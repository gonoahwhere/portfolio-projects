// Gives access to jsonDecode and jsonEncode, used for break valid text on purpose
import 'dart:convert';


// flutter_test gives us test(), expect() and the checks used below
import 'package:flutter_test/flutter_test.dart';

// The Project, Item, Link, Tag and tag colours, and the project bundle
import 'package:knowah/models/project.dart';
import 'package:knowah/models/item.dart';
import 'package:knowah/models/link.dart';
import 'package:knowah/models/tag.dart';
import 'package:knowah/models/project_bundle.dart';
import 'package:knowah/themes/tag_colour.dart';

// The exporter makes valid text, importer checks text stays valid
import 'package:knowah/services/project_exporter.dart';
import 'package:knowah/services/project_importer.dart';

void main() {
    // The same small project as the import/export tests
    ProjectBundle sampleBundle() {
        final doubleJump = Item(id: 'item-1', title: 'Double Jump', description: 'Press Space twice', status: ItemStatus.active);
        final level2 = Item(id: 'item-2', title: 'Level 2');
        final movement = Tag(id: 'tag-1', name: 'movement', colour: TagColour.pink);

        return ProjectBundle(
            project: Project(id: 'project-1', name: 'Platformer'),
            items: [doubleJump, level2],
            tags: [movement],
            // Which tags are on which items
            itemTags: {'item-1': ['tag-1']},
            links: [Link(type: LinkType.introducedIn, from: doubleJump, to: level2)]
        );
    }

    // The valid text, turned into a Map so a test can break part of it
    // jsonEncode then turns the broken Map back into text
    Map<String, dynamic> sampleData() => jsonDecode(ProjectExporter.export(sampleBundle())) as Map<String, dynamic>;

    // Checks that importing the text throws an ImportException
    Matcher importError(String words) => throwsA(isA<ImportException>().having((e) => e.message, 'message', contains(words)));

    // group() bundles related tests together under one name
    group('Import checks', () {
        // TC68: text that isn't JSON at all is rejected
        test('TC68a: Text that is not JSON is rejected', () {
            expect(() => ProjectImporter.importText('this is not json'), importError('not valid JSON'));
        });

        // TC68: JSON that isn't a KNOWAH project is rejected
        test('TC68b: JSON that is not a KNOWAH project is rejected', () {
            // Right shape, wrong format name
            final wrongName = sampleData()..['format'] = 'something-else';
            expect(() => ProjectImporter.importText(jsonEncode(wrongName)), importError('not a KNOWAH project'));

            // A list, where a project should be an object
            expect(() => ProjectImporter.importText('[1, 2, 3]'), importError('not a KNOWAH project'));
        });

        // TC68: a version this app doesn't understand is rejected
        test('TC68c An unsupported version is rejected:', () {
            final future = sampleData()..['version'] = 99;
            expect(() => ProjectImporter.importText(jsonEncode(future)), importError('Unsupported version: 99'));
        });

        // TC68: text with a required part missing is rejected
        test('TC68d: A missing required part is rejected', () {
            // The whoe items list is missing
            final noItems = sampleData()..remove('items');
            expect(() => ProjectImporter.importText(jsonEncode(noItems)), importError('Missing required part: items'));

            // One item has no title
            final noTitle = sampleData();
            ((noTitle['items'] as List)[0] as Map).remove('title');
            expect(() => ProjectImporter.importText(jsonEncode(noTitle)), importError('Missing required part: title'));
        });

        // TC68: text over the size limit is rejected
        test('TC68e: Text over the size limit is rejected', () {
            final huge = 'a' * (ProjectImporter.maxLength + 1);
            expect(() => ProjectImporter.importText(huge), importError('too large'));
        });

        // TC68: names and titles that break the app's rules are rejected, with the rule's own message
        test('TC68f: Data that breaks the app\'s rules is rejected', () {
            // An empty project name
            final noName = sampleData();
            (noName['project'] as Map)['name'] = '';
            expect(() => ProjectImporter.importText(jsonEncode(noName)), importError('Name cannot be empty'));

            // An item title over 80 characters
            final longTitle = sampleData();
            ((longTitle['items'] as List)[0] as Map)['title'] = 'a' * 81;
            expect(() => ProjectImporter.importText(jsonEncode(longTitle)), importError('Title cannot be longer than 80'));

            // A tag name over 24 characters
            final longTag = sampleData();
            ((longTag['tags'] as List)[0] as Map)['name'] = 'a' * 25;
            expect(() => ProjectImporter.importText(jsonEncode(longTag)), importError('Name cannot be longer than 24'));
        });

        // TC68: links and tag pairs that point at something not in the file are rejected
        test('TC68g: A link or tag pair pointing at nothing is rejected', () {
            // A link to an item that isn't in the file
            final badLink = sampleData();
            ((badLink['links'] as List)[0] as Map)['to'] = 'item-99';
            expect(() => ProjectImporter.importText(jsonEncode(badLink)), importError('not in the file'));

            // A tag pair using a tag that isn't in the file
            final badPair = sampleData();
            ((badPair['itemTags'] as List)[0] as Map)['tagId'] = 'tag-99';
            expect(() => ProjectImporter.importText(jsonEncode(badPair)), importError('not in the file'));
        });

        // TC68: two tags with the same name, ignoring capitalisation are rejected
        test('TC68h: Two tags with the same name are rejected', () {
            final data = sampleData();

            // Add a second tag whose name matches the first, but in capitals
            (data['tags'] as List).add({'id': 'tag-2', 'name': 'MOVEMENT', 'colour': 'lime'});
            expect(() => ProjectImporter.importText(jsonEncode(data)), importError('same name'));
        });
    });
}