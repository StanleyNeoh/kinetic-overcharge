# Team voice sometimes misses the first host packet

Status: needs-triage

Claimed by: Codex

Resolution: Closed

Priority: High

## Observation

Run game/tests/communications.gd on Windows with a fresh profile. The original failed at line 44 twice in three runs. One failure kept running until timeout. Three copies with recipient logging also failed at the same check. The host listed its ally, but the ally had no playback stream. Enemy and spectator streams were empty.

[Test evidence](../evidence/voice.md)

## Suggested check

Check the start of real speech on both transports. Test delivery across several frames and assert that opponents and spectators receive nothing. Keep a separate measurement for first-packet loss. A single unreliable packet cannot establish sustained voice failure.

## Comments

17 December 2026, ko-23. Added reliable opening audio in both directions, kept continuous audio on unreliable delivery and exercised ally-only streams with generated samples on both transports.
