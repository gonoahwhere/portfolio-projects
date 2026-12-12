// Flutter's ready-made building blocks
import 'package:material_ui/material_ui.dart';

// The Item and the Link, with their statuses and types
import 'package:knowah/models/item.dart';
import 'package:knowah/models/link.dart';

// Knowah colours
import 'package:knowah/themes/app_colours.dart';

// The 3D box, text and button
import 'package:knowah/widgets/panel_3d.dart';
import 'package:knowah/widgets/text_3d.dart';
import 'package:knowah/widgets/button_3d.dart';

// The Tag, and the chip that shows one
import 'package:knowah/models/tag.dart';
import 'package:knowah/widgets/tag_chip.dart';

// Turns a status like ItemStatus.draft into the text 'Draft'
String statusLabel(ItemStatus status) {
    // status.name is 'draft', so capitilisation is needed for the first letter
    return status.name[0].toUpperCase() + status.name.substring(1);
}

// Turns a link type like LinkType.introducedIn into the text 'Introduced In'
String linkLabel(LinkType type) {
    switch (type) {
        case LinkType.introducedIn:
            return 'Introduced In';
        case LinkType.appearsIn:
            return 'Appears In';
        case LinkType.blocks:
            return 'Blocks';
        case LinkType.fixes:
            return 'Fixes';
        case LinkType.relatedTo:
            return 'Related To';
    }
}

// The heading and boxes that describe one item
// Used by the side panel and the details screen, so they always match
// StatelessWidget because it never changes one it is drawn
class ItemDetailBoxes extends StatelessWidget {
    // The item to describe (null means nothing is selected yet)
    final Item? item;

    // All the links, only show the ones that start from this item
    final List<Link> links;

    // The tags on this item
    final List<Tag> tags;

    // What happens when Delete is pressed, null means no Delete button is shown
    final VoidCallback? onDelete;

    // What happens when Edit is pressed, null means no Edit button is shown
    final VoidCallback? onEdit;

    // What happens when Add Link is pressed, null means no Add Link button is shown
    final VoidCallback? onAddLink;

    const ItemDetailBoxes({
        super.key, 
        required this.item, 
        this.links = const [],
        this.tags = const [],
        this.onDelete,
        this.onEdit,
        this.onAddLink,
    });
    
    // A small label above a box, indicating what the section is
    Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text3D(
            text,
            colour: AppColours.textDim,
            fontSize: 12,
            depth: 1,
        ),
    );

    @override
    Widget build(BuildContext context) {
        // A local copy, so Dart knows it isn't null inside the if below
        final current = item;

        return Column(
            // Fill the available height, so the Delete button can sit at the bottom
            mainAxisSize: MainAxisSize.max,
            // Makes each box stretch the full width
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
                // Small heading, above the boxes
                const Text3D(
                    'ITEM DETAILS',
                    colour: AppColours.textDim,
                    fontSize: 14,
                ),
                const SizedBox(height: 12),

                // Box 1: the title, or a message if nothing is selected
                _label('NAME'),
                Panel3D(child: Text3D(current?.title ?? 'Select an item')),

                // The rest only shows once an item is selected
                if (current != null) ...[
                    // Box 2: the status
                    const SizedBox(height: 14),
                    _label('STATUS'),
                    Panel3D(child: Text3D(statusLabel(current.status))),

                    // The tags on this item, as coloured chips if it has any
                    if (tags.isNotEmpty) ... [
                        const SizedBox(height: 14),
                        _label('TAGS'),
                        // Wrap puts the chips side by side, and drops to a new line when full
                        Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [for (final tag in tags) TagChip(tag: tag)],
                        ),
                    ],

                    // One box for every link that starts from this item
                    if (links.any((l) => l.from.id == current.id)) ...[
                        const SizedBox(height: 14),
                        _label('LINKS'),
                        for (final link in links.where((l) => l.from.id == current.id)) ...[
                            Panel3D(
                                // For example: introduced in → Level 2
                                child: Text3D('${linkLabel(link.type)} → ${link.to.title}'),
                            ),
                            const SizedBox(height: 14),
                        ],
                    ],

                    // The Add Link button
                    if (onAddLink != null) ...[
                        const SizedBox(height: 14),
                        Button3D(
                            label: 'Add Link',
                            onPressed: onAddLink!
                        ),
                    ],

                    // The Edit and Delete button, only if there is something that can edited or deleted
                    if (onDelete != null) ...[
                        // Takes all the leftover space, pushing the buttons to the bottom
                        const Spacer(),
                        Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                                // Edit button on the left
                                if (onEdit != null)
                                    SizedBox(
                                        width: 120,
                                        child: Button3D(
                                            label: 'Edit',
                                            lightAmber: true,
                                            onPressed: onEdit!,
                                        ),
                                    ),
                                
                                // Delete button on the right
                                if (onDelete != null)
                                    SizedBox(
                                        width: 120,
                                        child: Button3D(
                                            label: 'Delete',
                                            red: true,
                                            onPressed: onDelete!,
                                        ),
                                    ),
                            ],
                        ),
                    ],
                ],
            ],
        );
    }
}