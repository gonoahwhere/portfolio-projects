// Flutter's building blocks, needed to draw a test screen
import 'package:material_ui/material_ui.dart';

// flutter_test gives us test(), expect() and the checks used below
import 'package:flutter_test/flutter_test.dart';

// The Item we show, and the screen we are testing
import 'package:knowah/screens/item_list_screen.dart';
import 'package:knowah/models/item.dart';

void main() {
    // TC41: typing in the search box filters the Item list by title
    testWidgets('TC41: Item list search filters the items by title', (tester) async {
        // Three items to search through
        final items = [
            Item(title: 'Double Jump'),
            Item(title: 'Wall Slide'),
            Item(title: 'Slime Enemy'),
        ];

        // Draw the Item list with those items
        await tester.pumpWidget(MaterialApp(home: ItemListScreen(items: items)));

        // Before search, all three should be showing
        expect(find.text('Double Jump'), findsOneWidget);
        expect(find.text('Wall Slide'), findsOneWidget);
        expect(find.text('Slime Enemy'), findsOneWidget);

        // Type in capital letters on purpose, search ignores capitals
        // 'SL' is inside 'Wall Slide' and 'Slime Enemy', but not 'Double Jump'
        await tester.enterText(find.byType(TextField), 'SL');
        await tester.pumpAndSettle();

        // On the two matching items should be showing
        expect(find.text('Wall Slide'), findsOneWidget);
        expect(find.text('Slime Enemy'), findsOneWidget);
        expect(find.text('Double Jump'), findsNothing);

        // Type something that matching nothing, a message should appear
        await tester.enterText(find.byType(TextField), 'zzz');
        await tester.pumpAndSettle();
        
        expect(find.text('No items found'), findsOneWidget);
    });
}