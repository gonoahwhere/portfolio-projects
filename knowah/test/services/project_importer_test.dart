// flutter_test gives us test(), expect() and the checks used below
import 'package:flutter_test/flutter_test.dart';

// The Project, Item, Link, Tag and tag colours, and the project bundle
import 'package:knowah/models/project.dart';
import 'package:knowah/models/item.dart';
import 'package:knowah/models/link.dart';
import 'package:knowah/models/tag.dart';
import 'package:knowah/models/project_bundle.dart';
import 'package:knowah/themes/tag_colour.dart';

// The exporter, which makes the text that these tests import
import 'package:knowah/services/project_exporter.dart';

// This file doesn't exist yet
import 'package:knowah/services/project_importer.dart';

void main() {
    // The same small project as the export tests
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

    // The text that export makes from the project
    String sampleText() => ProjectExporter.export(sampleBundle());

    // group() bundles related tests together under one name
    group('Import', () {
        // TC67: importing reads the project and its items back out of the text
        test('TC67a: Import reads the project and its items', () {
            final bundle = ProjectImporter.importText(sampleText());

            expect(bundle.project.name, 'Platformer');
            expect(bundle.items.length, 2);
            expect(bundle.items[0].title, 'Double Jump');
            expect(bundle.items[0].description, 'Press Space twice');
            expect(bundle.items[0].status, ItemStatus.active);
            expect(bundle.items[1].title, 'Level 2');
            expect(bundle.items[1].status, ItemStatus.draft);
        });

        // TC67: every ID is replaced, so an import can never match, or overwrite an existing project
        test('TC67b: Import gives everything new IDs and never attaches it to the new project', () {
            final bundle = ProjectImporter.importText(sampleText());

            // None of the IDs written in the text should be reused
            expect(bundle.project.id, isNot('project-1'));
            expect(bundle.items.map((i) => i.id), isNot(contains('item-1')));
            expect(bundle.items.map((i) => i.id), isNot(contains('item-2')));
            expect(bundle.tags.map((t) => t.id), isNot(contains('tag-1')));

            // Every item and tag should belong to the new project
            for (final item in bundle.items) {
                expect(item.projectId, bundle.project.id);
            }

            for (final tag in bundle.tags) {
                expect(tag.projectId, bundle.project.id);
            }
        });

        // TC67: the tags, tag pairs and links survive, pointing at the new IDs
        test('TC67c: Tags, tag pairs and links survive, pointing at the new IDs', () {
            final bundle = ProjectImporter.importText(sampleText());

            // The tag, with its colour
            expect(bundle.tags.length, 1);
            expect(bundle.tags.first.name, 'movement');
            expect(bundle.tags.first.colour, TagColour.pink);

            // The taf is on Double Jump, found using the new IDs
            expect(bundle.itemTags[bundle.items[0].id], [bundle.tags.first.id]);

            // The link joins the same two items, found using the new IDs
            expect(bundle.links.length, 1);
            expect(bundle.links.first.type, LinkType.introducedIn);
            expect(bundle.links.first.from.id, bundle.items[0].id);
            expect(bundle.links.first.to.id, bundle.items[1].id);
        });

        // TC67: importing the same text twice makes two separate copies
        test('TC67d: Importing teh same text twice makes two separate copies', () {
            final first = ProjectImporter.importText(sampleText());
            final second = ProjectImporter.importText(sampleText());

            expect(first.project.id, isNot(second.project.id));
            expect(first.items[0].id, isNot(second.items[0].id));
            expect(first.tags[0].id, isNot(second.tags[0].id));
        });
    });
}
