// Gives access to Random, used to make the ID
import 'dart:math';

// The possible statuses an Item can have
// An enum is a fixed list of choices, so nobody can type a status that doesn't exist
enum ItemStatus { draft, active, done, cut }

// An Item is the general form every design note starts from
class Item {
    // 'final' means the title is set once when the Item is created
    // The ID is hidden from the user, but the database and sync need it
    final String id;
    final String title;
    final ItemStatus status;

    // When the item was made
    final DateTime createdAt;

    // When hte Item was last changed (same as createdAt for a new Item)
    // 'late final' means it is set once, inside teh constructor body below
    late final DateTime editedAt;

    // Which project this Item belongs to
    // The ? means it can be empty, as previous code creates Items without one
    final String? projectId;

    // A longer note about the item, empty text means no description yet
    final String description;

    // The constructor runs when Item(title: '...') is written
    // id is optional, a new Item gets a fresh one, and an Item 
    // loaded from the database passes its saved one in
    // The code after the colon is an 'initialiser list': it runs
    // checks before the Item is created
    Item({
        String? id,
        required this.title,
        this.status = ItemStatus.draft,
        DateTime? createdAt,
        DateTime? editedAt,
        this.projectId,
        this.description = '',
    }) : id = id ?? _newId(),
        createdAt = createdAt ?? DateTime.now() {
            // A new Item has not been edited yet, so editedAt starts the same as createdAt
            this.editedAt = editedAt ?? this.createdAt;

            // Reject any empty title (rule: title is required)
            if (title.isEmpty) {
                throw ArgumentError('Title cannot be empty');
            }

            // Reject a title over 80 characters (rule: max 80)
            if (title.length > 80) {
                throw ArgumentError('Title cannot be longer than 80 characters');
            }
        }
    
    // Makes an edited copy of this Item, where any value given replaces the old one
    // The ? on eahc means its optional, any piece left out stays as it was
    Item copyWith({
        String? title,
        String? description,
        ItemStatus? status
    }) {
        // Item(...) runs the same title rules as always, so a bad edit is still rejected
        return Item(
            // Kept from the original, so the database knows it's the same item
            id: id,
            projectId: projectId,
            createdAt: createdAt,
            // 'title ?/ this.title' means use the new title or keep the old one
            title: title ?? this.title,
            description: description ?? this.description,
            status: status ?? this.status,
            // An edit moves the edited time forward to now
            editedAt: DateTime.now(),
        );
    }

    // Makes a new ID from the current time plus a random number
    // The time keeps IDs different over time, the ranodm part keeps two
    // items made at the same moment, or on different devices different
    // 'static' means it belongs to the Item class itself, not to one Item
    static String _newId() {
        final time = DateTime.now().microsecondsSinceEpoch;
        final random = Random().nextInt(1 << 32);
        return '$time-$random';
    }
}