# Add match-wide push-to-talk
Status: ready-for-agent
Claimed by: Codex
Resolution: Closed

Add a distinct binding in `game/controls.gd`. In `game/communications.gd`, carry the selected channel through the first and subsequent audio packets. Have the host validate the sender and route each packet to the appropriate audience. Support spectators without assuming they have a team slot. Keep existing packet limits and exclude the sender from playback.

## Acceptance checks

- Extend `game/tests/communications.gd` with host, teammate, opponent and spectator coverage. Verify match voice in both directions, including outside team modes. Team voice stays private.
- Pressing both keys must never broaden a team transmission. Release, loss of focus, text entry and disconnect stop transmission. No queued team audio leaks into match voice.
- Verify channel and speaker indicators, rebinding, and microphone playback on separate clients. Update HUD help, PLAY.md and README.md.

## Comments

B speaks to the match. V stays private to teammates. Loopback tests cover host, guest and spectator routing with generated audio samples.
