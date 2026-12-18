# 07: Fly the course with a controller

**What to build:** As a controller player, I want to navigate menus and fly with a gamepad, so that I can join a chase without a keyboard.

**Blocked by:** 06 Rebind movement controls

**Status:** ready-for-human

**Resolution:** Closed as consolidated. Outstanding checks moved to [final playtest #45](45-final-playtest.md).

**Parent:** [Private playtest spec](../spec.md) · Story 7

## Acceptance criteria

- [x] Provide remappable movement, view, wings, braking, both boosts and menu actions with sensitivity and dead zone settings.
- **Moved to #45.** Demonstrate a lap, a return flick and a reconnect without stuck input. Record comfort issues separately from physics changes.

## Comments

- Godot 4.8 Linux on task07 from 0ffed2b. scripts/test-gamepad.sh exercised Start, D-pad navigation, Resume without jumping, left stick movement, a full right-stick turn for 30 ticks and return for 30 ticks (residual yaw under 0.001 radians). Simulated disconnect while moving and turning cleared both inputs. After reconnect, A, RB and RT produced deployed wings and velocity (0.02, 3.17, -14.79). Remapping jump to X, turn to 450°/s and dead zone to 25% ignored 23% deflection and turned 90° in 12 ticks at full deflection. scripts/test-controls.sh passed. Both controls pages fit the Linux 1280×720 window with the session title and footer hidden.
- Hardware pending. Record Windows build, controller model, eight-gate lap time, return flick and unplug/reconnect with sticks held. Record drift, reach and turn comfort separately. No pilot physics changes.
- Controller-only join entry on task07 from 98d058a. Linux Godot 4.8 gamepad test entered 10.0.0.2 and a mixed-case test code, cancelled a clear, reached Join room and verified direct keyboard typing on the same field. The on-screen keyboard fits 1280×720. This checks input through join selection. A live two-machine controller session still needs verification.

- Automated lap on Linux, Godot 4.8, game revision `395f43b`. `scripts/test-gamepad.sh` now steers from spawn through all eight gates using the default synthetic right stick, A, shoulder buttons and trigger. An initial route missed gate four on its first approach and later ended in a fatal collision. Delaying jump by one tick and aiming through the west side of gate four produced three consecutive clean finishes at 15.93 seconds. This leaves physical drift, ergonomics and native reconnection pending.
- Build `4a007db` repeated the simulated eight-gate lap in 15.93 s with no deaths. The physical controller checks above remain open.
- 2026-12-16 13:53 UTC, Windows build 26300, Godot 4.8 Standard headless. Tested an isolated copy of the `4a007db` source with separate user data. The first sandboxed import could not read the Windows root certificate store. The retry imported cleanly. `scripts/controller_lap.gd` at 60 fps cleared gates 1–8 in 15.93 s with zero deaths. `game/tests/gamepad.gd` passed join entry, menu navigation, Resume without jumping, stick turn and return, simulated disconnect/reconnect and remapping. Forward input cleared and flight resumed with residual yaw below 0.001 rad. Both scripts exited 0 without engine or script errors.
- Physical play remains pending. Windows reported only the Xbox synthetic gamepad bus in the connected controller query. A pilot still needs to test the packaged game with a physical pad and report the lap, return flick while gliding, unplug/reconnect, drift and comfort.
- 2026-12-16 14:03 UTC, Windows, local package `4a007db`. SHA-256 matched for the Windows ZIP, EXE and PCK. The isolated headless EXE logged a certificate store error and timed out after 15 s. A retry with certificate access exited 0 after 1,800 frames without a lap summary. The EXE lap remains unverified.
- 14:04 UTC, packaged PCK passed. The bundled Godot 4.8 editor loaded the verified PCK with `--main-pack` and ran `scripts/controller_lap.gd` headlessly at 60 fps with fresh user data. Synthetic gamepad input cleared gates 1 through 8 in 15.93 s with zero deaths and a recorded best of 15.93 s. Exit 0, no logged errors. The physical controller checks remain pending.

- 2026-12-16. Controller work is on hold at the owner's request. The synthetic lap above remains the last recorded run. No hardware result is available.

- 2026-12-18. [Windows ko-27 test record](../../overnight/windows-acceptance.md). Synthetic controller input completed eight gates in 27.2 seconds with zero deaths. The remap case passed. Physical reconnect, flick and comfort checks remain on hold.
