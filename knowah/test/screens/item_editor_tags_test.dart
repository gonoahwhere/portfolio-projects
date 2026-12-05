// Flutter's building blocks, needed to draw a test screen
import 'package:material_ui/material_ui.dart';

// flutter_test gives us test(), expect() and the checks used below
import 'package:flutter_test/flutter_test.dart';

// Drift's in-memory database, for tests
import 'package:drift/native.dart';

// The database, the Item and Tag we save into it, the colours a Tag can have, and the screen we are testing
import 'package:knowah/database/app_db.dart';
import 'package:knowah/models/item.dart';
import 'package:knowah/models/tag.dart';
import 'package:knowah/themes/tag_colour.dart';
import 'package:knowah/screens/item_list_screen.dart';

void main() {
    // TC60: tapping a tag in the editor puts it on the item
    testWidgets('TC60a: Tapping a tag in the editor puts it on the item', (tester) async {
        // make the pretend window PC sized, because the Edit button is in the details panel
        tester.view.physicalSize = const Size(1400, 900);
        tester.view.devicePixelRatio = 1.0;

        // Put the window size back to normal when the test ends
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        // A fresh database, with one item and two tags in the same project
        final database = AppDB(NativeDatabase.memory());
        final item = Item(title: 'Double Jump', projectId: 'project-1');
        final movement = Tag(name: 'movement', projectId: 'project-1');
        final combat = Tag(name: 'combat', colour: TagColour.pink, projectId: 'project-1');
        
        await tester.runAsync(() async {
            await database.saveItem(item);
            await database.saveTag(movement);
            await database.saveTag(combat);
        });

        await tester.pumpWidget(MaterialApp(
            home: ItemListScreen(items: [item], database: database, projectId: 'project-1'),
        ));

        // Select the item, press Edit, and wait for the editor to load the project's tags
        await tester.tap(find.text('Double Jump'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Edit'));
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
        await tester.pumpAndSettle();

        // Tap the 'combat' chip in the editor to switch it on
        await tester.tap(find.byKey(Key('item-editor-tag-${combat.id}')));
        await tester.pump();

        // Press Save, wait for the database to finish, then wait for the editor to close
        await tester.tap(find.byKey(const Key('item-editor-save')));
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
        await tester.pumpAndSettle();

        // The database should show 'combat' on the item, and nothing else
        final saved = await tester.runAsync(() => database.getTagsForItem(item.id));
        expect(saved!.map((t) => t.name), ['combat']);

        // The tag should be showing on screen, in the row, and in the details panel
        expect(find.text('combat'), findsWidgets);

        // Close the database
        await tester.runAsync(() => database.close());
    });

    // TC60: tapping a tag that is already on the item takes it off
    testWidgets('TC60b: Tapping a tag that is on the item takes it off', (tester) async {
        // make the pretend window PC sized, because the Edit button is in the details panel
        tester.view.physicalSize = const Size(1400, 900);
        tester.view.devicePixelRatio = 1.0;

        // Put the window size back to normal when the test ends
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        // A fresh database, with one item with the 'movement' tag on it
        final database = AppDB(NativeDatabase.memory());
        final item = Item(title: 'Double Jump', projectId: 'project-1');
        final movement = Tag(name: 'movement', projectId: 'project-1');

        await tester.runAsync(() async {
            await database.saveItem(item);
            await database.saveTag(movement);
            await database.addTagToItem(item.id, movement.id);
        });

        await tester.pumpWidget(MaterialApp(
            home: ItemListScreen(items: [item], itemTags: {item.id: [movement]}, database: database, projectId: 'project-1'),
        ));

        // Open the editor
        await tester.tap(find.text('Double Jump'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Edit'));
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
        await tester.pumpAndSettle();

        // Tap the 'movement' chip to switch it off, then press Save
        await tester.tap(find.byKey(Key('item-editor-tag-${movement.id}')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('item-editor-save')));
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
        await tester.pumpAndSettle();

        // The database should show no tags on the item, but the tag itself still exists
        final onItem = await tester.runAsync(() => database.getTagsForItem(item.id));
        expect(onItem, isEmpty);
        final inProject = await tester.runAsync(() => database.getTagsForProject('project-1'));
        expect(inProject!.length, 1);

        // The chip should be hone from the screen
        expect(find.text('movement'), findsNothing);

        // Close the database
        await tester.runAsync(() => database.close());
    });
}