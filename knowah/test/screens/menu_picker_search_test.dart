// Flutter's building blocks, needed to draw a test screen
import 'package:material_ui/material_ui.dart';

// flutter_test gives us test(), expect() and the checks used below
import 'package:flutter_test/flutter_test.dart';

// Drift's in memory database, for tests
import 'package:drift/native.dart';

// The database, the Project we save into it, and the screen we are testing
import 'package:knowah/database/app_db.dart';
import 'package:knowah/screens/menu_screen.dart';
import 'package:knowah/models/project.dart';

void main() {
    // TC40: the Open Project pop up is search first, with Recent and All projects sections
    testWidgets('TC40: Open Project is search first with Recent and All projects sections', (tester) async {
        // Make the pretend window PC sized, so the whole pop up fits on screen
        tester.view.physicalSize = const Size(1400, 900);
        tester.view.devicePixelRatio = 1.0;

        // Put the window size back to normal when the test ends
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        // A fresh, empty database that lives only in memory
        final database = AppDB(NativeDatabase.memory());

        // Four projects, where only Beta and Delta have ever been opened
        // runAsync lets real database work happen inside a widget test
        await tester.runAsync(() async {
            final alpha = Project(name: 'Alpha');
            final beta = Project(name: 'Beta');
            final gamma = Project(name: 'Gamma');
            final delta = Project(name: 'Delta');

            for (final project in [alpha, beta, gamma, delta]) {
                await database.saveProject(project);
            }

            await database.markProjectOpened(beta.id, DateTime(2020, 1, 1));
            await database.markProjectOpened(delta.id, DateTime(2020, 1, 2));
        });

        // Draw the Menu, passing it the database
        await tester.pumpWidget(MaterialApp(home: MenuScreen(database: database)));

        // Wait for the Menu to finish loading, then redraw
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
        await tester.pump();

        // Press Open Project, and wait for the pop up to load every project and appear
        await tester.tap(find.text('Open Project'));
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
        await tester.pumpAndSettle();

        // The Menu behind the pop up shows some of the same names, so this helper
        // only looks for text inside the pop up
        Finder inDialog(String text) => find.descendant(
            of: find.byType(AlertDialog),
            matching: find.text(text),
        );

        // The search box and both section headings should be there
        expect(find.byType(TextField), findsOneWidget);
        expect(inDialog('RECENT'), findsOneWidget);
        expect(inDialog('ALL PROJECTS'), findsOneWidget);

        // Beta and Delta were opened, so they appear in both sections
        expect(inDialog('Beta'), findsNWidgets(2));
        expect(inDialog('Delta'), findsNWidgets(2));

        // Alpha and Gamma were never opened, so they are only in the full list
        expect(inDialog('Alpha'), findsOneWidget);
        expect(inDialog('Gamma'), findsOneWidget);

        // The total number of projects is shown at the bottom
        expect(inDialog('4 projects'), findsOneWidget);

        // Type in capital letters on purpose, search ignores capitals
        // 'TA' matches Beta and Delta, but not Alpha or Gamma
        await tester.enterText(find.byType(TextField), 'TA');
        await tester.pumpAndSettle();

        // The secions are replaced by the matching projects and a count
        expect(inDialog('2 results'), findsOneWidget);
        expect(inDialog('Beta'), findsOneWidget);
        expect(inDialog('Delta'), findsOneWidget);
        expect(inDialog('Alpha'), findsNothing);
        expect(inDialog('RECENT'), findsNothing);

        // Type something that matches nothing, a message should appear
        await tester.enterText(find.byType(TextField), 'zzz');
        await tester.pumpAndSettle();

        expect(inDialog('No projects found'), findsOneWidget);

        // Close the database
        await tester.runAsync(() => database.close());
    });
}