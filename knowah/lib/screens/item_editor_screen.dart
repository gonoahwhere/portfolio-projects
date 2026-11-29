// Flutter's ready-made building blocks
import 'package:material_ui/material_ui.dart';

// The Item being edited
import 'package:knowah/models/item.dart';

// Knowah colours
import 'package:knowah/themes/app_colours.dart';

// The 3D button and text
import 'package:knowah/widgets/button_3d.dart';
import 'package:knowah/widgets/text_3d.dart';

// A screen for editing one item's title and description
// It doesn't save anything itself, it passes the edited item back
// StatefulWidget because the text boxes change while the screen is open
class ItemEditorScreen extends StatefulWidget {
    // The item to edit
    final Item item;

    const ItemEditorScreen({
        super.key,
        required this.item,
    });

    @override
    State<ItemEditorScreen> createState() => _ItemEditorScreenState();
}

// This is the part that remembers what is typed in the boxes
class _ItemEditorScreenState extends State<ItemEditorScreen> {
    // A controller holds the text in a box, and lets us read or set it
    late final TextEditingController _titleController;
    late final TextEditingController _descriptionController;

    // initState runs once, when the screen is first created
    @override
    void initState() {
        super.initState();
        // Start each box with the item's current text already typed in
        _titleController = TextEditingController(text: widget.item.title);
        _descriptionController = TextEditingController(text: widget.item.description);
    }

    // dispose runs when the screen is closed, so the controllers can tidy up after themselves
    @override
    void dispose() {
        _titleController.dispose();
        _descriptionController.dispose();
        super.dispose();
    }

    // Makes the edited copy from what is typed, and passes it back to the previous screen
    void _save() {
        // copyWith keeps the id, project and created time, and runs the title rules
        final edited = widget.item.copyWith(
            title: _titleController.text,
            description: _descriptionController.text,
        );

        // Navigator.pop closes this screen, and passes the edited item back
        Navigator.pop(context, edited);
    }

    @override
    Widget build(BuildContext context) {
        return Scaffold(
            // The name tag the TC45 test uses to find this screen
            key: const Key('item-editor-screen'),
            body: Padding(
                padding: const EdgeInsets.all(16),
                // ListView scrolls if the window is too short
                child: ListView(
                    children: [
                        // The heading
                        const Text3D(
                            'EDIT ITEM',
                            colour: AppColours.textDim,
                            fontSize: 14,
                        ),

                        // The title box
                        TextField(
                            // The name tag the test uses to find this box
                            key: const Key('item-editor-title'),
                            controller: _titleController,
                            style: const TextStyle(color: AppColours.text),
                            decoration: InputDecoration(
                                labelText: 'Title',
                                // A rounded border
                                border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(4)
                                ),
                            ),
                        ),
                        const SizedBox(height: 16),

                        // The description box, taller than the title box
                        TextField(
                            key: const Key('item-editor-description'),
                            controller: _descriptionController,
                            style: const TextStyle(color: AppColours.text),
                            // At least 3 lines tall, growing up to 6 as more is typed
                            minLines: 3,
                            maxLines: 6,
                            decoration: InputDecoration(
                                labelText: 'Description',
                                border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(4),
                                ),
                            ),
                        ),
                        const SizedBox(height: 24),

                        // Save on the left, Cancel on the right
                        Row(
                            children: [
                                SizedBox(
                                    width: 140,
                                    child: Button3D(
                                        // The name tag the test uses to find this button
                                        key: const Key('item-editor-save'),
                                        label: 'Save',
                                        cyan: true,
                                        onPressed: _save,
                                    ),
                                ),

                                // A gap wider than the 3D edge, so the buttons don't touch
                                const SizedBox(width: 20),
                                SizedBox(
                                    width: 140,
                                    child: Button3D(
                                        label: 'Cancel',
                                        red: true,
                                        // pop with nothing means no changes were made
                                        onPressed: () => Navigator.pop(context),
                                    ),
                                ),
                            ],
                        ),
                    ],
                ),
            ),
        );
    }
}