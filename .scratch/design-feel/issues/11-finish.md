# 11 · Unify menu feedback and typography

Status: needs-triage
Claimed by: Unclaimed
Resolution: Open

## Player impact and evidence

Home uses orange focus, the lobby uses cyan and Comfort uses lime. Practice gives both selection and Start a lime fill. School wraps 4 m/s across two lines. Hacker splits 5 s between lines. The lobby explains a disabled launch at the bottom, away from the button. Controls places related actions across rows.

[Reference frame](../frames/school.png) · [hangar.gd:81](../../../game/hangar.gd#L81) · [session_menu.gd:88](../../../game/session_menu.gd#L88) · [flight_panel.gd:27](../../../game/flight_panel.gd#L27) · [controls.gd:214](../../../game/controls.gd#L214) · [range_lessons.gd:7](../../../game/range_lessons.gd#L7)

## Proposed change

Use a consistent focus outline with corner marks, a persistent selected indicator, and lime fill for the main action. Group bindings by movement, combat, communication and menus. Keep units together and put launch requirements beside Launch. Try an 80–120 ms highlight fade with immediate input and a reduced-motion path.

## Acceptance check

Review every focus path with a pad and keyboard. Verify focus is distinct from selection in grayscale. Check longest class text, units, remaps and failure messages. Navigation must work during transitions.

## Comments
