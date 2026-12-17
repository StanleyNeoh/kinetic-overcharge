# Local RTC tests warn during stream teardown

Status: needs-triage

Claimed by: Codex

Resolution: Closed

Priority: Investigate

## Observation

The internet and public_room fixtures both printed their pass markers followed by an SCTP reset warning for stream 3, errno 2.

[Test evidence](../evidence/warnings.txt)

## Suggested check

Repeat RTC close after a clean disconnect and verify that a new session can reconnect. No user-facing failure was established.

## Comments

17 December 2026, ko-23. Added explicit data-channel closure and allowed remote peers to process departures before teardown. Manual and mock room fixtures passed on rerun.
