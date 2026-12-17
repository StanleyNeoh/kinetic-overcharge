# Replace numbered team labels
Status: ready-for-agent
Claimed by: Codex
Resolution: Closed

Use one shared mapping from team IDs to display names. Team 1 becomes Volt and Team 2 becomes Ember. Preserve the existing numeric IDs, team colors and match rules.

## Acceptance checks

- Verify lobby headings, join and move actions, empty-team prompts, HUD scores, round results and match winners use the same names.
- Check both teams and spectators agree on the winning name after switching sides. Keep non-team modes unchanged.
- Update the spectator color guide in PLAY.md and tests that assert numbered team labels.

## Comments

Volt and Ember appear in the lobby, HUD and results. Team rules and rendered checks passed.
