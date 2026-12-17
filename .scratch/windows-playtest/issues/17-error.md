# Invalid room code feedback looks like ordinary help

Status: needs-triage

Claimed by: Codex

Resolution: Closed

Priority: Polish

## Observation

Submit an empty Join lobby field. Focus returns to the field correctly, but the message uses the normal muted summary style above a wide gap and wraps “digits” alone.

[Screen reference](../evidence/invalid.png)

## Suggested check

Place a short inline validation message next to the field. Preserve selection for quick replacement and include a non-color error cue.

## Comments

17 December 2026, ko-23. Validation now appears next to the input with an exclamation mark. Entering text restores the original help.
