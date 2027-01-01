# Shift-click input investigation

The tested input paths did not reliably report Shift while clicking inside an open pie menu. The released package uses [middle-click queueing](QUEUEING.md). The following shortcuts and indicators belonged to experimental builds only.

## Early input tests

- **Q1–Q2** tracked Shift on the stage and forwarded the radial area’s modifier to its synthetic mouse event. The Q2 label appeared, but the Shift indicator did not.
- **Q3–Q5** added left and right Shift key codes and tested queueing independently with `qq`.
- **Q6** checked keyboard events, mouse movement, and the game shortcut manager. The shortcut callback had no release flag, so the experiment limited it to one selection or 1.5 seconds. None of the indicators appeared.
- **Q7** explored an optional [Windows Shift relay](../shift-helper/README.md). This experiment required an external process and was dropped when development returned to a package-only approach.

## Search field input

`PieMenuMain.Initialize` binds `KEY_DOWN` to `OnKeySpam` and `KEY_UP` to `OnKeyPress` on the search text field. Always On mode focuses the field automatically. Manual activation registers T or Enter through `InputActionManager`. The text field updates on `CHANGE`, and the key-up handler reads the resulting text and starts a 260 ms filtering timer.

The Q7.1 `qk` probe showed down and up codes and the Shift flag. Q8 added mouse-down (D), button press (B), focus change (F), mouse-up (U), and click (C). A plus meant Shift was reported and a minus meant it was absent.

## Evidence

- Q7.1 search probe showed a different Shift flag on A versus Shift+A. Standalone modifier presses and releases produced no visible search-field event.
- Q8 reported D- B- U- C- in both cases. The original stage mouse-down, menu button, mouse-up and click all reported false. No focus-change marker appeared. Preserving the flag on a synthetic button event cannot recover missing data at the stage.
- The follow-up qk test with Shift+A followed by clicks before and after releasing Shift did not yield a usable Shift signal. Typing a shifted letter first does not solve click detection.
- [ActionScript KeyboardEvent](https://airsdk.dev/reference/actionscript/3.0/flash/events/KeyboardEvent.html#shiftKey) and [MouseEvent](https://airsdk.dev/reference/actionscript/3.0/flash/events/MouseEvent.html#shiftKey) each expose shiftKey on the individual event. [Keyboard](https://airsdk.dev/reference/actionscript/3.0/flash/ui/Keyboard.html) has no documented general key-state polling method. The common [event-backed approach](https://stackoverflow.com/questions/2613196/check-keyboard-state-without-using-keyboardevent-in-as3) requires both press and release.
- Autodesk's [Scaleform integration guide](https://help.autodesk.com/cloudhelp/ENU/Scaleform-Help/scaleform_help/integration_tutorial/integration_game_engine/integration_processing.html) describes forwarding Shift with a keyboard event. The [native mouse event](https://help.autodesk.com/cloudhelp/ENU/Scaleform-Help/cpp_ref/00965.html) lists no keyboard modifier member. [MouseEventEx](https://help.autodesk.com/cloudhelp/ENU/Scaleform-Help/scaleform_help/as3_reference/mouseeventx_extensions.html) adds cursor, nesting and button indices. This is consistent with the observations. The documentation does not establish how the Sims 4 engine implements every input path.
- [InputDelegate.as](../src/scripts/scaleform/clik/managers/InputDelegate.as) populates keyHash via stage key events. A last-seen Shift flag from a letter can remain true after release, and there may be no letter event before a click.
- [PieMenuMain.as](../src/scripts/widgets/Gameplay/PieMenu/PieMenuMain.as) reads modShift from WorldPickUpEvent when opening the menu. That sample predates any change to Shift while navigating the menu. Using it for a later selection would also conflate opening the cheat menu with queueing.

A scan of the 618 scripts found 468 distinct literal names passed to CallGameService, CallUIService, AddMessageListener and RegisterServiceHandler. None identified a live modifier query. [LiveDragManager](../src/scripts/olympus/core/LiveDragManager.as) reads isOverUI from MouseFocusChanged, and [NavManager](../src/scripts/olympus/gamepad/NavManager.as) handles ShouldSendMouseLeftClick for navigation. These are examples of consumers, not a complete list of services implemented by the game.

## Q9 shortcut test

The `qj` probe removed search focus and registered six shortcuts. T and Shift+T were the keyboard controls. Code 1 was a candidate left-click binding, tested with and without Shift. The remaining registrations checked Shift alone with both modifier masks.

The display showed `Test 6` and then `TK`. Both keyboard controls fired. Neither mouse binding produced a marker, and no separate Shift callback was observed. This rules out the tested mapping under those conditions.

## Searching the game archive

Use `python3 scan_ui.py UI.package` to list candidate identifiers and resource IDs from the installed game UI. [SimsEdit](https://simsedit.com/ui-mods/gfx/gfx-intro/) describes this archive. The scanner reads the index and Scaleform resources only. Results include unrelated names and shared code, so verify promising identifiers against the relevant decompiled widget before proposing a change. The scanner is a development tool and never runs in game.

## Installed UI archive findings

The supplied UI.package has SHA-256 2af3ae3b74571293c3472a5434404b6d6c22c2bd58dbca501631255ce6c8ef4b. It contains 258 Scaleform movies. The bytecode scan read 258 ABC blocks and 1,076,359 method bodies including duplicated libraries. It produced 1,093 candidate methods. Repeated copies of the same libraries account for most matches.

- The installed PieMenuMain reads modShift on WorldPickUpEvent when opening the menu. It still sends interactions.select followed by HidePieMenu when choosing an item. The other world-pick consumer found, PhoneController, uses the event to dismiss its panel.
- The apparent live state variable _shiftKeyDown in the Scaleform ScrollBar is set and cleared by stage KEY_DOWN and KEY_UP when keyCode equals Keyboard.SHIFT. That is the same mechanism already tested. InputDelegate.readInput returns null.
- InputActionManager passes keyCode and modifiers to InputTrigger.FromKeyBinding. PlayerCheats checks a keyboard chord. The focus-navigation and text-editing code reads Shift on another key event. DragEvent and FlexMouseEvent copy event flags. None of these supplies a separate live Shift sample.
- HotkeyPress in TimeControlsMain is an audio cue. CASAPI's GetCatalogItemsSelectedWithModifiers concerns color swatches. The numeric matches were copies of InputDelegate.inputToNav, a navigation mapping.
- No verified package-only way to distinguish the two clicks emerged. The analysis covers the supplied UI scripts, not every possible native game service. A scanner hit does not demonstrate that the game forwards an event at runtime.

### Reproduce locally

From the repository root with FFDec unpacked and a JDK (tested with Java 25), use Bash. The pipe carries binary data.

    mkdir -p build
    python3 scan_ui.py UI.package
    python3 scan_ui.py --abc UI.package | java -Xmx1g -cp 'tools/ffdec/ffdec.jar:tools/ffdec/lib/*' tools/InspectInput.java > build/modifier-hits.txt

The report lists resource group and instance, method index, match type and referenced names. The Java pass scans named bytecode operands and selected integer constants in keyboard-related methods. Dynamic names, computed values and native implementations can escape that filter. The first pass also searches raw strings such as modShift. Keep the archive and extracted game code out of source control.
