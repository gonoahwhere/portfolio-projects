// Flutter's building blocks, needed to draw a test screen
import 'package:material_ui/material_ui.dart';

// flutter_test gives us test(), expect() and the checks used below
import 'package:flutter_test/flutter_test.dart';

// Drift's in memory database, for tests
import 'package:drift/native.dart';

// The database and the Project we save into it
// Recent project jobs don't exist so tests will fail
import 'package:knowah/database/app_db.dart';
import 'package:knowah/models/project.dart';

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

    // TC35: the recent list is the 3 most recently opened projects, newest first
    test('TC35: Recent projects are the 3 newest, with newest first', () async {
        // Four projects
        final alpha = Project(name: 'Alpha');
        final beta = Project(name: 'Beta');
        final gamma = Project(name: 'Gamma');
        final delta = Project(name: 'Delta');
        
        for (final project in [alpha, beta, gamma, delta]) {
            await database.saveProject(project);
        }

        // Open them on four different days, so the order is certain
        await database.markProjectOpened(alpha.id, DateTime(2026, 11, 1));
        await database.markProjectOpened(beta.id, DateTime(2026, 11, 2));
        await database.markProjectOpened(gamma.id, DateTime(2026, 11, 3));
        await database.markProjectOpened(delta.id, DateTime(2026, 11, 4));

        // Only the 3 newest should come back, with the newest first
        // .map turns the list of Projects into a list of their names
        final recent = await database.getRecentProjects();
        expect(recent.map((p) => p.name), ['Delta', 'Gamma', 'Beta']);
    });

    // TC36: opening a project moves it to the top of the list
    test('TC36: Opening a project moves it to the top', () async {
        // Four projects
        final alpha = Project(name: 'Alpha');
        final beta = Project(name: 'Beta');
        final gamma = Project(name: 'Gamma');
        final delta = Project(name: 'Delta');
        
        for (final project in [alpha, beta, gamma, delta]) {
            await database.saveProject(project);
        }

        // Open them on four different days, so the order is certain
        await database.markProjectOpened(alpha.id, DateTime(2026, 11, 1));
        await database.markProjectOpened(beta.id, DateTime(2026, 11, 2));
        await database.markProjectOpened(gamma.id, DateTime(2026, 11, 3));
        await database.markProjectOpened(delta.id, DateTime(2026, 11, 4));

        // Open the oldest project again, on a later day
        await database.markProjectOpened(alpha.id, DateTime(2026, 11, 5));

        // Alpha should now be first, and Beta should have dropped out of the top 3
        final recent = await database.getRecentProjects();
        expect(recent.map((p) => p.name), ['Alpha', 'Delta', 'Gamma']);
    });
}