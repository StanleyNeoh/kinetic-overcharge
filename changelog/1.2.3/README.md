# Kinetic Overcharge 1.2.3

## Flight and wall running

- Hold **Space** on keyboard or **A** on controller to jump and glide. Aim to steer and release to fold your wings. The separate wing toggle and free look controls are gone.
- Keep holding jump as you pass a wall on either side. Within 0.9 m, you automatically start a wall run if you’re moving at least 6 m/s along the wall. You can keep looking ahead.
- Hold jump past the edge to resume gliding. To kick away, release and press jump again within 0.16 seconds.
- **Ctrl** crouches on the ground. **Shift** or **RB** sprints. The training range and controls menu now teach the new bindings.

## Multiplayer

Hosts and players need the same build. The movement protocol changed in 1.2.3.

## Private playtest build

The [ko-27 candidate](../../.scratch/private-playtest/release.md#build-identity) includes these changes after the initial 1.2.3 release. [Field testing](../../.scratch/private-playtest/issues/45-final-playtest.md) is still pending.

- **First flight and controls.** A guided takeoff introduces sprint, boost, glide and landing. Mouse turn distance stays consistent across window sizes. Menus distinguish focus from selection, and controller prompts follow the active device.
- **Combat and objectives.** Held laser fire follows simulation timing. Flag pickups resolve before scoring so a simultaneous theft blocks capture on either side. The HUD explains blocked captures, lethal boosts and protected hits.
- **Respawns.** If enemies cover both faces of the launch wall, returning players can use an unoccupied, sheltered ground lane. Opening positions stay the same. If every lane is watched, the game uses the best available deck position.
- **Teams and results.** Lobbies show projected lives. Results show the score, deciding rule, capture credit and available actions for players and spectators. Hosts can replay or return everyone to the lobby.
- **Connections and voice.** ENet repairs incomplete team updates and refreshes the roster after membership changes. A listener’s mute follows the returning player’s reserved seat. Remote wall runs now display the correct pose.
