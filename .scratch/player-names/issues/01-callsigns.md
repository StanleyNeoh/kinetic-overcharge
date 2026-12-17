# Editable player callsigns
Status: ready-for-agent
Claimed by: Codex
Resolution: Closed

Let each player edit their own display name in Settings and the lobby. Save the choice locally. Keep network identity, permissions, team assignment and scores tied to stable IDs.

## Acceptance checks

- The host validates changes for the sender only. Trim whitespace, reject control characters, display markup literally and distinguish duplicate callsigns. Blank names revert to a numbered Pilot fallback.
- Verify host, guest, spectator and late joiner see consistent names in the roster, match HUD, new chat messages and voice indicators.
- Test long names, reconnecting, restarting and switching teams. Preserve bot identification and the local You indicator.

## Comments

Settings stores callsigns locally. The host assigns distinct names. Checked the rendered lobby and network roster updates.
