// Flutter's ready-made building blocks
import 'package:flutter_test/flutter_test.dart';

// The colours a tag can have
import 'package:knowah/themes/tag_colour.dart';

// This file doesn't exist yet, so the test with fail (Red)
import 'package:knowah/models/tag.dart';

void main() {
    // group() bundles related tests together under one name
    group('Tag rules', () {
        // TC55: an empty name must be rejected
        test('TC55a: Rejects an empty name', () {
            // Creating a Tag with '' will throw an error
            expect(() => Tag(name: ''), throwsArgumentError);
        });

        // TC55: a name longer than 24 characters must be rejected
        test('TC55b: Rejects a name over 24 characters', () {
            // 'a' * 25 makes a string of 25 letters
            expect(() => Tag(name: 'a' * 25), throwsArgumentError);
        });

        // TC55: every new Tag gets its own unique ID, and a given ID is kept
        test('TC55c: Each new Tag gets its own unique ID, and a given ID is kept', () {
            final first = Tag(name: 'movement');
            final second = Tag(name: 'movement');

            // The ID is never empty, and two tags never share one, even with the same name
            expect(first.id, isNotEmpty);
            expect(first.id, isNot(second.id));

            // An ID that is given is kept, which is needed when loading from the database
            expect(Tag(name: 'movement', id: 'tag-123').id, 'tag-123');
        });

        // TC55: the colour defaults to violet, and a colour that is given is kept
        test('TC55d: Colour defaults to violet, and a given colour is kept', () {
            expect(Tag(name: 'movement').colour, TagColour.violet);
            expect(Tag(name: 'combat', colour: TagColour.pink).colour, TagColour.pink);
        });

        // A normal tag should keep everything it is given
        test('Keeps the name and project it is given', () {
            final tag = Tag(name: 'movement', projectId: 'project-1');

            expect(tag.name, 'movement');
            expect(tag.projectId, 'project-1');
        });
    });
}