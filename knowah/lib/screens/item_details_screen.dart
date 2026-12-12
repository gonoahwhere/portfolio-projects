// Flutter's ready-made building blocks
import 'package:material_ui/material_ui.dart';

// The Item and the Link made in another file
import 'package:knowah/models/item.dart';
import 'package:knowah/models/link.dart';

// The 3D button, text and the shared details boxes
import 'package:knowah/widgets/button_3d.dart';
import 'package:knowah/widgets/item_detail_boxes.dart';

// The Tag, so this screen can be passed the item's tags
import 'package:knowah/models/tag.dart';

// Shows one item on its own screen
// Used when the window is too narrow for the side panel
// StatelessWidget because it never changes once it is drawn
class ItemDetailsScreen extends StatelessWidget {
    // The item to show
    final Item item;

    // All the links, so the screen can show this item's links
    final List<Link> links;

    // The tags on this item, passed in like the links
    final List<Tag> tags;

    // What happens when each button is pressed, null means that button isn't shown
    final VoidCallback? onEdit;
    final VoidCallback? onDelete;
    final VoidCallback? onAddLink;

    const ItemDetailsScreen({
        super.key, 
        required this.item, 
        this.links = const [],
        this.tags = const [],
        this.onEdit,
        this.onDelete,
        this.onAddLink,
    });

    // Wraps an action so it closes this screen first, then runs
    // No action means no button
    VoidCallback? _closeThen(BuildContext context, VoidCallback? action) {
        if (action == null) return null;

        return () {
            // Navigator.pop closes this screen and goes back to the list
            Navigator.pop(context);
            action();
        };
    }

    @override
    Widget build(BuildContext context) {
        // Scaffold is a blank page
        return Scaffold(
            // SafeArea keeps everything clear of the top bar on mobile
            body: SafeArea(
                // Padding keeps everything away from the edges of the dinwo
                child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                        // The name tag the TC13 and TC17 tests use to find this screen
                        key: const Key('details-screen'),
                        // Makes each box stretch the full width
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                            // Back button, in the top left
                            // Align + SizedBox stop the button stretching the full width
                            Align(
                                alignment: Alignment.centerLeft,
                                child: SizedBox(
                                    width: 120,
                                    child: Button3D(
                                        label: 'Back',
                                        // Navigator.pop closes this screen and goes back
                                        onPressed: () => Navigator.pop(context),
                                    ),
                                ),
                            ),
                            const SizedBox(height: 20),

                            // Expanded gives the boxes the rest of the screen's height
                            // The same boxes the side panel uses
                            Expanded(
                                child: ItemDetailBoxes(
                                    item: item, 
                                    links: links,
                                    tags: tags,
                                    onAddLink: _closeThen(context, onAddLink),
                                    onEdit: _closeThen(context, onEdit),
                                    onDelete: _closeThen(context, onDelete)
                                ),
                            ),
                        ],
                    ),
                ),
            ),
        );
    }
}