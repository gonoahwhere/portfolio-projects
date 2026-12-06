// Flutter's building blocks, needed to draw a test screen
import 'package:material_ui/material_ui.dart';

// flutter_test gives us test(), expect() and the checks used below
import 'package:flutter_test/flutter_test.dart';

// Drift's in memory database, for tests
import 'package:drift/native.dart';

// The database, the Item saved into it, and the screen that is tested
import 'package:knowah/database/app_db.dart';
import 'package:knowah/screens/item_list_screen.dart';
import 'package:knowah/models/item.dart';

void main() {
    // TC33: pressing Delete asks first, and Cancel keeps the item
    testWidgets('TC33: Delect asks first and Cancel keeps the item', (tester) async {
        // Make the pretend window PC sized, as the delete button is in the side panel
        tester.view.physicalSize = const Size(1400, 900);
        tester.view.devicePixelRatio = 1.0;

        // Put the window size back to normal when the test ends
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

        // Select the item, so its details and the delete button appear
        await tester.tap(find.text('Double Jump'));
        await tester.pumpAndSettle();

        // Press Delete, a confirmation pop up should appear
        await tester.tap(find.text('Delete'));
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsOneWidget);

        // Press Cancel, the pop up should close
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsNothing);

        // The item should still be in the database
        final saved = await tester.runAsync(() => database.getItemsForProject('project-1'));
        expect(saved!.length, 1);

        // Close the database
        await tester.runAsync(() => database.close());
    });

    // TC34: confirming Delete removes the item from the list and the database
    testWidgets('TC34: Confirming Delete removes the item', (tester) async {
        // Make the pretend window PC sized, as the delete button is in the side panel
        tester.view.physicalSize = const Size(1400, 900);
        tester.view.devicePixelRatio = 1.0;

        // Put the window size back to normal when the test ends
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

        // Select the item, then press Delet
        await tester.tap(find.text('Double Jump'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Delete'));
        await tester.pumpAndSettle();

        // The pop up has its own Delete button, so only look for it inside the pop up
        await tester.tap(find.descendant(
            of: find.byType(AlertDialog),
            matching: find.text('Delete'),
        ));
        await tester.pumpAndSettle();

        // Wait for the database to finish deleting, then redraw
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
        await tester.pump();
        
        // The item should be gone from the screen
        expect(find.text('Double Jump'), findsNothing);

        // The item should also be gone from the database
        final saved = await tester.runAsync(() => database.getItemsForProject('project-1'));
        expect(saved, isEmpty);

        // Close the database
        await tester.runAsync(() => database.close());
    });
}