# V2 · Standalone checks

Each game owns its source, tests, launchers, templates manifest and packaging helpers. Identical local copies of a script or WebRTC library can be changed independently. The shared checkout provides the optional version selector, downloaded Godot tools and local build output.

## Check paths

Run `python v2/tooling/check_isolation.py v1 v2` from the repository root with Python 3.9 or later. With only V2 present, omit both folder arguments. The [checker](../../../tooling/check_isolation.py) flags literal cross-version paths in source and configuration, plus links that resolve outside the selected tree. Dynamic paths also need an isolated build.

## Check a clean build

1. Copy one complete version folder into an empty parent. Omit generated `.godot/` caches. For V2, the minimum desktop build needs `v2/game`, `v2/scripts`, `v2/tooling` and `v2/concepts/round-2`. Keep all concept inputs for Blender work.
2. Run the matching setup and release scripts from that parent with a fresh test profile. The [V2 build guide](../../../game/README.md#desktop-builds-and-releases) lists the flags. On Windows, use `.\v2\scripts\powershell\setup-godot.ps1` then `.\v2\scripts\powershell\release.ps1 windows`. Inspect export logs and verify the ZIP checksum.
3. Repeat in a second empty parent with the other game’s own setup and release scripts. Keep the two profiles separate. Check that each package starts without access to the other tree.

## Windows launch with Smart App Control

With Smart App Control on, extract the complete Windows ZIP into a fresh folder. Check the EXE with `Get-FileHash` against the [Windows release template](../../../tooling/shared/templates.sha256). Launch the game and join a WebRTC room. Check [Code Integrity events](https://learn.microsoft.com/en-us/windows/apps/develop/smart-app-control/test-your-app-with-smart-app-control#checking-event-logs) for event 3077 during both steps. In the event details, check the policy name and blocked file. The process loading a DLL can differ from the file Windows blocked.

On 25 December 2026, one Windows PC running `VerifiedAndReputableDesktop` blocked the original v2.1.1 EXE (SHA-256 prefix `D786890B77D0`). A playtest with the stock Godot 4.8 EXE (`582330ED96D4`) and the same 12 other files opened the game window and connected a local WebRTC host and guest. Neither step produced a game block event. Repeat the check on each affected PC.

## Multiple displays on macOS

[Godot 4.8](https://github.com/godotengine/godot/blob/4.8-stable/platform/macos/display_server_macos.mm#L262-L287) hides a screen-sized borderless window when the app loses focus. The [display checks](../../../game/tests/microphone.gd) verify that V2 requests borderless maximization with multiple displays. Check actual focus changes in the exported Mac app.

1. Extend the desktop across two displays. If possible, pair a Retina display with a standard display. Move the game to the second display and press **F11** at Home.
2. Click and type in another app on the first display. Check that the game stays visible on the second display and the other app keeps keyboard focus. The menu bar and Dock may remain visible.
3. Click back into the game and press **F11**. Check the original window size and position. Repeat on the first display using **Settings → Graphics → Display → Borderless fullscreen**, then relaunch with that setting saved.
4. Launch with one display and check that **F11** still fills the whole screen.

## Discord voice on macOS

The [microphone test](../../../game/tests/microphone.gd) checks window geometry and game voice controls. Use the exported app on a Mac to check Discord with the game in focus.

1. Keep the game's microphone permission denied and **Settings → Audio → Microphone** off. Start a Discord call and confirm the other person can hear you before opening the app.
2. Open the app from Finder. Speak while playing in **Windowed**, then **Borderless fullscreen**, then **Windowed** again. Check both directions of the call after each change. Relaunch with borderless selected and repeat.
3. From a window, use the green macOS button to compare native full screen. If voice drops there, repeat with [Game Mode turned off](https://support.apple.com/en-us/105118) while still in full screen. Keep the Discord input device and voice mode the same throughout.

## Check simultaneous hosts

Run each game’s `tests/network.gd` with one host and one guest per game. Use the same room code in both. Pass `--room=V2TEST05 --host --no-impact --tuning=quick` after the argument separator on each host, then `--room=V2TEST05 --join=127.0.0.1 --expect-quick` on its guest. Repeat with `--rtc` on all peers and `KO_ICE_SERVERS=[]` for local WebRTC. Wait for each host to report readiness before starting its guest.

Expect zero exit codes, no engine errors and one catch per peer. V2 reports weapon use as well. Direct hosting uses UDP 39126 for V2 and 39125 for the original game. Local signaling uses TCP 9081 and 9080 respectively. The [room fixture](../../../game/tests/public_room.gd) checks public discovery locally. Internet routing, NAT traversal and voice chat require separate testing.
