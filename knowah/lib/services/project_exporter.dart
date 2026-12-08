// Gives access to jsonEncoder, used for turning Maps and Lists into JSON text
import 'dart:convert';

// The bundle containing everything about a project
import 'package:knowah/models/project_bundle.dart';

// Turns a project into text that can be copied
class ProjectExporter {
    // The name that marks a text as a KNOWAH project
    static const String formatName = 'knowah-project';

    // The version of the format
    // If the format changes, this increases so old files are still recognised
    static const int formatVersion = 1;

    // Turns a bundle into JSON text
    static String export(ProjectBundle bundle) {
        // A Map is a list of named pieces
        final Map<String, Object> data = {
            'format': formatName,
            'version': formatVersion,
            'project': {
                'id': bundle.project.id,
                'name': bundle.project.name,
            },

            // One entry for every item
            'items': [
                for (final item in bundle.items)
                    {
                        'id': item.id,
                        'title': item.title,
                        'description': item.description,
                        // .name turns ItemStatus.active into the text 'active'
                        'status': item.status.name,
                    },
            ],
            'tags': [
                for (final tag in bundle.tags)
                    {
                        'id': tag.id,
                        'name': tag.name,
                        'colour': tag.colour.name,
                    },
            ],
            
            // One entry for every pair, item and tag
            'itemTags': [
                for (final entry in bundle.itemTags.entries)
                    for (final tagId in entry.value)
                        {'itemId': entry.key, 'tagId': tagId},
            ],

            // Links point at their items by ID
            'links': [
                for (final link in bundle.links)
                    {
                        'from': link.from.id,
                        'to': link.to.id,
                        'type': link.type.name,
                    },
            ],
        };

        // withIndent adds line breaks and spaces, so the text remains easy to read and copy
        return const JsonEncoder.withIndent('  ').convert(data);        
    }
}