// Flutter's building blocks, needed to draw a test screen
import 'package:material_ui/material_ui.dart';

// flutter_test gives us test(), expect() and the checks used below
import 'package:flutter_test/flutter_test.dart';

// Drift's in memory database, for tests
import 'package:drift/native.dart';

// The database, what gets saved into it, and the screen that is tested
import 'package:knowah/database/app_db.dart';
import 'package:knowah/screens/menu_screen.dart';
import 'package:knowah/models/item.dart';
import 'package:knowah/models/project.dart';

void main() {
    // TC31: opening a project shows the items of that project only
    testWidgets('TC31: Opening a project shows only that project\'s items', (tester) async {
        // A fresh, empty database that lives only in memory
        final database = AppDB(NativeDatabase.memory());

        // Two projects, each with a single item
        // The item titles are different from the Menu's placeholder items
        // This prevents the test passing accidentally
        final caverns = Project(name: 'Crystal Caverns');
        final bounds = Project(name: 'Skybound');

        // runAsync lets real database work happen inside a widget test
        await tester.runAsync(() async {
            await database.saveProject(caverns);
            await database.saveProject(bounds);
            await database.markProjectOpened(caverns.id);
            await database.markProjectOpened(bounds.id);
            await database.saveItem(Item(title: 'Gem Collection', projectId: caverns.id));
            await database.saveItem(Item(title: 'Gliding', projectId: bounds.id));
        });

        // Draw the Menu, passing it the database
        await tester.pumpWidget(MaterialApp(home: MenuScreen(database: database)));
        
        // Wait for the Menu to load its projects, then redraw
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
        await tester.pump();

        // Open the Crystal Caverns project
        await tester.tap(find.text('Crystal Caverns'));

        // Wait for the items to load from the database, then wait for the screen change
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
        await tester.pumpAndSettle();

        // Crystal Cavern's item should be showing, and the Skybound item should not
        expect(find.text('Gem Collection'), findsOneWidget);
        expect(find.text('Gliding'), findsNothing);

        // Close the database
        await tester.runAsync(() => database.close());
    });
}