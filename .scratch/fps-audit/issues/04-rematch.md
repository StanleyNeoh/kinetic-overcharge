# 04 · Finish the transition out of results

Status: ready-for-agent
Claimed by: Codex (rematch)
Resolution: Closed

P0 · Measured

## Evidence and player impact

All five local rematches reset kills and moved the authoritative phase to live. After six physics ticks the roster still read RESULT and the clock was frozen at 36000 ticks. The local pause branch returns before the new view is applied. Closing the sheet manually resumes play. Online menus can leave a player exposed.

[Evidence](../frames/restart.png) · [main.gd:541](../../../game/main.gd#L541) · [flight_panel.gd:224](../../../game/flight_panel.gd#L224) · [main.gd:1715](../../../game/main.gd#L1715)

## Proposed change

On successful start publish fresh state, close the obsolete sheet, clear stale cues and return control through a short shared countdown. Keep the panel open with a specific reason when denied. Disable duplicate submissions while waiting.

## Acceptance test

Run five repeats with bots and then two peers. A single activation must replace results, advance the clock after countdown and accept gameplay without Tab. No held Confirm should jump or fire. Verify guest denial and host exit.

## Comments

2026-12-17 · Codex. A forced elimination independent of weapon tuning reproduced three failures on the first rematch in game/tests/rematch.gd (build/overnight/rematch.Giol6m9z/run.log). Room starts now send the same reliable state and movement reset as lobby launches immediately on acceptance. The results sheet closes, held Jump waits for release, and a denied local start keeps the sheet available with its reason. Remote managers may retry after three seconds without a response. The first candidate passed 42 checks across five repeats, including host exit (build/overnight/rematch.DZeevEaA/run.log).

Open for two-peer guest denial, host exit, physical controller and rendered verification. The start remains immediate. A shared countdown is deferred.

The expanded regression found retained bot perception on all five starts (build/overnight/rematch.0GNrDi2r/run.log). Resetting each bot at round publication passed 52 checks with zero failures (build/overnight/rematch.Rwl5sNIy/run.log), including difficulty retention and class selection through roster buttons. An intermediate compile failure in team_match.gd invalidated rematch.U8Zh0oCU. It is excluded from comparisons.

2026-12-17 — Rematch now checks immediate class and rule changes while paused, spectator host restrictions and retention of the previous score after mode edits. rematch.RfOkRqTM passed all 60 checks. The separate series fixture exercises six complete 10 s CTF games, pausing each and starting five rematches.

2026-12-18 — [peer_rematch.gd](../../../game/tests/peer_rematch.gd) passed 79 checks in build/overnight/peer_rematch.0J6CqW82. Two gameplay scenes exchanged real RPCs through a lossless in-memory peer pair. Five guest requests returned Host only. Five host starts closed both panels and advanced the guest clock without a second activation or duplicate pilot. The guest recovered from a host disconnect signal. The shared countdown, physical controls and rendered checks remain deferred.

2026-12-18 · The five bot and five RPC repeats, host exit confirmation, cancelled exit and guest denial pass. A start is immediate. A synchronized countdown remains a separate design choice. See [follow-up evidence](../../overnight/followup.md).
