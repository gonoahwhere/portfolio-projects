// Flutter's building blocks, needed to draw a test screen
import 'package:material_ui/material_ui.dart';

// SystemChannels lets the test listen to what the app sends to the clipboard
import 'package:flutter/services.dart';

// testWidgets allows testing a screen without opening the app
import 'package:flutter_test/flutter_test.dart';

// Drift's in memory database, for tests
import 'package:drift/native.dart';

// The database, the Item and Project saved into it, and the screen that is tested
import 'package:knowah/database/app_db.dart';
import 'package:knowah/models/item.dart';
import 'package:knowah/models/project.dart';
import 'package:knowah/screens/menu_screen.dart';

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

    // Opens the project's menu and chooses Export, then waits for the pop up
    Future<void> chooseExport(WidgetTester tester, Project project) async {
        await tester.tap(find.byKey(Key('project-menu-${project.id}')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Export'));
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
        await tester.pumpAndSettle();
    }

    // TC70: choosing Export shows the project as text in a pop up
    testWidgets('TC70c: Export shows the project as text', (tester) async {
        final (database, project) = await showMenu(tester);
        await chooseExport(tester, project);

        // The pop up should be showing, and the text is also on the Menu behind it
        expect(find.byType(AlertDialog), findsOneWidget);
        Finder inDialog(String text) => find.descendant(
            of: find.byType(AlertDialog),
            matching: find.textContaining(text),
        );

        // The text should say what it is, which project it is, and include the item
        expect(inDialog('"format": "knowah-project"'), findsOneWidget);
        expect(inDialog('"name": "Platformer"'), findsOneWidget);
        expect(inDialog('Wall Slide'), findsOneWidget);

        await tester.runAsync(() => database.close());
    });

    // TC70: the Copy button puts the text on the clipboard
    testWidgets('TC70d: Copy puts the export text on the clipboard', (tester) async {
        // Listen for what the app sends to the clipboard, and keep the text it sends
        String? copied;
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
            if (call.method == 'Clipboard.setData') {
                copied = (call.arguments as Map)['text'] as String;
            }
            return null;
        });

        // Stop listening when the test ends
        addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));

        final (database, project) = await showMenu(tester);
        await chooseExport(tester, project);

        // Press Copy inside the pop up
        await tester.tap(
            find.descendant(
                of: find.byType(AlertDialog),
                matching: find.text('Copy')
            )
        );
        await tester.pump();

        // The clipboard should have the whole export text
        expect(copied, contains('knowah-project'));
        expect(copied, contains('Wall Slide'));

        await tester.runAsync(() => database.close());
    });
}