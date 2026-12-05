// drift/native.dart lets us make a database that lives only in memory
import 'package:drift/native.dart';

// flutter_test gives us test(), expect() and the checks used below
import 'package:flutter_test/flutter_test.dart';

// The database that is being tested, the items in it don't exist yet
import 'package:knowah/database/app_db.dart';

// The Tag and Item being saved into it
import 'package:knowah/models/tag.dart';
import 'package:knowah/models/item.dart';

void main() {
    // 'late' means this gets its value later, in setUp below
    late AppDB database;

    // setUp runs before every test, so each test starts with a fresh empty database
    setUp(() {
        database = AppDB(NativeDatabase.memory());
    });

    // tearDown runs after every test and closes the database
    tearDown(() async {
        await database.close();
    });

    // TC57: a tag can be put on an item, and the item's tags load back in
    test('TC57a: A tag can be put on an item', () async {
        final item = Item(title: 'Double Jump', projectId: 'project-1');
        final tag = Tag(name: 'movement', projectId: 'project-1');
        await database.saveItem(item);
        await database.saveTag(tag);

        // Put the tag on the item
        await database.addTagToItem(item.id, tag.id);

        // The item's tags should be exactly that one tag
        final tags = await database.getTagsForItem(item.id);
        expect(tags.length, 1);
        expect(tags.first.id, tag.id);
        expect(tags.first.name, 'movement');
    });

    // TC57: putting the same tag on the same item twice doesn't make a duplicate
    test('TC57b: Adding the same tag twice makes no duplicate', () async {
        final item = Item(title: 'Double Jump', projectId: 'project-1');
        final tag = Tag(name: 'movement', projectId: 'project-1');
        await database.saveItem(item);
        await database.saveTag(tag);

        await database.addTagToItem(item.id, tag.id);
        await database.addTagToItem(item.id, tag.id);

        expect((await database.getTagsForItem(item.id)).length, 1);
    });

    // TC57: a tag can be taken off an item, and the tag itself stays
    test('TC57c: A tag can be taken off an item and the tag stays', () async {
        final item = Item(title: 'Double Jump', projectId: 'project-1');
        final tag = Tag(name: 'movement', projectId: 'project-1');
        await database.saveItem(item);
        await database.saveTag(tag);

        await database.addTagToItem(item.id, tag.id);

        // Take it off again
        await database.removeTagFromItem(item.id, tag.id);

        // The item has no tags now, but the tag still exists in the project
        expect(await database.getTagsForItem(item.id), isEmpty);
        expect((await database.getTagsForProject('project-1')).length, 1);
    });

    // TC57: deleting a tag removes it from the items that had it, and the items stay
    test('TC57d: Deleting a tag removes it from items and the items stay', () async {
        final item = Item(title: 'Double Jump', projectId: 'project-1');
        final tag = Tag(name: 'movement', projectId: 'project-1');
        await database.saveItem(item);
        await database.saveTag(tag);

        await database.addTagToItem(item.id, tag.id);

        // Delete the tag itself
        await database.deleteTag(tag.id);

        // The tag is gone from the project and from the item, but the item is still here
        expect(await database.getTagsForProject('project-1'), isEmpty);
        expect(await database.getTagsForItem(item.id), isEmpty);
        expect((await database.getItemsForProject('project-1')).length, 1);
    });

    // TC57: deleting an item removes its tag links, and the tags stay
    test('TC57e: Deleting an item removes its tag links and the tags stay', () async {
        final item = Item(title: 'Double Jump', projectId: 'project-1');
        final tag = Tag(name: 'movement', projectId: 'project-1');
        await database.saveItem(item);
        await database.saveTag(tag);

        await database.addTagToItem(item.id, tag.id);

        // Delete the item
        await database.deleteItem(item.id);

        // The tag is still in the project, but nothing links it to the deleted item
        expect((await database.getTagsForProject('project-1')).length, 1);
        expect(await database.getTagsForItem(item.id), isEmpty);
    });

    // TC57: deleting a project also deletes its tags
    test('TC57f: Deleting a project also deletes its tags', () async {
        final item = Item(title: 'Double Jump', projectId: 'project-1');
        final tag = Tag(name: 'movement', projectId: 'project-1');
        await database.saveItem(item);
        await database.saveTag(tag);

        await database.addTagToItem(item.id, tag.id);

        // Delete the whole project
        await database.deleteProject('project-1');

        // Nothing should be left behind, no tags and no tag links
        expect(await database.getTagsForProject('project-1'), isEmpty);
        expect(await database.getTagsForItem(item.id), isEmpty);
    });
}