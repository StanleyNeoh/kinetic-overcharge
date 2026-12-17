# Multiplayer quality of life

Walk a host and guest through creation, invitation, join, play, interruption and recovery. Separate local room creation from successful publication. Show progress and allow cancel. Ignore a late success from a canceled attempt.

| Failure | What the player needs |
|---|---|
| Invalid or expired code | Editable entry and a clear route to a fresh code |
| Version mismatch or full room | Specific reason and a useful next action |
| Signaling interrupted | Explain whether the current match still works and whether new guests can join |
| Guest disconnected | Bounded retry or explicit rejoin, status of reserved slot, clean exit |
| Host lost | State whether the session ended or transferred. Offer recovery supported by the transport. |

After rejoin compare identity, side, role, life state, score, chat channel and mute choices. Avoid duplicate pilots or an extra life. Explain who hears team and match voice. Stop transmission on focus loss or departure. Check leaving as host separately from leaving as guest.

Use isolated local peers for repeatable checks. Log state transitions without publishing private codes. Label packet simulation, local loopback and separate-network play distinctly. Only the last establishes reachability between those networks.
