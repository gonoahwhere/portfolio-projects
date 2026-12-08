// Flutter's building blocks, needed to draw a test screen
import 'package:material_ui/material_ui.dart';

// testWidgets allows testing a screen without opening the app
import 'package:flutter_test/flutter_test.dart';

// Drift's in memory database, for tests
import 'package:drift/native.dart';

// The database, the Item and Project saved into it, and the screen that is tested
import 'package:knowah/database/app_db.dart';
import 'package:knowah/models/item.dart';
import 'package:knowah/models/project.dart';
import 'package:knowah/screens/menu_screen.dart';

// Turns a project into the text that gets pasted back in
import 'package:knowah/services/project_exporter.dart';

void main() {
    // Sets up a database with one opened project that has one item, and shows the Menu
    Future<(AppDB, Project)> showMenu(WidgetTester tester) async {
        final database = AppDB(NativeDatabase.memory());
        final project = Project(name: 'Platformer');

        // runAsync lets real database work happen inside a widget test
        await tester.runAsync(() async {
            await database.saveProject(project);
            await database.markProjectOpened(project.id);
            await database.saveItem(Item(title: 'Wall Slide', projectId: project.id));
        });

        // Draw the Menu, and wait for it to load its projects
        await tester.pumpWidget(MaterialApp(home: MenuScreen(database: database)));
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
        await tester.pump();

        return (database, project);
    }

    // The pop up has some of the same words as the Menu behind it
    Finder inDialog(Finder finder) => find.descendant(
        of: find.byType(AlertDialog),
        matching: finder,
    );

    // TC71: Import Project opens a pop up with a text box, and Cancel closes it with nothing imported
    testWidgets('TC71a: Import Project opens a pop up, and Cancel imports nothing', (tester) async {
        final (database, _) = await showMenu(tester);

        // Press Import Project, the pop up should appear, with a box to paste into
        await tester.tap(find.text('Import Project'));
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsOneWidget);
        expect(find.byKey(const Key('project-import-text')), findsOneWidget);

        // Press Cancel, the pop up shoud close
        await tester.tap(inDialog(find.text('Cancel')));
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsNothing);

        // Nothing should have been imported, still only the one project
        final all = await tester.runAsync(() => database.getAllProjects());
        expect(all!.length, 1);

        await tester.runAsync(() => database.close());
    });

    // TC71: pasting exported text and pressing Import adds a separate copy of the project
    testWidgets('TC71b: Imported exported text adds a separate copy', (tester) async {
        final (database, original) = await showMenu(tester);

        // Export the project to text, the same text the Export pop up shows
        final bundle = await tester.runAsync(() => database.getProjectBundle(original.id));
        final text = ProjectExporter.export(bundle!);

        // Press Import Project, paste the text into the box, and press Import
        await tester.tap(find.text('Import Project'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byKey(const Key('project-import-text')), text);
        await tester.tap(inDialog(find.text('Import')));

        // Wait for the database to save and the Menu to reload, then redraw
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
        await tester.pumpAndSettle();

        // The pop up should be closed, and the Menu should now list two projects called Platformer
        expect(find.byType(AlertDialog), findsNothing);
        expect(find.text('Platformer'), findsNWidgets(2));

        // The database should hold two projects with different IDs
        final all = await tester.runAsync(() => database.getAllProjects());
        expect(all!.length, 2);
        final copy = all.firstWhere((p) => p.id != original.id);

        // The copy has its own item, and the original still has its own
        final copyItems = await tester.runAsync(() => database.getItemsForProject(copy.id));
        expect(copyItems!.map((i) => i.title), ['Wall Slide']);
        final originalItems = await tester.runAsync(() => database.getItemsForProject(original.id));
        expect(originalItems!.map((i) => i.title), ['Wall Slide']);

        await tester.runAsync(() => database.close());
    });

    // TC72: a text that cannot be imported shows the reason, keeps the pop up open and saves nothing
    testWidgets('TC72a: Text that is not a project shows the reason', (tester) async {
        final (database, _) = await showMenu(tester);

        // Press Import Project, type something that is not JSON, and press Import
        await tester.tap(find.text('Import Project'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byKey(const Key('project-import-text')), 'this is not json');
        await tester.tap(inDialog(find.text('Import')));
        await tester.pumpAndSettle();

        // The reason from the importer should be showing, under the box
        expect(find.text('The text is not valid JSON'), findsOneWidget);

        // The pop up should still be open, so the user can fix it
        expect(find.byType(AlertDialog), findsOneWidget);

        // Nothing should have been imported, still only the one project
        final all = await tester.runAsync(() => database.getAllProjects());
        expect(all!.length, 1);

        await tester.runAsync(() => database.close());
    });

    // TC72: text that breaks one of the app's rules shows that rule's message
    testWidgets('TC72b: Text that breaks a rule shows the rule', (tester) async {
        final (database, original) = await showMenu(tester);

        // Export the project, then break the text
        final bundle = await tester.runAsync(() => database.getProjectBundle(original.id));
        final damaged = ProjectExporter.export(bundle!).replaceFirst('"name": "Platformer"', '"name": ""');

        // Press Import Project, paste the damaged text, press Import
        await tester.tap(find.text('Import Project'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byKey(const Key('project-import-text')), damaged);
        await tester.tap(inDialog(find.text('Import')));
        await tester.pumpAndSettle();

        // The app's own rule message should be showing, and the pop up should still be open
        expect(find.text('Name cannot be empty'), findsOneWidget);
        expect(find.byType(AlertDialog), findsOneWidget);

        // Nothing should have been imported
        final all = await tester.runAsync(() => database.getAllProjects());
        expect(all!.length, 1);

        await tester.runAsync(() => database.close());
    });
}