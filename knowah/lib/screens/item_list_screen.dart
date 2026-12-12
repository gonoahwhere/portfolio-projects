// Flutter's ready-made building blocks
import 'package:material_ui/material_ui.dart';

// The Item and the Link made in another file
import 'package:knowah/models/item.dart';
import 'package:knowah/models/link.dart';

// Knowah colours
import 'package:knowah/themes/app_colours.dart';

// The main that wraps the screen (sidebar for PC)
import 'package:knowah/widgets/app_shell.dart';

// The 3D box, text and button
import 'package:knowah/widgets/panel_3d.dart';
import 'package:knowah/widgets/text_3d.dart';
import 'package:knowah/widgets/button_3d.dart';

// The boxes that describe one item, and the label helpers
import 'package:knowah/widgets/item_detail_boxes.dart';

// The screend, that shows one item on its own, and for editing an item
import 'package:knowah/screens/item_details_screen.dart';
import 'package:knowah/screens/item_editor_screen.dart';

// The database, so the screen can save a new item
import 'package:knowah/database/app_db.dart';

// The Tag, and the chip that shows one
import 'package:knowah/models/tag.dart';
import 'package:knowah/widgets/tag_chip.dart';

// The Item list shows every item in the project
// StatefulWidget because it changes while the app runs (which item is selected)
class ItemListScreen extends StatefulWidget {
    // The database to save new items into, empty means this screen can't add items
    final AppDB? database;

    // the project a new item belongs to
    final String? projectId;

    // The items to show. They are handed in, so the screen doesn't care where they came from
    final List<Item> items;

    // The links between those items, handed in the same way
    final List<Link> links;

    // The tags on each item, passed in like the links
    final Map<String, List<Tag>> itemTags;

    // links is optional, starts as an empty list, earlier tests still work
    const ItemListScreen({
        super.key,
        this.database,
        this.projectId,
        required this.items,
        this.links = const [],
        this.itemTags = const {},
    });

    @override
    State<ItemListScreen> createState() => _ItemListScreenState();
}

// This is the part that remembers which item is selected
class _ItemListScreenState extends State<ItemListScreen> {
    // The item the user tapped last (null means nothing is selected yet)
    Item? _selected;
    
    // The screen's own list of items, which new items get added t
    List<Item> _items = [];

    // The screen's own copy of each item's tags
    Map<String, List<Tag>> _itemTags = {};

    // The screen's own copy of the links, so deleting an item can 
    // remove its links from the screen
    List<Link> _links = [];

    // What the user has typed in the search box, empty until something is typed
    String _query = '';
    
    // initState runs once, when the screen is first created
    @override
    void initState() {
        super.initState();
        // List.of makes a copy, so the list that is passed is never changed
        _items = List.of(widget.items);
        // Copy the tags passed in, so the list that is passed is never changed
        _itemTags = {
            for (final entry in widget.itemTags.entries) 
                entry.key: List.of(entry.value)
        };
        // Copy the links passed in, so the list that is passed is never changed
        _links = List.of(widget.links);
    }

    // Opens the editor empty, then saves the new item and its tags that comes back
    Future<void> _newItem() async {
        // The answer is teh new item with its tags, null if Cancel was pressed
        final ItemEditResult? created = await Navigator.push<ItemEditResult>(
            context,
            MaterialPageRoute(
                // No item given, so the editor starts empty, and knows which project the item joins
                builder: (context) => ItemEditorScreen(
                    projectId: widget.projectId,
                    database: widget.database,
                ),
            ),
        );

        // null means Cancel was pressed, so there is nothing to save
        if (created == null) return;
        
        // A local copy, so Dart knows it isn't null below
        final database = widget.database;
        if (database == null) return;

        // Save the new item, then its tags
        await database.saveItem(created.item);
        await database.setTagsForItem(created.item.id, created.tags.map((t) => t.id).toList());

        // 'mounted' is false if the screen went away while waiting
        if (!mounted) return;

        // setState adds the item and its tags to the screen's copies and redraws the screen
        setState(() {
            _items.add(created.item);
            _itemTags[created.item.id] = created.tags;
        });
    }

    // Asks 'are you sure?' and deletes the item only if the user confirms
    Future<void> _deleteItem(Item item) async {
        // showDialog gives back true (Delete), false (Cancel) or null (dismissed)
        final bool? confirmed = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
                // Make the AlertDialog itself invisible so only our own 3D panel shows
                backgroundColor: Colors.transparent,
                elevation: 0,
                surfaceTintColor: Colors.transparent,
                // No built in padding, our panel does its own
                contentPadding: EdgeInsets.zero,
                content: SizedBox(
                    // A fixed width, the same as the New Project/Item pop ups
                    width: 380,
                    child: Padding(
                        // Room on the right and bottom for the 3D edge
                        padding: const EdgeInsets.only(right: 5, bottom: 5),
                        child: Panel3D(
                            // More space inside than a list row has
                            padding: const EdgeInsets.all(24),
                            child: Column(
                                // Only as tall as its contents
                                mainAxisSize: MainAxisSize.min,
                                // Stretches the buttons to the full width
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                    // The heading, centred
                                    const Center(
                                        child: Text3D(
                                            'DELETE ITEM',
                                            colour: AppColours.textDim,
                                            fontSize: 14,
                                        ),
                                    ),
                                    const SizedBox(height: 16),

                                    // The question names the item, so the user knows what they are deleting
                                    Center(
                                        child: Text3D('Delete "${item.title}"?'),
                                    ),
                                    const SizedBox(height: 24),

                                    // The two buttons, side by side
                                    Row(
                                        children: [
                                            // Expanded gives each button an equal share of width
                                            Expanded(
                                                // Delete closes the pop up and passes back true
                                                child: Button3D(
                                                    label: 'Delete',
                                                    red: true,
                                                    onPressed: () => Navigator.pop(context, true),
                                                ),
                                            ),

                                            // A gap wider than the 3D edge, so the buttons don't touch
                                            const SizedBox(width: 20),
                                            Expanded(
                                                // Cancel closes the pop up and passes back false
                                                child: Button3D(
                                                    label: 'Cancel',
                                                    onPressed: () => Navigator.pop(context, false),
                                                ),
                                            ),
                                        ],
                                    ),
                                ],
                            ),
                        ),
                    ),
                ),
            ),
        );

        // Anything other than a clear yes means the item stays
        if (confirmed != true) return;

        // A local copy, so Dart knows it isn't null below
        final database = widget.database;
        if (database == null) return;

        // Remove the item from the database, and wait until it has finished
        await database.deleteItem(item.id);

        // 'mounted' is false if the screen went away while waiting
        if (!mounted) return;

        // setState removes the item and its links, clears the selection and redraws
        setState(() {
            _items.removeWhere((i) => i.id == item.id);
            _links.removeWhere((l) => l.from.id == item.id || l.to.id == item.id);
            _selected = null;
        });
    }

    // Asks which kind of link, and which item to link to, in a pop up
    Future<void> _addLink(Item item) async {
        // A local copy, so Dart knows it isn't null below
        final database = widget.database;
        if (database == null) return;

        // The other items in the project, an item can't link to itself, so this one is left out
        final others = _items.where((i) => i.id != item.id).toList();

        // The choices made so far, which live out here so they are remembered when the pop up redraws
        LinkType type = LinkType.introducedIn;
        Item? target;

        // The error message shown above the buttons, null means no message
        String? errorText;

        // showDialog opens the pop up, and 'await' waits until it is closed
        // The answer is the Link that was saved, null if Cancel was pressed
        final Link? created = await showDialog<Link>(
            context: context,
            // StatefulBuilder gives the pop up its own setState, so it can redraw as choices are made
            builder: (context) => StatefulBuilder(
                builder: (context, setDialogState) {
                    // The chosen Link type is cyan, and the others are amber
                    Color chipColour(LinkType t) => t == type ? AppColours.cyan : AppColours.lightAmber;

                    return AlertDialog(
                        // Make the AlertDialog itself invisible so only our own 3D panel shows
                        backgroundColor: Colors.transparent,
                        elevation: 0,
                        surfaceTintColor: Colors.transparent,
                        // No built in pading, our panel does its own
                        contentPadding: EdgeInsets.zero,
                        content: SizedBox(
                            // A fixed width, the same as the other pop ups
                            width: 460,
                            child: Padding(
                                // Room on the right and bottom for the 3D edge
                                padding: const EdgeInsets.only(right: 5, bottom: 5),
                                // Panel3D gives the pop up the dark fill, border and 3D edge
                                child: Panel3D(
                                    // More space inside than a list row has
                                    padding: const EdgeInsets.all(24),
                                    child: Column(
                                        // Only as tall its contents
                                        mainAxisSize: MainAxisSize.min,
                                        // Stretches the list and buttons to the full width
                                        crossAxisAlignment: CrossAxisAlignment.stretch,
                                        children: [
                                            // The heading names the item that the link starts from
                                            Center(
                                                child: Text3D(
                                                    'Add link from ${item.title}',
                                                    colour: AppColours.textDim,
                                                    fontSize: 14,
                                                ),
                                            ),
                                            const SizedBox(height: 16),

                                            // The five link types, as chips to tap
                                            const Text3D(
                                                'LINK TYPE',
                                                colour: AppColours.textDim,
                                                fontSize: 12
                                            ),
                                            const SizedBox(height: 8),

                                            Wrap(
                                                spacing: 8,
                                                runSpacing: 8,
                                                children: [
                                                    for (final linkType in LinkType.values)
                                                        GestureDetector(
                                                            // The name tag the tests use to find this chip
                                                            key: Key('item-link-type-${linkType.name}'),
                                                            onTap: () => setDialogState(() {
                                                                type = linkType;
                                                                errorText = null;
                                                            }),
                                                            child: Container(
                                                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                                                decoration: BoxDecoration(
                                                                    // A faint tint and a half strength border, like the tag chips
                                                                    color: chipColour(linkType).withValues(alpha: 0.12),
                                                                    borderRadius: BorderRadius.circular(4),
                                                                    border: Border.all(color: chipColour(linkType).withValues(alpha: 0.5)),
                                                                ),
                                                                child: Text3D(
                                                                    linkLabel(linkType),
                                                                    colour: chipColour(linkType),
                                                                    fontSize: 12,
                                                                    depth: 1,
                                                                ),
                                                            ),
                                                        ),
                                                ],
                                            ),
                                            const SizedBox(height: 16),

                                            // The items to link to
                                            const Text3D(
                                                'LINK TO',
                                                colour: AppColours.textDim,
                                                fontSize: 12
                                            ),
                                            const SizedBox(height: 8),

                                            if (others.isEmpty)
                                                // Nothing to link to yet
                                                const Center(child: Text3D('No other items to link to'))
                                            else 
                                                // The list scrolls if there are many items
                                                // ConstrainedBox stops it growing taller than 200 pixels
                                                ConstrainedBox(
                                                    constraints: const BoxConstraints(maxHeight: 200),
                                                    child: SingleChildScrollView(
                                                        // Room on the right and bottom, so the 3D edges aren't cut off
                                                        padding: const EdgeInsets.only(right: 5, bottom: 5),
                                                        child: Column(
                                                            crossAxisAlignment: CrossAxisAlignment.stretch,
                                                            children: [
                                                                for (final other in others)
                                                                    Padding(
                                                                        // Space below, wider than the 3D edge
                                                                        padding: const EdgeInsets.only(bottom: 14),
                                                                        child: Panel3D(
                                                                            // The name tag the tests use to find this row
                                                                            key: Key('item-link-target-${other.id}'),
                                                                            // The chosen item is cyan
                                                                            filled: target?.id == other.id,
                                                                            onTap: () => setDialogState(() {
                                                                                target = other;
                                                                                errorText = null;
                                                                            }),
                                                                            child: Text3D(other.title),
                                                                        ),
                                                                    ),
                                                            ],
                                                        ),
                                                    ),
                                                ),
                                                // The error message, in red, when when no item was chosen
                                                if (errorText != null) ...[
                                                    const SizedBox(height: 8),
                                                    Center(
                                                        child: Text3D(
                                                            errorText!,
                                                            colour: AppColours.red,
                                                            fontSize: 12
                                                        ),
                                                    ),
                                                ],
                                            const SizedBox(height: 16),

                                            // The two buttons, side by side
                                            Row(
                                                children: [
                                                    // Expanded gives each button an equal share of the width
                                                    Expanded(
                                                        // Add Link passes back the type and item chosen
                                                        child: Button3D(
                                                            label: 'Add Link',
                                                            cyan: true,
                                                            onPressed: () async {
                                                                // A local copy, so Dart knows it isn't null below
                                                                final chosen = target;
                                                                if (chosen == null) {
                                                                    // Nothing was chosen, say what to do and keep the pop up open
                                                                    setDialogState(() => errorText = 'Choose an item to link to');
                                                                    return;
                                                                }

                                                                // try: attempt to make and save the link, which runs the link rules
                                                                try {
                                                                    final link = Link(type: type, from: item, to: chosen);
                                                                    await database.saveLink(link);

                                                                    // 'context.mounted' is false if the pop up closed while waiting
                                                                    if (!context.mounted) return;

                                                                    // Saved, close the pop up and pass the link back
                                                                    Navigator.pop(context, link);
                                                                } on ArgumentError catch (error) {
                                                                    // catch: a rule was broken, so show its message and keep the pop up open
                                                                    if (!context.mounted) return;
                                                                    setDialogState(() => errorText = error.message.toString());
                                                                }
                                                            },
                                                        ),
                                                    ),

                                                    // A gap wider than the 3D edge, so the buttons don't touch
                                                    const SizedBox(width: 20),
                                                    Expanded(
                                                        // Cancel closes the pop up and passes back nothing
                                                        child: Button3D(
                                                            label: 'Cancel',
                                                            onPressed: () => Navigator.pop(context),
                                                        ),
                                                    ),
                                                ],
                                            ),
                                        ],
                                    ),
                                ),
                            ),
                        ),
                    );
                },
            ),
        );

        // null means Cancel was pressed, so there is nothing to add
        if (created == null) return;

        // 'mounted' is false if the screen went away while waiting
        if (!mounted) return;

        // The pop up aready saved the link, setState only adds it to the screen's own copy
        setState(() => _links.add(created));
    }

    // Opens the editor, then saves the edited item and its tags that comes back
    Future<void> _editItem(Item item) async {
        // The answer is teh edited item with its tags, null if Cancel was pressed
        final ItemEditResult? edited = await Navigator.push<ItemEditResult>(
            context,
            MaterialPageRoute(
                builder: (context) => ItemEditorScreen(
                    item: item,
                    database: widget.database,
                    // The tags the item has now, switched on when the editor opens
                    selectedTags: _itemTags[item.id] ?? const [],
                ),
            ),
        );

        // null means Cancel was pressed, so there is nothing to save
        if (edited == null) return;

        // A local copy, so Dart knows it isn't null below
        final database = widget.database;
        if (database == null) return;

        // The edited item has the same ID, so this replaces the stored one
        await database.saveItem(edited.item);
        await database.setTagsForItem(edited.item.id, edited.tags.map((t) => t.id).toList());

        // 'mounted' is false if the screen went away while waiting
        if (!mounted) return;

        // Swap the edited item and its tags in, and select it
        setState(() {
            final index = _items.indexWhere((i) => i.id == item.id);
            if (index != -1) _items[index] = edited.item;
            _itemTags[edited.item.id] = edited.tags;
            _selected = edited.item;
        });
    }

    @override
    Widget build(BuildContext context) {
        // Scaffold is a blank page
        return Scaffold(
            // AppShell adds the sidebar on a wide window
            body: AppShell(
                // The Items entry lights up cyan
                active: 'Items',
                // Padding keeps the content away from the edges
                child: Padding(
                    padding: const EdgeInsets.all(16),
                    // LayoutBuilder tells us how much width the content has
                    child: LayoutBuilder(
                        builder: (context, constraints) {
                            // Wider than 700 pixels counts as a PC layout
                            final isWide = constraints.maxWidth > 700;

                            if (isWide) {
                                // PC: the list on the left, the details panel on the right
                                return Row(
                                    // Lines up the tops of both sides
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                        // flex: 2 means the list gets twice the share of the details panel
                                        // true tells the list the details panel is showing
                                        Expanded(flex: 2, child: _list(true)),
                                        // A thin line splitting the list from the details
                                        const SizedBox(width: 24),
                                        Container(
                                            width: 1,
                                            height: double.infinity,
                                            color: AppColours.border,
                                        ),
                                        const SizedBox(width: 24),
                                        Expanded(flex: 1, child: _details()),
                                    ],
                                );
                            }

                            // Mobile: only the list
                            // false tells the list there is no details panel
                            return _list(false);
                        },
                    ),
                ),
            ),
        );
    }

    // The back button and the list of items
    Widget _list(bool isWide) {
        // The typed text, trimmed and in lowercase, so capitals don't matter
        final search = _query.trim().toLowerCase();

        // Keep only the items whose title contains the typed text
        // Emptty search matches every item
        final visibleItems = _items
            .where((i) => i.title.toLowerCase().contains(search))
            .toList();

        // ListView is a scrolling list
        return ListView(
            // Room for the 3D edges on the right and bottom
            // A ListView cuts off anything drawn outside itself
            // so without this, the edges would be sliced off
            padding: const EdgeInsets.only(right: 5, bottom: 5),
            children: [
                // New Item on the left, Back on the right
                // Row puts them side by side, and the Spacer in the middle pushes them apart
                Row(
                    children: [
                        // The New Item button only shows when the screen can save
                        if (widget.database != null && widget.projectId != null)
                            SizedBox(
                                width: 160,
                                child: Button3D(
                                    label: '+ New Item',
                                    cyan: true,
                                    onPressed: _newItem,
                                ),
                            ),
                        // Spacer takes up all the free space between the two buttons
                        const Spacer(),
                        SizedBox(
                            width: 120,
                            child: Button3D(
                                label: 'Back',
                                // Navigator.pop closes this screen and goes back
                                onPressed: () => Navigator.pop(context),
                            ),
                        ),
                    ],
                ),
                // Space between the button and the first row
                const SizedBox(height: 20),

                // The search box, above the list
                TextField(
                    // The colour of the text being typed
                    style: const TextStyle(color: AppColours.text),
                    decoration: InputDecoration(
                        hintText: 'Search items',
                        hintStyle: const TextStyle(color: AppColours.textFaint),
                        // A rounded border
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(4),
                        ),
                    ),
                    // Every keystroke saves the text and redraws the list
                    onChanged: (value) => setState(() => _query = value),
                ),
                const SizedBox(height: 14),

                // A message when the search matches nothing
                if (search.isNotEmpty && visibleItems.isEmpty)
                    const Center(child: Text3D('No items found')),

                // Make one row for every matching item
                for (final item in visibleItems) _itemRow(item, isWide),
            ],
        );
    }

    // One row in the list
    Widget _itemRow(Item item, bool isWide) {
        // The tags on this item, empty list if it has none
        final tags = _itemTags[item.id] ?? const <Tag>[];
        return Padding(
            // Space between one row and the next
            // Bigger than 8 so the 3D edges don't touch the next row
            padding: const EdgeInsets.only(bottom: 14),
            child: Panel3D(
                // The selected row stays cyan
                filled: _selected == item,
                // Panel3D also lights up cyan while held, because onTap is given
                onTap: () {
                    if (isWide) {
                        // The details panel is showing, so just fill it
                        // setState tells Flutter to redraw with the new selected item
                        setState(() => _selected = item);
                    } else {
                        // No room for the panel, so open the details on their own screen
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => ItemDetailsScreen(
                                    item: item, 
                                    links: _links,
                                    // The tags on this item, an empty list if it has none
                                    tags: _itemTags[item.id] ?? const [],
                                    // The same actions as the wide layout, only shown if the screen can save
                                    onEdit: widget.database != null ? () => _editItem(item) : null,
                                    onDelete: widget.database != null ? () => _deleteItem(item) : null,
                                    onAddLink: widget.database != null ? () => _addLink(item) : null,
                                ),
                            ),
                        );
                    }
                },
                // Column stacks the title row above the tag chips
                child: Column(
                    // Lines everything up on the left
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                        // Row puts the title on the left and the status on the right
                        Row(
                            children: [
                                // Expanded makes the title take all the free space
                                // which pushes the status over to the right edge
                                Expanded(
                                    child: Text3D(
                                        item.title,
                                        colour: AppColours.text,
                                    )
                                ),

                                // The status, in a quieter grey-blue colour
                                Text3D(
                                    statusLabel(item.status),
                                    colour: AppColours.textDim
                                ),
                            ],
                        ),

                        // The tag chips under the title, only if the item has any
                        if (tags.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [for (final tag in tags) TagChip(tag: tag)],
                            ),
                        ],
                    ],
                ),
            ),
        );
    }

    // The details panel on the right (PC only)
    Widget _details() {
        return Padding(
            // The name tag the TC08 test uses to find this panel
            key: const Key('details-panel'),
            // Room for the 3D edge on the right and bottom
            padding: const EdgeInsets.only(right: 5, bottom: 5),
            // No Column around it, so the boxes get the panel's full height
            // The Delete button only appears when an item is selected and the screen can save
            child: ItemDetailBoxes(
                item: _selected,
                links: _links,
                tags: _selected == null 
                    ? const [] 
                    : (_itemTags[_selected!.id] ?? const []),
                onAddLink: (_selected != null && widget.database != null)
                    ? () => _addLink(_selected!)
                    : null,
                onEdit: (_selected != null && widget.database != null)
                    ? () => _editItem(_selected!)
                    : null,
                onDelete: (_selected != null && widget.database != null)
                    ? () => _deleteItem(_selected!)
                    : null,
            ),
        );
    }
}