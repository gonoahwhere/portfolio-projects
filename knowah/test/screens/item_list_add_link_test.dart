// Flutter's building blocks, needed to draw a test screen
import 'package:material_ui/material_ui.dart';

// flutter_test gives us test(), expect() and the checks used below
import 'package:flutter_test/flutter_test.dart';

// Drift's in-memory database, for tests
import 'package:drift/native.dart';

// The database, the Item to edit, and the screen that is tested
import 'package:knowah/database/app_db.dart';
import 'package:knowah/models/item.dart';
import 'package:knowah/screens/item_list_screen.dart';

// The link types. so the test can check which one was saved
import 'package:knowah/models/link.dart';

void main() {
    // The pop up has some of the same words as the screen behind it,
    Finder inDialog(Finder finder) => find.descendant(
        of: find.byType(AlertDialog),
        matching: finder
    );

    // Makes the pretend window PC sized, because the Add Link button button is in the side panel
    void useWideWindow(WidgetTester tester) {
        tester.view.physicalSize = const Size(1400, 900);
        tester.view.devicePixelRatio = 1.0;

        // Put the window size back to normal when the test ends
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
    }

    // TC73: Add Link opens a pop up with the link types and the other items, and Cancel saves nothing
    testWidgets('TC73a: Add Link shows the link types and the other items', (tester) async {
        useWideWindow(tester);

        // A fresh database, with three saved items in the same project
        final database = AppDB(NativeDatabase.memory());
        final wallSlide = Item(title: 'Wall Slide', projectId: 'project-1');
        final level2 = Item(title: 'Level 2', projectId: 'project-1');
        final slime = Item(title: 'Slime Enemy', projectId: 'project-1');

        await tester.runAsync(() async {
            for (final item in [wallSlide, level2, slime]) {
                await database.saveItem(item);
            }
        });

        await tester.pumpWidget(MaterialApp(
            home: ItemListScreen(items: [wallSlide, level2, slime], database: database, projectId: 'project-1'),
        ));

        // Select Wall Slide, then press Add Link in the details panel
        await tester.tap(find.text('Wall Slide'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Add Link'));
        await tester.pumpAndSettle();

        // The pop up should be showing, and say which item the link starts from
        expect(find.byType(AlertDialog), findsOneWidget);
        expect(inDialog(find.textContaining('Wall Slide')), findsOneWidget);

        // All five link types should be offered
        for (final label in ['Introduced In', 'Appears In', 'Blocks', 'Fixes', 'Related To']) {
            expect(inDialog(find.text(label)), findsOneWidget);
        }

        // The other items should be offered, but not Wall Slide itself
        // An item cannot link to itself
        expect(inDialog(find.text('Level 2')), findsOneWidget);
        expect(inDialog(find.text('Slime Enemy')), findsOneWidget);
        expect(inDialog(find.text('Wall Slide')), findsNothing);

        // Press Cancel, the pop up should close, and no link is saved
        await tester.tap(inDialog(find.text('Cancel')));
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsNothing);
        final links = await tester.runAsync(() => database.getLinksForProject('project-1'));
        expect(links, isEmpty);

        await tester.runAsync(() => database.close());
    });

    // TC73: with no other item to link to, the pop up says there is nothing to link to
    testWidgets('TC73b: Add Link says when there is no other item', (tester) async {
        useWideWindow(tester);

        // A project with only item
        final database = AppDB(NativeDatabase.memory());
        final wallSlide = Item(title: 'Wall Slide', projectId: 'project-1');
        await tester.runAsync(() => database.saveItem(wallSlide));

        await tester.pumpWidget(MaterialApp(
            home: ItemListScreen(items: [wallSlide], database: database, projectId: 'project-1'),
        ));

        await tester.tap(find.text('Wall Slide'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Add Link'));
        await tester.pumpAndSettle();

        // The pop up should explain that there is nothing to link to
        expect(inDialog(find.text('No other items to link to')), findsOneWidget);

        await tester.runAsync(() => database.close());
    });

    // TC74: choosing a type and an item, then pressing Add Link, saves the link and shows it
    testWidgets('TC74a: Adding a link saves it and shows it in the details', (tester) async {
        useWideWindow(tester);

        // A fresh database, with two saved items in the same project
        final database = AppDB(NativeDatabase.memory());
        final wallSlide = Item(title: 'Wall Slide', projectId: 'project-1');
        final level2 = Item(title: 'Level 2', projectId: 'project-1');

        await tester.runAsync(() async {
            await database.saveItem(wallSlide);
            await database.saveItem(level2);
        });

        await tester.pumpWidget(MaterialApp(
            home: ItemListScreen(items: [wallSlide, level2], database: database, projectId: 'project-1'),
        ));

        // Select Wall Slide, then press Add Link in the details panel
        await tester.tap(find.text('Wall Slide'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Add Link'));
        await tester.pumpAndSettle();

        // Choose the 'blocks' type, then choose Level 2
        await tester.tap(find.byKey(const Key('item-link-type-blocks')));
        await tester.pump();
        await tester.tap(find.byKey(Key('item-link-target-${level2.id}')));
        await tester.pump();

        // Press Add Link inside the pop up, and wait for the database to save
        await tester.tap(inDialog(find.text('Add Link')));
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
        await tester.pumpAndSettle();

        // The pop up should be closed, and the link should show in Wall Slide's details
        expect(find.byType(AlertDialog), findsNothing);
        expect(
            find.descendant(
                of: find.byKey(const Key('details-panel')),
                matching: find.text('Blocks → Level 2'),
            ),
            findsOneWidget,
        );

        // The database should hold the link, with the type chosen and both items
        final links = await tester.runAsync(() => database.getLinksForProject('project-1'));
        expect(links!.length, 1);
        expect(links.first.type, LinkType.blocks);
        expect(links.first.from.id, wallSlide.id);
        expect(links.first.to.id, level2.id);

        await tester.runAsync(() => database.close());
    });

    // TC74: pressing Add Link without choosing an item shows a message and keeps the pop up open
    testWidgets('TC74b: Adding a link without choosing an item shows a message', (tester) async {
        useWideWindow(tester);

        final database = AppDB(NativeDatabase.memory());
        final wallSlide = Item(title: 'Wall Slide', projectId: 'project-1');
        final level2 = Item(title: 'Level 2', projectId: 'project-1');

        await tester.runAsync(() async {
            await database.saveItem(wallSlide);
            await database.saveItem(level2);
        });

        await tester.pumpWidget(MaterialApp(
            home: ItemListScreen(items: [wallSlide, level2], database: database, projectId: 'project-1'),
        ));

        await tester.tap(find.text('Wall Slide'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Add Link'));
        await tester.pumpAndSettle();

        // Press Add Link inside the pop up, without choosing an item
        await tester.tap(inDialog(find.text('Add Link')));
        await tester.pumpAndSettle();

        // A message should say what to do, and the pop up should remain open
        expect(inDialog(find.text('Choose an item to link to')), findsOneWidget);
        expect(find.byType(AlertDialog), findsOneWidget);

        // Nothing should have been saved
        final links = await tester.runAsync(() => database.getLinksForProject('project-1'));
        expect(links, isEmpty);

        await tester.runAsync(() => database.close());
    });

    // TC75: adding a link that already exists shows a message, and keeps the pop up open, nothing is saved
    testWidgets('TC75: A link that already exists shows a message', (tester) async {
        useWideWindow(tester);

        // A fresh database, with two items and a link already saved between them
        final database = AppDB(NativeDatabase.memory());
        final wallSlide = Item(title: 'Wall Slide', projectId: 'project-1');
        final level2 = Item(title: 'Level 2', projectId: 'project-1');
        final existing = Link(type: LinkType.blocks, from: wallSlide, to: level2);

        await tester.runAsync(() async {
            await database.saveItem(wallSlide);
            await database.saveItem(level2);
            await database.saveLink(existing);
        });

        // The screen is passed the link
        await tester.pumpWidget(MaterialApp(
            home: ItemListScreen(items: [wallSlide, level2], links: [existing], database: database, projectId: 'project-1'),
        ));

        await tester.tap(find.text('Wall Slide'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Add Link'));
        await tester.pumpAndSettle();

        // Choose the same type and the same item as the link that already exists
        await tester.tap(find.byKey(const Key('item-link-type-blocks')));
        await tester.pump();
        await tester.tap(find.byKey(Key('item-link-target-${level2.id}')));
        await tester.pump();

        // Press Add Link inside the pop up, and wait for the database to answer
        await tester.tap(inDialog(find.text('Add Link')));
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
        await tester.pumpAndSettle();

        // The database's message should be showing, and the pop up should remain open
        expect(inDialog(find.text('That link already exists')), findsOneWidget);
        expect(find.byType(AlertDialog), findsOneWidget);

        // Still only the one link in the database
        final links = await tester.runAsync(() => database.getLinksForProject('project-1'));
        expect(links!.length, 1);

        await tester.runAsync(() => database.close());
    });
}