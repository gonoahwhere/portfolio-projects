// The Project, Item, Link, Tag and tag colours, and the project bundle
import 'package:knowah/models/project.dart';
import 'package:knowah/models/item.dart';
import 'package:knowah/models/link.dart';
import 'package:knowah/models/tag.dart';
import 'package:knowah/models/project_bundle.dart';
import 'package:knowah/themes/tag_colour.dart';

// A small project that each test below uses
// It has two items, a tag on the first item, and a link between the items
ProjectBundle sampleBundle() {
    final doubleJump = Item(id: 'item-1', title: 'Double Jump', description: 'Press Space twice', status: ItemStatus.active);
    final level2 = Item(id: 'item-2', title: 'Level 2');
    final movement = Tag(id: 'tag-1', name: 'movement', colour: TagColour.pink);

    return ProjectBundle(
        project: Project(id: 'project-1', name: 'Platformer'),
        items: [doubleJump, level2],
        tags: [movement],
        // Which tags are on which items
        itemTags: {'item-1': ['tag-1']},
        links: [Link(type: LinkType.introducedIn, from: doubleJump, to: level2)]
    );
}