// Flutter's building blocks, needed to draw a test screen
import 'package:material_ui/material_ui.dart';

// flutter_test gives us test(), expect() and the checks used below
import 'package:flutter_test/flutter_test.dart';

// Drift's in memory database, for tests
import 'package:drift/native.dart';

// The database, the Project we save into it, and the screens we are testing
import 'package:knowah/database/app_db.dart';
import 'package:knowah/screens/menu_screen.dart';
import 'package:knowah/screens/item_list_screen.dart';
import 'package:knowah/models/project.dart';

// The 3D button the pop up's project list is made of
import 'package:knowah/widgets/button_3d.dart';

void main() {
    // TC39: Open Project lists every project, and choosing one opens it
    testWidgets('TC39: Open Project lists every project and opens the chosen one', (tester) async {
        // A fresh, empty database that lives only in memory
        final database = AppDB(NativeDatabase.memory());

        // Four projects, opened on four different days (Alpha is the oldest)
        // runAsync lets real database work happen inside a widget test
        await tester.runAsync(() async {
            final names = ['Alpha', 'Beta', 'Gamma', 'Delta'];

            for (var i = 0; i < names.length; i++) {
                final project = Project(name: names[i]);
                await database.saveProject(project);
                await database.markProjectOpened(project.id, DateTime(2020, 1, i + 1));
            }
        });

        // Draw the Menu, passing it the database
        await tester.pumpWidget(MaterialApp(home: MenuScreen(database: database)));

        // Wait for the Menu to load its recent projects, then redraw
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
        await tester.pump();

        // Alpha is too old for the recent list, which shows 3, so it isn't on screen yet
        expect(find.text('Alpha'), findsNothing);

        // Press Open Project, and wait for the pop up to load every project and appear
        await tester.tap(find.text('Open Project'));
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
        await tester.pumpAndSettle();

        // The pop up should be showing, and Alpha should be in it
        expect(find.byType(AlertDialog), findsOneWidget);
        expect(find.text('Alpha'), findsOneWidget);

        // Search for Alpha first, so it is at the top of the list and can be tapped
        await tester.enterText(find.byType(TextField), 'Alpha');
        await tester.pumpAndSettle();

        // Choose Alpha, and wait for its items to load and the Item list to appear
        await tester.tap(find.widgetWithText(Button3D, 'Alpha'));
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
        await tester.pumpAndSettle();

        // The Item list should now be on screen
        expect(find.byType(ItemListScreen), findsOneWidget);

        // Close the database
        await tester.runAsync(() => database.close());
    });
}