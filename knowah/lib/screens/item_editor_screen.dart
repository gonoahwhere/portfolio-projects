// Flutter's ready-made building blocks
import 'package:material_ui/material_ui.dart';

// The Item being edited
import 'package:knowah/models/item.dart';

// Knowah colours
import 'package:knowah/themes/app_colours.dart';

// The 3D button and text
import 'package:knowah/widgets/button_3d.dart';
import 'package:knowah/widgets/text_3d.dart';

// The statusLabel helper, which turns ItemStatus.actve into the text 'Active'
import 'package:knowah/widgets/item_detail_boxes.dart';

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
    
    // The status chosen in the dropdown
    late ItemStatus _status;

    // initState runs once, when the screen is first created
    @override
    void initState() {
        super.initState();
        // Start each box with the item's current text already typed in
        _titleController = TextEditingController(text: widget.item.title);
        _descriptionController = TextEditingController(text: widget.item.description);
        // Status with the item's current status selected
        _status = widget.item.status;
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
            status: _status,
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
                        const SizedBox(height: 16),

                        DropdownButtonFormField<ItemStatus>(
                            // The name tag the TC46 test uses to find this dropdown
                            key: const Key('item-editor-status'),
                            // Which choice is selected when the screen opens
                            initialValue: _status,
                            // The colours of the open menu and its text
                            dropdownColor: AppColours.panel2,
                            style: const TextStyle(color: AppColours.text),
                            decoration: InputDecoration(
                                labelText: 'Status',
                                border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(4)
                                ),
                            ),
                            // One choice for every status, draft, active, done and cut
                            items: [
                                for (final status in ItemStatus.values)
                                    DropdownMenuItem(
                                        value: status,
                                        child: Text(statusLabel(status)),
                                    ),
                            ],
                            // Runs when the user picks a choice, remember it and redraw
                            onChanged: (value) {
                                if (value != null) setState(() => _status = value);
                            },
                        ),
                        const SizedBox(height: 24),

                        // Save on the left, Cancel on the right, both centered
                        Center(
                            child: Row(
                                mainAxisSize: MainAxisSize.min,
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
                                    const SizedBox(width: 400),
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
                        ),
                    ],
                ),
            ),
        );
    }
}