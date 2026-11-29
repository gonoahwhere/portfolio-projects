// flutter_test gives us test(), expect() and the checks used below
import 'package:flutter_test/flutter_test.dart';

// This file does not exist yet, that is the purpose of TDD
// The test is written first, then the code is written to make it pass
import 'package:knowah/models/item.dart';

void main() {
    // group() bundles related tests together under one name
    // Group 1: everything about the title
    group('Item title rules', () {
        // TC01: an empty title must be rejected
        test('TC01: Rejects an empty title', () {
            // expected output is an Item with '' throws an error
            expect(() => Item(title: ''), throwsArgumentError);
        });

        // TC02: a title longer than 80 characters must be rejected
        test('TC02: Rejects a title over 80 characters', () {
            // 'a' * 81 makes a string of 81 letters
            expect(() => Item(title: 'a' * 81), throwsArgumentError);
        });

        // A normal title should work and be stored
        test('Accepts a valid title', () {
            final item = Item(title: 'Double Jump');
            expect(item.title, 'Double Jump');
        });
    });

    // Group 2: everything about the status
    group('Item status rules', () {
        // TC09: a new Item starts as a Draft, and keeps any status it is given
        // Not status given so it should be Draft
        test('TC09: Item status defaults to Draft and can be set', () {
            final plain = Item(title: 'Double Jump');
            expect(plain.status, ItemStatus.draft);

            // A status that is given should be kept
            final active = Item(title: 'Double Jump', status: ItemStatus.active);
            expect(active.status, ItemStatus.active);
        });
    });

    // Group 3: everyhing about the ID
    group('Item ID rules', () {

        // TC18: every new Item gets its own unique ID
        test('TC18a: Each new Item gets its own unique ID', () {
            final first = Item(title: 'Double Jump');
            final second = Item(title: 'Double Jump');

            // The ID is never empty
            expect(first.id, isNotEmpty);
            // Two items never share an ID, even with the same title
            expect(first.id, isNot(second.id));
        });

        // TC18 (rule): an ID that is given is kept, which is needed when loading from the database
        test('TC18b: An ID that is given is kept', () {
            final item = Item(title: 'Double Jump', id: 'abc-123');
            expect(item.id, 'abc-123');
        });
    });

    // Group 4: everything about the dates
    group('Item date rules', () {
        // TC19: a new Item records when it was created and last edited
        test('TC19a: A new Item records when it was created and edited', () {
            // Note the time just before and just after making the Item
            final before = DateTime.now();
            final item = Item(title: 'Double Jump');
            final after = DateTime.now();

            // The created time sits between those two moments
            expect(item.createdAt.isBefore(before), isFalse);
            expect(item.createdAt.isAfter(after), isFalse);

            // A brand new Item has not been edited yet, so both times match
            expect(item.editedAt, item.createdAt);
        });

        // TC19 (rule): dates that are given are kept, which is needed when loading from the database
        test('TC19b: Dates that are given are kept', () {
            final earlier = DateTime(2026, 11, 1);
            final later = DateTime(2026, 11, 14);
            final item = Item(title: 'Double Jump', createdAt: earlier, editedAt: later);

            expect(item.createdAt, earlier);
            expect(item.editedAt, later);
        });
    });

    // Group 5: everything about which project an Item belongs to
    group('Item project rules', () {
        // TC29: an Item remembers which project it belongs to
        test('TC29: Item keeps the project Id it is given', () {
            // The project ID is the same kind of text as a Project's id
            // Passing it in links this Item to that Project
            final item = Item(title: 'Double Jump', projectId: 'project-1');

            // The Item should pass back the same project ID it was given
            expect(item.projectId, 'project-1');
        });
    });

    // Group 6: everything about editing an Item
    group('Item editing rules', () {
        // TC42: an edited copy has the new values, but keeps the same identity
        test('TC42a: copyWith changing the title and status, but keeps the identity', () {
            // An item make on a known day, so we can check the dates
            final original = Item(
                title: 'Double Jump',
                status: ItemStatus.draft,
                projectId: 'project-1',
                createdAt: DateTime(2026, 11, 1),
            );

            // Make an edited copy with a new title and status
            final edited = original.copyWith(title: 'Double Jump v2', status: ItemStatus.active);

            // The things we changed
            expect(edited.title, 'Double Jump v2');
            expect(edited.status, ItemStatus.active);

            // The things that must stay the same, so it is still the same item
            expect(edited.id, original.id);
            expect(edited.projectId, 'project-1');
            expect(edited.createdAt, DateTime(2026, 11, 1));

            // The edited time moves forward
            expect(edited.editedAt.isAfter(original.editedAt), isTrue);
        });

        // TC42 (rule): the title rules still apply to an edited copy
        test('TC42b: copyWith rejects an empty title', () {
            final original = Item(title: 'Double Jump');

            // An edit can't sneak past the rule that a title is required
            expect(() => original.copyWith(title: ''), throwsArgumentError);
        });

        test('TC42c: copyWith rejects a title over 80 characters', () {
            final original = Item(title: 'Double Jump');

            // 'a' * 81 makes a string of 81 letters
            expect(() => original.copyWith(title: 'a' * 81), throwsArgumentError);
        });
    });

    // Group 7: everything about an Item's description
    group('Item description rules', () {
        // TC43: a new an Item has an empty description unless one is given
        test('TC43a: A new Item has an empty description by default', () {
            final item = Item(title: 'Double Jump');

            // '' is empty text, meaning no description was set yet
            expect(item.description, '');
        });

        // TC43 (rule): a description that is given is kept
        test('TC43b: A description that is given is kept', () {
            final item = Item(title: 'Double Jump', description: 'Press Space twice');

            expect(item.description, 'Press Space twice');
        });

        // TC43: an edited copy can change the description, or keep the old one
        test('TC43c: copyWith can change the description', () {
            final original = Item(title: 'Double Jump', description: 'Press Space twice');

            // Changing the description
            final changed = original.copyWith(description: 'Press Space once more');
            expect(changed.description, 'Press Space once more');

            // Leaving it out keeps the old one
            final kept = original.copyWith(title: 'Double Jump v2');
            expect(kept.description, 'Press Space twice');
        });
    });
}