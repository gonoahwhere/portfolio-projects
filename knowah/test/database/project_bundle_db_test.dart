// drift/native.dart lets us make a database that lives only in memory
import 'package:drift/native.dart';

// flutter_test gives us test(), expect() and the checks used below
import 'package:flutter_test/flutter_test.dart';

// The database, the Item, Project, Link, Tag and its colours it saves and the project it saves into
import 'package:knowah/database/app_db.dart';
import 'package:knowah/models/project.dart';
import 'package:knowah/models/item.dart';
import 'package:knowah/models/link.dart';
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

    // TC70: a whole project can be loaded into one bundle
    test('TC70a: A whole project can be loaded into a bundle', () async {
        // A project with two items, a tag on the first item, and a link between the items
        final project = Project(name: 'Platformer');
        final doubleJump = Item(title: 'Double Jump', status: ItemStatus.active, projectId: project.id);
        final level2 = Item(title: 'Level 2', projectId: project.id);
        final movement = Tag(name: 'movement', colour: TagColour.pink, projectId: project.id);

        await database.saveProject(project);
        await database.saveItem(doubleJump);
        await database.saveItem(level2);
        await database.saveTag(movement);
        await database.addTagToItem(doubleJump.id, movement.id);
        await database.saveLink(Link(type: LinkType.introducedIn, from: doubleJump, to: level2));

        // Load everything about the project in one go
        final bundle = await database.getProjectBundle(project.id);

        // The bundle should hold all of it
        expect(bundle, isNotNull);
        expect(bundle!.project.name, 'Platformer');
        expect(bundle.items.length, 2);
        expect(bundle.tags.length, 1);

        // The tag is on Double Jump
        expect(bundle.itemTags[doubleJump.id], [movement.id]);

        // The link joins the two items
        expect(bundle.links.length, 1);
        expect(bundle.links.first.type, LinkType.introducedIn);
    });

    // TC70: a project that doesn't exist gives nothing back, instead of crashing
    test('TC70b: Loading a project that does not exist gives nothing', () async {
        expect(await database.getProjectBundle('no-such-project'), isNull);
    });
}