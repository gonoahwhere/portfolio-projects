// Flutter's building blocks, needed to draw a test screen
import 'package:material_ui/material_ui.dart';

// flutter_test gives us test(), expect() and the checks used below
import 'package:flutter_test/flutter_test.dart';

// Drift's in memory database, for tests
import 'package:drift/native.dart';

// The database, the Project we save into it, and the Item and screen we are testing
import 'package:knowah/database/app_db.dart';
import 'package:knowah/screens/menu_screen.dart';
import 'package:knowah/models/project.dart';
import 'package:knowah/models/item.dart';

void main() {
    // TC50: each recent project has a menu button that shows Rename and Delete
    testWidgets('TC50: A recent project has a menu with Rename and Delete', (tester) async {
        // A fresh, empty database that lives only in memory
        final database = AppDB(NativeDatabase.memory());

        // One project, marked as opened so it shows in the recent list
        // runAsync lets real database work happen inside a widget test
        final project = Project(name: 'Side-Scroller');
        await tester.runAsync(() async {
            await database.saveProject(project);
            await database.markProjectOpened(project.id);
        });

        // Draw the Menu, passing it the database
        await tester.pumpWidget(MaterialApp(home: MenuScreen(database: database)));

        // Wait for the Menu to load its projects, then redraw
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
        await tester.pump();

        // Rename and Delete aren't showing yet
        expect(find.text('Rename'), findsNothing);
        expect(find.text('Delete'), findsNothing);

        // Press the Menu button next to the project
        // Each one has a name tag made from the project's Id, so the test finds the right one
        await tester.tap(find.byKey(Key('project-menu-${project.id}')));
        await tester.pumpAndSettle();

        // The menu should now show both choices
        expect(find.text('Rename'), findsOneWidget);
        expect(find.text('Delete'), findsOneWidget);

        // Close the database
        await tester.runAsync(() => database.close());
    });

    // TC52: choosing Rename opens a pop up with the current name, and Save shows the new name
    testWidgets('TC52a: Renaming a project from its menu shows the new name', (tester) async {
        // A fresh, empty database, with one project that has been opened
        final database = AppDB(NativeDatabase.memory());
        final project = Project(name: 'Side-Scroller');

        await tester.runAsync(() async {
            await database.saveProject(project);
            await database.markProjectOpened(project.id);
        });

        // Draw the Menu, and wait for it to load its projects
        await tester.pumpWidget(MaterialApp(home: MenuScreen(database: database)));
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
        await tester.pump();

        // The pop up has the same words as the Menu behind it, so this
        // only looks for things inside the pop up
        Finder inDialog(Finder finder) => find.descendant(
            of: find.byType(AlertDialog),
            matching: finder,
        );

        // Open the project's menu, and choose Rename
        await tester.tap(find.byKey(Key('project-menu-${project.id}')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Rename'));
        await tester.pumpAndSettle();

        // The pop up should be showing, with the current name already typed in the box
        expect(find.byType(AlertDialog), findsOneWidget);
        expect(inDialog(find.text('Side-Scroller')), findsOneWidget);

        // Replace the name with a new one, and press Save
        await tester.enterText(inDialog(find.byType(TextField)), 'Platformer');
        await tester.tap(find.text('Save'));

        // Wait for the database to save and the Menu to reload, then redraw
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
        await tester.pumpAndSettle();

        // the Menu should show the new name, and not the old one
        expect(find.text('Platformer'), findsOneWidget);
        expect(find.text('Side-Scroller'), findsNothing);

        // The database should hold the new name, under the same ID
        final saved = await tester.runAsync(() => database.getProjectById(project.id));
        expect(saved?.name, 'Platformer');

        // Close the database
        await tester.runAsync(() => database.close());
    });

    // TC52 (rule): renaming to an empty name shows a message, keeps the pop up open and changes nothing
    testWidgets('TC52b: An empty new name shows a message', (tester) async {
        // A fresh, empty database, with one project that has been opened
        final database = AppDB(NativeDatabase.memory());
        final project = Project(name: 'Side-Scroller');

        await tester.runAsync(() async {
            await database.saveProject(project);
            await database.markProjectOpened(project.id);
        });

        // Draw the Menu, and wait for it to load its projects
        await tester.pumpWidget(MaterialApp(home: MenuScreen(database: database)));
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
        await tester.pump();

        // The pop up has the same words as the Menu behind it, so this
        // only looks for things inside the pop up
        Finder inDialog(Finder finder) => find.descendant(
            of: find.byType(AlertDialog),
            matching: finder,
        );

        // Open the project's menu, and choose Rename
        await tester.tap(find.byKey(Key('project-menu-${project.id}')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Rename'));
        await tester.pumpAndSettle();

        // Clear the box, and press Save
        await tester.enterText(inDialog(find.byType(TextField)), '');
        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();

        // The message from the Project rule should be showing, and the pop up should still be open
        expect(find.text('Name cannot be empty'), findsOneWidget);
        expect(find.byType(AlertDialog), findsOneWidget);

        // The old name should be untouched in the database
        final saved = await tester.runAsync(() => database.getProjectById(project.id));
        expect(saved?.name, 'Side-Scroller');

        // Close the database
        await tester.runAsync(() => database.close());
    });

    // TC52 (rule): renaming to a name with more than 80 characters shows a message, keeps the pop up open and changes nothing
    testWidgets('TC52c: A name longer than 80 characters shows a message', (tester) async {
        // A fresh, empty database, with one project that has been opened
        final database = AppDB(NativeDatabase.memory());
        final project = Project(name: 'Side-Scroller');

        await tester.runAsync(() async {
            await database.saveProject(project);
            await database.markProjectOpened(project.id);
        });

        // Draw the Menu, and wait for it to load its projects
        await tester.pumpWidget(MaterialApp(home: MenuScreen(database: database)));
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
        await tester.pump();

        // The pop up has the same words as the Menu behind it, so this
        // only looks for things inside the pop up
        Finder inDialog(Finder finder) => find.descendant(
            of: find.byType(AlertDialog),
            matching: finder,
        );

        // Open the project's menu, and choose Rename
        await tester.tap(find.byKey(Key('project-menu-${project.id}')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Rename'));
        await tester.pumpAndSettle();

        // Clear the box, and press Save
        await tester.enterText(inDialog(find.byType(TextField)), 'a' * 81);
        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();

        // The message from the Project rule should be showing, and the pop up should still be open
        expect(find.text('Name cannot be longer than 80 characters'), findsOneWidget);
        expect(find.byType(AlertDialog), findsOneWidget);

        // The old name should be untouched in the database
        final saved = await tester.runAsync(() => database.getProjectById(project.id));
        expect(saved?.name, 'Side-Scroller');

        // Close the database
        await tester.runAsync(() => database.close());
    });

    // TC53: choosing Delete asks first, and Cancel keeps the project
    testWidgets('TC53a: Delete asks first and Cancel keeps the project', (tester) async {
        // A fresh, empty database, with one project that has been opened
        final database = AppDB(NativeDatabase.memory());
        final project = Project(name: 'Side-Scroller');

        await tester.runAsync(() async {
            await database.saveProject(project);
            await database.markProjectOpened(project.id);
        });

        // Draw the Menu, and wait for it to load its projects
        await tester.pumpWidget(MaterialApp(home: MenuScreen(database: database)));
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
        await tester.pump();

        // The pop up has the same words as the Menu behind it, so this
        // only looks for things inside the pop up
        Finder inDialog(Finder finder) => find.descendant(
            of: find.byType(AlertDialog),
            matching: finder,
        );

        // Open the project's menu, and choose Delete
        // A confirmation pop up should appear
        await tester.tap(find.byKey(Key('project-menu-${project.id}')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Delete'));
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsOneWidget);

        // Press Cancel, the pop up should close
        await tester.tap(inDialog(find.text('Cancel')));
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsNothing);

        // The project should still be on the Menu, and in the database
        expect(find.text('Side-Scroller'), findsOneWidget);
        final saved = await tester.runAsync(() => database.getProjectById(project.id));
        expect(saved, isNotNull);

        // Close the database
        await tester.runAsync(() => database.close());
    });

    // TC53: confirming Delete removes the project and its items
    testWidgets('TC53b: Confirming Delete removes the project and its items', (tester) async {
        // A fresh, empty database, with one project that has been opened
        final database = AppDB(NativeDatabase.memory());
        final project = Project(name: 'Side-Scroller');

        await tester.runAsync(() async {
            await database.saveProject(project);
            await database.markProjectOpened(project.id);
        });

        // Draw the Menu, and wait for it to load its projects
        await tester.pumpWidget(MaterialApp(home: MenuScreen(database: database)));
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
        await tester.pump();

        // The pop up has the same words as the Menu behind it, so this
        // only looks for things inside the pop up
        Finder inDialog(Finder finder) => find.descendant(
            of: find.byType(AlertDialog),
            matching: finder,
        );

        // Open the project's menu, and choose Delete
        // A confirmation pop up should appear
        await tester.tap(find.byKey(Key('project-menu-${project.id}')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Delete'));
        await tester.pumpAndSettle();

        // Confirm by pressing Delete inside the pop up
        await tester.tap(inDialog(find.text('Delete')));

        // Wait for the database to finish and the Menu to reload, then redraw
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
        await tester.pumpAndSettle();

        // The project should be gone from the Menu
        expect(find.text('Side-Scroller'), findsNothing);

        // it should also be gone from the database, along with its items
        final gone = await tester.runAsync(() => database.getProjectById(project.id));
        expect(gone, isNull);
        final items = await tester.runAsync(() => database.getItemsForProject(project.id));
        expect(items, isEmpty);

        // Close the database
        await tester.runAsync(() => database.close());
    });
}