// Flutter's building blocks, needed to draw a test screen
import 'package:material_ui/material_ui.dart';

// flutter_test gives us test(), expect() and the checks used below
import 'package:flutter_test/flutter_test.dart';

// Drift's in-memory database, for tests
import 'package:drift/native.dart';

// The database, the Item saved into it, and the screen that is tested
import 'package:knowah/database/app_db.dart';
import 'package:knowah/models/item.dart';
import 'package:knowah/screens/item_list_screen.dart';

void main() {
    // Makes the pretend window mobile sized, so the list opens the details on their own screen
    void useNarrowWindow(WidgetTester tester) {
        tester.view.physicalSize = const Size(400, 800);
        tester.view.devicePixelRatio = 1.0;

        // Put the window size back to normal when the test ends
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
    }

    // Looks for something only on the details screen
    Finder onDetails(Finder finder) => find.descendant(
        of: find.byKey(const Key('details-screen')),
        matching: finder
    );

    // Looks for something only inside a pop up
    Finder inDialog(Finder finder) => find.descendant(
        of: find.byType(AlertDialog),
        matching: finder
    );

    // TC76: edit works from the narrow details screen
    testWidgets('TC76a: Edit works from the narrow details screen', (tester) async {
        useNarrowWindow(tester);

        // A fresh database, with one saved item
        final database = AppDB(NativeDatabase.memory());
        final item = Item(title: 'Double Jump', projectId: 'project-1');
        await tester.runAsync(() => database.saveItem(item));

        await tester.pumpWidget(MaterialApp(
            home: ItemListScreen(items: [item], database: database, projectId: 'project-1'),
        ));

        // Tap the item, its details open on their own screen
        await tester.tap(find.text('Double Jump'));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('details-screen')), findsOneWidget);

        // Tap edit, the editor should open, and wait for it to load
        await tester.tap(onDetails(find.text('Edit')));
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('item-editor-screen')), findsOneWidget);

        // Change the title, press Save, and wait for the database
        await tester.enterText(find.byKey(const Key('item-editor-title')), 'Double Jump v2');
        await tester.tap(find.byKey(const Key('item-editor-save')));
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
        await tester.pumpAndSettle();

        // Should be back on the item list, showing the new title, and the database should store it
        expect(find.text('Double Jump v2'), findsOneWidget);
        final saved = await tester.runAsync(() => database.getItemsForProject('project-1'));
        expect(saved!.first.title, 'Double Jump v2');

        await tester.runAsync(() => database.close());
    });

    // TC76: delete works from the narrow details screen
    testWidgets('TC76b: Delete works from the narrow details screen', (tester) async {
        useNarrowWindow(tester);

        final database = AppDB(NativeDatabase.memory());
        final item = Item(title: 'Double Jump', projectId: 'project-1');
        await tester.runAsync(() => database.saveItem(item));

        await tester.pumpWidget(MaterialApp(
            home: ItemListScreen(items: [item], database: database, projectId: 'project-1'),
        ));

        // Open the details, then press Delete, a confirmation pop up should appear
        await tester.tap(find.text('Double Jump'));
        await tester.pumpAndSettle();
        await tester.tap(onDetails(find.text('Delete')));
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsOneWidget);

        // Confirm by pressing Delete inside teh pop up, and wait for the database
        await tester.tap(inDialog(find.text('Delete')));
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
        await tester.pumpAndSettle();

        // The item should be gone from the list and the database, and the details screen should close
        expect(find.text('Double Jump'), findsNothing);
        expect(find.byKey(const Key('details-screen')), findsNothing);
        final saved = await tester.runAsync(() => database.getItemsForProject('project-1'));
        expect(saved, isEmpty);

        await tester.runAsync(() => database.close());
    });

    // TC76: add link works from the narrow details screen
    testWidgets('TC76c: Add Link works from the narrow details screen', (tester) async {
        useNarrowWindow(tester);

        // A fresh database, with two saved items
        final database = AppDB(NativeDatabase.memory());
        final wallSlide = Item(title: 'Wall Slide', projectId: 'project-1');
        final level2 = Item(title: 'Level 2', projectId: 'project-1');

        await tester.runAsync(() async {
            await database.saveItem(wallSlide);
            await database.saveItem(level2);
        });

        await tester.pumpWidget(MaterialApp(
            home: ItemListScreen(items: [wallSlide, level2], database: database, projectId: 'project-1'),
        ));

        // Open Wall Slide's details, then press Add Link, the pop up should appear
        await tester.tap(find.text('Wall Slide'));
        await tester.pumpAndSettle();
        await tester.tap(onDetails(find.text('Add Link')));
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsOneWidget);

        // Tap Level 2, select a type, press Add Link, and wait for the database
        await tester.tap(find.byKey(Key('item-link-target-${level2.id}')));
        await tester.pump();
        await tester.tap(inDialog(find.text('Add Link')));
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
        await tester.pumpAndSettle();

        // The link should be saved
        final links = await tester.runAsync(() => database.getLinksForProject('project-1'));
        expect(links!.length, 1);
        expect(links.first.from.id, wallSlide.id);
        expect(links.first.to.id, level2.id);

        // Back on the list, open Wall Slide, its details should show the link
        await tester.tap(find.text('Wall Slide'));
        await tester.pumpAndSettle();
        expect(onDetails(find.text('Introduced In → Level 2')), findsOneWidget);

        await tester.runAsync(() => database.close());
    });
}