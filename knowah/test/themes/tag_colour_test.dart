// flutter_test gives us test(), expect() and the checks used below
import 'package:flutter_test/flutter_test.dart';

// Knowahs colours, so the test can check the reserved ones
import 'package:knowah/themes/app_colours.dart';

// The 3D text helpers
import 'package:knowah/themes/effects.dart';

// The list of tag colours
import 'package:knowah/themes/tag_colour.dart';

void main() {
    // group() bundles related tests together under one name
    group('Tag colours', () {
        // TC54: every tag colour is different, and each has a shadow that is different from itself
        test('TC54a: Every tag colour is different and has its own shadow', () {
            // A Set keeps each value only once, so if two colours were the same, the Set would be smaller
            final colours = TagColour.values.map((c) => c.colour).toSet();
            expect(colours.length, TagColour.values.length);

            // The 3D edge only shows if the shadow differs from the colour
            for (final tagColour in TagColour.values) {
                expect(tagColour.shadow, isNot(tagColour.colour));
            }
        });

        // TC54: a colour is stored by name, so a saved name must turn back into the same colour
        test('TC54b: A saved colour name turns back into the same colour', () {
            // .name is the stored text, such as 'violet', and fromName turns it back
            for (final tagColour in TagColour.values) {
                expect(TagColour.fromName(tagColour.name), tagColour);
            }

            // A name that no longer exists, falls back to violet instead of crashing
            expect(TagColour.fromName('no-colour'), TagColour.violet);
        });

        // TC54: text in a tag colour gets that colour's 3D edge
        test('TC54c: Text in a tag colour gets that colour\'s shadow', () {
            for (final tagColour in TagColour.values) {
                expect(shadowFor(tagColour.colour), tagColour.shadow);
            }
        });

        // TC54: tag colours never use the colours the app already uses
        test('TC54d: No tag colour is cyan, red, or lightAmber', () {
            final colours = TagColour.values.map((c) => c.colour).toList();

            expect(colours, isNot(contains(AppColours.cyan)));
            expect(colours, isNot(contains(AppColours.red)));
            expect(colours, isNot(contains(AppColours.lightAmber)));
        });
    });
}