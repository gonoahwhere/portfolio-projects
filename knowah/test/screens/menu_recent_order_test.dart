// Flutter's building blocks, needed to draw a test screen
import 'package:material_ui/material_ui.dart';

// flutter_test gives us test(), expect() and the checks used below
import 'package:flutter_test/flutter_test.dart';

// Drift's in memory database, for tests
import 'package:drift/native.dart';

// The database, the Project saved into it, and the screen that is tested
import 'package:knowah/database/app_db.dart';
import 'package:knowah/models/project.dart';
import 'package:knowah/screens/menu_screen.dart';

void main() {
    // TC37: the Menu shows only the 3 most recently opened projects
    testWidgets('TC37: Menu shows only the 3 most recently opened projects', (tester) async {
        // A fresh, empty database that lives only in memory
        final database = AppDB(NativeDatabase.memory());

        // Four projects, opened on four different days, oldest first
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

        // Wait for the Menu to load its projects, then redraw
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
        await tester.pump();

        // The 3 newest should be showing, and the oldest should not
        expect(find.text('Delta'), findsOneWidget);
        expect(find.text('Gamma'), findsOneWidget);
        expect(find.text('Beta'), findsOneWidget);
        expect(find.text('Alpha'), findsNothing);

        // Close the database
        await tester.runAsync(() => database.close());
    });

    // TC38: opening a project from the Menu moves it to the top of the list
    testWidgets('TC38: Opening a project moves it to the top', (tester) async {
        // A fresh, empty database that lives only in memory
        final database = AppDB(NativeDatabase.memory());

        // Two projects, Alpha was opened first and Beta was opened second
        await tester.runAsync(() async {
            final alpha = Project(name: 'Alpha');
            final beta = Project(name: 'Beta');

            await database.saveProject(alpha);
            await database.saveProject(beta);
            await database.markProjectOpened(alpha.id, DateTime(2020, 1, 1));
            await database.markProjectOpened(beta.id, DateTime(2020, 1, 2));
        });

        // Draw the Menu, passing it the database
        await tester.pumpWidget(MaterialApp(home: MenuScreen(database: database)));

        // Wait for the Menu to load its projects, then redraw
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
        await tester.pump();

        // Beta was opened most recently, so it starts above Alpha
        // getTopLeft(...).dy is how far down the screen a widget is, smaller means higher up
        expect(
            tester.getTopLeft(find.text('Beta')).dy,
            lessThan(tester.getTopLeft(find.text('Alpha')).dy),
        );

        // Open Alpha, and wait for the Item list to appear
        await tester.tap(find.text('Alpha'));
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
        await tester.pumpAndSettle();

        // Go back to the Menu, and wait for it to reload
        await tester.tap(find.text('Back'));
        await tester.pumpAndSettle();
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
        await tester.pump();

        // Alpha was just opened, so it should now be above Beta
        expect(
            tester.getTopLeft(find.text('Alpha')).dy,
            lessThan(tester.getTopLeft(find.text('Beta')).dy),
        );

        // Close the database
        await tester.runAsync(() => database.close());
    });
}