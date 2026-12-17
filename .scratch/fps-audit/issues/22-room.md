# 22 · Make room state and exits predictable

Status: needs-triage
Claimed by: Unclaimed
Resolution: Open

P2 · Rendered and source

## Evidence and player impact

Local pause correctly distinguishes a paused session from an online match that continues. Return to lobby and Quit to Home go directly to actions. A host leaving can interrupt others. The console receives RTT and correction counts while affected players have little diagnostic context.

[Evidence](../frames/pause.png) · [session_menu.gd:142](../../../game/session_menu.gd#L142) · [session_menu.gd:371](../../../game/session_menu.gd#L371) · [main.gd:1184](../../../game/main.gd#L1184) · [main.gd:580](../../../game/main.gd#L580)

## Proposed change

Explain the affected group on host exit. Offer Cancel with safe initial focus for destructive departures. Preserve direct exits in harmless practice. Distinguish local play, publishing, usable code, degraded signaling and session loss. Show a discreet poor-link indicator when measured.

## Acceptance test

Test cancel during join, stale success, host loss, reconnect, code copy before readiness and leave during results. Ensure input focus returns, team and class survive valid recovery and no second pilot appears. Repeat across separate networks.

## Comments
