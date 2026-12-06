// drift/native.dart lets us make a database that lives only in memory
import 'package:drift/native.dart';

// flutter_test gives us test(), expect() and the checks used below
import 'package:flutter_test/flutter_test.dart';

// The database, the Item and its links that it saves into it
import 'package:knowah/database/app_db.dart';
import 'package:knowah/models/link.dart';
import 'package:knowah/models/item.dart';

void main() {
    // 'late' means this gets its value later, in setUp below
    late AppDB database;

    // setUp runs before every test, so each test starts with a fresh empty database
    setUp(() {
        database = AppDB(NativeDatabase.memory());
    });

    // tearDown runs after test and closes the database
    tearDown(() async {
        await database.close();
    });

    // TC63: a saved link loads back with its type and both items
    test('TC63a: A saved link can be loaded again', () async {
        final doubleJump = Item(title: 'Double Jump', projectId: 'project-1');
        final level2 = Item(title: 'Level 2', projectId: 'project-1');
        await database.saveItem(doubleJump);
        await database.saveItem(level2);

        // Double Jump is 'introduced in' Level 2
        await database.saveLink(Link(type: LinkType.introducedIn, from: doubleJump, to: level2));

        // Load the project's links, exactly one should come back
        final links = await database.getLinksForProject('project-1');
        expect(links.length, 1);

        // It should have the same type, and both items
        expect(links.first.type, LinkType.introducedIn);
        expect(links.first.from.id, doubleJump.id);
        expect(links.first.from.title, 'Double Jump');
        expect(links.first.to.id, level2.id);
        expect(links.first.to.title, 'Level 2');
    });

    // TC63: the same two items cannot have the same link twice
    test('TC63b: A repeated link is rejected', () async {
        final doubleJump = Item(title: 'Double Jump', projectId: 'project-1');
        final level2 = Item(title: 'Level 2', projectId: 'project-1');
        await database.saveItem(doubleJump);
        await database.saveItem(level2);

        await database.saveLink(Link(type: LinkType.introducedIn, from: doubleJump, to: level2));

        // The same type between two items, in the same direction, must be rejected
        await expectLater(
            database.saveLink(Link(type: LinkType.introducedIn, from: doubleJump, to: level2)),
            throwsArgumentError,
        );

        // Only the first link should have been saved
        expect((await database.getLinksForProject('project-1')).length, 1);
    });

    // TC63: the same two items can have a different type of link
    test('TC63c: The same two items can have a different type of link', () async {
        final doubleJump = Item(title: 'Double Jump', projectId: 'project-1');
        final level2 = Item(title: 'Level 2', projectId: 'project-1');
        await database.saveItem(doubleJump);
        await database.saveItem(level2);

        await database.saveLink(Link(type: LinkType.introducedIn, from: doubleJump, to: level2));
        await database.saveLink(Link(type: LinkType.relatedTo, from: doubleJump, to: level2));

        // Both link sshould be saved
        expect((await database.getLinksForProject('project-1')).length, 2);
    });

    // TC63: deleting an item removes the links it is part of, and other links remain
    test('TC63d: Deleting an item removes its links', () async {
        final a = Item(title: 'Double Jump', projectId: 'project-1');
        final b = Item(title: 'Level 2', projectId: 'project-1');
        final c = Item(title: 'Slime Enemy', projectId: 'project-1');

        for (final item in [a, b, c]) {
            await database.saveItem(item);
        }

        // a links to b
        // b links to c
        // a links to c
        await database.saveLink(Link(type: LinkType.introducedIn, from: a, to: b));
        await database.saveLink(Link(type: LinkType.relatedTo, from: b, to: c));
        await database.saveLink(Link(type: LinkType.relatedTo, from: a, to: c));

        // Delete b: both links that involve b should be deleted
        await database.deleteItem(b.id);

        // Only the link from a to c should remain
        final links = await database.getLinksForProject('project-1');
        expect(links.length, 1);
        expect(links.first.from.id, a.id);
        expect(links.first.to.id, c.id);
    });

    // TC63: deleting a project deletes its links to
    test('TC63e: Deleting a project also deletes its links', () async {
        final a = Item(title: 'Double Jump', projectId: 'project-1');
        final b = Item(title: 'Level 2', projectId: 'project-1');
        await database.saveItem(a);
        await database.saveItem(b);

        await database.saveLink(Link(type: LinkType.introducedIn, from: a, to: b));

        // Delete the whole project
        await database.deleteProject('project-1');

        // Links should also be deleted
        final rows = await database.select(database.linkRows).get();
        expect(rows, isEmpty);
    });
}