# Kinetic Overcharge 1.3.0

## Flight, combat and multiplayer

- **First flight and controls.** A guided takeoff introduces sprint, boost, glide and landing. Mouse turn distance stays consistent across window sizes. Menus distinguish focus from selection, and controller prompts follow the active device.
- **Combat and objectives.** Held laser fire follows simulation timing. Flag pickups resolve before scoring so a simultaneous theft blocks capture on either side. The HUD explains blocked captures, lethal boosts and protected hits.
- **Respawns.** If enemies cover both faces of the launch wall, returning players can use an unoccupied, sheltered ground lane. Opening positions stay the same. If every lane is watched, the game uses the best available deck position.
- **Teams and results.** Lobbies show projected lives. Results show the score, deciding rule, capture credit and available actions for players and spectators. Hosts can replay or return everyone to the lobby.
- **Connections and voice.** ENet repairs incomplete team updates and refreshes the roster after membership changes. A listener’s mute follows the returning player’s reserved seat. Remote wall runs now display the correct pose.

## Playing together

Use matching 1.3.0 builds for every player and server. This release uses the ko-27 network protocol. Compare the revision in `BUILD.txt` and verify each ZIP against its own checksum.

See the [private build guide](../../.scratch/private-playtest/release.md#build-identity). The [final playtest](../../.scratch/private-playtest/issues/45-final-playtest.md) remains open for physical devices, players on separate networks, relay gameplay and experienced team matches.
