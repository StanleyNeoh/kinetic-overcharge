# Kinetic Overcharge • Pursuit prototype

Extract the whole archive, keep the executable and PCK together and launch KineticOvercharge. The game opens on the starting runway. Follow the lime gate. The timer starts as you leave the start. Pass through all eight gates in order. Best time lasts for the session.

## First flight

Run with W. Jump with Space, look slightly up and press V to accelerate. Tap Shift to open the wings. Hold Alt while turning to steer, then release Alt to look around freely. Watch the cyan flight-path marker. The curved meter shows wing alignment. A hollow arc means the wings are folded.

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
| R / T | Restart course / toggle damage-free solo practice |
| F / H | Switch field of view / hide or show controls |
| Esc | Session menu and quit |
| G / X | Host toggles tag / swaps pursuit roles |

Choose Controls in the session menu to change a key or mouse button. Select an action, then press the new input. Esc cancels capture and always opens the session menu in flight. Slide and air brake can share a button or use separate ones. Invert wing lock to steer by default and hold to release. Save applies the layout across launches. Defaults restores the original layout when saved.

A high-speed head-on impact can kill you. Glancing contact preserves speed along the surface. Practice disables impact damage. After three seconds outside, training returns you to the last cleared gate or the start. Runs using training are marked assisted and cannot set a best time. Disable training and restart for a clean attempt. In normal play, death or a boundary timeout restarts the course.

## Gamepad

Use the left stick to move and the right stick to look. A jumps, B slides or brakes, RB toggles wings and LB locks wings to your view. RT gives a rear blast and LT gives a forward blast. Press Y to restart. Open Controls → Gamepad to remap inputs or cycle the turn rate and dead zone.

Press Start for the session menu. Navigate with the D-pad, confirm with A and go back with B. Confirm on the server address or room code to open the on-screen keyboard. Clear replaces the existing text with an empty field. Choose Aa to switch letter case, Done to apply or B to discard. Move down to Join room and confirm. You can also type directly into either field with a physical keyboard.

## Two pilots

For LAN play, press Esc, enter a matching private room code on both machines and select Host on this PC on one. On the guest, replace 127.0.0.1 with the host’s LAN address and select Join room. The host can toggle tag with G. Come within two metres with a clear path to register a catch, then separate before trying again. X changes the hunter and resets the count.

For separate networks, a reachable server must be available on UDP 39125. A Linux host can run the following from the extracted folder. Replace the example code.

    ./KineticOvercharge.x86_64 --headless -- --server --room=example

Both players use Join room with the server address and matching code. The first guest controls G and X. The server starts in tag mode. This prototype uses direct ENet connections. It has no managed relay, lobby discovery or NAT traversal. Use trusted test networks and a throwaway room code. The menu does not pause online play.

## Scope

This is a movement test with original greybox geometry. There are no classes, weapons or team matches. The arena and motion tuning are experimental. The room code is a session check and does not provide encrypted authentication.

Built with Godot 4.8. See Godot-Licenses.txt in the release archive.

### Compare practice movement

Launch with `scripts/godot.sh -- --tuning=baseline` (default) or `scripts/godot.sh -- --tuning=quick`. Quick raises rear blast from 16 to 18 m/s before modifiers. The practice HUD shows the preset and rear blast strength. A room uses its host’s preset until you return to solo training.

Run `scripts/test.sh --movement-only` to replay both presets twice. Hold forward from spawn, jump at tick 20, boost at 21 and deploy wings at 32 (ticks start at zero). The finish is the first gate’s Z plane. Each `build/logs/route-*.log` records the Git build, settings, time in seconds, final speed in m/s and endpoint in metres. Repeat runs must agree within one tick (1/60 s), 0.01 m/s and 0.01 m.

### Review a two-pilot chase

Launch the host or dedicated server with `--no-impact` after the Godot argument separator `--` to disable collision damage for both pilots. Restart without the flag for normal impacts. Leaving the arena for three seconds still returns a pilot to spawn. Only solo training restores checkpoints.

In tag, an unobstructed pass within 2 m scores once until separation. Swapping roles or toggling mode clears the tag tally. Both peers log `CHASE` lines with seconds since hosting and pilot numbers in join order. For a swap or mode change the number identifies the newly assigned hunter. Start a new record after a disconnect as pilot numbers can change.

Copy the [trial sheet](.scratch/private-playtest/trial.md) for each run. Match times to the host clock and add the route and each pilot's observation. Mark a disengagement when someone escapes and the chase ends. Mark a reversal only when the defender gains positional advantage and begins pursuing. No automatic event establishes a reversal.
