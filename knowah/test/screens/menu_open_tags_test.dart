// Flutter's building blocks, needed to draw a test screen
import 'package:material_ui/material_ui.dart';

// flutter_test gives us test(), expect() and the checks used below
import 'package:flutter_test/flutter_test.dart';

// Drift's in memory database, for tests
import 'package:drift/native.dart';

// The database, the Project Item and Tag we save into it
// The colours a tag can have and the screens we are testing
import 'package:knowah/database/app_db.dart';
import 'package:knowah/models/item.dart';
import 'package:knowah/models/project.dart';
import 'package:knowah/models/tag.dart';
import 'package:knowah/screens/menu_screen.dart';
import 'package:knowah/themes/tag_colour.dart';

void main() {
    // TC59: opening a fresh project shows its items tags as chips
    testWidgets('TC59: Opening a project shows its items tags', (tester) async {
        // A fresh, empty database that lives only in memory
        final database = AppDB(NativeDatabase.memory());

        // A project with one item, and a tag on that item
        // runAsync lets real database work happen inside a widget test
        await tester.runAsync(() async {
            final project = Project(name: 'Platformer');
            await database.saveProject(project);
            await database.markProjectOpened(project.id);

            final item = Item(title: 'Wall Slide', projectId: project.id);
            await database.saveItem(item);

            final tag = Tag(name: 'movement', colour: TagColour.pink, projectId: project.id);
            await database.saveTag(tag);
            await database.addTagToItem(item.id, tag.id);
        });

        // Draw the Menu, and wait for it to load its projects
        await tester.pumpWidget(MaterialApp(home: MenuScreen(database: database)));
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
        await tester.pump();

        // Open the project, and wait for its items and tags to load
        await tester.tap(find.text('Platformer'));
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
        await tester.pumpAndSettle();

        // The item should be showing, with its tag as a chip
        expect(find.text('Wall Slide'), findsOneWidget);
        expect(find.text('movement'), findsOneWidget);

        // Close the database
        await tester.runAsync(() => database.close());
    });
}
