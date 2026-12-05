// Flutter's building blocks, needed to draw a test screen
import 'package:material_ui/material_ui.dart';

// flutter_test gives us test(), expect() and the checks used below
import 'package:flutter_test/flutter_test.dart';

// The Item and Tag we show, the colours the tag can be, and the screen we are testing
import 'package:knowah/screens/item_list_screen.dart';
import 'package:knowah/models/item.dart';
import 'package:knowah/themes/tag_colour.dart';
import 'package:knowah/models/tag.dart';

void main() {
    // TC58: each item row shows its tags as chips in the tag's colour
    testWidgets('TC58a: Item rows show their tags in the tag colours', (tester) async {
        // Two items: Double Jump has two tags, Level 2 has none
        final doubleJump = Item(title: 'Double Jump');
        final level2 = Item(title: 'Level 2');
        final movement = Tag(name: 'movement', colour: TagColour.lime);
        final combat = Tag(name: 'combat', colour: TagColour.pink);

        // Draw the Item list, passing it the tags of each item
        await tester.pumpWidget(MaterialApp(
            home: ItemListScreen(
                items: [doubleJump, level2],
                itemTags: {doubleJump.id: [movement, combat]},
            ),
        ));

        // Both tag names should be on screen
        expect(find.text('movement'), findsOneWidget);
        expect(find.text('combat'), findsOneWidget);

        // Each tag name should be drawn in its own colour
        // tester.widget gets the Text widget itself
        final movementText = tester.widget<Text>(find.text('movement'));
        final combatText = tester.widget<Text>(find.text('combat'));
        expect(movementText.style?.color, TagColour.lime.colour);
        expect(combatText.style?.color, TagColour.pink.colour);
    });

    // TC58: the details panel shows the tags of the selected item
    testWidgets('TC58b: The details panel shows the tags of the selecte item', (tester) async {
        // Make the pretend window PC sized, as the details panel only shows on a wide window
        tester.view.physicalSize = const Size(1400, 900);
        tester.view.devicePixelRatio = 1.0;

        // Put the window size back to normal when the test ends
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final doubleJump = Item(title: 'Double Jump');
        final movement = Tag(name: 'movement', colour: TagColour.lime);

        await tester.pumpWidget(MaterialApp(
            home: ItemListScreen(
                items: [doubleJump],
                itemTags: {doubleJump.id: [movement]},
            ),
        ));

        // Select the item, so its details appear
        await tester.tap(find.text('Double Jump'));
        await tester.pumpAndSettle();

        // The tag is in the item's row too, so only look for it inside the details panel
        expect(
            find.descendant(
                of: find.byKey(const Key('details-panel')),
                matching: find.text('movement'),
            ),
            findsOneWidget,
        );
    });

    // TC62: on a narrow window, the details screen shows the tags of the item
    testWidgets('TC62: The narrow details screen shows the tags of the item', (tester) async {
        // Make the pretend window mobile sized 
        tester.view.physicalSize = const Size(400, 800);
        tester.view.devicePixelRatio = 1.0;

        // Put the window size bck to normal when the test ends
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final doubleJump = Item(title: 'Double Jump');
        final movement = Tag(name: 'movement', colour: TagColour.violet);

        await tester.pumpWidget(MaterialApp(
            home: ItemListScreen(items: [doubleJump], itemTags: {doubleJump.id: [movement]}),
        ));

        // Tap the item to open its details screen
        await tester.tap(find.text('Double Jump'));
        await tester.pumpAndSettle();

        // The tag is on the list row too
        // Look for the tag only inside the detail screen
        expect(
            find.descendant(
                of: find.byKey(const Key('details-screen')),
                matching: find.text('movement'),
            ),
            findsOneWidget,
        );
    });
}