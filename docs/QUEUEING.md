# Queueing and inventory findings

The working implementation keeps the visible menu in place while the game refreshes its interaction choices. The two main classes are [PieMenuBase.as](../src/scripts/widgets/Gameplay/PieMenu/PieMenuBase.as) and [PieMenuMain.as](../src/scripts/widgets/Gameplay/PieMenu/PieMenuMain.as).

## How a middle-click works

1. `OnQueuePress` catches the middle button on a menu button or its radial hit area, before the normal left-button filter or stage dismissal. It ignores disabled options, categories, and presses during a refresh.
2. `QueueButton` marks the selection and dispatches the usual selection event without animating the buttons out.
3. `OnOptionSelected` sends `interactions.select` and `HidePieMenu`. The queue branch in `Hide` preserves the displayed buttons, category stack, and search field.
4. After 120 ms, `RequestFreshMenu` requests choices for the same target with a new client request ID. The response supplies fresh interaction IDs without redrawing the menu. If the refresh times out after five seconds, the menu closes.
5. For subsequent clicks, `ResolveChoice` matches the displayed action by affordance ID, target IDs, and localized label. Missing, disabled, or ambiguous matches are rejected. The displayed choices remain a snapshot until the menu is reopened.

## Inventory support

Personal and container inventories use `OpenPieMenuWithObjectId`. Both supply an item ID. The container ID can be null for a Sim’s own inventory. The refresh keeps the original item and container arguments and changes only the request ID. Middle-click skips `CloseObjectInventory` while a refresh is pending. A regular left-click keeps the original closing behavior.

The game can stop offering an action when an item moves or is consumed. Refreshing the same item avoids silently selecting a different item in the stack.

## Prototype results

The Q numbers refer to development builds. The released package has no diagnostic shortcuts or queue toggle.

| Build | What we learned |
| --- | --- |
| Q1–Q2 | Shift-click initially closed the menu. The radial area could drop modifier flags when forwarding a press. Forwarding Shift and tracking keyboard events did not resolve detection. |
| Q3 | The temporary `qq` toggle isolated selection from Shift detection. Reusing the menu reference without the normal hide sequence increased the submission counter, but no actions entered the game queue. Ordinary clicks worked. |
| Q4 | Completing normal selection and reopening the menu after 350 ms queued actions. The menu moved toward the cursor and lost its subgroup. |
| Q5 | Retaining the displayed tree while refreshing the game’s choices preserved the menu position, search, and navigation in game. |
| Q6–Q9 | [Input tests](SHIFT-INPUT.md) found no reliable package-only Shift-click signal. |
| Q10 | The code handled both button and radial presses. Middle-click queueing worked in game. The temporary diagnostics and `qq` toggle were removed for release. |

The [first release](https://github.com/v3377/Tmex-SmarterPieMenu-V337-Addendum/releases/tag/mouse3-queue-clean) introduced middle-click queueing for Sims and world objects. The [inventory release](https://github.com/v3377/Tmex-SmarterPieMenu-V337-Addendum/releases/tag/mouse3-queue-inventory) extended it to personal and container inventories. Both were tested in game.
