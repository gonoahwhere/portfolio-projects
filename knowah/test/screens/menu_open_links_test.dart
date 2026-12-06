// Flutter's building blocks, needed to draw a test screen
import 'package:material_ui/material_ui.dart';

// flutter_test gives us test(), expect() and the checks used below
import 'package:flutter_test/flutter_test.dart';

// Drift's in memory database, for tests
import 'package:drift/native.dart';

// The database, the Item, Project, Links, and the screen that is tested
import 'package:knowah/database/app_db.dart';
import 'package:knowah/screens/menu_screen.dart';
import 'package:knowah/models/item.dart';
import 'package:knowah/models/project.dart';
import 'package:knowah/models/link.dart';

void main() {
    // TC64: opening a project shows its saved links in the details panel
    testWidgets('TC64: Opening a project shows its saved links', (tester) async {
        // Make the pretend window PC sized, because the details panel only shows on a wide window
        tester.view.physicalSize = const Size(1400, 900);
        tester.view.devicePixelRatio = 1.0;

        // Put the window size back to normal when the test ends
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        // A fresh, empty database that lives only in memory
        final database = AppDB(NativeDatabase.memory());

        // A project with two items, and a saved link between them
        // runAsync lets real database work happen inside a widget test
        await tester.runAsync(() async {
            final project = Project(name: 'Platformer');
            await database.saveProject(project);
            await database.markProjectOpened(project.id);

            final wallSlide = Item(title: 'Wall Slide', projectId: project.id);
            final level2 = Item(title: 'Level 2', projectId: project.id);
            await database.saveItem(wallSlide);
            await database.saveItem(level2);

            // Wall Slide is 'introduced in' Level 2
            await database.saveLink(Link(type: LinkType.introducedIn, from: wallSlide, to: level2));
        });

        // Draw the Menu, and wait for it to load its projects
        await tester.pumpWidget(MaterialApp(home: MenuScreen(database: database)));
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
        await tester.pump();

        // Open the project, and wait for its items, tags and links to load
        await tester.tap(find.text('Platformer'));
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
        await tester.pumpAndSettle();

        // Select Wall Slide, so its details appear
        await tester.tap(find.text('Wall Slide'));
        await tester.pumpAndSettle();

        // The details panel should show the saved link
        expect(
            find.descendant(
                of: find.byKey(const Key('details-panel')),
                matching: find.text('Introduced In → Level 2'),
            ),
            findsOneWidget,
        );

        // Close the database
        await tester.runAsync(() => database.close());
    });
}