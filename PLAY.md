# Kinetic Overcharge • Pursuit prototype

Extract the whole archive, keep the executable and PCK together and launch KineticOvercharge. The game opens on the starting runway. Follow the lime gate. The timer starts when you move more than one metre from spawn. Pass through all eight gates in order. Best time lasts for the session.

## First flight

Run with W. Jump with Space, look slightly up and press V to accelerate. Tap Shift to open the wings. Hold Alt while turning to steer, then release Alt to look around freely. Watch the cyan flight-path marker. The curved meter shows wing alignment. A hollow arc means the wings are folded.

Tap V repeatedly to stack boosts. Each press costs 10 HP, even in practice. Boosting at 10 HP or less kills you and restarts the course. Go three seconds without boosting or taking damage to start recovering 25 HP per second.

B switches blast direction. A rear blast pushes you towards the crosshair. A forward blast pushes you away from it. Try a quick backwards glance before using the stronger forward blast. Open the wings along your direction of travel to coast. Open across it to brake. Cyan launch pads add altitude.

| Input | Action |
| --- | --- |
| Mouse and WASD | Look and move |
| Space | Jump, hold for repeat jumps, vault near low cover |
| Hold Space towards a wall | Wall run, release and press again to jump off |
| Shift / hold Alt | Toggle wings / steer wings with view |
| Hold Ctrl | Slide on the ground or brake while gliding |
| V or Mouse 4 | Boost |
| B or Mouse 5 | Reverse blast direction |
| Hold C | Temporarily invert the selected direction for a boost |
| Q / E | Rear / forward blast without changing the selection |
| Caps Lock (hold) | Walk |
| R / T | Restart course / toggle impact-free solo practice |
| F / H | Switch field of view / hide or show controls |
| Esc | Session menu and quit |
| G / X | Host toggles tag / swaps pursuit roles |

Choose Controls in the session menu to change a key or mouse button. Select an action, then press the new input. Esc cancels capture and always opens the session menu in flight. Slide and air brake can share a button or use separate ones. Invert wing lock to steer by default and hold to release. Save applies the layout across launches. Defaults restores the original layout when saved.

A high-speed head-on impact can kill you. Glancing contact preserves speed along the surface. Practice disables impact damage. After three seconds outside, training returns you to the last cleared gate or the start. Runs using training are marked assisted and cannot set a best time. Disable training and restart for a clean attempt. In normal play, death or a boundary timeout restarts the course.

## Gamepad

Use the left stick to move and the right stick to look. A jumps, B slides or brakes, RB toggles wings and LB locks wings to your view. RT gives a rear blast and LT gives a forward blast. Press Y to restart. Open Controls → Gamepad to remap inputs or cycle the turn rate and dead zone.

Press Start for the session menu. Navigate with the D-pad, confirm with A and go back with B. Confirm on the server address or room code to open the on-screen keyboard. Clear replaces the existing text with an empty field. Choose Aa to switch letter case, Done to apply or B to discard. Move down to Join room and confirm. You can also type directly into either field with a physical keyboard.

## Two pilots

**WebRTC on a trusted LAN** requires matching builds with the native WebRTC library. No account is needed. Press Esc on both PCs.

1. Host leaves the address at `127.0.0.1` and the code blank, then selects **WebRTC Create**. Share the displayed code and your LAN IP privately.
2. Guest enters the host’s LAN IP and code, then selects **WebRTC Join**. The host’s signaling service uses TCP 9080.
3. Host presses G to toggle tag or X to swap roles and reset catches. Come within two metres with a clear path to score, then separate. The menu leaves the chase running.

Across networks, both players can enter the same reachable signaling URL in the address field before creating or joining. A code alone cannot locate a host. Some networks also require a relay. See [WebRTC setup](SETUP.md#webrtc-rooms).

**Direct ENet** uses UDP 39125. On a LAN, enter the same temporary code on both machines. Select **Host on this PC** on one and **Join room** with the host’s LAN IP on the other. For separate networks, a reachable dedicated Linux server can run from the extracted folder with a throwaway code.

    ./KineticOvercharge.x86_64 --headless -- --server --room=example

Both players select **Join room** with the server address and matching code. Dedicated sessions start in tag mode. The first guest controls G and X.

## Scope

This is a movement test with original greybox geometry. There are no classes, weapons or team matches. The arena and motion tuning are experimental. The room code is a session check and does not provide encrypted authentication.

Built with Godot 4.8. See Godot-Licenses.txt in the release archive.

### Compare practice movement

Baseline is the default. Quick raises the rear blast from 16 to 18 m/s before modifiers. From the extracted folder, run `.\KineticOvercharge.exe -- --tuning=quick` in Windows PowerShell or `./KineticOvercharge.x86_64 -- --tuning=quick` on Linux. Launch normally to return to Baseline.

The practice HUD shows the preset and rear blast strength. A room uses its host’s preset until you return to solo training.

### Review a two-pilot chase

Launch the host or dedicated server with `--no-impact` after the Godot argument separator `--` to disable collision damage for both pilots. Restart without the flag for normal impacts. Leaving the arena for three seconds still returns a pilot to spawn. Only solo training restores checkpoints.

In tag, an unobstructed pass within 2 m scores once until separation. Swapping roles or toggling mode clears the tag tally. Both peers log `CHASE` lines with seconds since hosting and pilot numbers in join order. For a swap or mode change the number identifies the newly assigned hunter. Start a new record after a disconnect as pilot numbers can change.

Copy the [trial sheet](.scratch/private-playtest/trial.md) for each run. Match times to the host clock and add the route and each pilot's observation. Mark a disengagement when someone escapes and the chase ends. Mark a reversal only when the defender gains positional advantage and begins pursuing. No automatic event establishes a reversal.
