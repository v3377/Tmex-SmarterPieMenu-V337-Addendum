# Tmex-SmarterPieMenu-V337-Addendum

Based on [Smarter Pie Menu v2.0](https://www.patreon.com/posts/smarter-pie-menu-83099506) for The Sims 4 by [TwistedMexi](https://www.patreon.com/TwistedMexi).

The extraction is complete. Keep the original package in its sibling folder. The builder checks its SHA-256 and uses it as the template for every build. The files are decompiled ActionScript 3, with generated variable names and no original comments or authoring project. Many classes are bundled game and UI dependencies.

## Middle-click queueing

Press the mouse wheel on an enabled interaction to queue it while keeping the menu, subgroup and search visible. Left-click to finish normally. Right-click or Escape dismisses the menu. The package works on its own. Search has no reserved diagnostic or queue shortcuts.

The menu briefly ignores selections while refreshing available actions. If the game no longer offers a unique match, the middle-click is ignored. Open the menu again to see updated choices. Middle-click also requests fresh actions for items in a Sim’s inventory or an open container. Each refresh targets the same item. If the item is consumed or moved, the menu may close. A normal left-click retains the usual closing behavior.

## Make a change

Open [PieMenuMain.as](src/scripts/widgets/Gameplay/PieMenu/PieMenuMain.as). For a first check, change the prompt in HandleEnableSearch, save, then run these commands from this directory using Python 3.9+ and Java on PATH. The tested versions were Python 3.14 and OpenJDK 25. On Windows you can use py instead of python3.

    python3 project.py build

The output is `dist/Tmex-SmarterPieMenu-V337-Addendum.package`. Only use the output after a successful build. Check the re-decompiled changed classes in build/review against your edits. That folder may contain files from earlier builds. The compiler can rename locals or change semantics. Test in game with only one copy of this UI override installed. Check opening a pie menu, typing a partial match, clearing it, entering a category, going back and closing the menu. Keep the original outside Mods for rollback.

## Where to edit

Under src/scripts/widgets/Gameplay/PieMenu/

- PieMenuMain.as → HandlePieMenuSearch lowercases labels and applies substring matching. It clears categories for fewer than 10 matches and for single results in a category.
- PieMenuMain.as → SetTriggerMode and AlwaysHandleSearch control T, Enter and automatic focus. SettingsChangeSearchMode functions save the preference.
- PieMenuMain.as → SetFontSize scales large text by 1.25 and adjusts its position. Keep the reverse offsets in sync.
- [PieMenuBase.as](src/scripts/widgets/Gameplay/PieMenu/PieMenuBase.as) → UpdateOptionButtons sorts options. CalculateSizeAndPosition handles layout. Button click handlers send focus messages.
- assets/piemenu_I1.dds is the separate 46×46 texture. Preserve the 128-byte header and pixel format.

## Reproduction and limits

    python3 project.py test

Run on a clean extraction. This checks a byte-for-byte rebuild, then changes the prompt in a temporary copy, imports the class, repacks both resources, reads the package back and checks the decompiled prompt. It leaves dist and your source untouched. It does not test the game runtime.

To repeat extraction in a fresh directory, copy project.py and tools/ffdec.zip into the same relative layout beside the original folder and run python3 project.py extract. Existing project files are protected. The tool archive is [JPEXS FFDec CLI 26.7.0](https://github.com/jindrapetrik/jpexs-decompiler/releases/tag/version26.7.0) with licenses inside. FFDec may report that external movie imports were ignored. Those dependencies are supplied separately by the game.

The DBPF index has two zlib resources, DDS 00B2D882-00000000-987A62FD4E4EF301 and Scaleform GFX 62ECC59A-00000000-F335C695884B7E64. The builder preserves resource keys and unchanged compressed blocks. It compares existing .as files with baseline/scripts.json, imports only changed classes into the original movie, and updates lengths and offsets. Keep baseline unchanged. baseline/piemenu.gfx is for inspection. Editing it has no effect on builds. Adding or removing classes and rebuilding the timeline are outside this workflow.

## Historical builds

The following tests describe older tagged builds. Their shortcuts and diagnostic labels have been removed from the current package.

## Shift-click test 1

Build with python3 project.py build. This prototype reuses the active server_reference_id for each interactions.select request. It does not check for server acceptance. The clean-extraction test described above applies to the baseline commit 95f49aa.

1. With the game closed, replace the original in Mods with the dist package. Avoid other pie menu or queue replacements during this test.
2. Start with an empty queue. Pick an object or Sim normally and open a category with several simple actions that do not open dialogs.
3. Hold Shift and left-click directly on the same enabled interaction twice, then another one. Watch the queue after each press. Try actions that can be repeated through ordinary clicks as a control.
4. Release Shift. Check the category stays put. Click normally to submit the final action and close. Repeat from filtered search results and check that Escape or clicking outside dismisses the menu.
5. If only the first selection works, note whether a different action or the final normal click works and whether the menu remained visible. This distinguishes button handling from possible expiry of the menu reference.

The prototype targets direct mouse presses. Controller input and drag-to-select gestures retain their original paths. Restore the original package to roll back.

## Shift-click test 2

Open the menu normally. The empty search label should show Q2. Press Shift after opening the menu and keep it held while clicking. Q2 Shift means a keyboard event reached the menu. Q2 Press means an interaction bypassed the closing animation. Q2 Sent means the UI posted the selection command. Only the game queue can confirm acceptance. The label is temporary and uses the existing search display.

This build tracks keyboard Shift during menu use, forwards the radial hit area's mouse modifier, and branches inside the same handler as ordinary button presses. The server reference is still reused. Try a second action before releasing Shift, then finish with an ordinary click.

## Shift-click test 3

Q3 also checks Shift on the search field and accepts left and right Shift key codes. To test submission independently of Shift, open a fresh menu, activate search if necessary and quickly type qq with the search empty. Q3 ON enables repeated ordinary left-clicks until you quickly type qq again or dismiss the menu. Q3 Sent counts submitted commands. Check the actual game queue for each selection. This is a diagnostic shortcut and reserves the exact search qq.

## Shift-click test 4

Q3 displayed submission counts but no actions queued in the reported test. Ordinary selection worked. Q4 runs that normal animation, selection and hide sequence once per choice. After Hide it waits 350 ms and requests a fresh menu for the same world pick with a new client request ID. Changing target or Sim cancels pending reopening. No action is automatically repeated.

Test with a world object and simple actions without dialogs. Type qq quickly in empty search to enable Q4 ON. Select an action, check the game queue, then wait for a fresh top-level menu at the previous position. Repeat and check both actions. Toggle qq off to finish normally. This test does not preserve search or category, reopen inventory menus, or change Shift detection.

## Shift-click test 5

Q4 queued successfully but moved the menu and reset navigation. Q5 keeps the existing display and category stack while sending the selection and HidePieMenu messages. A fresh choices response supplies IDs for later clicks. The displayed choices remain a snapshot. Missing, disabled or ambiguous matches are rejected. Reopen normally to see newly available choices.

Enable qq on an empty search, enter a nested group and select an action. Wait for Q5 ... to clear, then select another. Check actual queued actions, position, subgroup, Back, search and Escape. A refresh taking over five seconds closes the display. Shift detection is unchanged. The game may still hide the widget during the refresh.

## Shift-click test 6

Start with qq off. Open a regular menu, then press Shift, move onto an action and click. Q6 Key indicates a keyboard event, Q6 Mouse indicates a modified pointer move, and Q6 Game indicates a shortcut callback. The shortcut alone arms one selection for up to 1.5 seconds because that callback has no key-up flag. If no release is delivered a quick click after releasing Shift can still queue. Try a second click while holding Shift, then release and click normally. The qq toggle remains available. The Q5 tag is the last in-game verified queue implementation.

## Shift-click test 7

Q6's input paths produced no visible indicator in testing. Q7 adds an optional [Windows Shift relay](shift-helper/README.md). The package still supports qq by itself. The helper is built separately from project.py. The release includes the helper source and tests.

### Search input probe (Q7.1)

PieMenuMain.Initialize hooks KEY_DOWN to OnKeySpam and KEY_UP to OnKeyPress on mcInput.textField. AlwaysHandleSearch focuses the input. SetTriggerMode registers T or Enter through InputActionManager for manual activation. TextInput.handleTextChange updates text on CHANGE. OnKeyPress reads the resulting text, handles qq and qk immediately, and normally restarts a 260 ms timer for filtering. Typed text and standalone Shift delivery are separate questions.

With the relay stopped and an empty active search, quickly type qk. Keys replaces the prompt. Tap Shift, tap A alone, then hold Shift and tap A. D and U indicate down and up, followed by keyCode and + for shiftKey true or - for false. Note the result before releasing Shift. Escape exits the menu. The probe only displays the latest event pair locally. It temporarily takes over search for this menu.

## Shift-click test 8

Package only. Uses Q5 queue logic with qq. Q7.1 testing showed that typing a letter with Shift changes the keyboard event modifier flag, while pressing or releasing a modifier alone produced no visible search-field event. The Scaleform InputDelegate consumes the same stage keyboard events. A last-seen letter modifier cannot reliably establish whether Shift was released before the next click.

Q8 checks original mouse-down and mouse focus-change signals before the button handler. Type qk quickly in an empty search. Directly click an enabled interaction without Shift and then Shift-click it, holding Shift through release. In probe mode the interaction is suppressed. D is stage mouse-down, B the button press, F the focus change if present, U mouse-up, C click. Each plus indicates that event reported Shift. Compare the two strings. Exit with Escape. Q8 records U and C for diagnosis only. No Windows helper is used.

## Shift-click test 9

Q8 returned D- B- U- C- both ways. Q9 adds a separate qj test of the game shortcut manager with the search field unfocused. Use Always On search, type qj quickly and note the initial registration count. Press T, Shift+T, click an interaction, then Shift-click it. The label collects unique results. T and K are the plain and shifted keyboard controls. M and X are plain and shifted candidate mouse bindings (code 1, experimental). S indicates Shift alone. Registration does not prove delivery. Escape closes the probe and removes the bindings. qk now uses Y and N for modifier flags. qq continues to toggle normal queue mode.

## Test 10 — middle-click queueing

With qq off, press the mouse wheel on an enabled interaction. The button and radial hit area handle the raw middle-button press before the ordinary left-button filter or stage dismissal. Both use the same queue submission and refresh path as qq. This does not toggle qq. Middle presses on category buttons or disabled interactions do nothing. Use left-click for navigation or to select and close normally.

Test a repeatable action twice in a subgroup, waiting for each refresh, then another action. Verify the actual game queue, navigation and final ordinary click. The world-object and inventory limitations from test 5 still apply. If the menu closes or nothing happens, type qk into empty search and middle-click a button directly. M3 means the raw handler recognized the press. Escape exits the probe.
