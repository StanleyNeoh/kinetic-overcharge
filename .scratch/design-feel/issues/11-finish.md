# 11 · Unify menu feedback and typography

Status: ready-for-agent
Claimed by: Codex
Resolution: Closed as consolidated. Outstanding checks moved to [final playtest #45](../../private-playtest/issues/45-final-playtest.md).

## Player impact and evidence

Home uses orange focus, the lobby uses cyan and Comfort uses lime. Practice gives both selection and Start a lime fill. School wraps 4 m/s across two lines. Hacker splits 5 s between lines. The lobby explains a disabled launch at the bottom, away from the button. Controls places related actions across rows.

[Reference frame](../frames/school.png) · [hangar.gd:81](../../../game/hangar.gd#L81) · [session_menu.gd:88](../../../game/session_menu.gd#L88) · [flight_panel.gd:27](../../../game/flight_panel.gd#L27) · [controls.gd:214](../../../game/controls.gd#L214) · [range_lessons.gd:7](../../../game/range_lessons.gd#L7)

## Proposed change

Use a consistent focus outline with corner marks, a persistent selected indicator, and lime fill for the main action. Group bindings by movement, combat, communication and menus. Keep units together and put launch requirements beside Launch. Try an 80–120 ms highlight fade with immediate input and a reduced-motion path.

## Acceptance check

Review every focus path with a pad and keyboard. Verify focus is distinct from selection in grayscale. Check longest class text, units, remaps and failure messages. Navigation must work during transitions.

## Comments

2026-12-18 — Home, Practice and School distinguish a cyan focus outline from a persistent selection bar and lime main action. Numeric units stay together, including the slash in m/s. No animation delay was added. game/tests/first_flight.gd exposed the focus, selection and unit issues in build/overnight/first_flight.R7GCBk98 and passed in vXtFGCaE. The first rendered School screen still split m/s after the slash. Adding a word joiner fixed the split in the 1280×720 flight2 rerun. The School and Hacker captures keep 4 m/s and 5 s together. This pass covers those three menus only. The full keyboard, pad and grayscale review remains open.

2026-12-18 · Focus returns to the opener, prompts follow device changes and units are explicit. Grayscale pad navigation across transitions still requires review. See [follow-up evidence](../../overnight/followup.md).

2026-12-18 — game/tests/menu_navigation.gd checked directional reachability and viewport bounds for 504 visible focus targets across repeated screen visits, with actual key and pad events on the paths through Home, Settings, Controls, local lobby, Practice, Free World pause and School. build/overnight/menu_navigation.7ZbqO6FJ passed. With --focus-only under Xvfb and Mesa at 1280×720, build/followup/focus.zPWYXdAV contains six captures. Each pair shows the selected row and a different focused row. Sampled luminance contrast against the row fill was 9.34 to 1 for the left selection bar and 10.80 to 1 for the upper focus outline on Home, Practice and School. A shutdown warning in focus.0uxrNhuN cleared after allowing time for teardown. This measures the sampled pixels and focus paths only. A physical controller and visual review of all failure states remain open.

- 2026-12-18. [Windows ko-27 test record](../../overnight/windows-acceptance.md). Menu navigation and rendered class selection passed on Windows. Physical focus navigation and full visual review of error states remain open.

- 2026-12-18. [Windows recovery layout](../../overnight/package_errors.gd) passed 61 cases per window at 960×540, 1280×720 and 1920×810 on the extracted PCK beginning 633ca49f. Each of 30 injected messages restored focus in both Join and Create. The initial check flagged 13 pixels of empty label space left by a longer prompt. The rendered invalid-code line clears the field and a simulated click six pixels inside its upper edge focused it. Logs are in build/covered-return/errors-*.log. These checks cover room failures. Physical controller review remains on hold.
