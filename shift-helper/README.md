# Q7 Windows test

Close The Sims 4. Replace the previous Smarter Pie Menu package in Mods with the included package. Keep ShiftRelay.exe outside Mods and launch it normally. Leave its console open while playing. Close it to stop. No installation or admin rights required. The executable is unsigned.

Open a pie menu normally with qq off and search empty. Hold Shift and check for Q7 Shift. Select two actions, letting each refresh finish. Release Shift, check for Q7, and use an ordinary click to finish. If this fails, check whether the console showed game focus and Shift held/released. The qq shortcut works without the helper.

The helper checks the foreground process and polls only Shift while a supported Sims 4 window is focused. It posts F13 to that window when held and every 250 ms, and F14 on release. This happens even outside the pie menu while playing, so avoid other game bindings for these keys. The menu expires the signal after 850 ms if release is lost. No network, startup changes, or file logging. Delivery of posted messages depends on how the game handles input.

To rebuild from this folder with Go 1.22 or later on Windows x64, run

    go test .
    go build -trimpath -buildvcs=false -ldflags="-s -w" -o ShiftRelay.exe .

Q7.1 optional package-only test: before running the helper, quickly type qk into empty search. When Keys appears, try Shift alone, A alone, and Shift+A. D and U are key-down and key-up. + means the event reported Shift. Escape closes the probe menu.
