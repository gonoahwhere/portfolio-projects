// drift/native.dart lets us make a database that lives only in memory
import 'package:drift/native.dart';

// flutter_test gives us test(), expect() and the checks used below
import 'package:flutter_test/flutter_test.dart';

// The database that is being tested, the items in it don't exist yet
import 'package:knowah/database/app_db.dart';

// The Tag being saved into it, and the colours it can have
import 'package:knowah/models/tag.dart';
import 'package:knowah/themes/tag_colour.dart';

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

    // TC56: a saved tag loads back with everything it was saved with
    test('TC56a: A saved tag can be loaded again', () async {
        final tag = Tag(name: 'movement', colour: TagColour.pink, projectId: 'project-1');

        // Put the tag in the database, then load that project's tags
        await database.saveTag(tag);
        final loaded = await database.getTagsForProject('project-1');

        // Exactly one tag should come back, with everything saved
        // as it is a new Tag, we compare the details and not the object itself
        expect(loaded.length, 1);
        expect(loaded.first.id, tag.id);
        expect(loaded.first.name, 'movement');
        expect(loaded.first.colour, TagColour.pink);
        expect(loaded.first.projectId, 'project-1');
    });

    // TC56: a name that is already used in the project is refused, ignoring capitalisation
    test('TC56b: A duplicate tag is refused, ignoring capitalisation', () async {
        await database.saveTag(Tag(name: 'Combat', projectId: 'project-1'));

        // 'combat' in lowercase is the same as 'Combat'
        await expectLater(
            database.saveTag(Tag(name: 'combat', projectId: 'project-1')),
            throwsArgumentError,
        );

        // Only the first tag should have been saved
        final loaded = await database.getTagsForProject('project-1');
        expect(loaded.length, 1);
        expect(loaded.first.name, 'Combat');
    });

    // TC56: the same name is allowed in a different project
    test('TC56c: The same tag name is allowed in a different project', () async {
        await database.saveTag(Tag(name: 'combat', projectId: 'project-1'));
        await database.saveTag(Tag(name: 'combat', projectId: 'project-2'));

        // Each project should have its own 'combat' tag
        expect((await database.getTagsForProject('project-1')).length, 1);
        expect((await database.getTagsForProject('project-2')).length, 1);
    });

    // TC56: a tag with no project is refused, as it has nowhere to live
    test('TC56d: A taag without a project is refused', () async {
        // No projectId given, so this tag belongs to nothing
        await expectLater(database.saveTag(Tag(name: 'combat')), throwsArgumentError);
    });

    // TC56: saving the same tag again replaces it, so a tag can be changed
    test('TC56e: Saving the same tag replaces it', () async {
        final tag = Tag(name: 'combat', colour: TagColour.pink, projectId: 'project-1');
        await database.saveTag(tag);

        // The same ID and name with a new colour must not clash with itself
        await database.saveTag(Tag(
            id: tag.id,
            name: 'combat',
            colour: TagColour.lime,
            projectId: 'project-1',
        ));

        // There should still only be one tag, with the new colour
        final loaded = await database.getTagsForProject('project-1');
        expect(loaded.length, 1);
        expect(loaded.first.colour, TagColour.lime);
    });
}