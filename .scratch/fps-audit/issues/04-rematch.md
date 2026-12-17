# 04 · Finish the transition out of results

Status: needs-triage
Claimed by: Unclaimed
Resolution: Open

P0 · Measured

## Evidence and player impact

All five local rematches reset kills and moved the authoritative phase to live. After six physics ticks the roster still read RESULT and the clock was frozen at 36000 ticks. The local pause branch returns before the new view is applied. Closing the sheet manually resumes play. Online menus can leave a player exposed.

[Evidence](../frames/restart.png) · [main.gd:541](../../../game/main.gd#L541) · [flight_panel.gd:224](../../../game/flight_panel.gd#L224) · [main.gd:1715](../../../game/main.gd#L1715)

## Proposed change

On successful start publish fresh state, close the obsolete sheet, clear stale cues and return control through a short shared countdown. Keep the panel open with a specific reason when denied. Disable duplicate submissions while waiting.

## Acceptance test

Run five repeats with bots and then two peers. A single activation must replace results, advance the clock after countdown and accept gameplay without Tab. No held Confirm should jump or fire. Verify guest denial and host exit.

## Comments
