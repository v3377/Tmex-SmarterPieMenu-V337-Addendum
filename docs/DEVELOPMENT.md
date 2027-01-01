# Building and editing Smarter Pie Menu

The project contains decompiled ActionScript 3. Some variable names were generated during decompilation. The original comments and authoring project are unavailable. Many classes are shared game and UI dependencies.

## Setup

Extract [TwistedMexi’s original v2.0 package](https://www.patreon.com/posts/smarter-pie-menu-83099506) alongside the repository. The builder checks the original file’s SHA-256 and uses it as the template for each build.

```text
parent/
├── Tmex-SmarterPieMenu-V337-Addendum/
│   └── project.py
└── TwistedMexi's Smarter Pie Menu v2.0 Official/
    └── Tmex-SmarterPieMenu.package
```

## Make a change

Open [PieMenuMain.as](../src/scripts/widgets/Gameplay/PieMenu/PieMenuMain.as). For a first check, change the prompt in HandleEnableSearch, save, then run this command from the repository root using Python 3.9+ and Java on PATH. The tested versions were Python 3.14 and OpenJDK 25. On Windows you can use py instead of python3.

    python3 project.py build

The output is `dist/Tmex-SmarterPieMenu-V337-Addendum.package`. Only use the output after a successful build. Check the re-decompiled changed classes in build/review against your edits. That folder may contain files from earlier builds. The compiler can rename locals or change semantics. Test in game with only one copy of this UI override installed. Check opening a pie menu, typing a partial match, clearing it, entering a category, going back and closing the menu. Keep the original outside Mods for rollback.

## Where to edit

Under src/scripts/widgets/Gameplay/PieMenu/

- PieMenuMain.as → HandlePieMenuSearch lowercases labels and applies substring matching. It clears categories for fewer than 10 matches and for single results in a category.
- PieMenuMain.as → SetTriggerMode and AlwaysHandleSearch control T, Enter and automatic focus. SettingsChangeSearchMode functions save the preference.
- PieMenuMain.as → SetFontSize scales large text by 1.25 and adjusts its position. Keep the reverse offsets in sync.
- [PieMenuBase.as](../src/scripts/widgets/Gameplay/PieMenu/PieMenuBase.as) → UpdateOptionButtons sorts options. CalculateSizeAndPosition handles layout. Button click handlers send focus messages.
- assets/piemenu_I1.dds is the separate 46×46 texture. Preserve the 128-byte header and pixel format.

## Reproduction and limits

    python3 project.py test

Run on a clean extraction. This checks a byte-for-byte rebuild, then changes the prompt in a temporary copy, imports the class, repacks both resources, reads the package back and checks the decompiled prompt. It leaves dist and your source untouched. It does not test the game runtime.

To repeat extraction in a fresh directory, copy project.py and tools/ffdec.zip into the same relative layout beside the original folder and run python3 project.py extract. Existing project files are protected. The tool archive is [JPEXS FFDec CLI 26.7.0](https://github.com/jindrapetrik/jpexs-decompiler/releases/tag/version26.7.0) with licenses inside. FFDec may report that external movie imports were ignored. Those dependencies are supplied separately by the game.

The DBPF index has two zlib resources, DDS 00B2D882-00000000-987A62FD4E4EF301 and Scaleform GFX 62ECC59A-00000000-F335C695884B7E64. The builder preserves resource keys and unchanged compressed blocks. It compares existing .as files with baseline/scripts.json, imports only changed classes into the original movie, and updates lengths and offsets. Keep baseline unchanged. baseline/piemenu.gfx is for inspection. Editing it has no effect on builds. Adding or removing classes and rebuilding the timeline are outside this workflow.

## Test the current build in game

Start with an empty queue. Middle-click a repeatable interaction twice, then another one in the same subgroup. Check the Sim’s actual queue after each press. Confirm that the menu stays anchored, Back works, and a final left-click closes the menu. Repeat from filtered search results, a Sim’s inventory, and an open container. Check that Escape and right-click dismiss the menu.
