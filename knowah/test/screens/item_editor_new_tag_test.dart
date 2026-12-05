// Flutter's building blocks, needed to draw a test screen
import 'package:material_ui/material_ui.dart';

// flutter_test gives us test(), expect() and the checks used below
import 'package:flutter_test/flutter_test.dart';

// Drift's in-memory database, for tests
import 'package:drift/native.dart';

// The database, the Tag we save into it, the colours a Tag can have, and the screen we are testing
import 'package:knowah/database/app_db.dart';
import 'package:knowah/models/tag.dart';
import 'package:knowah/themes/tag_colour.dart';
import 'package:knowah/screens/item_list_screen.dart';

void main() {
    // Opens the editor from + New Item, and waits for it to load the project's tags
    // The tests below all follow this, so this helper sits here
    Future<void> openEditor(WidgetTester tester, AppDB database) async {
        // Make the present window PC sized, so the whole editor can fit on screen
        tester.view.physicalSize = const Size(1400, 1000);
        tester.view.devicePixelRatio = 1.0;

        // Put the window size back to normal when the test ends
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        // Draw an empty Item list, passing it the database and the project it belongs to
        await tester.pumpWidget(MaterialApp(
            home: ItemListScreen(items: const [], database: database, projectId: 'project-1'),
        ));

        // Press + New Item, and wait for the editor to load
        await tester.tap(find.text('+ New Item'));
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
        await tester.pumpAndSettle();
    }

    // TC61: typing a name, picking a colour and pressing Add creates the tag and switches it on
    testWidgets('TC61a: Creating a tag in the editor adds it to the project and the item', (tester) async {
        final database = AppDB(NativeDatabase.memory());
        await openEditor(tester, database);

        // Every tag colour should be offered as a swatch
        // Each has a name tag made from the colour's name
        for (final tagColour in TagColour.values) {
            expect(find.byKey(Key('tag-swatch-${tagColour.name}')), findsOneWidget);
        }

        // Give the item a title, so it can be saved
        await tester.enterText(find.byKey(const Key('item-editor-title')), 'Wall Slide');

        // Type a tag name, pick lime, and press Add
        await tester.enterText(find.byKey(const Key('tag-new-tag-name')), 'stealth');
        await tester.tap(find.byKey(const Key('tag-swatch-lime')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('tag-new-tag-add')));
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
        await tester.pumpAndSettle();

        // The new tag should now be in the editor as a chip
        expect(find.text('stealth'), findsOneWidget);

        // The tag should be saved in the project, with lime as its colour
        final projectTags = await tester.runAsync(() => database.getTagsForProject('project-1'));
        expect(projectTags!.length, 1);
        expect(projectTags.first.name, 'stealth');
        expect(projectTags.first.colour, TagColour.lime);

        // Press Save, wait for the database to finish, then wait for the editor to close
        await tester.tap(find.byKey(const Key('item-editor-save')));
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
        await tester.pumpAndSettle();

        // The new tag should be on the new item
        final items = await tester.runAsync(() => database.getItemsForProject('project-1'));
        final onItem = await tester.runAsync(() => database.getTagsForItem(items!.first.id));
        expect(onItem!.map((t) => t.name), ['stealth']);

        // Close the database
        await tester.runAsync(() => database.close());
    });

    // TC61: pressing Add with no name shows a message and creates nothing
    testWidgets('TC61b: An empty tag name shows a message', (tester) async {
        final database = AppDB(NativeDatabase.memory());
        await openEditor(tester, database);

        // press Add without typing a name
        await tester.tap(find.byKey(const Key('tag-new-tag-add')));
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
        await tester.pumpAndSettle();

        // The message from the Tag rule should be showing
        expect(find.text('Name cannot be empty'), findsOneWidget);

        // Nothing should have been saved
        final projectTags = await tester.runAsync(() => database.getTagsForProject('project-1'));
        expect(projectTags, isEmpty);

        // Close the database
        await tester.runAsync(() => database.close());
    });

    // TC61: entering a name over 24 characters shhows a message and creates nothing
    testWidgets('TC61c: A tag name over 24 characters shows a message', (tester) async {
        final database = AppDB(NativeDatabase.memory());
        await openEditor(tester, database);

        // Enter a tag name longer than 24 characters
        await tester.enterText(find.byKey(const Key('tag-new-tag-name')), 'a' * 25);

        // press Add
        await tester.tap(find.byKey(const Key('tag-new-tag-add')));
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
        await tester.pumpAndSettle();

        // The message from the Tag rule should be showing
        expect(find.text('Name cannot be longer than 24 characters'), findsOneWidget);

        // Nothing should have been saved
        final projectTags = await tester.runAsync(() => database.getTagsForProject('project-1'));
        expect(projectTags, isEmpty);

        // Close the database
        await tester.runAsync(() => database.close());
    });

    // TC61: a name that is already used in the project is refused, ignoring capitalisation
    testWidgets('TC61d: A duplicate tag name shows a message', (tester) async {
        final database = AppDB(NativeDatabase.memory());

        // The project already has a tag called 'Combat'
        await database.saveTag(Tag(name: 'Combat', projectId: 'project-1'));
        await openEditor(tester, database);

        // Try to create 'combat' in lowercase
        await tester.enterText(find.byKey(const Key('tag-new-tag-name')), 'combat');
        await tester.tap(find.byKey(const Key('tag-new-tag-add')));
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
        await tester.pumpAndSettle();

        // The mesasge from the database rule should be showing
        expect(find.text('A tag with that name already exists'), findsOneWidget);

        // Still onlt the one tag in the project
        final projectTags = await tester.runAsync(() => database.getTagsForProject('project-1'));
        expect(projectTags!.length, 1);

        // Close the database
        await tester.runAsync(() => database.close());
    });
}