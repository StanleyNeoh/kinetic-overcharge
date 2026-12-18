# 18 · Give players control of voice and room coordination

Status: ready-for-agent
Claimed by: Codex
Resolution: Closed as consolidated. Outstanding checks moved to [final playtest #45](../../private-playtest/issues/45-final-playtest.md).

P1 · Source review

## Evidence and player impact

Chat and voice are gated out of the lobby. During play there is push-to-talk and a speaker indicator. No per-peer playback mute is exposed in the roster. The Wind and Cues controls do not independently silence incoming voice. A team cannot coordinate a start inside the room through this interface.

[Evidence](../frames/rematch.png) · [communications.gd:54](../../../game/communications.gd#L54) · [communications.gd:241](../../../game/communications.gd#L241) · [communications.gd:262](../../../game/communications.gd#L262) · [flight_panel.gd:185](../../../game/flight_panel.gd#L185)

## Proposed change

Make mute incoming voice and mute individual available before joining and during play. Provide an accessible ready or acknowledge control for private groups. Label team and match channels. Consider text-only lobby coordination before adding more voice surfaces.

## Acceptance test

In a local multi-peer test mute one peer, change channel, reconnect and leave. Check sender release on focus loss, no spill to spectators, and a visible mute indicator. Verify audibility separately with human listeners.

## Comments

2026-12-17 — Roster Voice menu can stop all playback or mute individuals across channels. Focus loss releases talk. Silent PCM fixture voice_controls.qNhQlTx4 checked active stream stop, independent speakers, master toggle, unmute and spectator team rejection. Lobby chat and voice remain gated. Hardware and private multi-peer checks are open.

2026-12-18 · Voice control regression and persisted gain checks passed. Dummy audio cannot establish actual audibility or isolation. See [follow-up evidence](../../overnight/followup.md).

18 December · [Reserved-slot mute regression](../../overnight/issues/15-voice-rejoin.md) reproduced and fixed on Linux. The isolated transport tests used generated PCM. Human audibility, microphone permission and real speaker mixing remain pending.

- 2026-12-18. [Windows ko-27 test record](../../overnight/windows-acceptance.md). Voice rejoin passed 17 automated checks on Windows. Identity and synthetic samples cannot establish physical microphone quality or intelligibility.
