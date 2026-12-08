// The Project, Item, Link and Tag that make up a project
import 'package:knowah/models/project.dart';
import 'package:knowah/models/item.dart';
import 'package:knowah/models/link.dart';
import 'package:knowah/models/tag.dart';

// Everything about a single project, gathered in one place
// Export turns it into text, and import turns it back into a project
// It doesn't touch the database
class ProjectBundle {
    // The project itself
    final Project project;

    // Its items, tags and links between the items
    final List<Item> items;
    final List<Tag> tags;
    final List<Link> links;

    // Which tags are on which items
    final Map<String, List<String>> itemTags;

    const ProjectBundle({
        required this.project,
        this.items = const [],
        this.tags = const [],
        this.itemTags = const {},
        this.links = const [],
    });
}