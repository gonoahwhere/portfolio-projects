// Imports Flutter's ready-made building blocks
import 'package:material_ui/material_ui.dart';

// The tag to show
import 'package:knowah/models/tag.dart';

// The 3D text helper
import 'package:knowah/widgets/text_3d.dart';

// A small coloured label showing one tag, like 'movement' in pink
// StatelessWidget because it never changes once it is drawn
class TagChip extends StatelessWidget {
    // The tag to show
    final Tag tag;

    // Whether the chip is switched on, if a chip is switch off its shown as dimmed
    final bool selected;

    const TagChip({
        super.key,
        required this.tag,
        this.selected = true,
    });

    @override
    Widget build(BuildContext context) {
        // The tag's colour, tag.colour is the TagColour, additional .colour is the actual Color
        final colour = tag.colour.colour;

        // Opacity fades the whole chip, so chips that are switched on are vibrant
        // and chips that are switched off are dimmed
        return Opacity(
            opacity: selected ? 1.0 : 0.6,
            child: Container(
                // Space between the border and the name
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                    // A faint tint of the tag colour, and a border at half strength, like the buttons
                    color: colour.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: colour.withValues(alpha: 0.5)),
                ),
                
                // The name in the tag colour, with its own 3D edge, Text3D picks the matching shadow
                child: Text3D(
                    tag.name,
                    colour: colour,
                    fontSize: 12,
                    depth: 1,
                ),
            ),
        );
    }
}