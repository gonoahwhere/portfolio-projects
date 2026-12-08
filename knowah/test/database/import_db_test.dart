// drift/native.dart lets us make a database that lives only in memory
import 'package:drift/native.dart';

// flutter_test gives us test(), expect() and the checks used below
import 'package:flutter_test/flutter_test.dart';

// The database that is being tested, the items in it don't exist yet
import 'package:knowah/database/app_db.dart';

// The Item, Project, Project Bundle and Tag being saved into it
import 'package:knowah/models/item.dart';
import 'package:knowah/models/tag.dart';
import 'package:knowah/models/project.dart';
import 'package:knowah/models/project_bundle.dart';

// The exporter and importer
import 'package:knowah/services/project_exporter.dart';
import 'package:knowah/services/project_importer.dart';

// The shared sample project
import '../helpers/sample_bundle.dart';

void main() {
    // 'late' means this gets its value later, in setUp below
    late AppDB database;

    // setUp runs before every test, so each test starts with a fresh empty database
    setUp(() {
        database = AppDB(NativeDatabase.memory());
    });

    // tearDown runs after every test and closes the database
    tearDown(() async {
        await database.close();
    });

    // Exports the same project to text, then imports that text into a new bundle
    ProjectBundle importedSample() => ProjectImporter.importText(ProjectExporter.export(sampleBundle()));

    // TC69: importing saves the project, items, tags, tag pairs and links, attached to the new project
    test('TC69a: Importing saves the whole project', () async {
        final bundle = importedSample();

        await database.importProject(bundle);

        // The project is saved, under its new ID
        final project = await database.getProjectById(bundle.project.id);
        expect(project?.name, 'Platformer');

        // Its two items are saved
        final items = await database.getItemsForProject(bundle.project.id);
        expect(items.length, 2);

        // Its tag is saved, and it is on the first item
        final tags = await database.getTagsForProject(bundle.project.id);
        expect(tags.length, 1);
        final doubleJump = items.firstWhere((i) => i.title == 'Double Jump');
        expect((await database.getTagsForItem(doubleJump.id)).map((t) => t.name), ['movement']);

        // Its link is saved, between the two new items
        final links = await database.getLinksForProject(bundle.project.id);
        expect(links.length, 1);
        expect(links.first.from.title, 'Double Jump');
        expect(links.first.to.title, 'Level 2');
    });

    // TC69: an existing project with the same name is left alone, and the import is a separate copy
    test('TC69b: Importing never overwrites an existing project', () async {
        // An existing project that has the same name as the one being imported, with one item of its own
        final existing = Project(name: 'Platformer');
        await database.saveProject(existing);
        await database.saveItem(Item(title: 'My Own Item', projectId: existing.id));

        // Import the sample, which is also called 'Platformer'
        final bundle = importedSample();
        await database.importProject(bundle);

        // There should now be two projects, with two different IDs
        final all = await database.getAllProjects();
        expect(all.length, 2);
        expect(bundle.project.id, isNot(existing.id));
        
        // The existing project still only has its own item
        final existingItems = await database.getItemsForProject(existing.id);
        expect(existingItems.map((i) => i.title), ['My Own Item']);
    });

    // TC69: if something goes wrong halfway, nothing is saved
    test('TC69c: A failed import saves nothing', () async {
        // A bundle with two tags whose names clash, ignoring capitalisation
        // The database rejects the second tag, which is halfway through the import
        final project = Project(name: 'Broken');
        final bundle = ProjectBundle(
            project: project,
            tags: [
                Tag(name: 'Combat', projectId: project.id),
                Tag(name: 'combat', projectId: project.id),
            ],
        );

        // The import should fail with the database's own message
        await expectLater(database.importProject(bundle), throwsArgumentError);

        // The project was saved before the failure, so if it is still there, the import was not all or nothing
        expect(await database.getAllProjects(), isEmpty);
        expect(await database.getTagsForProject(project.id), isEmpty);
    });
}