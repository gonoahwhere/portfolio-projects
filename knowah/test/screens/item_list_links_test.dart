// Flutter's building blocks, needed to draw a test screen
import 'package:material_ui/material_ui.dart';

// flutter_test gives us test(), expect() and the checks used below
import 'package:flutter_test/flutter_test.dart';

// Drift's in memory database, for tests
import 'package:drift/native.dart';

// The database, the Item, Links, and the screen that is tested
import 'package:knowah/database/app_db.dart';
import 'package:knowah/screens/item_list_screen.dart';
import 'package:knowah/models/item.dart';
import 'package:knowah/models/link.dart';

void main() {
    // TC65: deleting an item removes the links involving it from the screen
    testWidgets('TC65b: Deleting an item removes its links from the screen', (tester) async {
        // Make the pretend window PC sized, because the details panel only shows on a wide window
        tester.view.physicalSize = const Size(1400, 900);
        tester.view.devicePixelRatio = 1.0;

        // Put the window size back to normal when the test ends
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        // Two saved items, and a link
        // Wall Slide is 'introduced in' Level 2
        final database = AppDB(NativeDatabase.memory());
        final wallSlide = Item(title: 'Wall Slide', projectId: 'project-1');
        final level2 = Item(title: 'Level 2', projectId: 'project-1');
        
        await tester.runAsync(() async {
            await database.saveItem(wallSlide);
            await database.saveItem(level2);
        });

        final links =[Link(type: LinkType.introducedIn, from: wallSlide, to: level2)];

        await tester.pumpWidget(MaterialApp(
            home: ItemListScreen(items: [wallSlide, level2], links: links, database: database, projectId: 'project-1'),
        ));

        // Select Wall Slide, its link to Level 2 should be showing in the details panel
        await tester.tap(find.text('Wall Slide'));
        await tester.pumpAndSettle();
        expect(find.text('Introduced In → Level 2'), findsOneWidget);

        // Select Level 2, press Delete, and Confirm inside the pop up
        await tester.tap(find.text('Level 2'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Delete'));
        await tester.pumpAndSettle();
        await tester.tap(
            find.descendant(
                of: find.byType(AlertDialog),
                matching: find.text('Delete')
            )
        );

        // Wait for the database to finish and the screen to redraw
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
        await tester.pumpAndSettle();

        // Select Wall Slide again, Level 2 is gone so the link to it must be gone too
        await tester.tap(find.text('Wall Slide'));
        await tester.pumpAndSettle();
        expect(find.text('Introduced In → Level 2'), findsNothing);

        // Close the database
        await tester.runAsync(() => database.close());
    });
}