// Flutter's building blocks, needed to draw a test screen
import 'package:material_ui/material_ui.dart';

// flutter_test gives us test(), expect() and the checks used below
import 'package:flutter_test/flutter_test.dart';

// Drift's in memory database, for tests
import 'package:drift/native.dart';

// The database and the screen we are testing
import 'package:knowah/database/app_db.dart';
import 'package:knowah/screens/item_list_screen.dart';

void main() {
    // TC32: adding an item shows it in the list and saves it to the database
    testWidgets('TC32a: Adding an item shows it in the list and saves it', (tester) async {
        // A fresh, empty database that lives only in memory
        final database = AppDB(NativeDatabase.memory());

        // Draw an empty Item list, passing it the database and the project it belongs to
        // ItemListScreen has no database or projectId yet, so this won't compile just yet
        await tester.pumpWidget(MaterialApp(
            home: ItemListScreen(
                items: const [],
                database: database,
                projectId: 'project-1',
            ),
        ));

        // The item doesn't exist yet
        expect(find.text('Wall Slide'), findsNothing);

        // Click the add button, and wait for the pop up to appear
        await tester.tap(find.text('+ New Item'));
        await tester.pumpAndSettle();

        // Type a title into the text box in the pop up
        await tester.enterText(
            find.descendant(
                of: find.byType(AlertDialog),
                matching: find.byType(TextField)
            ),
            'Wall Slide'
        );

        // Press Create, and wait for the pop up to close
        await tester.tap(find.text('Create'));
        await tester.pumpAndSettle();

        // Wait for the database to save, then redraw
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
        await tester.pump();

        // The new item should now be in the list on screen
        expect(find.text('Wall Slide'), findsOneWidget);

        // it should be saved in the database, in this project
        final saved =await tester.runAsync(() => database.getItemsForProject('project-1'));
        expect(saved!.length, 1);
        expect(saved.first.title, 'Wall Slide');

        // Close the database
        await tester.runAsync(() => database.close());
    });

    // TC32 (extra check): pressing Create with an empty title shows a message and saves nothing
    // Written after the code, as the pop up was built with an empty title check already present
    testWidgets('TC32b: An empty item title shows a message', (tester) async {
        // A fresh, empty database that lives only in memory
        final database = AppDB(NativeDatabase.memory());

        // Draw an empty Item list, passing it the database and project it belongs to
        await tester.pumpWidget(MaterialApp(
            home: ItemListScreen(
                items: const [],
                database: database,
                projectId: 'project-1',
            ),
        ));

        // Click the add button, and wait for the pop up to appear
        await tester.tap(find.text('+ New Item'));
        await tester.pumpAndSettle();

        // Press Create without typing a title
        await tester.tap(find.text('Create'));
        await tester.pumpAndSettle();

        // The message from the Item rule should be showing, and the pop up should still be open
        expect(find.text('Title cannot be empty'), findsOneWidget);
        expect(find.byType(AlertDialog), findsOneWidget);

        // Nothing should have been saved to the database
        final saved = await tester.runAsync(() => database.getItemsForProject('project-1'));
        expect(saved, isEmpty);

        // Close the database
        await tester.runAsync(() => database.close());
    });
}