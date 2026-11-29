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

    // links is optional, starts as an empty list, earlier tests still work
    const ItemListScreen({
        super.key,
        this.database,
        this.projectId,
        required this.items,
        this.links = const []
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

    // What the user has typed in the search box, empty until something is typed
    String _query = '';
    
    // initState runs once, when the screen is first created
    @override
    void initState() {
        super.initState();
        // List.of makes a copy, so the list we were passed is never changed
        _items = List.of(widget.items);
    }

    // Asks for an item title in a pop up, saves the item, then adds it to the list
    Future<void> _newItem() async {
        // Holds whatever the user types, empty until something is typed
        String enteredTitle = '';

        // The message shown under the text box (null means no message)
        // It lives out here so it is remembered when the pop up redraws
        String? errorText;

        // showDialog opens the pop up and 'await' waits until it is closed
        // the answer is whatever the pop up was closed with, null if Cancel was pressed
        final String? title = await showDialog<String>(
            context: context,
            // StatefulBuilder gives the pop up its own setState, so it can redraw it
            builder: (context) => StatefulBuilder(
                builder: (context, setDialogState) => AlertDialog(
                    // Make the AlertDialog itself invisible so only our own 3D panel shows
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                    surfaceTintColor: Colors.transparent,
                    // No built in padding, our panel does its own
                    contentPadding: EdgeInsets.zero,
                    content: SizedBox(
                        // A fixed width, so the pop up doesn't stretch or squash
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
                                    // Stretches the text box and buttons to the full width
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [
                                        // The heading, centred
                                        const Center(
                                            child: Text3D(
                                                'NEW ITEM',
                                                colour: AppColours.textDim,
                                                fontSize: 14,
                                            ),
                                        ),
                                        const SizedBox(height: 16),

                                        // The text box where the name is typed
                                        TextField(
                                            // The cursor starts inside the box
                                            autofocus: true,
                                            // The colour of the text being typed
                                            style: const TextStyle(color: AppColours.text),
                                            decoration: InputDecoration(
                                                hintText: 'Item name',
                                                hintStyle: const TextStyle(color: AppColours.textFaint),
                                                // errorText shows the message under the box, nothing if it is null
                                                errorText: errorText,
                                                // The box border, slightly rounded, like the buttons
                                                enabledBorder: OutlineInputBorder(
                                                    borderRadius: BorderRadius.circular(4),
                                                    borderSide: BorderSide(
                                                        color: AppColours.textDim.withValues(alpha: 0.5),
                                                    ),
                                                ),

                                                // Cyan while the cursor is inside the box
                                                focusedBorder: OutlineInputBorder(
                                                    borderRadius: BorderRadius.circular(4),
                                                    borderSide: const BorderSide(color: AppColours.cyan),
                                                ),

                                                // Red when there is an error message
                                                errorBorder: OutlineInputBorder(
                                                    borderRadius: BorderRadius.circular(4),
                                                    borderSide: const BorderSide(color: AppColours.red),
                                                ),
                                                focusedErrorBorder: OutlineInputBorder(
                                                    borderRadius: BorderRadius.circular(4),
                                                    borderSide: const BorderSide(color: AppColours.red),
                                                ),
                                            ),
                                            // onChanged runs every time the user types, keeping the latest text
                                            onChanged: (value) => enteredTitle = value,
                                        ),
                                        const SizedBox(height: 24),

                                        // The two buttons, side by size
                                        Row(
                                            children: [
                                                // Expanded gives each button an equal share of the width
                                                Expanded(
                                                    // Create checks the name, then closes the pop up and passes it back
                                                    child: Button3D(
                                                        label: 'Create',
                                                        cyan: true,
                                                        onPressed: () {
                                                            // try: attempt to make the Item, which runs the name rules
                                                            try {
                                                                Item(title: enteredTitle);
                                                                // No error, so the name is fine, close the pop up
                                                                Navigator.pop(context, enteredTitle);
                                                            } on ArgumentError catch (error) {
                                                                // catch: the name broke a rule, so show its message
                                                                // and keep the pop up open
                                                                setDialogState(() => errorText = error.message.toString());
                                                            }
                                                        },
                                                    ),
                                                ),

                                                // A gap wider than the 3D edge, so the buttons don't touch
                                                const SizedBox(width: 20),
                                                Expanded(
                                                    // Cancel closes the pop up and passes back nothing (null)
                                                    child: Button3D(
                                                        label: 'Cancel',
                                                        red: true,
                                                        onPressed: () => Navigator.pop(context),
                                                    ),
                                                ),
                                            ],
                                        ),
                                    ],
                                ),
                            ),
                        ),
                    )
                ),
            ),
        );

        // null means Cancel was pressed, so there is nothing to save
        if (title == null) return;

        // A local copy, so Dart knows it isn't null below
        final database = widget.database;
        if (database == null) return;

        // Make the item, check the title and save it in this project
        final item = Item(title: title, projectId: widget.projectId);
        await database.saveItem(item);

        // 'mounted' is false is the screen went away while we were waiting
        if (!mounted) return;

        // setState adds the item to the list and redraws the screen
        setState(() => _items.add(item));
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

        // 'mounted' is false if the screen went away while we were waiting
        if (!mounted) return;

        // setState removes the item from the list, clears the selection and redraws
        setState(() {
            _items.removeWhere((i) => i.id == item.id);
            _selected = null;
        });
    }

    // Opens the editor, then saves whatever comes back
    Future<void> _editItem(Item item) async {
        // Navigator.push opens the edit, and 'await' waits until it closes
        // The answer is the edited Item, null if Cancel was pressed
        final Item? edited = await Navigator.push<Item>(
            context,
            MaterialPageRoute(builder: (context) => ItemEditorScreen(item: item)),
        );

        // Null means Cancel was pressed, so there is nothing to save
        if (edited == null) return;

        // A local copy, so Dart knows it isn't null below
        final database = widget.database;
        if (database == null) return;

        // The edited item has the same Id, so this replaces the stored one
        await database.saveItem(edited);

        // 'mounted' is false if the screen went away while we were waiting
        if (!mounted) return;

        // Swap the edited item into the list in place of the old one, and select it
        // Without this, the details panel would still show the old title
        setState(() {
            final index = _items.indexWhere((i) => i.id == item.id);
            if (index != -1) _items[index] = edited;
            _selected = edited;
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
                                builder: (context) => ItemDetailsScreen(item: item, links: widget.links),
                            ),
                        );
                    }
                },
                // Row puts the title on the left and the status on the right
                child: Row(
                    children: [
                        // Expanded makes the title take all the free space
                        // which pushes the status over to the right edge
                        Expanded(child: Text3D(
                            colour: AppColours.text,
                            item.title
                            )
                        ),
                        // The status, in a quieter grey-blue colour
                        Text3D(
                            statusLabel(item.status),
                            colour: AppColours.textDim,
                        ),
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
                links: widget.links,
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