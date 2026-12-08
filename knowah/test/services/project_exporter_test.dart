// Gives access to jsonDecode, used for turning JSON text into Dart maps and lists
import 'dart:convert';

// flutter_test gives us test(), expect() and the checks used below
import 'package:flutter_test/flutter_test.dart';

// The Project, Item, Links, Tag and Tag colours that go into the export
import 'package:knowah/models/project.dart';
import 'package:knowah/models/item.dart';
import 'package:knowah/models/link.dart';
import 'package:knowah/models/tag.dart';
import 'package:knowah/themes/tag_colour.dart';

// These files don't exist yet
import 'package:knowah/models/project_bundle.dart';
import 'package:knowah/services/project_exporter.dart';

void main() {
    // A small project that each test below uses
    // It has two items, a tag on the first item, and a link between the items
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

    // group() bundles related tests together under one name
    group('Export', () {
        // TC66: the text says what it is, which version of the format it is, and whichproject
        test('TC66a: Export has a format name, a version and a project name', () {
            final text = ProjectExporter.export(sampleBundle());

            // jsonDecode turns the text back into a Map
            final data = jsonDecode(text) as Map<String, dynamic>;

            expect(data['format'], 'knowah-project');
            expect(data['version'], 1);
            expect((data['project'] as Map)['name'], 'Platformer');
        });

        // TC66: every item is exported with its title, description and status
        test('TC66b: Export includes every item with its details', () {
            final data = jsonDecode(ProjectExporter.export(sampleBundle())) as Map<String, dynamic>;
            final items = data['items'] as List;

            expect(items.length, 2);
            expect(items[0]['id'], 'item-1');
            expect(items[0]['title'], 'Double Jump');
            expect(items[0]['description'], 'Press Space twice');
            expect(items[0]['status'], 'active');
            expect(items[1]['title'], 'Level 2');
        });

        // TC66: tags, tag pairs and links are exported, using IDs to point at item and tags
        test('TC66c: Export includes the tags, the tag pairs and the links', () {
            final data = jsonDecode(ProjectExporter.export(sampleBundle())) as Map<String, dynamic>;

            // The tag, with its colour stored as text
            final tags = data['tags'] as List;
            expect(tags.length, 1);
            expect(tags[0]['id'], 'tag-1');
            expect(tags[0]['name'], 'movement');
            expect(tags[0]['colour'], 'pink');

            // Which tag is on which item
            final itemTags = data['itemTags'] as List;
            expect(itemTags.length, 1);
            expect(itemTags[0]['itemId'], 'item-1');
            expect(itemTags[0]['tagId'], 'tag-1');

            // The link, pointing at the two items by ID
            final links = data['links'] as List;
            expect(links.length, 1);
            expect(links[0]['from'], 'item-1');
            expect(links[0]['to'], 'item-2');
            expect(links[0]['type'], 'introducedIn');
        });
    });
}