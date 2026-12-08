// Gives access to jsonDecode, used to turn JSON text into Maps and Lists
import 'dart:convert';

// The Project, Item, Link, Tag and tag colours, and the project bundle
import 'package:knowah/models/project.dart';
import 'package:knowah/models/item.dart';
import 'package:knowah/models/link.dart';
import 'package:knowah/models/tag.dart';
import 'package:knowah/models/project_bundle.dart';
import 'package:knowah/themes/tag_colour.dart';

// The exporter, so the importer knows the format name and version to export
import 'package:knowah/services/project_exporter.dart';

// What is thrown when text can't be imported
// Uses plain English, so screen can show to user as it is
class ImportException implements Exception {
    final String message;

    const ImportException(this.message);

    // toString is what shows if the exception is printed
    @override
    String toString() => message;
}

// Turns exported text back into a project, as a new copy
// Checks before trusting data
class ProjectImporter {
    // The longest text that will be read, about 1MB
    // A limit stops huge amounts of text from freezing the app
    static const int maxLength = 1000000;

    // Reads the text and builds a bundle with new IDs for everything
    // Nothing keeps the ID it had in the text, imports can never overwrite an existing project
    // Throws an ImportException with a clear message, if the text cannot be imported
    static ProjectBundle importText(String text) {
        // Check 1, the size
        if (text.length > maxLength) {
            throw const ImportException('The text is too large to import');
        }

        // Check 2, is the text JSON?
        final Object? decoded;
        try {
            decoded = jsonDecode(text);
        } on FormatException {
            throw const ImportException('The text is not valid JSON');
        }

        // Check 3, JSON can be list or number, but a project is a Map
        // Check 4, it must say that it is a KNOWAH project
        if (decoded is! Map<String, dynamic> || decoded['format'] != ProjectExporter.formatName) {
            throw const ImportException('This is not a KNOWAH project');
        }
        final data = decoded;

        // Check 5, the version must be one that this app understands
        if (!data.containsKey('version')) {
            throw const ImportException('Missing required part: version');
        }

        if (data['version'] != ProjectExporter.formatVersion) {
            throw ImportException('Unsupported version: ${data['version']}');
        }

        // Check 6, the contents, building each piece as it is checked
        // The models enforce the app's rules using ArgumentError
        // catch below turns those into ImportExceptions using the rule's own message
        try {
            // Project makes its own fresh ID, and checks the name
            final projectData = _object(data, 'project');
            final project = Project(name: _string(projectData, 'name'));

            // Which old item ID became which new Item
            final itemsByOldId = <String, Item>{};
            for (final entry in _list(data, 'items')) {
                // Item makes its own fresh ID, and runs the title rules
                itemsByOldId[_string(entry, 'id')] = Item(
                    title: _string(entry, 'title'),
                    // The description is optional, so empty ones are fine
                    description: entry['description'] is String ? entry['description'] as String : '',
                    // byName turns the text 'active' back into ItemStatus.active
                    status: ItemStatus.values.byName(_string(entry, 'status')),
                    // Every item belongs to the new project
                    projectId: project.id,
                );
            }

            // The same for tags
            final tagsByOldId = <String, Tag>{};
            // The names seen so far, in lowercase, so 'Combat' and 'combat' count as the same
            final tagNames = <String>{};
            for (final entry in _list(data, 'tags')) {
                final tag = Tag(
                    name: _string(entry, 'name'),
                    // fromName turns the text 'pink' back into TagColour.pink
                    colour: TagColour.fromName(_string(entry, 'colour')),
                    projectId: project.id,
                );

                // A Set's add gives back false if the name was already in it
                // Reject the import with a clear message
                if (!tagNames.add(tag.name.toLowerCase())) {
                    throw ImportException('Two tags have the same name: ${tag.name}');
                }

                tagsByOldId[_string(entry, 'id')] = tag;
            }

            // Which tag is on which item, using the new IDs
            final itemTags = <String, List<String>>{};
            for (final entry in _list(data, 'itemTags')) {
                // Loop up the new item and the new tag by the old IDs
                final item = itemsByOldId[_string(entry, 'itemId')];
                final tag = tagsByOldId[_string(entry, 'tagId')];
                if (item == null || tag == null) {
                    throw const ImportException('A tag pair points at an item or tag that is not in the file');
                }
                // putIfAbsent makes an empty list for the item the first time it is seen
                itemTags.putIfAbsent(item.id, () => []).add(tag.id);
            }

            // The links, joining the new items
            final links = <Link>[];
            for (final entry in _list(data, 'links')) {
                final from = itemsByOldId[_string(entry, 'from')];
                final to = itemsByOldId[_string(entry, 'to')];
                if (from == null || to == null) {
                    throw const ImportException('A link points at an item that is not in the file');
                }

                links.add(Link(
                    type: LinkType.values.byName(_string(entry, 'type')),
                    from: from,
                    to: to,
                ));
            }

            return ProjectBundle(
                project: project,
                items: itemsByOldId.values.toList(),
                tags: tagsByOldId.values.toList(),
                itemTags: itemTags,
                links: links,
            );
        } on ArgumentError catch (error) {
            // A rule was broken, so reject the import, and pass on the rule's own message
            throw ImportException(error.message.toString());
        }
    }

    // Reads a piece of text from a Map, and checks it is there
    static String _string(Map<String, dynamic> data, String key) {
        final value = data[key];
        if (value == null) {
            throw ImportException('Missing required part: $key');
        }

        if (value is! String) {
            throw ImportException('Wrong kind of data for: $key');
        }

        return value;
    }

    // Reads an object from a Map, and checks it is there
    static Map<String, dynamic> _object(Map<String, dynamic> data, String key) {
        final value = data[key];
        if (value == null) {
            throw ImportException('Missing required part: $key');
        }

        if (value is! Map<String, dynamic>) {
            throw ImportException('Wrong kind of data for: $key');
        }

        return value;
    }

    // Reads a list of objets from a map, and checks the list is there and only holds objects
    static List<Map<String, dynamic>> _list(Map<String, dynamic> data, String key) {
        final value = data[key];
        if (value == null) {
            throw ImportException('Missing required part: $key');
        }

        if (value is! List) {
            throw ImportException('Wrong kind of data for: $key');
        }

        final result = <Map<String, dynamic>>[];
        for (final entry in value) {
            if (entry is! Map<String, dynamic>) {
                throw ImportException('Wrong kind of data for: $key');
            }
            result.add(entry);
        }

        return result;
    }
}