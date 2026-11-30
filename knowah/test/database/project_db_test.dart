// drift/native.dart lets us make a database that lives only in memory
import 'package:drift/native.dart';

// flutter_test gives us test(), expect() and the checks used below
import 'package:flutter_test/flutter_test.dart';

// The database, the Item it saves and the project it saves into
import 'package:knowah/database/app_db.dart';
import 'package:knowah/models/project.dart';
import 'package:knowah/models/item.dart';

void main() {
    // 'late' means this gets its value later, in setUp
    late AppDB database;

    // setUp runs before every test, so each test starts wtih a fresh empty database
    setUp(() {
        database = AppDB(NativeDatabase.memory());
    });

    // tearDown runs after every test and closes the database
    tearDown(() async {
        await database.close();
    });

    // TC23: a saved project can be found again
    test('TC23: A saved project can be found again', () async {
        final project = Project(name: 'Side-Scroller');

        await database.saveProject(project);

        // The list of all projects should contain a project with the ID
        // The IDs are compared as the database gives back a new Project object
        final all = await database.getAllProjects();
        expect(all.map((p) => p.id), contains(project.id));

        // Finding it by ID should give back the same name
        final found = await database.getProjectById(project.id);
        expect(found?.name, 'Side-Scroller');
    });

    // TC24: saving with an ID that is already there replaces the old project
    test('TC24: Saving a project with an existing ID replaces it', () async {
        await database.saveProject(Project(name: 'Side-Scroller', id: 'abc'));
        await database.saveProject(Project(name: 'Card Battler', id: 'abc'));

        // Only one project should exist, and it should be the newer one
        final all = await database.getAllProjects();
        expect(all.length, 1);
        expect(all.first.name, 'Card Battler');
    });

    // TC25: a deleted project is gone
    test('TC25: A deleted project is gone', () async {
        final project = Project(name: 'Side-Scroller');
        await database.saveProject(project);

        await database.deleteProject(project.id);

        // The list is empty, and looking it by ID finds nothing
        expect(await database.getAllProjects(), isEmpty);
        expect(await database.getProjectById(project.id), isNull);
    });

    // TC49: deleting a project also deletes its items, and leaves other projects items alone
    test('TC49: Deleting a project also deletes its items', () async {
        // Two projects, each with one item
        final doomed = Project(name: 'Side-Scroller');
        final kept = Project(name: 'Card Battler');

        await database.saveProject(doomed);
        await database.saveProject(kept);

        await database.saveItem(Item(title: 'Double Jump', projectId: doomed.id));
        await database.saveItem(Item(title: 'Card Draw', projectId: kept.id));

        // Delete the first project
        await database.deleteProject(doomed.id);

        // Its items should be gone too
        expect(await database.getItemsForProject(doomed.id), isEmpty);

        // The other projects items should still be there
        final keptItems = await database.getItemsForProject(kept.id);
        expect(keptItems.length, 1);
        expect(keptItems.first.title, 'Card Draw');
    });

    // TC51: renaming a project changes its name, and keeps its ID and its items
    test('TC51a: Renaming a project keeps its ID and its items', () async {
        // A project with one item inside it
        final project = Project(name: 'Side-Scroller');
        await database.saveProject(project);
        await database.saveItem(Item(title: 'Double Jump', projectId: project.id));

        // Rename it
        await database.renameProject(project.id, 'Platformer');

        // Looking it up by the same ID should give teh new name
        final found = await database.getProjectById(project.id);
        expect(found?.name, 'Platformer');

        // The item inside should still be there
        final items = await database.getItemsForProject(project.id);
        expect(items.length, 1);
    });

    // TC51 (rule): renaming to an empty name is refused, and the old name stays
    test('TC51b: Renaming a project to an empty name is refused', () async {
        final project = Project(name: 'Side-Scroller');
        await database.saveProject(project);

        // expectLater waits for the rename to finish, then checks that it threw an error
        await expectLater(database.renameProject(project.id, ''), throwsArgumentError);

        // The old name should be untouched
        final found = await database.getProjectById(project.id);
        expect(found?.name, 'Side-Scroller');
    });

    // TC51 (rule): renaming to a name longer than 80 characters is refused, and the old name stays
    test('TC51c: Renaming to a name longer than 80 characters is refused', () async {
        final project = Project(name: 'Side-Scroller');
        await database.saveProject(project);

        // expectLater waits for the rename to finish, then checks that it threw an error
        await expectLater(database.renameProject(project.id, 'a' * 81), throwsArgumentError);

        // The old name should be untouched
        final found = await database.getProjectById(project.id);
        expect(found?.name, 'Side-Scroller');
    });
}