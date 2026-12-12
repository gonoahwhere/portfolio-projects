# KNOWAH Test Log

## TC01: Empty title is rejected
- Type: Unit
- Category: Input
- Test file: test/models/item_test.dart
- Expected: creating an Item with an empty title throws an error
- Failed first (Red): A1-item-red
- Passes now (Green): A2-item-green

## TC02: Title over 80 characters is rejected
- Type: Unit
- Category: Input
- Test file: test/models/item_test.dart
- Expected: creating an Item with a title over 80 characters throws an error
- Failed first (Red): A1-item-red
- Passes now (Green): A2-item-green

## TC03: Menu shows the 2 project buttons
- Type: Acceptance
- Category: Visual
- Test file: test/screens/menu_screen_test.dart
- Expected: the Menu screen shows '+ New Project' and 'Open Project'
- Failed first (Red): A3-menu-red
- Passes now (Green): A4-menu-green

## TC04: Earlier tests still pass after the Menu layout change
- Type: Regression
- Category: System Status
- Test file: all files in test/
- Expected: every earlier test still passes after each change
- Run 1: after the menu layout change, TC01 to TC03 pass (A5-regression)
- Run 2: after adding Item list screen, TC01 to TC03 and TC05 pass (A8-regression)
- Run 3: after adding navigation, TC01 to TC03, TC05 and TC06 pass (A11-regression)
- Run 4: after adding the Back button, TC01 to TC03 and TC05 to TC07 pass (A14-regression)
- Run 5: after adding the details panel, TC01 to TC03, and TC05 to TC08 all pass (A17-regression)
- Run 6: after adding Item status, TC01 to TC03, and TC05 to TC09 all pass (A20-regression)
- Run 7: after adding the status row, TC01 to TC03, and TC05 to T10 all pass (A23-regression)
- Run 8: after the Text3D refactor, TC01 to TC03, and TC05 to TC10 all pass (A24-refactor)
- Run 9: after the details panel refactor, TC01 to TC03, and TC05 to TC10 all pass (A25-refactor)
- Run 10: after adding the sidebar and the divider line, TC01 to TC03, and TC05 to TC11 all pass (A28-regression)
- Run 11: after wrapping the Item list in the side sidebar, TC01 to TC03, and TC05 to TC11 all pass (A29-regression)
- Run 12: after adding the mobile bottom bar, TC01 to TC03, and TC05 to TC12 all pass (A32-regression)
- Run 13: after adding the details screen for narrow windows, TC01 to TC03, and TC05 to TC13 all pass (A35-regression)
- Run 14: after adding the status box to the details panel, TC01 to TC03, and TC05 to TC14 all pass (A38-regression)
- Run 15: after adding the Link model, TC01 to TC03 and TC05 to TC15 all pass (A41-regression)
- Run 16: after showing links in the details panel, TC01 to TC03 and TC05 to TC16 all pass (A44-regression)
- Run 17: after adding status and links to the narrow details screen, TC01 to TC03 and TC05 to TC17 all pass (A47-regression)
- Run 18: after adding Item IDs, TC01 to TC03 and TC05 to TC18 all pass (A50-regression)
- Run 19: after adding Item dates, TC01 to TC03 and TC05 to TC19 all pass (A53-regression)
- Run 20: end of the Project and database group, TC01 to TC03 and TC05 to TC25 all pass (A58-regression)
- Run 21: after the Menu started loading projects from the database, TC03, TC06 and TC07 stopped compiling (A61-regression-fail) and were updated to give the Menu a database, all tests now pass (A62-regression)
- Run 22: end of the Menu and projects group, TC01 to TC03 and TC05 to TC28 all pass (A68-regression)
- Run 23: after restyling the New Project pop up, TC01 to TC03 and TC05 to TC28 all pass (A69-refactor)
- Run 24: after the items group (TC29 to TC34), the recent projects group (TC35 to TC40) and the Item list search (TC41), all tests pass (A90-regression), full output in docs/test-results-run24.txt
- Run 25: end of the item editing group (TC42 to TC48), plus TC49, all tests pass (A107-regression), full output in docs/test-results-run25.txt
- Run 26: end of the project rename and delete group (TC49 to TC53), all tests pass (A116-regression), full output in docs/test-results-run26.txt
- Run 27: end of the tags group (TC54 to TC62), all test pass (A135-regression), full output in docs/test-results-run27.txt
- Run 28: afer the ID helper refactor, all tests pass (A136-refactor), full output in docs/test-results/run28.txt
- Run 29: end of the links group (TC63 to TC65), all tests pass (A143-regression), full output in docs/test-results/run29.txt
- Run 30: end of the export and import group (TC66 to TC72), all tests pass (A160-regression), full output in docs/test-results/run30.txt
- Run 31: end of the add link group (TC73 to TC75), all tests pass (A167-regression), full output in docs/test-results/run31.txt
- Run 32: end of the final styling group, added Edit, Delete and Add Link buttons to the mobile item details screen (A173-regression), full output in docs/test-results/run32.txt
- Repeat after each new screen or feature

## Refactors: Third step of Red, Green, Refactor
- Refactor 1: Menu split into PC and mobile layouts (checked by regression Run 1, A5-regression)
- Refactor 2: Button3D, Panel3D and AppColours pulled out into shared files (no separate screenshot, covered by later regression runs)
- Refactor 3: Text3D so the 3D edge follows the text colour (checked by regression Run 8, A24-refactor)
- Refactor 4: Details panel split into a heading plus separate boxes (checked by regression Run 9, A25-refactor)
- Refactor 5: Dividual line between the list and details panel (checked by regression Run 10, A28-regression)
- Refactor 6: Sidebar logo centred (checked by regression Run 11, A29-regression)
- Refactor 7: Detail boxes moved into one shared widget used by the side panel and the details screen (checked by regression Run 17, A47-regression)
- Refactor 8: New Project pop up restyled with Panel3D, Button3D and Text3D to match the rest of the app (checked by regression Run 23, A69-refactor)
- Refactor 9: Delete item pop up restyled with Panel3D, Button3D and Text3D to match the rest of the app (checked by Run 24, A90-regression)
- Refactor 10: The ID helper moved into one shared function, used by Item, Project and Tag (checked by Run 28, A136-refactor)
- Refactor 11: Added monospace font to export and import, hidden debug banner (checked by Run 32, A173-regression)
- Refactor 12: Button3D and Panel3D switch to a compact size on phone sized windows (checked by Run 32, A173-regression)
- Refactor 13: SafeArea added to the Menu, Item list and detail screen and editor, so content clears top bar on mobile (checked by Run 32, A173-regression)
- Refactor 14: section labels in the item details for Tags and Links (checked by the Run 32, A173-regression)
- Refactor 15: three dot pop up menu, Add Link, Export and Import pop ups restyled to match (checked by the Run 32, A173-regression)

## Manual Check: Projects survive closing and reopening the app
- Type: Acceptance
- Steps: create a project, stop the app, run it again
- Result: the project is still in the recent list (A65-perist)

## Manual Check: The app runs on an iPhone simulator wiht the phone layout
- Type: Acceptance
- Steps: open the app an the iPhone 18 Pro simulator (iOS 27.2), create a project, add an item, open its details
- Result: the phone layout shows, bottom bar, details on their screen, and the data is saved (A168-ios-menu, A169-ios-item-list, A170-ios-item-details)

## TC05: Item list shows the title of each item
- Type: Acceptance
- Category: Visual
- Test file: test/screens/item_list_screen_test.dart
- Expected: the Item list screen shows the title of every item it is given
- Failed first (Red): A6-itemlist-red
- Passes now (Green): A7-itemlist-green

## TC06: Tapping a recent project button opens the Item list
- Type: Acceptance
- Category: Input
- Test file: test/screens/navigation_test.dart
- Expected: tapping 'Side-Scroller' on the Menu shows the Item list screen
- Failed first (Red): A9-nav-red
- Passes now (Green): A10-nav-green

## TC07: Back button returns to the Menu
- Type: Acceptance
- Category: Input
- Test file: test/screens/navigation_test.dart
- Expected: pressing 'Back' on the Item list shows the Menu again
- Failed first (Red): A12-back-red
- Passes now (Green): A13-back-green

## TC08: Tapping an item shows it in the details panel
- Type: Acceptance
- Category: Visual
- Test file: test/screens/item_list_screen_test.dart
- Expected: on a wide window, tapping an item shows its title in the details panel
- Failed first (Red): A15-details-red
- Passes now (Green): A16-details-green

## TC09: Item status defaults to Draft and can be set
- Type: Unit
- Category: Input
- Test file: test/models/item_test.dart
- Expected: a new Item is Draft unless another status is given
- Failed first (Red): A18-status-red
- Passes now (Green): A19-status-green

## TC10: Item list shows the status of each item
- Type: Acceptance
- Category: Visual
- Test file: test/screens/item_list_screen_test.dart
- Expected: each row shows its item's status (for example Active or Draft)
- Failed first (Red): A21-status-row-red
- Passes now (Green): A22-status-row-green

## TC11: Wide window shows the sidebar menu
- Type: Acceptance
- Category: Visual
- Test file: test/widgets/app_shell_test.dart
- Expected: on a wide window, a sidebar shows Dashboard, Items, Board, Searches and Export
- Failed first (Red): A26-sidebar-red
- Passes now (Green): A27-sidebar-green

## TC12: Narrow window shows the bottom menu bar
- Type: Acceptance
- Category: Visual
- Test file: test/widgets/app_shell_test.dart
- Expected: on a narrow window, a bottom bar shows Home, Items, Board, Saved and Export
- Failed first (Red): A30-bottom-bar-red
- Passes now (Green): A31-bottom-bar-green

## TC13: Tapping an item on a narrow window opens its details
- Type: Acceptance
- Category: Input
- Test file: test/screens/item_list_screen_test.dart
- Expected: on a narrow window, tapping an item opens a details screen showing that item
- Failed first (Red): A33-details-screen-red
- Passes now (Green): A34-details-screen-green

## TC14: Details panel shows the status of the selected item
- Type: Acceptance
- Category: Visual
- Test file: test/screens/item_list_screen_test.dart
- Expected: tapping an item shows its status in the details panel
- Failed first (Red): A36-details-status-red
- Passes now (Green): A37-details-status-green

## TC15: Link keeps its type and items, and rejects linking an item to itself
- Type: Unit
- Category: Input
- Test file: test/models/link_test.dart
- Expected: a Link holds its type, from item and to item, and throws an error if both items are the same
- Failed first (Red): A39-link-red
- Passes now (Green): A40-link-green

## TC16: Details panel shows the links of the selected item
- Type: Acceptance
- Category: Visual
- Test file: test/models/item_list_screen_test.dart
- Expected: tapping an item shows its links in the details panel, for example: 'Introduced In → Level 2'
- Failed first (Red): A42-links-red
- Passes now (Green): A43-links-green

## TC17: Narrow details screen shows the status and links
- Type: Acceptance
- Category: Visual
- Test file: test/models/item_list_screen_test.dart
- Expected: on a narrow window, the details screen shows the item's status and its links
- Failed first (Red): A45-links-screen-red
- Passes now (Green): A46-links-screen-green

## TC18: Items get unique IDs, and a given ID is kept
- Type: Unit
- Category: Input
- Test file: test/models/item_test.dart
- Expected: every new Item gets a non-empty ID that no other item shares, and an ID passed in is kept
- Failed first (Red): A48-id-red
- Passes now (Green): A49-id-green

## TC19: Items record when they are created and edited
- Type: Unit
- Category: Input
- Test file: test/models/item_test.dart
- Expected: a new Item gets a created time and an edited time that match, and any dates passed in are kept
- Failed first (Red): A51-dates-red
- Passes now (Green): A52-dates-green

## TC20: Project with an empty name is rejected
- Type: Unit
- Category: Input
- Test file: test/models/project_test.dart
- Expected: creating a Project with an empty name throws an error
- Failed first (Red): A54-project-red
- Passes now (Green): A55-project-green

## TC21: Project name over 80 characters is rejected
- Type: Unit
- Category: Input
- Test file: test/models/project_test.dart
- Expected: creating a Project with a name over 80 characters throws an error
- Failed first (Red): A54-project-red
- Passes now (Green): A55-project-green

## TC22: Projects get unique IDs, and a given ID is kept
- Type: Unit
- Category: Input
- Test file: test/models/project_test.dart
- Expected: every new Project gets a non-empty ID that no other project shares, and an ID passed in is kept
- Failed first (Red): A54-project-red
- Passes now (Green): A55-project-green

## TC23: A saved project can be found again
- Type: Unit
- Category: System Status
- Test file: test/database/project_db_test.dart
- Expected: after saving a project to the database, it appears in the list of all projects and can be fetched by its ID
- Failed first (Red): A56-database-red
- Passes now (Green): A57-database-green

## TC24: Saving a project with an existing ID replaces it
- Type: Unit
- Category: System Status
- Test file: test/database/project_db_test.dart
- Expected: saving a project whose ID is already stored replaces the old one, with no duplicate
- Failed first (Red): A56-database-red
- Passes now (Green): A57-database-green

## TC25: A deleted project is gone
- Type: Unit
- Category: System Status
- Test file: test/database/project_db_test.dart
- Expected: after deleting a project by ID, it no longer appears in the list of all projects
- Failed first (Red): A56-database-red
- Passes now (Green): A57-database-green

## TC26: Recent projects on the Menu come from the database
- Type: Acceptance
- Category: Visual
- Test file: test/screens/menu_recent_projects_test.dart
- Expected: projects saved in the database appear as the recent projects on the Menu
- Failed first (Red): A59-menu-db-red
- Passes now (Green): A60-menu-db-green

## TC27: Creating a new project adds it to the recent projects
- Type: Acceptance
- Category: Input
- Test file: test/screens/menu_new_project_test.dart
- Expected: pressing + New Project, typing a name and pressing Create saves the project, and it appears in the recent projects
- Failed first (Red): A63-new-project-red
- Passes now (Green): A64-new-project-green

## TC28: An empty project name shows a message and saves nothing
- Type: Acceptance
- Category: Input
- Test file: test/screens/menu_new_project_test.dart
- Expected: pressing Create with an empty name shows 'Name cannot be empty', keeps the pop up open and saves nothing
- Failed first (Red): A66-empty-name-red
- Passes now (Green): A67-empty-name-green

## TC29: Item keeps the project ID it is given
- Type: Unit
- Category: Input
- Test file: test/models/item_test.dart
- Expected: an Item created with a project ID returns that same project ID
- Failed first (Red): A70-item-project-red
- Passes now (Green): A71-item-project-green

## TC30: An item saves to the database and loads again, an an item without a project is refused
- Type: Unit
- Category: System Status
- Test file: test/database/item_db_test.dart
- Expected: a saved item comes back with the same ID, title, status and project ID, and saving an item with no project throws an error
- Failed first (Red): A72-item-db-red
- Passes now (Green): A73-item-db-green

## TC31: Opening a project shows only that project's items
- Type: Acceptance
- Category: System Status
- Test file: test/screens/menu_open_project_test.dart
- Expected: tapping a recent project opens the Item list with that project's items from the database, and not another project's items
- Failed first (Red): A74-open-project-red
- Passes now (Green): A75-open-project-green

## TC32: Adding an item shows it in the list and saves it to the project
- Type: Acceptance
- Category: Input
- Test file: test/screens/item_list_add_test.dart
- Expected: pressing + New Item, typing a title and pressing Create adds the item to the list and saves it to the database in the open project
- Failed first (Red): A76-add-item-red
- Passes now (Green): A77-add-item-green

## TC33: Delete asks first, and Cancel keeps the item
- Type: Acceptance
- Category: Input
- Test file: test/screens/item_list_delete_test.dart
- Expected: pressing Delete on a selected item opens a confirmation pop up, and Cancel closes it with the item still saved
- Failed first (Red): A78-delete-red
- Passes now (Green): A79-delete-green

## TC34: Confirming Delete removes the item
- Type: Acceptance
- Category: Input
- Test file: test/screens/item_list_delete_test.dart
- Expected: confirming Delete removes the item from the list and from the database
- Failed first (Red): A78-delete-red
- Passes now (Green): A79-delete-green

## TC35: Recent projects are the 3 most recently opened, newest first
- Type: Unit
- Category: System Status
- Test file: test/database/recent_projects_test.dart
- Expected: with four projects opened on four different days, the recent list returns only the 3 newest, with the newest first
- Failed first (Red): A80-recent-red
- Passes now (Green): A81-recent-green

## TC36: Opening a project moves it to the top of the recent list
- Type: Unit
- Category: System Status
- Test file: test/database/recent_projects_test.dart
- Expected: opening an older project again puts it first in the recent list
- Failed first (Red): A80-recent-red
- Passes now (Green): A81-recent-green

## TC37: The Menu shows only the 3 most recently opened projects
- Type: Acceptance
- Category: Visual
- Test file: test/screens/menu_recent_order_test.dart
- Expected: with four opened projects, the Menu's recent list shows only the 3 newest and leaves out the oldest
- Failed first (Red): A82-menu-order-red
- Passes now (Green): A83-menu-order-green

## TC38: Opening a project moves it to the top of the Menu's list
- Type: Acceptance
- Category: Input
- Test file: test/screens/menu_recent_order_test.dart
- Expected: after clicking Open Project and coming back, that project is first in the recent list
- Failed first (Red): A82-menu-order-red
- Passes now (Green): A83-menu-order-green

## TC39: Open Project lists every project and opens the chosen one
- Type: Acceptance
- Category: Input
- Test file: test/screens/menu_open_picker_test.dart
- Expected: pressing Open Project shows a pop up listing every project, including ones too old for the recent list, and choosing one opens its Item list
- Failed first (Red): A84-open-picker-red
- Passes now (Green): A85-open-picker-green

## TC40: Open Project is search first with Recent and All projects sections
- Type: Acceptance
- Category: Input
- Test file: test/screens/menu_picker_search_test.dart
- Expected: the Open Project pop up has a search box, a Recent section and an All projects section with a project count, typing filters all projects and shows a result count or a message when no match is found
- Failed first (Red): A86-picker-search-red
- Passes now (Green): A87-picker-search-green

## TC41: Item list search filters the items by title
- Type: Acceptance
- Category: Input
- Test file: test/screens/item_list_search_test.dart
- Expected: typing in the Item list's search box shows only the items whose title contains the text, and shows a message if nothing matches
- Failed first (Red): A88-item-search-red
- Passes now (Green): A89-item-search-green

## TC42: An Item can be edited into a changed copy that keeps its identity
- Type: Unit
- Category: Input
- Test file: test/models/item_test.dart
- Expected: copyWith changes the title and status, keeps the id, project ID and created time, moves the edited time forward, and still rejects an title thats empty or over 80 characters
- Failed first (Red): A91-item-copy-red
- Passes now (Green): A92-item-copy-green

## TC43: An Item has a description
- Type: Unit
- Category: Input
- Test file: test/models/item_test.dart
- Expected: a new Item has an empty description by default, a description passed in is kept, and copyWith can change it or keep the old one
- Failed first (Red): A93-item-description-red
- Passes now (Green): A94-item-description-green

## TC44: An Item's description is saved in the database, and an edited item replaces the stored one
- Type: Unit
- Category: System Status
- Test file: test/models/item_db_test.dart
- Expected: a saved item loads back with its description, and saving an edited copy replaces the stored item instead of adding a second one
- Failed first (Red): A95-description-db-red
- Passes now (Green): A96-description-db-green

## TC45: Editing an item updates the list and the database
- Type: Acceptance
- Category: Input
- Test file: test/models/item_editor_test.dart
- Expected: pressing Edit on a selected item opens up the editor, changing the title and description, then pressing Save closes it, updates the item in the list and saves the item with the new values to the database
- Failed first (Red): A97-item-editor-red
- Passes now (Green): A98-item-editor-green

## TC46: Changing the status in the editor saves it
- Type: Acceptance
- Category: Input
- Test file: test/screens/item_editor_test.dart
- Expected: choosing a different status in the editor's dropdown and pressing Save shows the new status in the list and saves it to the database
- Failed first (Red): A99-item-status-red
- Passes now (Green): A100-item-status-green

## TC47: + New Item opens the editor and saves a new item
- Type: Acceptance
- Category: Input
- Test file: test/screens/item_editor_test.dart
- Expected: pressing + New Item opens the same editor screen with empty boxes, filling it in and pressing Save adds the item to the list and saves it, in the open project
- Failed first (Red): A101-new-item-red
- Passes now (Green): A102-new-item-green

## TC48: + New Item follows the same Item rules
- Type: Acceptance
- Category: Input
- Test file: test/screens/item_editor_test.dart
- Expected: pressing Save with an empty title shows "Title cannot be empty", a title over 80 characters shows "Title cannot be more than 80 characters", under the title box and keeps the editor open saving nothing
- Failed first (Red): A103-empty-title-red
- Passes now (Green): A104-empty-title-green

## TC49: Deleting a project also deletes its items
- Type: Unit
- Category: System Status
- Test file: test/database/project_db_test.dart
- Expected: after deleting a project, its items are removed from the database, and other projects items are untouched
- Failed first (Red): A105-project-delete-red
- Passes now (Green): A106-project-delete-green

## TC50: A recent project has a menu with Rename and Delete
- Type: Acceptance
- Category: Visual
- Test file: test/screens/menu_project_options_test.dart
- Expected: each project in the Menu's recent list has a menu button, and pressing it shows Rename and Delete
- Failed first (Red): A108-project-menu-red
- Passes now (Green): A109-project-menu-green

## TC51: A project can be renamed in the database
- Type: Unit
- Category: System Status
- Test file: test/database/menu_project_options_test.dart
- Expected: each project in the Menu's recent list has a menu button, and pressing it shows Rename and Delete
- Failed first (Red): A110-rename-project-red
- Passes now (Green): A111-rename-project-green

## TC52: Rename from the project's menu works, and a name longer than 80 characters or empty shows a message
- Type: Acceptance
- Category: Input
- Test file: test/screens/menu_project_options_test.dart
- Expected: choosing Rename opens a pop up with the current name, Save shows the new name in the recent list and in the database, and a name of more than 80 characters or empty show a message and changes nothing
- Failed first (Red): A112-rename-menu-red
- Passes now (Green): A113-rename-menu-green

## TC53: Delete from the project's menu asks first, then removes the project and its items
- Type: Acceptance
- Category: Input
- Test file: test/screens/menu_project_options_test.dart
- Expected: choosing Delete opens a confirmation pop up, Cancel keeps the project and confirming removes the project from the Menu and the database, along with its items
- Failed first (Red): A114-delete-menu-red
- Passes now (Green): A115-delete-menu-green

## TC54: Tag colours: each has its own shadow, saved names turn back into colours, and 3D text uses the right edge
- Type: Unit
- Category: Visual
- Test file: test/themes/tag_colour_test.dart
- Expected: every tag colour is different and has a shadow that differs from it, a saved colour turns back into the same colour, unknown names fall back to violet and each tag has its own shadow
- Failed first (Red): A117-tag-colour-red
- Passes now (Green): A118-tag-colour-green

## TC55: A Tag has a name, a colour and an ID, and the name rules apply
- Type: Unit
- Category: Input
- Test file: test/models/tag_test.dart
- Expected: creating a Tag with an empty name or a name over 24 characters throws an error, each new Tag gets a unique ID and a given Id is kept, the colour defaults to violet and a given colour is kept
- Failed first (Red): A119-tag-red
- Passes now (Green): A120-tag-green

## TC56: Tags save to the database, and a duplicate name in a project is refused
- Type: Unit
- Category: System Status
- Test file: test/database/tag_db_test.dart
- Expected: a saved tag loads back with its Id, name, colour and project, a name already used in the project is refused but allowed in other projects, a tag without a project is refused and saving the same tag again replaces it
- Failed first (Red): A121-tag-db-red
- Passes now (Green): A122-tag-db-green

## TC57: Tags can be put on items, and the delete rule keeps the data clear
- Type: Unit
- Category: System Status
- Test file: test/database/item_tag_db_test.dart
- Expected: a tag can be put on an item and loads back with it, adding the same time twice makes no duplicate. a tag can be taken off an item while the tag stays, deleting a tag removes it from items while the items stay. deleting an item removes its tag links while the tags stay, deleting a project also deletes its tags and tag links
- Failed first (Red): A123-item-tag-red
- Passes now (Green): A124-item-tag-green

## TC58: An item's tags are shown as coloured chips
- Type: Acceptance
- Category: Visual
- Test file: test/screens/item_tags_display_test.dart
- Expected: each item row shows its tags by name in the tag's colour, and the details panel shows the tags of the selected item
- Failed first (Red): A125-tag-chip-red
- Passes now (Green): A126-tag-chip-green

## TC59: Opening a project loads its items tags
- Type: Acceptance
- Category: System Status
- Test file: test/screens/menu_open_tags_test.dart
- Expected: opening a project loads each item's tas from the database, and the Item list shows them as chips
- Failed first (Red): A127-tag-load-red
- Passes now (Green): A128-tag-load-green

## TC60: Tags can be switched on and off in the editor
- Type: Acceptance
- Category: Input
- Test file: test/screens/item_editor_tags_test.dart
- Expected: the editor shows the project's tags as chips, tapping one switches it on or off, and Save keeps the choice in the database and on screen, with the tag itself unchanged
- Failed first (Red): A129-editor-tags-red
- Passes now (Green): A130-editor-tags-green

## TC61: A new tag can be created in the editor
- Type: Acceptance
- Category: Input
- Test file: test/screens/item_editor_new_tag_test.dart
- Expected: the editor offers every tag colour as a swatch, typing a name, picking a colour and pressing Add creates the tag in the project in that colour and switches it on for the item, an empty name, name longer than 24 characters and a duplicate name all show messages and create nothing
- Failed first (Red): A131-new-tag-red
- Passes now (Green): A132-new-tag-green

## TC62: The narrow details screen shows the item's tags
- Type: Acceptance
- Category: Visual
- Test file: test/screens/item_tags_display_test.dart
- Expected: on a narrow window, tapping an item opens its details screen, which shows the item's tags as chips
- Failed first (Red): A133-narrow-tag-red
- Passes now (Green): A134-narrow-tag-green

## TC63: Links save to the database, and the link rules and delete rules apply
- Type: Unit
- Category: System Status
- Test file: test/database/link_db_test.dart
- Expected: a saved link loads back with its type and both items, the same link between two items is rejected, the same two items can have a different type of link, deleting an item removes the links it is part of while other links stay, deleting a project removes its links
- Failed first (Red): A137-link-db-red
- Passes now (Green): A138-link-db-green

## TC64: Opening a project shows its saved links
- Type: Acceptance
- Category: System Status
- Test file: test/screens/menu_open_links_test.dart
- Expected: opening a project loads its saved links from the database, and the details panel of a linked item shows them, for example 'introduced in → Level 2'
- Failed first (Red): A139-link-load-red
- Passes now (Green): A140-link-load-green

## TC65: Link rules work on copies of items, and deleting an item removes its link from the screen
- Type: Unit and Acceptance
- Category: Input
- Test files: test/models/link_test.dart, test/screens/item_list_links_test.dart
- Expected: linking an item to a separate copy of itself is rejected, after deleting an item the links involving it no longer show on other items details
- Failed first (Red): A141-link-fixes-red
- Passes now (Green): A142-link-fixes-green

## TC66: Export builds a versioned text of a project
- Type: Unit
- Category: System Status
- Test file: test/services/project_exporter_test.dart
- Expected: exporting a project gives JSON text with a format name, a version number and the project name, every item with its title, description and status, and the tags, tag pairs and links, using IDs to point at items and tags
- Failed first (Red): A144-export-red
- Passes now (Green): A145-export-green

## TC67: Import reads exported text back, as a new copy with new IDs
- Type: Unit
- Category: System Status
- Test file: test/services/project_importer_test.dart
- Expected: importing exported text gives back the project name, its items, tags, tag pairs and links, every ID is replaced and the items and tags belong to the new project, so an import can never overwrite an existing project, the same text imported twice makes two separate copies
- Failed first (Red): A146-import-red
- Passes now (Green): A147-import-green

## TC68: Import rejects bad input with a clear message
- Type: Unit
- Category: Input
- Test file: test/services/project_importer_validation_test.dart
- Expected: import rejects, with a clear message, text that is not JSON, JSON that is not a KNOWAH project, an unsupported version, a missing required part, text over the size limit, a project name, item title or tag name that breaks the rules, and a link or tag pair that points at something not in the file
- Failed first (Red): A148-import-check-red
- Passes now (Green): A149-import-check-green
- Added later (TC68h): A152-dupe-tag-red, A153-dupe-tag-green

## TC69: An import is saved to the database as a new copy, all or nothing
- Type: Unit
- Category: System Status
- Test file: test/database/import_db_test.dart
- Expected: importing saves the project, its items, tags, tag pairs and links under the new IDs, an existing project, even with the same name, is untouched and the import is a separate copy, if something fails halfway, nothing is saved
- Failed first (Red): A150-import-db-red
- Passes now (Green): A151-import-db-green

## TC70: A project can be exported from the Menu as text
- Type: Unit and Acceptance
- Category: System Status
- Test files: test/database/project_bundle_db_test.dart, test/screens/menu_export_test.dart
- Expected: a whole project loads into one bundle, and a project that doesn't exist gives nothing, choosing Export in a project's menu shows its export text in a pop up, and Copy puts that text on the clipboard
- Failed first (Red): A154-export-screen-red
- Passes now (Green): A155-export-screen-green

## TC71: A project can be imported from the Menu by pasting text
- Type: Acceptance
- Category: Input
- Test file: test/screens/menu_import_test.dart
- Expected: Import Project opens a pop up with a box to paste into, and Cancel closes it with nothing imported, pasting exported text and pressing Import adds a separate copy of the project and its items, shown in the recent list, and the original is untouched
- Failed first (Red): A156-import-screen-red
- Passes now (Green): A157-import-screen-green

## TC72: An import that cannot be read shows the reason and saves nothing
- Type: Acceptance
- Category: Input
- Test file: test/screens/menu_import_test.dart
- Expected: pasting text that is not valid JSON shows 'The text is not valid JSON' under the box, pasting text taht breaks a rule shows that rule's own message, pop up stays open for either of these and nothing is imported
- Failed first (Red): A158-import-error-red
- Passes now (Green): A159-import-error-green

## TC73: Add Link offers the link types and the other items
- Type: Acceptance
- Category: Input
- Test file: test/screens/item_list_add_link_test.dart
- Expected: pressing Add Link on a selected item opens a pop up naming that item, offering the five link types and the project's other items but never the item itself, and Cancel saves nothing, with no other item, the pop up says 'No other items to link to'
- Failed first (Red): A161-add-link-red
- Passes now (Green): A162-add-link-green

## TC74: Adding a link saves it and shows it, and asks for an item if none is chosen
- Type: Acceptance
- Category: Input
- Test file: test/screens/item_list_add_link_test.dart
- Expected: choosing a link type and an item, then pressing Add Link, closes the pop up, saves the link with that type between the two items, and shows it in the details panel, pressing Add Link without choosing an item shows 'Choose an item ot link to', and keeps the pop up open and saves nothing
- Failed first (Red): A163-link-save-red
- Passes now (Green): A164-link-save-green

## TC75: A link that already exists shows a message and saves nothing new
- Type: Acceptance
- Category: Input
- Test file: test/screens/item_list_add_link_test.dart
- Expected: choosing the same type and item as an existing link, then pressing Add Link, shows 'That link already exists' in the pop up, keeps it open, and leaves the database with only the original link
- Failed first (Red): A165-dupe-link-red
- Passes now (Green): A166-dupe-link-green

## TC76: Edit, Delete and Add Link work from the narrow details screen
- Type: Acceptance
- Category: Input
- Test file: test/screens/item_details_actions_test.dart
- Expected: on a narrow window, the details screen has Edit, Delete and Add Link, each one closes the details screen and does the same on a wide window, Edit opens the editor and Save updates the list and database, Delete asks first and then removes the item, and Add Link saves a link that shows when the item is opened again
- Failed first (Red): A171-mobile-actions-red
- Passes now (Green): A172-mobile-actions-green