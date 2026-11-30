// Drift's building blocks, and the helper that picks where the database file lives
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

// The Project made in another file, containing the rules
import 'package:knowah/models/project.dart';

// The Item that is saved to and loaded from the database
import 'package:knowah/models/item.dart';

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

// The DATABASE tells Drift which tables it contians
@DriftDatabase(tables: [ProjectRows, ItemRows])
class AppDB extends _$AppDB {
    // Tests pass in an in memory database file instead of a real file
    AppDB([QueryExecutor? executor]) : super(executor ?? driftDatabase(name: 'knowah'));

    // Bump this number everytime the tables change
    @override
    int get schemaVersion => 4;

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
            // First remove the items that belong to this project
            await (delete(itemRows)..where((t) => t.projectId.equals(id))).go();

            // Then remove the project itself
            await (delete(projectRows)..where((t) => t.id.equals(id))).go();
        });
    }

    // MARK OPENED: record the time a project was opened
    // 'when' is option, no time given means 'right now', and tests give a time
    // so they can control the order
    Future<void> markProjectOpened(String id, [DateTime? when]) async {
        // update(...).write changes only the columns we give it, on the matching row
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

    // DELETE ITEM: remove the row whos id matches
    Future<void> deleteItem(String id) async {
        await (delete(itemRows)..where((t) => t.id.equals(id))).go();
    }
}