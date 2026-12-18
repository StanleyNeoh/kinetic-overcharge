# 22 · Make room state and exits predictable

Status: ready-for-agent
Claimed by: Codex
Resolution: Closed as consolidated. Outstanding checks moved to [final playtest #45](../../private-playtest/issues/45-final-playtest.md).

P2 · Rendered and source

## Evidence and player impact

Local pause correctly distinguishes a paused session from an online match that continues. Return to lobby and Quit to Home go directly to actions. A host leaving can interrupt others. The console receives RTT and correction counts while affected players have little diagnostic context.

[Evidence](../frames/pause.png) · [session_menu.gd:142](../../../game/session_menu.gd#L142) · [session_menu.gd:371](../../../game/session_menu.gd#L371) · [main.gd:1184](../../../game/main.gd#L1184) · [main.gd:580](../../../game/main.gd#L580)

## Proposed change

Explain the affected group on host exit. Offer Cancel with safe initial focus for destructive departures. Preserve direct exits in harmless practice. Distinguish local play, publishing, usable code, degraded signaling and session loss. Show a discreet poor-link indicator when measured.

## Acceptance test

Test cancel during join, stale success, host loss, reconnect, code copy before readiness and leave during results. Ensure input focus returns, team and class survive valid recovery and no second pilot appears. Repeat across separate networks.

## Comments

2026-12-18 — The pause and results panels now share a confirmation before an online manager moves everyone to the lobby. An online player-host gets a separate warning that Quit to Home closes the room for pilots and spectators. Local play, practice and guests leaving individually retain direct exits. Cancel receives initial focus. Escape and the menu action dismiss the prompt, restore the opener and preserve room state. Losing the room dismisses a stale prompt.

[host_exit.gd](../../../game/tests/host_exit.gd) reproduced the immediate lobby action in build/overnight/host_exit.sA2L52D0. Injected Escape initially failed to dismiss the focused button in host_exit.5jPl0o6J. Explicit cancel handling passed all 16 checks in host_exit.PhBXMqjL, including Enter on Cancel, both lobby openers, host quit and direct local exit. The same isolated run passed all 54 round results checks. These cases exercise online host UI by changing the local-room flag, without opening a socket. Separate-network loss, stale joins, code readiness and physical pad acceptance remain open.

2026-12-18 — A host disconnect signal during Audio and comfort left settings open over recovery (build/overnight/peer_rematch.dV8rCWwF). Both recovery paths now dismiss editing and clear the settings opener before closing bindings. The [two-peer regression](../../../game/tests/peer_rematch.gd) passed 79 checks in peer_rematch.0J6CqW82, including a lobby launch during preferences and a host disconnect after results. The fixture uses in-memory packets and simulates disconnect signals. No live route was exercised.

2026-12-18 · Local ENet and WebRTC reconnect and host loss passed. Independent networks still required. See [follow-up evidence](../../overnight/followup.md).

2026-12-18 — [peer_soak.gd](../../../game/tests/peer_soak.gd) ran two Godot scenes in one isolated Linux process using in-memory RPCs, simulated disconnect signals and fresh peer IDs at 60 fixed FPS. The default run passed 206 checks across 20 reconnects in build/overnight/peer_soak.14vk1dQN. Adding `-- --long-soak` passed 606 checks across 60 reconnects and 21,960 gameplay ticks in 87.518 s under a 210 s timeout (peer_soak.h9bq1FIs). The long run dropped 789 movement packets, delayed 788 and dropped 693 pilot snapshots in bursts of three. Every reconnect restored team, class, slot and working fire input. Old bodies and inboxes cleared. Peak guest prediction backlog was 12 and host input queue peaked at 5.

After two warmup reconnects, all 59 long-run samples recorded 5,858 nodes, 14,159 objects and zero orphan nodes. Static memory measured 123,160,282 bytes at cycle 10 and 123,174,962 at cycle 60, peaking at 123,175,329. No stale pilot was observed. Median cycle p50 and p95 wall intervals were 3.107 and 5.113 ms across both scenes. Cycle 60 had a 28.528 ms p95 and the worst single interval of 128.652 ms. The 20-reconnect run peaked at 19.222 ms. Two-pilot host timing reports had a median of 589 µs per tick and worst report of 3,825 µs in the long run. Other jobs overlapped on this VPS. These measurements do not establish a rendered frame budget or independent-network behavior.

The first long attempt (peer_soak.7uOSGdls) reached the CTF time limit, so the fixture now uses the standard 10-minute LTS round to keep reconnects within live play. See [lobby rule evidence](12-uneven.md).

2026-12-18 · All four eight-pilot ENet and WebRTC host configurations passed in build/vps/network.log. One dedicated WebRTC 60-tick sample averaged 17.331 ms. [Measurements and limitations](../../overnight/vps.md). Independent-network and relay validation remain pending.

- 2026-12-18. [Windows ko-27 test record](../../overnight/windows-acceptance.md). Native Windows detected Linux host exit. Recovery with the Windows pack cleared motion over three rejoins under WSL. Independent networks remain open.

- 2026-12-18. [Recovery menu checks](../../overnight/package_errors.gd) passed in three window sizes. Injecting room failure messages returned focus to the visible code field or launch button, including timeouts and host loss. No signaling service was contacted. The separate-network requirement remains open.
