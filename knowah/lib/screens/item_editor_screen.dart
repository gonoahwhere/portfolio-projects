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

// The database, the Tag and the chip that shows one
import 'package:knowah/database/app_db.dart';
import 'package:knowah/models/tag.dart';
import 'package:knowah/widgets/tag_chip.dart';

// The colours a tag can have, for the swatches
import 'package:knowah/themes/tag_colour.dart';

// What the edit passes back when Save is pressed
// The item and the tags chosen for it
class ItemEditResult {
    final Item item;
    final List<Tag> tags;

    const ItemEditResult({
        required this.item,
        required this.tags,
    });
}

// A screen for editing one item's title and description
// It doesn't save anything itself, it passes the edited item back
// StatefulWidget because the text boxes change while the screen is open
class ItemEditorScreen extends StatefulWidget {
    // The database, only used to load the project's tags
    final AppDB? database;

    // The item to edit, empty means it is a new item
    final Item? item;

    // The project a new item belongs to, only needed when creating
    final String? projectId;

    // The tags the item already has, empty for new items
    final List<Tag> selectedTags;

    const ItemEditorScreen({
        super.key,
        this.database,
        this.item,
        this.projectId,
        this.selectedTags = const [],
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

    // The message shown under the title box, null means no message
    String? _titleError;

    // The tags the project has, and the IDs of the ones switched on
    late List<Tag> _availableTags;
    late Set<String> _selectedTagIds;
    
    // The new tag's name box, the colour picked for it, and the message under the box
    late final TextEditingController _newTagController;
    TagColour _newTagColour = TagColour.violet;
    String? _newTagError;

    // initState runs once, when the screen is first created
    @override
    void initState() {
        super.initState();
        // Start each box with the item's current text, or empty for a new item
        _titleController = TextEditingController(text: widget.item?.title ?? '');
        _descriptionController = TextEditingController(text: widget.item?.description ?? '');
        // A new item starts as a Draft
        _status = widget.item?.status ?? ItemStatus.draft;
        // Start with the item's current tags switched on
        _selectedTagIds = widget.selectedTags.map((t) => t.id).toSet();
        // Once the project's tags have loaded, show at least the tags the item already has
        _availableTags = List.of(widget.selectedTags);
        _newTagController = TextEditingController();
        _loadTags();
    }

    // dispose runs when the screen is closed, so the controllers can tidy up after themselves
    @override
    void dispose() {
        _titleController.dispose();
        _descriptionController.dispose();
        super.dispose();
    }

    // Asks the database for the project's tags, then redraws the screen with them
    Future<void> _loadTags() async {
        final database = widget.database;
        // An existing item knows its project, a new one was given it
        final projectId = widget.item?.projectId ?? widget.projectId;
        if (database == null || projectId == null) return;

        final tags = await database.getTagsForProject(projectId);

        // 'mounted' is false if the screen went away while waiting
        if (!mounted) return;

        setState(() => _availableTags = tags);
    }

    // Creates a new tag in the project, and switches it on for this item
    Future<void> _addTag() async {
        final database = widget.database;
        // An existing item knows its project, a new one was given it
        final projectId = widget.item?.projectId ?? widget.projectId;
        if (database == null || projectId == null) return;

        // try: attempt to make and save the tag, which runs the name rules and the duplicate rules
        try {
            // trim() removes spaces from the ends, so ' combat ' counts as 'combat'
            final tag = Tag(
                name: _newTagController.text.trim(),
                colour: _newTagColour,
                projectId: projectId,
            );
            await database.saveTag(tag);

            // 'mounted' is false if the screen went away why were waiting
            if (!mounted) return;

            // Add the tag to the chips, switch it on for this item, and clear the box
            setState(() {
                _availableTags = [..._availableTags, tag];
                _selectedTagIds.add(tag.id);
                _newTagController.clear();
                _newTagError = null;
            });
        } on ArgumentError catch (error) {
            // catch: a rule was broken, so show its message under the box
            if (!mounted) return;
            setState(() => _newTagError = error.message.toString());
        }
    }

    // Makes the item from what is typed, and passes it back to the previous screen
    void _save() {
        // A local copy, so dart knows whether it is empty below
        // copyWith keeps the id, project and created time, and runs the title rules
        final existing = widget.item;

        // try: attempt to make an item, which runs the title rules
        try {
            // Editing: copyWith keeps the id, project and created time
            // New: Item(...) makes a fresh item in the given project
            // Both run the same title rules
            final Item result = existing == null
                ? Item(
                    title: _titleController.text,
                    description: _descriptionController.text,
                    status: _status,
                    projectId: widget.projectId,
                )
                : existing.copyWith(
                    title: _titleController.text,
                    description: _descriptionController.text,
                    status: _status,
                );

            // The tags that are switched on, as Tag objects
            final chosen = _availableTags.where((t) => _selectedTagIds.contains(t.id)).toList();

            // No error, Navigator.pop closes this screen, and passes the item and its tags back
            Navigator.pop(context, ItemEditResult(item: result, tags: chosen));
        } on ArgumentError catch (error) {
            // catch: the title broke a role, so show its message and keep the editor open
            setState(() => _titleError = error.message.toString());
        }
    }

    @override
    Widget build(BuildContext context) {
        return Scaffold(
            // The name tag the TC45 test uses to find this screen
            key: const Key('item-editor-screen'),
            // SafeArea keeps everything clear of the top bar on mobile
            body: SafeArea(
                child: Padding(
                    padding: const EdgeInsets.all(16),
                    // Column stacks the scrolling area above the buttons
                    child: Column(
                        children: [
                            // Expanded makes the scrolling area take all the space above the buttons
                            Expanded(
                                // ListView scrolls if the window is too short
                                child: ListView(
                                    children: [
                                        // The heading says which job this is
                                        Text3D(
                                            widget.item == null ? 'NEW ITEM' : 'EDIT ITEM',
                                            colour: AppColours.textDim,
                                            fontSize: 14,
                                        ),
                                        const SizedBox(height: 16),

                                        // The title box
                                        TextField(
                                            key: const Key('item-editor-title'),
                                            controller: _titleController,
                                            style: const TextStyle(color: AppColours.text),
                                            decoration: InputDecoration(
                                                labelText: 'Title',
                                                // errorText shows the message under the box, nothing if it is null
                                                errorText: _titleError,
                                                border: OutlineInputBorder(
                                                    borderRadius: BorderRadius.circular(4)
                                                ),
                                            ),
                                            // Typing again clears the message
                                            onChanged: (_) {
                                                if (_titleError != null) setState(() => _titleError = null);
                                            },
                                        ),
                                        const SizedBox(height: 16),

                                        // The description box, taller than the title box
                                        TextField(
                                            key: const Key('item-editor-description'),
                                            controller: _descriptionController,
                                            style: const TextStyle(color: AppColours.text),
                                            minLines: 3,
                                            maxLines: 6,
                                            decoration: InputDecoration(
                                                labelText: 'Description',
                                                border: OutlineInputBorder(
                                                    borderRadius: BorderRadius.circular(4)
                                                ),
                                            ),
                                        ),
                                        const SizedBox(height: 16),

                                        // The status dropdown
                                        DropdownButtonFormField<ItemStatus>(
                                            key: const Key('item-editor-status'),
                                            initialValue: _status,
                                            dropdownColor: AppColours.panel2,
                                            style: const TextStyle(color: AppColours.text),
                                            decoration: InputDecoration(
                                                labelText: 'Status',
                                                border: OutlineInputBorder(
                                                    borderRadius: BorderRadius.circular(4)
                                                ),
                                            ),
                                            items: [
                                                for (final status in ItemStatus.values)
                                                    DropdownMenuItem(value: status, child: Text(statusLabel(status))),
                                            ],
                                            onChanged: (value) {
                                                if (value != null) setState(() => _status = value);
                                            },
                                        ),
                                        const SizedBox(height: 24),

                                        // The tags section, shown whenever the editor can reach the database
                                        if (widget.database != null) ...[
                                            const Text3D(
                                                'ITEM TAGS',
                                                colour: AppColours.textDim,
                                                fontSize: 14,
                                            ),
                                            const SizedBox(height: 8),

                                            // The project's tags, as chips to tap on and off
                                            if (_availableTags.isNotEmpty) ...[
                                                Wrap(
                                                    spacing: 8,
                                                    runSpacing: 8,
                                                    children: [
                                                        for (final tag in _availableTags)
                                                            GestureDetector(
                                                                // The name tag the TC60 test uses to find this chip
                                                                key: Key('item-editor-tag-${tag.id}'),
                                                                // remove gives back true if the tag was on
                                                                // and false if it wasn't there, in which case, add it
                                                                onTap: () => setState(() {
                                                                    if (!_selectedTagIds.remove(tag.id)) {
                                                                        _selectedTagIds.add(tag.id);
                                                                    }
                                                                }),
                                                                child: TagChip(
                                                                    tag: tag,
                                                                    selected: _selectedTagIds.contains(tag.id)
                                                                ),
                                                            ),
                                                    ],
                                                ),
                                                const SizedBox(height: 16),
                                            ],

                                            // The new tag box: a name, colour and an Add button
                                            const Text3D(
                                                'NEW TAG',
                                                colour: AppColours.textDim,
                                                fontSize: 12,
                                            ),
                                            const SizedBox(height: 8),
                                            TextField(
                                                // The name tag the TC61 test uses to find this box
                                                key: const Key('tag-new-tag-name'),
                                                controller: _newTagController,
                                                style: const TextStyle(color: AppColours.text),
                                                decoration: InputDecoration(
                                                    hintText: 'Tag name',
                                                    errorText: _newTagError,
                                                    border: OutlineInputBorder(
                                                        borderRadius: BorderRadius.circular(4)
                                                    ),
                                                ),
                                                // Typing again clears the message
                                                onChanged: (_) {
                                                    if (_newTagError != null) setState(() => _newTagError = null);
                                                },
                                            ),
                                            const SizedBox(height: 12),

                                            // The colour swatches: rounded squares, one for every tag colour
                                            Wrap(
                                                spacing: 10,
                                                runSpacing: 10,
                                                children: [
                                                    for (final tagColour in TagColour.values)
                                                        GestureDetector(
                                                            key: Key('tag-swatch-${tagColour.name}'),
                                                            onTap: () => setState(() => _newTagColour = tagColour),
                                                            child: Container(
                                                                width: 28,
                                                                height: 28,
                                                                decoration: BoxDecoration(
                                                                    color: tagColour.colour,
                                                                    // Slightly rounded corners, the same as the buttons and chips
                                                                    borderRadius: BorderRadius.circular(4),
                                                                    // The picked swatch gets a white ring, in the same shape
                                                                    border: Border.all(
                                                                        color: tagColour == _newTagColour ? AppColours.white : Colors.transparent,
                                                                        width: 2,
                                                                    ),
                                                                ),
                                                            ),
                                                        ),
                                                ],
                                            ),
                                            const SizedBox(height: 12),

                                            // Add creates the tag in the project
                                            SizedBox(
                                                width: 140,
                                                child: Button3D(
                                                    key: const Key('tag-new-tag-add'),
                                                    label: 'Add Tag',
                                                    onPressed: _addTag,
                                                ),
                                            ),
                                            const SizedBox(height: 24),
                                        ],
                                    ],
                                ),
                            ),
                            const SizedBox(height: 16),

                            // Save on the left, Cancel on the right, always visible below the scrolling area
                            Row(
                                children: [
                                    SizedBox(
                                        width: 140,
                                        child: Button3D(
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
                                            // pop with nothing means no changes were made
                                            onPressed: () => Navigator.pop(context),
                                        ),
                                    ),
                                ],
                            )
                        ]
                    )
                )
            ),
        );
    }
}