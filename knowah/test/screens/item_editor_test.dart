// Flutter's building blocks, needed to draw a test screen
import 'package:material_ui/material_ui.dart';

// flutter_test gives us test(), expect() and the checks used below
import 'package:flutter_test/flutter_test.dart';

// Drift's in-memory database, for tests
import 'package:drift/native.dart';

// The database, the Item we edit, and the screen we are testing
import 'package:knowah/database/app_db.dart';
import 'package:knowah/models/item.dart';
import 'package:knowah/screens/item_list_screen.dart';

void main() {
    // TC45: editing an item's title and description updates the list and the database
    testWidgets('TC45: Editing an item updates the list and the database', (tester) async {
        // Make the pretend window PC sized, because the Edit button is in the side panel
        tester.view.physicalSize = const Size(1400, 900);
        tester.view.devicePixelRatio = 1.0;

        // Put thge window size back to normal when the test ends
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        // A fresh database, with one item saved into it
        final database = AppDB(NativeDatabase.memory());
        final item = Item(title: 'Double Jump', projectId: 'project-1');
        await tester.runAsync(() => database.saveItem(item));

        // Draw the Item list, passing it the item, the database and the project
        await tester.pumpWidget(MaterialApp(
            home: ItemListScreen(items: [item], database: database, projectId: 'project-1'),
        ));

        // Select the item, so its details and the Edit button appear
        await tester.tap(find.text('Double Jump'));
        await tester.pumpAndSettle();
        
        // Press Edit: the editor screen should appear
        await tester.tap(find.text('Edit'));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('item-editor-screen')), findsOneWidget);

        // Change the title and the description
        // Each text box has a Key, so the test can find it
        await tester.enterText(find.byKey(const Key('item-editor-title')), 'Double Jump v2');
        await tester.enterText(find.byKey(const Key('item-editor-description')), 'Hold Space to float');

        // Press Save, wait for the database to finish, then wait for the screen to close
        await tester.tap(find.byKey(const Key('item-editor-save')));
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
        await tester.pumpAndSettle();

        // The editor should be closed
        expect(find.byKey(const Key('item-editor-screen')), findsNothing);

        // The list should show the new title, and the old title should be gone
        // findsWidgets means 'one or more', the title is in the list row and the details panel
        expect(find.text('Double Jump v2'), findsWidgets);
        expect(find.text('Double Jump'), findsNothing);

        // The database should hold the edited item, the same item, but with new values
        final saved = await tester.runAsync(() => database.getItemsForProject('project-1'));
        expect(saved!.length, 1);
        expect(saved.first.id, item.id);
        expect(saved.first.title, 'Double Jump v2');
        expect(saved.first.description, 'Hold Space to float');

        // Close the database
        await tester.runAsync(() => database.close());
    });

    // TC46: changing the status in the editor updates the list and the database
    testWidgets('TC46: Changing the status in the editor saves it', (tester) async {
        // Make the pretend window PC sized, because the Edit button is in the side panel
        tester.view.physicalSize = const Size(1400, 900);
        tester.view.devicePixelRatio = 1.0;

        // Put thge window size back to normal when the test ends
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        // A fresh database, with one Draft item saved into it
        final database = AppDB(NativeDatabase.memory());
        final item = Item(title: 'Double Jump', projectId: 'project-1');
        await tester.runAsync(() => database.saveItem(item));

        await tester.pumpWidget(MaterialApp(
            home: ItemListScreen(items: [item], database: database, projectId: 'project-1'),
        ));

        // Select the item then open the editor
        await tester.tap(find.text('Double Jump'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Edit'));
        await tester.pumpAndSettle();

        // Open the status dropdown, and choose Active from the menu that appears
        // .last becasue the menu can show the same word twice
        await tester.tap(find.byKey(const Key('item-editor-status')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Active').last);
        await tester.pumpAndSettle();

        // Press save, wait for the database to finish, then wait for the screen to close
        await tester.tap(find.byKey(const Key('item-editor-save')));
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
        await tester.pumpAndSettle();

        // The list should now show the new status
        expect(find.text('Active'), findsWidgets);

        // The database should hold the new status
        final saved = await tester.runAsync(() => database.getItemsForProject('project-1'));
        expect(saved!.first.status, ItemStatus.active);

        // Close the database
        await tester.runAsync(() => database.close());
    });

    // TC47: + New Item opens the editor, and saving it adds a new item
    testWidgets('TC47: + New Item opens the editor and saves a new item', (tester) async {
        // A fresh, empty database that lives only in memory
        final database = AppDB(NativeDatabase.memory());

        // Draw an empty Item list, passing it the database and the project it belongs to
        await tester.pumpWidget(MaterialApp(
            home: ItemListScreen(items: const [], database: database, projectId: 'project-1'),
        ));

        // Press + New Item, the editor screen should appear and it should say NEW ITEM
        await tester.tap(find.text('+ New Item'));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('item-editor-screen')), findsOneWidget);
        expect(find.text('NEW ITEM'), findsOneWidget);

        // Fill in the title and description
        await tester.enterText(find.byKey(const Key('item-editor-title')), 'Wall Slide');
        await tester.enterText(find.byKey(const Key('item-editor-description')), 'Slide down walls');

        // Press Save, wait for the database to finish, then wait for the screen to close
        await tester.tap(find.byKey(const Key('item-editor-save')));
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
        await tester.pumpAndSettle();

        // The editor should be closed, and the new item should be in the list
        expect(find.byKey(const Key('item-editor-screen')), findsNothing);
        expect(find.text('Wall Slide'), findsWidgets);

        // The new item should be saved in the database, in this project, with its description
        final saved = await tester.runAsync(() => database.getItemsForProject('project-1'));
        expect(saved!.length, 1);
        expect(saved.first.title, 'Wall Slide');
        expect(saved.first.description, 'Slide down walls');
        expect(saved.first.projectId, 'project-1');

        // Close the database
        await tester.runAsync(() => database.close());
    });

    // TC48: pressing Save with an empty title shows a message, keeps the editor open and saves nothing
    testWidgets('TC48: An empty title in the editor shows a message', (tester) async {
        // A fresh, empty database that lives only in memory
        final database = AppDB(NativeDatabase.memory());

        // Draw an empty Item list, passing it the database and the project it belongs to
        await tester.pumpWidget(MaterialApp(
            home: ItemListScreen(items: const [], database: database, projectId: 'project-1'),
        ));

        // Press + New Item and wait for the editor to appear
        await tester.tap(find.text('+ New Item'));
        await tester.pumpAndSettle();

        // Press Save without typing a title
        await tester.tap(find.byKey(const Key('item-editor-save')));
        await tester.pumpAndSettle();

        // The message from the Item rule should be showing
        expect(find.text('Title cannot be empty'), findsOneWidget);

        // The editor should still be open, so the user can fix it
        expect(find.byKey(const Key('item-editor-screen')), findsOneWidget);

        // Nothing should have been saved to the database
        final saved = await tester.runAsync(() => database.getItemsForProject('project-1'));
        expect(saved, isEmpty);

        // Close the database
        await tester.runAsync(() => database.close());
    });
}