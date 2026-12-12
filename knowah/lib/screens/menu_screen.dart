// Imports Flutter's ready-made building blocks
import 'package:material_ui/material_ui.dart';

// Format numbers from 10000 to 10,000
import 'package:intl/intl.dart';

// Knowahs colours, the 3D helpers
import 'package:knowah/themes/app_colours.dart';
import 'package:knowah/themes/effects.dart';
import 'package:knowah/widgets/button_3d.dart';
import 'package:knowah/widgets/panel_3d.dart';
import 'package:knowah/widgets/text_3d.dart';

// Clipboard lives here
import 'package:flutter/services.dart';

// Turns a project into text
import 'package:knowah/services/project_exporter.dart';

// The screen to move to
import 'package:knowah/screens/item_list_screen.dart';

// The database the Menu reads its projects from
import 'package:knowah/database/app_db.dart';

// The Project that comes back from the database
import 'package:knowah/models/project.dart';

// The Tag, so the Menu can hold each item's tags
import 'package:knowah/models/tag.dart';

// Turns pasted text back into a project, as a new copy
import 'package:knowah/services/project_importer.dart';

// The bundle of everything about a project, which the pop up passes back
import 'package:knowah/models/project_bundle.dart';

// The Menu is the first screen the user sees
// StatefulWidget because it changes while the app runs (the list of projects load in)
class MenuScreen extends StatefulWidget {
    // The database to read the projects from, passed in by whoever shows the Menu
    final AppDB database;

    const MenuScreen({super.key, required this.database});

    @override
    State<MenuScreen> createState() => _MenuScreenState();
}

// This is the part that remembers the loaded projects
class _MenuScreenState extends State<MenuScreen> {
    // The projects shown in the recent list (empty until the database answers)
    List<Project> _projects = [];

    // initState runs once, when the screen is first created
    @override
    void initState() {
        super.initState();
        // Start loading the projects
        _loadProjects();
    }

    // Asks the database for every project, then redraws the screen with them
    Future<void> _loadProjects() async {
        // widget.database reaches the database field on MenuScreen above
        final projects = await widget.database.getRecentProjects();

        // 'mounted' is false is the screen went away while waiting
        if (!mounted) return;

        // setState puts the projects in the list and redraws the scene
        setState(() => _projects = projects);
    }

    // Asks for a project name in a po up, saves the project, then reloads teh list
    Future<void> _newProject() async {
        // Holds whatever the user types, empty until something is typed
        String enteredName = '';

        // The message shown under the text box (null means no message)
        // It lives out here so it is remembered when the pop up redraws
        String? errorText;

        // showDialog opens the pop up, and 'await' waits until it is closed
        // The answer is whatever the pop up was closed with, or null if Cancel was pressed
        final String? name = await showDialog<String>(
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
                                                'NEW PROJECT',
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
                                                hintText: 'Project name',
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
                                            onChanged: (value) => enteredName = value,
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
                                                            // try: attempt to make a Project, which runs the name rules
                                                            try {
                                                                Project(name: enteredName);
                                                                // No error, so the name is fine, close the pop up
                                                                Navigator.pop(context, enteredName);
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
                    ),
                ),
            ),
        );

        // null means Cancel was pressed, so there is nothing to save
        if (name == null) return;

        // Make the project, save it, and mark it as just opened so it shows in the recent list
        final project = Project(name: name);
        await widget.database.saveProject(project);
        await widget.database.markProjectOpened(project.id);

        // Reload the list so the new project appears
        await _loadProjects();
    }

    // Asks for a new name in a pop up, saves it, then reloads the list
    Future<void> _renameProject(Project project) async {
        // Holds whatever is typed, starting with the current name
        String enteredName = project.name;

        // The message shown under the text box, null means no message
        // Lives out here so it is remembered when the pop up redraws
        String? errorText;

        // showDialog opens the pop up, and 'await' waits until it is closed
        // The answer is the new name, null if Cancel was pressed
        final String? newName = await showDialog<String>(
            context: context,
            // StatefulBuilder gives the pop up its own setState, so it can redraw itself
            builder: (context) => StatefulBuilder(
                builder: (context, setDialogState) => AlertDialog(
                    // Make the AlertDialog itself invisible so only our own 3D panel shows
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                    surfaceTintColor: Colors.transparent,
                    // No built in padding, our panel does its own
                    contentPadding: EdgeInsets.zero,
                    content: SizedBox(
                        // A fixed width, the same as the other pop ups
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
                                                'RENAME PROJECT',
                                                colour: AppColours.textDim,
                                                fontSize: 14,
                                            ),
                                        ),
                                        const SizedBox(height: 16),

                                        // The text box, which opens with the current name already typed in
                                        TextFormField(
                                            // The cursor starts in the box
                                            autofocus: true,
                                            // initialValue is only used the first time the box is drawn
                                            initialValue: project.name,
                                            style: const TextStyle(color: AppColours.text),
                                            decoration: InputDecoration(
                                                hintText: 'Project name',
                                                hintStyle: const TextStyle(color: AppColours.textFaint),
                                                // errorText shows the message under the box, nothing if it null
                                                errorText: errorText,
                                                // The box border, slightly rounded, like the buttons
                                                enabledBorder: OutlineInputBorder(
                                                    borderRadius: BorderRadius.circular(4),
                                                    borderSide: BorderSide(
                                                        color: AppColours.textDim.withValues(alpha: 0.5)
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
                                            onChanged: (value) => enteredName = value,
                                        ),
                                        const SizedBox(height: 24),

                                        // The two buttons, side by side
                                        Row(
                                            children: [
                                                // Expanded gives each button an equal share of the width
                                                Expanded(
                                                    // Save checks the name, then closes the pop up and passes it back
                                                    child: Button3D(
                                                        label: 'Save',
                                                        cyan: true,
                                                        onPressed: () {
                                                            // try: attempt to make a Project, which runes the name rules
                                                            try {
                                                                Project(name: enteredName);
                                                                // No error, so the name is fine, close the pop up
                                                                Navigator.pop(context, enteredName);
                                                            } on ArgumentError catch (error) {
                                                                // catch: the name broke a rule, so show its message and keep the pop up open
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
                    ),
                ),
            ),
        );

        // null means Cancel was pressed, so there is nothing to change
        if (newName == null) return;

        // Change the name in the database, this runs the name rules again, and wait for it
        await widget.database.renameProject(project.id, newName);

        // 'mounted' is false if the screen went away while waiting
        if (!mounted) return;

        // Reload the list so the new name appears
        await _loadProjects();
    }

    // Asks 'are you sure?', and deletes the project and its items only if the user confirms
    Future<void> _deleteProject(Project project) async {
        // Count the items inside, so the question can say how many will be deleted
        final itemCount = (await widget.database.getItemsForProject(project.id)).length;

        // 'mounted' is false if the screen went away while waiting
        if (!mounted) return;

        // showDialog gives back true (Delete), false (Cancel) or null (closed another way)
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
                    // A fixed width, the same as the other pop ups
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
                                    // the heading, centred
                                    const Center(
                                        child: Text3D(
                                            'DELETE PROJECT',
                                            colour: AppColours.textDim,
                                            fontSize: 14,
                                        ),
                                    ),
                                    const SizedBox(height: 16),

                                    // The question names the project and says how many items will be deleted
                                    Center(
                                        child: Text3D(
                                            'Delete "${project.name}" and its $itemCount ${itemCount == 1 ? 'item' : 'items'}?',
                                        ),
                                    ),
                                    const SizedBox(height: 24),

                                    // The two buttons, side by side
                                    Row(
                                        children: [
                                            // Expanded gives each button an equal share of the width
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

        // Anything other than a clear yes means the project stays
        if (confirmed != true) return;

        // Remove the project and its items (one transaction, from TC49), and wait for it
        await widget.database.deleteProject(project.id);

        // 'mounted' is false if the screen went away while waiting
        if (!mounted) return;

        // Reload the list so the project disappears
        await _loadProjects();
    }

    // Shows a project as text in a pop up, with a button to copy it
    Future<void> _exportProject(Project project) async {
        // Gather everything about the project, and wait for the answer
        final bundle = await widget.database.getProjectBundle(project.id);

        // 'mounted' is false if the screen went away while waiting
        if (bundle == null || !mounted) return;

        // Turn it into text
        final text = ProjectExporter.export(bundle);

        // Whether Copy has been pressed, lives here so it remembers when the pop up redraws
        bool copied = false;

        // showDialog opens the pop up, and 'await' waits until it is closed
        await showDialog<void>(
            context: context,
            // StatefulBuilder gives the pop up its own setState, so the Copy button can change its label
            builder: (context) => StatefulBuilder(
                builder: (context, setDialogState) => AlertDialog(
                    // Make the AlertDialog itself invisible so only our 3D panel shows
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                    surfaceTintColor: Colors.transparent,
                    contentPadding: EdgeInsets.zero,
                    content: SizedBox(
                        width: 380,
                        child: Padding(
                            // Room on the right and bottom for the 3D edge
                            padding: const EdgeInsets.only(right: 5, bottom: 5),
                            child: Panel3D(
                                padding: const EdgeInsets.all(24),
                                child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [
                                        // The heading, and a line saying what this is for
                                        const Center(
                                            child: Text3D(
                                                'EXPORT PROJECT',
                                                colour: AppColours.textDim,
                                                fontSize: 14,
                                            ),
                                        ),
                                        const SizedBox(height: 8),

                                        const Center(
                                            child: Text3D(
                                                'Copy this text to back up or share the project',
                                                colour: AppColours.textFaint,
                                                fontSize: 12,
                                            ),
                                        ),
                                        const SizedBox(height: 16),

                                        // The text, in a dark box with a border
                                        Container(
                                            constraints: const BoxConstraints(maxHeight: 280),
                                            padding: const EdgeInsets.all(12),
                                            decoration: BoxDecoration(
                                                color: AppColours.panel,
                                                borderRadius: BorderRadius.circular(4),
                                                border: Border.all(
                                                    color: AppColours.textDim.withValues(alpha: 0.3),
                                                ),
                                            ),

                                            // It scrolls as the text can be long
                                            child: SingleChildScrollView(
                                                child: SelectableText(
                                                    text,
                                                    style: const TextStyle(
                                                        color: AppColours.text,
                                                        fontSize: 12,
                                                        fontFamily: 'SourceCodePro',
                                                        fontFamilyFallback: ['monospace', 'Courier'],
                                                    ),
                                                ),
                                            ),
                                        ),
                                        const SizedBox(height: 24),

                                        // Copy on the left, Close on the right
                                        Row(
                                            children: [
                                                Expanded(
                                                    child: Button3D(
                                                        // After it has been pressed, the label confirms it wokred
                                                        label: copied ? 'Copied' : 'Copy',
                                                        cyan: true,
                                                        onPressed: () {
                                                            Clipboard.setData(ClipboardData(text: text));
                                                            setDialogState(() => copied = true);
                                                        },
                                                    ),
                                                ),

                                                // A gap wider than the 3D edge, so the buttons don't touch
                                                const SizedBox(width: 20),
                                                Expanded(
                                                    child: Button3D(
                                                        label: 'Close',
                                                        onPressed: () => Navigator.pop(context)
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
            ),
        );
    }

    // Asks for pasted text in a pop up, checks it, then saves it as a new copy of the project
    Future<void> _importProject() async {
        // Holds whatever is pasted or typed, empty until something is entered
        String enteredText = '';

        // The message shown under the text box, null if no message shows
        // Lives out here so it is remembered when the pop up redraws
        String? errorText;

        // showDialog opens the pop up, and 'await' waits until it is closed
        // The answer is the project, null if Cancel was pressed
        final ProjectBundle? bundle = await showDialog<ProjectBundle>(
            context: context,
            // StatefulBuilder gives the pop up its own setState, so it can redraw itself
            builder: (context) => StatefulBuilder(
                builder: (context, setDialogState) => AlertDialog(
                    // Make the AlertDialog itself invisible so only our own 3D panel shows
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                    surfaceTintColor: Colors.transparent,
                    // No built in padding, our panel does its own
                    contentPadding: EdgeInsets.zero,
                    content: SizedBox(
                        // A fixed width, the same as the other pop ups
                        width: 380,
                        child: Padding(
                            // Room on the right and bottom for the 3D edge
                            padding: const EdgeInsets.only(right: 5, bottom: 5),
                            child: Panel3D(
                                padding: const EdgeInsets.all(24),
                                child: Column(
                                    // Only as tall as its contents
                                    mainAxisSize: MainAxisSize.min,
                                    // Stretches the text box and buttons to the full width
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [
                                        // The heading, and a line saying what to do
                                        const Center(
                                            child: Text3D(
                                                'IMPORT PROJECT',
                                                colour: AppColours.textDim,
                                                fontSize: 14,
                                            ),
                                        ),
                                        const SizedBox(height: 8),

                                        const Center(
                                            child: Text3D(
                                                'Paste an exported project below',
                                                colour: AppColours.textFaint,
                                                fontSize: 12,
                                            ),
                                        ),
                                        const SizedBox(height: 16),

                                        // The box to paste into, at least 4 lines tall and grows up to 8
                                        TextField(
                                            // The name tag the TC71 and TC72 tests use to find this box
                                            key: const Key('project-import-text'),
                                            autofocus: true,
                                            minLines: 4,
                                            maxLines: 8,
                                            style: const TextStyle(
                                                color: AppColours.text,
                                                fontSize: 12,
                                                fontFamily: 'SourceCodePro',
                                                fontFamilyFallback: ['monospace', 'Courier'],
                                            ),
                                            decoration: InputDecoration(
                                                hintText: 'Paste an exported project here',
                                                hintStyle: const TextStyle(color: AppColours.textFaint),
                                                errorText: errorText,

                                                // Same dark fill and inner padding as the export box
                                                filled: true,
                                                fillColor: AppColours.panel,
                                                // Stops the lighter fill colour appearing when the mouse is hovering over the box
                                                hoverColor: Colors.transparent,
                                                contentPadding: const EdgeInsets.all(12),

                                                enabledBorder: OutlineInputBorder(
                                                    borderRadius: BorderRadius.circular(4),
                                                    borderSide: BorderSide(
                                                        color: AppColours.textDim.withValues(alpha: 0.3)
                                                    ),
                                                ),
                                                focusedBorder: OutlineInputBorder(
                                                    borderRadius: BorderRadius.circular(4),
                                                    borderSide: BorderSide(color: AppColours.cyan),
                                                ),
                                                errorBorder: OutlineInputBorder(
                                                    borderRadius: BorderRadius.circular(4),
                                                    borderSide: BorderSide(color: AppColours.red),
                                                ),
                                                focusedErrorBorder: OutlineInputBorder(
                                                    borderRadius: BorderRadius.circular(4),
                                                    borderSide: BorderSide(color: AppColours.red),
                                                ),
                                            ),
                                            // Every change keeps the text, clears the old message, and redraws the count
                                            onChanged: (value) => setDialogState(() {
                                                enteredText = value;
                                                errorText = null;
                                            }),
                                        ),
                                        const SizedBox(height: 8),

                                        // How much has been pasted, against the limit and red if it is over
                                        Align(
                                            alignment: Alignment.centerRight,
                                            child: Text3D(
                                                '${enteredText.length} / ${NumberFormat.decimalPattern().format(ProjectImporter.maxLength)}',
                                                colour: enteredText.length > ProjectImporter.maxLength 
                                                    ? AppColours.red 
                                                    : AppColours.textFaint,
                                                fontSize: 11,
                                                depth: 1,
                                            ),
                                        ),
                                        const SizedBox(height: 16),

                                        // The two buttons, side by side
                                        Row(
                                            children: [
                                                // Expanded gives each button an equal share of the width
                                                Expanded(
                                                    // Import checks the text, then closes the pop up and passes the project back
                                                    child: Button3D(
                                                        label: 'Import',
                                                        cyan: true,
                                                        onPressed: () {
                                                            // try: attempt to read the text, which runs every check
                                                            try {
                                                                final checked = ProjectImporter.importText(enteredText);
                                                                // No error, close the pop up and pass the project back
                                                                Navigator.pop(context, checked);
                                                            } on ImportException catch (error) {
                                                                // catch: the text can't be imported, show the reason and keep the pop up open
                                                                setDialogState(() => errorText = error.message);
                                                            }
                                                        },
                                                    ),
                                                ),

                                                // A gap wider than the 3D edge, so the buttons don't touched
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
                ),
            ),
        );

        // null means Cancel was pressed, so there is nothing to import
        if (bundle == null) return;

        // Save the whole project in one go, and mark it as just opened so it shows in the recent list
        await widget.database.importProject(bundle);
        await widget.database.markProjectOpened(bundle.project.id);

        // 'mounted' is false if the screen went away while waiting
        if (!mounted) return;

        // Reload the list so the new project appears
        await _loadProjects();
    }

    // Shows a search first pop up of projects, and opens the one the user chooses
    Future<void> _pickProject() async {
        // Every project (for the A to Z list and search), and the 3 most recently opened
        final projects = await widget.database.getAllProjects();
        final recent = await widget.database.getRecentProjects();

        // 'mounted' is false if the screen went away while waiting
        if (!mounted) return;

        // Sort the full list by name, comparedTo puts text in A to Z order
        projects.sort((a, b) => a.name.compareTo(b.name));

        // What the user has typed into the search box, empty until typed in
        // It lives out here so it is remembered when the pop up redraws
        String query = '';

        // showDialog opens the pop up, and 'await' waits until it is closed
        // The answer is the Project that was chosen, null if Cancel was pressed
        final Project? chosen = await showDialog<Project>(
            context: context,
            // StatefulBuilder gives the pop up its own setState, so it can redraw as the user types
            builder: (context) => StatefulBuilder(
                builder: (context, setDialogState) {
                    // The typed text, trimmed and in lowercase, so capitals don't matter
                    final search = query.trim().toLowerCase();
                    final searching = search.isNotEmpty;

                    // Keep only the projects whose name contains the typed text
                    final matches = projects
                        .where((p) => p.name.toLowerCase().contains(search))
                        .toList();

                    // The wording for the counts ('1 result' but '2 results')
                    final resultText = matches.length == 1 ? '1 result' : '${matches.length} results';
                    final countText = matches.length == 1 ? '1 project' : '${matches.length} projects';

                    // One project button, centred and not full width
                    Widget row(Project project) => Padding(
                        // Space below, wider than the 3D edge, so buttons don't touch
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Center(
                            child: SizedBox(
                                width: 280,
                                child: Button3D(
                                    label: project.name,
                                    // Close the pop up and pass back this project
                                    onPressed: () => Navigator.pop(context, project),
                                ),
                            ),
                        ),
                    );

                    // A small heading above a group of projects
                    Widget heading(String text) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Center(
                            child: Text3D(
                                text,
                                colour: AppColours.textDim,
                                fontSize: 12,
                            ),
                        ),
                    );

                    return AlertDialog(
                        // Make the AlertDialog itself invisible so only our own 3D panel shows
                        backgroundColor: Colors.transparent,
                        elevation: 0,
                        surfaceTintColor: Colors.transparent,
                        // No built in padding, our panel does its own
                        contentPadding: EdgeInsets.zero,
                        content: SizedBox(
                            // A fixed width, the same as the other pop ups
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
                                        // Stretches the search box and buttons to the full width
                                        crossAxisAlignment: CrossAxisAlignment.stretch,
                                        children: [
                                            // The heading, centred
                                            const Center(
                                                child: Text3D(
                                                    'OPEN PROJECT',
                                                    colour: AppColours.textDim,
                                                    fontSize: 14,
                                                ),
                                            ),
                                            const SizedBox(height: 16),

                                            // The search box, with the cursor already in it
                                            TextField(
                                                autofocus: true,
                                                // The colour of the text being typed
                                                style: const TextStyle(color: AppColours.text),
                                                decoration: InputDecoration(
                                                    hintText: 'Search projects',
                                                    hintStyle: const TextStyle(color: AppColours.textFaint),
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
                                                ),
                                                // Every keystroke saves the text and redraws the pop up
                                                onChanged: (value) => setDialogState(() => query = value),
                                            ),
                                            const SizedBox(height: 16),

                                            // The list, in an area that scrolls if there are many projects
                                            // ConstrainedBox stops it growing taller than 260 pixels
                                            ConstrainedBox(
                                                constraints: const BoxConstraints(maxHeight: 260),
                                                child: SingleChildScrollView(
                                                    // Room on the right and bottom, so the 3D edges aren't cut off
                                                    padding: const EdgeInsets.only(right: 5, bottom: 5),
                                                    child: Column(
                                                        crossAxisAlignment: CrossAxisAlignment.stretch,
                                                        children: [
                                                            if (searching) ... [
                                                                // While searching: a message or the result count and matching
                                                                if (matches.isEmpty)
                                                                    const Center(child: Text3D('No projects found'))
                                                                else ...[
                                                                    heading(resultText),
                                                                    for (final project in matches) row(project),
                                                                ],
                                                            ] else if (projects.isEmpty)
                                                                // Nothing saved at all yet
                                                                const Center(child: Text3D('No projects yet'))
                                                            else ...[
                                                                // Not searching: the Recent section, only if something was opened
                                                                if (recent.isNotEmpty) ...[
                                                                    heading('RECENT'),
                                                                    for (final project in recent) row(project),
                                                                ],
                                                                // every project, A to Z
                                                                heading('ALL PROJECTS'),
                                                                for (final project in projects) row(project),
                                                            ],
                                                        ],
                                                    ),
                                                ),
                                            ),
                                            const SizedBox(height: 12),

                                            // The total number of projects, shown when not searching
                                            if (!searching && projects.isNotEmpty) ...[
                                                Center(
                                                    child: Text3D(
                                                        countText,
                                                        colour: AppColours.textDim,
                                                        fontSize: 12
                                                    ),
                                                ),
                                                const SizedBox(height: 12),
                                            ],

                                            // Cancel closes the pop up and passes back nothing (null)
                                            Button3D(
                                                label: 'Cancel',
                                                red: true,
                                                onPressed: () => Navigator.pop(context),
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

        // null means Cancel was pressed, so there is nothing to open
        if (chosen == null) return;

        // Open the project that was chosen
        await _openProject(chosen);
    }

    // Marks a project as opened, loads its items and their tags, and opens the Item list with them
    Future<void> _openProject(Project project) async {
        // Record that this project was just opened, so it moves to the top of the recent list
        await widget.database.markProjectOpened(project.id);

        // Ask the database for only this project's items, and wait for the answer
        final items = await widget.database.getItemsForProject(project.id);

        // The tags on each item, kept in a Map
        // The key is the item's ID, so the value is its list of tags
        final itemTags = <String, List<Tag>>{};
        for (final item in items) {
            itemTags[item.id] = await widget.database.getTagsForItem(item.id);
        }

        // The links between this project's items
        final links = await widget.database.getLinksForProject(project.id);

        // 'mounted' is false if the screen went away while waiting
        if (!mounted) return;

        // 'await' on Navigator.push waits until the Item list is closed again
        await Navigator.push(
            context,
            MaterialPageRoute(
                // The Item List, passed this project's items and their tags, the database and the project's ID
                builder: (context) => ItemListScreen(
                    items: items,
                    itemTags: itemTags,
                    links: links,
                    database: widget.database,
                    projectId: project.id,
                ),
            ),
        );

        if (!mounted) return;

        // Reload the list
        await _loadProjects();
    }

    @override
    Widget build(BuildContext context) {
        // Scaffold is a blank page
        return Scaffold(
            // Center puts everything in the middle of the page
            body: Center(
                // Scrolls if the window is too short to fit everything
                child: SingleChildScrollView(
                    // Column stacks its children from top to bottom
                    child: Column(
                        // Only as tall as its contents, so Centre can centre it
                        mainAxisSize: MainAxisSize.min,
                        children: [
                            // The app name
                            Text(
                                'KNOWAH',
                                style: TextStyle(
                                    fontFamily: 'RubikDirt', 
                                    fontSize: 64, 
                                    fontWeight: FontWeight.bold,
                                    // Adds a 3D effect using shadows
                                    shadows: extrude(AppColours.cyanShadow, 6),
                                ),
                            ),
                            // The tagline
                            Text(
                                'It knows. Noah knows.',
                                style: TextStyle(
                                    fontSize: 20, 
                                    fontWeight: FontWeight.normal,
                                    shadows: extrude(AppColours.textDimShadow, 2),
                                )
                            ),
                            // SizedBox is just empty space between things
                            const SizedBox(height: 24),

                            // Wrap puts its children side by side if there is room
                            // If not, the second child drops underneath (mobile)
                            Wrap(
                                // Centres the groups sideways
                                alignment: WrapAlignment.center,
                                // Keeps both groups lined up at the top
                                crossAxisAlignment: WrapCrossAlignment.start,
                                // Gap between the groups when side by side
                                spacing: 80,
                                // Gap between the groups when stacked
                                runSpacing: 32,
                                children: [
                                    // Left group: the 2 main buttons (fixed width, never stretches)
                                    SizedBox(
                                        width: 320,
                                        child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            // Makes the buttons fill the 320 pixels
                                            crossAxisAlignment: CrossAxisAlignment.stretch,
                                            children: [
                                                // Invisible copy of the 'Recent Projects' heading
                                                // Takes up the same space, so buttons line up properly
                                                const Opacity(
                                                    opacity: 0,
                                                    child: Text(
                                                        'RECENT PROJECTS',
                                                        textAlign: TextAlign.center,
                                                        style: TextStyle(
                                                            fontSize: 20,
                                                            fontWeight: FontWeight.normal
                                                        ),
                                                    ),
                                                ),
                                                const SizedBox(height: 4),

                                                // Button 1 - New Project, onPressed does nothing yet (empty function)
                                                Button3D(
                                                    label: '+ New Project',
                                                    onPressed: _newProject,
                                                ),
                                                const SizedBox(height: 14),

                                                // Button 2 - Open Project
                                                Button3D(
                                                    label: 'Open Project',
                                                    onPressed: _pickProject,
                                                ),
                                                const SizedBox(height: 14),

                                                // Button 3 - Import Project
                                                Button3D(
                                                    label: 'Import Project',
                                                    onPressed: _importProject,
                                                )
                                            ],
                                        ),
                                    ),

                                    // Right group: Recent Projects (same fixed width)
                                    SizedBox(
                                        width: 320,
                                        child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            crossAxisAlignment: CrossAxisAlignment.stretch,
                                            children: [
                                                // Recent Projects section
                                                Text(
                                                    'RECENT PROJECTS',
                                                    textAlign: TextAlign.center,
                                                    style: TextStyle(
                                                        fontSize: 20,
                                                        fontWeight: FontWeight.normal,
                                                        color: AppColours.textDim,
                                                        shadows: extrude(AppColours.textDimShadow, 2),
                                                    ),
                                                ),
                                                const SizedBox(height: 4),

                                                // One row for every recent project, the project button, then its menu
                                                // The ...[ ] puts a row and its spacing into the list together
                                                for (final project in _projects) ... [
                                                    Row(
                                                        children: [
                                                            // Expanded makes the project button take all the free space
                                                            Expanded(
                                                                child: Button3D(
                                                                    label: project.name,
                                                                    onPressed: () => _openProject(project),
                                                                ),
                                                            ),
                                                            // A gap wider than the 3D edge, so the menu doesn't touch the button
                                                            const SizedBox(width: 10),

                                                            // The ... menu for this project
                                                            PopupMenuButton<String>(
                                                                // The name tag the TC50 test ses to find this menu
                                                                key: Key('project-menu-${project.id}'),
                                                                // The three dots that are pressed to open the menu
                                                                icon: const Icon(Icons.more_horiz, color: AppColours.textDim),
                                                                // Runs when a choice is picked (Rename, Delete)
                                                                onSelected: (choice) {
                                                                    if (choice == 'rename') _renameProject(project);
                                                                    if (choice == 'export') _exportProject(project);
                                                                    if (choice == 'delete') _deleteProject(project);
                                                                },
                                                                // The open menu
                                                                color: AppColours.background,
                                                                elevation: 0,
                                                                surfaceTintColor: Colors.transparent,
                                                                shape: RoundedRectangleBorder(
                                                                    borderRadius: BorderRadius.circular(4),
                                                                    side: BorderSide(
                                                                        color: AppColours.textDim.withValues(alpha: 0.5),
                                                                        width: 2,
                                                                    ),
                                                                ),
                                                                
                                                                // A little space between the dots and the menu
                                                                offset: const Offset(0, 8),
                                                                // The list of choices in the menu, in the app's 3D text
                                                                itemBuilder: (context) => [
                                                                    const PopupMenuItem(
                                                                        value: 'rename',
                                                                        child: Center(child: Text3D('Rename')),
                                                                    ),
                                                                    const PopupMenuItem(
                                                                        value: 'export',
                                                                        child: Center(child: Text3D('Export')),
                                                                    ),

                                                                    // Delete is red
                                                                    const PopupMenuItem(
                                                                        value: 'delete',
                                                                        child: Center(child: Text3D('Delete', colour: AppColours.red)),
                                                                    )
                                                                ]
                                                            ),
                                                        ],
                                                    ),
                                                    const SizedBox(height: 14),
                                                ],
                                            ],
                                        ),
                                    ),
                                ],
                            ),
                        ],
                    ),
                ),
            )
        );
    }
}