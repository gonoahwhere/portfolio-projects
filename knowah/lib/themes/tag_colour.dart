// Imports Flutter's ready-made building blocks
import 'package:material_ui/material_ui.dart';

// Knowah colours
import 'package:knowah/themes/app_colours.dart';

// The colours a tag can have
// Each entry holds its colour and the matching 3D shadow, so they can never be mismatched
// Cyan, red and lightAmber are left out on purpose, because the app already uses them
enum TagColour {
    violet(AppColours.violet, AppColours.violetShadow),
    pink(AppColours.pink, AppColours.pinkShadow),
    yellow(AppColours.yellow, AppColours.yellowShadow),
    lime(AppColours.lime, AppColours.limeShadow),
    blurple(AppColours.blurple, AppColours.blurpleShadow),
    amber(AppColours.amber, AppColours.amberShadow);

    // The two pieces of data every entry carries
    final Color colour;
    final Color shadow;

    // The constructor, which fills in the two pieces for each entry above
    const TagColour(this.colour, this.shadow);

    // Turns a saved name like 'violet' back into the colour
    // 'static' means it belongs to TagColour itself, not to one colour
    // A name that doesn't exist falls back to violet instead of crashing
    static TagColour fromName(String name) {
        for (final tagColour in values) {
            // .name is the built in text of each entry, like 'violet'
            if (tagColour.name == name) return tagColour;
        }

        return TagColour.violet;
    }
}