// Drift's building blocks, and the helper that picks where the database file lives
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

// The Project made in another file, containing the rules
import 'package:knowah/models/project.dart';

// The Item that is saved to and loaded from the database
import 'package:knowah/models/item.dart';

// The Tag that is saved to and load from the database, and the colours it can have
import 'package:knowah/models/tag.dart';
import 'package:knowah/themes/tag_colour.dart';

// The link and its types, saved to and loaded from the database
import 'package:knowah/models/link.dart';

// The bundle of everything a project has, which an import saves
import 'package:knowah/models/project_bundle.dart';

// This line points at a file that Drift will write
// Will be underlined in red until the file exists
part 'app_db.g.dart';

// A TABLE describes what one row of stored data looks like
// Called 'ProjectRows' instead of 'Projects' as Drift makes a class
// from the table name, and 'Projects' is taken already
class ProjectRows extends Table {
    // Two text coloumns, ID and name
    TextColumn get id => text()();
    TextColumn get name => text()();

    // When the project was last opened, empty means it has never been opened
    DateTimeColumn get lastOpenedAt => dateTime().nullable()();

    // The ID is the primary key, as no two rows can share an ID
    @override
    Set<Column> get primaryKey => {id};
}

// The ITEMS table, one row for every item, in every project
// Called 'ItemRows' for the same reason as 'ProjectRows', Drift makes a class
// from the table name, and it shouldn't clash with the Item class
class ItemRows extends Table {
    // The item's own Id, and the ID of the project it belongs to
    TextColumn get id => text()();
    TextColumn get projectId => text()();

    // The item's title
    TextColumn get title => text()();

    // A longer note about the item
    // withDefault gives older rows, made before this, empty text
    TextColumn get description => text().withDefault(const Constant(''))();

    // The status stored as text, like 'draft' or 'active
    TextColumn get status => text()();

    // The Id is the primary key, as no two rows can share an ID
    @override
    Set<Column> get primaryKey => {id};
}

// The TAGS table, one row for every tag, in every project
// Called 'TagRows' for the same reason as 'ProjectRows' and 'ItemRows', Drift makes a class
// from the table name, and it shouldn't clash with the Tag class
class TagRows extends Table {
    // The tag's own ID, and the ID of the project it belongs to
    TextColumn get id => text()();
    TextColumn get projectId => text()();

    // The tag's name
    TextColumn get name => text()();

    // The colour stored as text, like 'violet'
    // TagColour.fromName turns it back into a colour when the tag is read
    TextColumn get colour => text()();

    // The ID is the primary key, as no two rows can share an ID
    @override
    Set<Column> get primaryKey => {id};
}

// The ITEM TAGS table, one row for every tag put on an item
// An item can have many tags, and a tag can be on many items, so each pair gets a row
class ItemTagRows extends Table {
    // The item, and the tag that is on it
    TextColumn get itemId => text()();
    TextColumn get tagId => text()();

    // The pair is the primary key, so the same tag can only be on the same item once
    @override
    Set<Column> get primaryKey => {itemId, tagId};
}

// The LINKS table: one row for every link between two items
// Called 'LinkRows' for the same reason as the other tables, Drift makes a class
// from the table name, and it shouldn't clash with the Link class
class LinkRows extends Table {
    // The item and link starts from, and the item it points to
    TextColumn get fromId => text()();
    TextColumn get toId => text()();

    // The type stored as text, like 'introducedIn'
    TextColumn get linkType => text()();

    // All three together are the primary key, so the same link can only exist once
    @override
    Set<Column> get primaryKey => {fromId, toId, linkType};
}

// The DATABASE tells Drift which tables it contians
@DriftDatabase(tables: [ProjectRows, ItemRows, TagRows, ItemTagRows, LinkRows])
class AppDB extends _$AppDB {
    // Tests pass in an in memory database file instead of a real file
    AppDB([QueryExecutor? executor]) : super(executor ?? driftDatabase(name: 'knowah'));

    // Bump this number everytime the tables change
    @override
    int get schemaVersion => 7;

    // What to do when an older database file is opened
    // 'from' is the version the file was made with
    @override
    MigrationStrategy get migration => MigrationStrategy(
        onUpgrade: (migrator, from, to) async {
            // Files made before version 2 have no items table, so add it
            if (from < 2) {
                await migrator.createTable(itemRows);
            }

            // Files made before version 3 have no last opened column, so add it
            if (from < 3) {
                await migrator.addColumn(projectRows, projectRows.lastOpenedAt);
            }

            // Files made before version 4 have no description column, so add it
            if (from < 4) {
                await migrator.addColumn(itemRows, itemRows.description);
            }

            // Files made before version 5 have no tags table, so add it
            if (from < 5) {
                await migrator.createTable(tagRows);
            }

            // Files made before version 6 have no item tags table, so add it
            if (from < 6) {
                await migrator.createTable(itemTagRows);
            }

            // Files made before version 7 have no links table, so add
            if (from < 7) {
                await migrator.createTable(linkRows);
            }
        },
    );

    // SAVE: insert the project or update it if the ID already exists
    Future<void> saveProject(Project project) {
        return into(projectRows).insertOnConflictUpdate(
            ProjectRowsCompanion.insert(id: project.id, name: project.name),
        );
    }

    // GET ALL: read every row and turn each one into a Project
    Future<List<Project>> getAllProjects() async {
        final rows = await select(projectRows).get();
        return rows.map((row) => Project(id: row.id, name: row.name)).toList();
    }

    // GET ONE: find the row whos ID matches, or null if there isn't one
    Future<Project?> getProjectById(String id) async {
        final row = await (select(projectRows)..where((t) => t.id.equals(id))).getSingleOrNull();
        if (row == null) return null;
        return Project(id: row.id, name: row.name);
    }

    // DELETE PROJECT: remove the project and every item inside it
    Future<void> deleteProject(String id) async {
        // A transaction makes the two deletes happen together, or not at all
        await transaction(() async {
            // Find the IDs of this project's items, so their tag links can be removed
            // .map picks just the id out of each row
            final itemIds = await (select(itemRows)..where((t) => t.projectId.equals(id)))
                .map((row) => row.id)
                .get();

            // Remove the tag links, then the items, then the tags, then the project itself
            await (delete(itemTagRows)..where((t) => t.itemId.isIn(itemIds))).go();
            await (delete(itemRows)..where((t) => t.projectId.equals(id))).go();
            await (delete(tagRows)..where((t) => t.projectId.equals(id))).go();
            await (delete(projectRows)..where((t) => t.id.equals(id))).go();

            // Remote the links that start from or end at this project's items
            await (delete(linkRows)..where((t) => t.fromId.isIn(itemIds) | t.toId.isIn(itemIds))).go();
        });
    }

    // MARK OPENED: record the time a project was opened
    // 'when' is option, no time given means 'right now', and tests give a time
    // so they can control the order
    Future<void> markProjectOpened(String id, [DateTime? when]) async {
        // update(...).write changes only the columns its given, on the matching row
        await (update(projectRows)..where((t) => t.id.equals(id))).write(
            // Value(...) is how Drift marks a column as 'set this one'
            ProjectRowsCompanion(lastOpenedAt: Value(when ?? DateTime.now())),
        );
    }

    // RENAME PROJECT: change the name of the project whos ID matches
    Future<void> renameProject(String id, String newName) async {
        // Making a Project runs the name rules (not empty, max 80) and throws if the name is bad
        // 'async' turns that thrown error into a failed Future, which is what the test checks for
        final checked = Project(id: id, name: newName);

        // Change only the name column on the matching row,so the ID, last opened time and items are untouched
        await (update(projectRows)..where((t) => t.id.equals(id))).write(
            ProjectRowsCompanion(name: Value(checked.name)),
        );
    }

    // GET RECENT: the 3 most recently opened projects, with newest first
    Future<List<Project>> getRecentProjects() async {
        final query = select(projectRows)
            // Leave out projects that have never been opened
            ..where((t) => t.lastOpenedAt.isNotNull())
            // Newest first, desc is descending so biggest time first
            ..orderBy([(t) => OrderingTerm.desc(t.lastOpenedAt)])
            // Only the first 3
            ..limit(3);

        final rows = await query.get();
        return rows.map((row) => Project(id: row.id, name: row.name)).toList();
    }

    // SAVE ITEM: insert the item, or update it if the ID already exists
    // 'async' matters here, it turns a thrown error into a failed Future,
    // which is what the test checks for
    Future<void> saveItem(Item item) async {
        // An item with no project has nowhere to live, so refuse it
        if (item.projectId == null) {
            throw ArgumentError('An item must belong to a project');
        }

        await into(itemRows).insertOnConflictUpdate(
            ItemRowsCompanion.insert(
                id: item.id,
                // The ! says 'I know this isn't empty' as it was checked above
                projectId: item.projectId!,
                title: item.title,
                // Value(...) is how Drift marks an optional column as 'set this one'
                description: Value(item.description),
                // .name turns ItemStatus.active into the text 'active
                status: item.status.name,
            ),
        );
    }

    // GET ITEMS: find th row whose projectId matches, and turn each into an Item
    Future<List<Item>> getItemsForProject(String projectId) async {
        final rows = await (select(itemRows)..where((t) => t.projectId.equals(projectId))).get();

        return rows.map((row) => Item(
            id: row.id,
            title: row.title,
            description: row.description,
            // byName turns the text 'active' back into ItemStatus.active
            status: ItemStatus.values.byName(row.status),
            projectId: row.projectId,
        )).toList();
    }

    // DELETE ITEM: remove the item, and its tag links, the tags themselves stay
    Future<void> deleteItem(String id) async {
        // A transaction makes the deletes happen together or not at all
        await transaction(() async {
            await (delete(itemTagRows)..where((t) => t.itemId.equals(id))).go();
            await (delete(itemRows)..where((t) => t.id.equals(id))).go();
            await (delete(linkRows)..where((t) => t.fromId.equals(id) | t.toId.equals(id))).go();
        });
    }

    // SAVE TAG: insert the tag, or update it if the ID already exists
    Future<void> saveTag(Tag tag) async {
        // A tag with no project has nowhere to live, so refuse it
        if (tag.projectId == null) {
            throw ArgumentError('A tag must belong to a project');
        }

        // Look at the other tags in this project
        final existing = await getTagsForProject(tag.projectId!);

        // A clash means a tag that has the same name but different IDs, ignoring capitalisation
        // Leaving out the tag's own ID means a tag can be saved again, for example with a new colour
        final clash = existing.any(
            (other) => other.id != tag.id && other.name.toLowerCase() == tag.name.toLowerCase(),
        );

        if (clash) {
            throw ArgumentError('A tag with that name already exists');
        }

        await into(tagRows).insertOnConflictUpdate(
            TagRowsCompanion.insert(
                id: tag.id,
                projectId: tag.projectId!,
                name: tag.name,
                // .name turns TagColour.pink into the text 'pink'
                colour: tag.colour.name,
            ),
        );
    }

    // GET TAGS: read the rows whose projectId matches, and turn each into a Tag
    Future<List<Tag>> getTagsForProject(String projectId) async {
        final query = select(tagRows)
            ..where((t) => t.projectId.equals(projectId))
            // A to Z, so the tags always come back in the same order
            ..orderBy([(t) => OrderingTerm.asc(t.name)]);

        final rows = await query.get();

        return rows.map((row) => Tag(
            id: row.id,
            name: row.name,
            // fromName turns the text 'pink' back into TagColour.pink
            colour: TagColour.fromName(row.colour),
            projectId: row.projectId,
        )).toList();
    }

    // ADD TAG TO ITEM: put a tag on an item
    Future<void> addTagToItem(String itemId, String tagId) async {
        await into(itemTagRows).insert(
            ItemTagRowsCompanion.insert(itemId: itemId, tagId: tagId),
            // insertOrIgnore skips the pair if it already exists there, instead of crashing
            mode: InsertMode.insertOrIgnore,
        );
    }

    // REMOVE TAG FROM ITEM: take a tag off an item, the tag itself stays
    Future<void> removeTagFromItem(String itemId, String tagId) async {
        // Delete the row only if both the item and the tag match
        await (delete(itemTagRows)..where((t) => t.itemId.equals(itemId) & t.tagId.equals(tagId))).go();
    }

    // SET TAGS FOR ITEM: make the item's tags exactly the ones given
    Future<void> setTagsForItem(String itemId, List<String> tagIds) async {
        // A transaction makes the changes happen together, or not at all
        await transaction(() async {
            // Take every tag off the item first
            await (delete(itemTagRows)..where((t) => t.itemId.equals(itemId))).go();

            // Then put the chosen tags back on
            for (final tagId in tagIds) {
                await into(itemTagRows).insert(
                    ItemTagRowsCompanion.insert(itemId: itemId, tagId: tagId),
                    mode: InsertMode.insertOrIgnore,
                );
            }
        });
    }

    // GET TAGS FOR ITEM: the tags that are on one item
    Future<List<Tag>> getTagsForItem(String itemId) async {
        // A join reads from two tables at once, for each pair belonging to this item
        // It finds the full tag row with the matching ID
        final query = select(tagRows).join([innerJoin(itemTagRows, itemTagRows.tagId.equalsExp(tagRows.id))])
            ..where(itemTagRows.itemId.equals(itemId))
            // A to Z, so the tags always come back in the same order
            ..orderBy([OrderingTerm.asc(tagRows.name)]);

        final rows = await query.get();

        // readTable picks the tag's part out of each joined row
        return rows.map((joined) {
            final row = joined.readTable(tagRows);
            return Tag(
                id: row.id,
                name: row.name,
                colour: TagColour.fromName(row.colour),
                projectId: row.projectId,
            );
        }).toList();
    }

    // DELETE TAG: remove the tag, and take it off every item that had it
    Future<void> deleteTag(String id) async {
        // A transaction makes the two deletes happen together or not at all
        await transaction(() async {
            await (delete(itemTagRows)..where((t) => t.tagId.equals(id))).go();
            await (delete(tagRows)..where((t) => t.id.equals(id))).go();
        });
    }

    // SAVE LINK: store a link between two items
    Future<void> saveLink(Link link) async {
        // Look for a link with the same start, end and type
        final existing = await (select(linkRows)
            ..where((t) =>
                t.fromId.equals(link.from.id) &
                t.toId.equals(link.to.id) &
                t.linkType.equals(link.type.name)))
            .getSingleOrNull();

        // The same two items cannot have the same link twice
        if (existing != null) {
            throw ArgumentError('That link already exists');
        }

        await into(linkRows).insert(
            LinkRowsCompanion.insert(
                fromId: link.from.id,
                toId: link.to.id,
                // .name turns LinkType.introducedIn into the text 'introducedIn'
                linkType: link.type.name,
            ),
        );
    }

    // GET LINKS: the link between a project's items, rebuilt as Link objects
    Future<List<Link>> getLinksForProject(String projectId) async {
        // A link joins two items, so load the project's items
        // The Map lets us find an item quickly by ID
        final items = await getItemsForProject(projectId);
        final itemsById = {for (final item in items) item.id: item};

        // Read the link rows that start from one of those items
        final rows = await (select(linkRows)..where((t) => t.fromId.isIn(itemsById.keys))).get();

        final links = <Link>[];

        for (final row in rows) {
            final from = itemsById[row.fromId];
            final to = itemsById[row.toId];

            // Skip a link whose item's can't be found
            // This should not happen but it prevents the app crashing
            if (from == null || to == null) continue;

            // byName turns the text 'introducedIn' back itno LinkType.introducedIn
            links.add(Link(type: LinkType.values.byName(row.linkType), from: from, to: to));
        }
        return links;
    }

    // IMPORT PROJECT: save a whole project, its items, tags, tag pairs and links in one go
    Future<void> importProject(ProjectBundle bundle) async {
        // A transaction makes everything happen. together, or not at all
        // If any job inside throws an error, every change made so far is undone
        await transaction(() async {
            // The project first, then what belongs to it
            // These are the same jobs everything else uses, so the same rules apple
            await saveProject(bundle.project);

            for (final tag in bundle.tags) {
                await saveTag(tag);
            }

            for (final item in bundle.items) {
                await saveItem(item);
            }

            // Put each tag on its item
            for (final entry in bundle.itemTags.entries) {
                for (final tagId in entry.value) {
                    await addTagToItem(entry.key, tagId);
                }
            }

            // The links last, because they join items that now exist
            for (final link in bundle.links) {
                await saveLink(link);
            }
        });
    }

    // GET PROJECT BUNDLE: everything about one project, gathered in one place, null if it doesn't exist
    Future<ProjectBundle?> getProjectBundle(String projectId) async {
        // Nothing to gather if there is no project
        final project = await getProjectById(projectId);
        if (project == null) return null;

        // The project's items, tags and links
        final items = await getItemsForProject(projectId);
        final tags = await getTagsForProject(projectId);
        final links = await getLinksForProject(projectId);

        // Which tags are on which items
        final itemTags = <String, List<String>>{};
        for (final item in items) {
            final onItem = await getTagsForItem(item.id);
            // Only items that have tags get an entry
            if (onItem.isNotEmpty) {
                itemTags[item.id] = onItem.map((t) => t.id).toList();
            }
        }

        return ProjectBundle(
            project: project,
            items: items,
            tags: tags,
            itemTags: itemTags,
            links: links,
        );
    }
}