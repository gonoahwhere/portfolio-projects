// The ID helper
import 'package:knowah/models/ids.dart';

// The colours a tag can have
import 'package:knowah/themes/tag_colour.dart';

// A Tag is a coloured label that can be put on items, like 'movement' or 'combat'
class Tag {
    // The longest name a tag can have
    // 'static const' means a fixed number that belongs to the Tag class itself
    static const int maxNameLength = 24;

    // 'final' means these are set once when the Tag is created
    final String id;
    final String name;
    final TagColour colour;

    // Which project this Tag belongs to
    // The ? means it can be empty
    final String? projectId;

    // The constructor runs when Tag(name: '...') is written
    // id and colour are optiona, a new Tag gets a fresh Id and starts violet
    // A Tag loaded from the database passes its saved ones in
    Tag({
        String? id,
        required this.name,
        this.colour = TagColour.violet,
        this.projectId,
    }) : id = id ?? newId() {
        // Reject an empty name (rule: name is required)
        if (name.isEmpty) {
            throw ArgumentError('Name cannot be empty');
        }

        // Reject a name longer that is too long
        if (name.length > maxNameLength) {
            throw ArgumentError('Name cannot be longer than $maxNameLength characters');
        }
    }
}