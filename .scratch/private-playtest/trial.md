# Two-player trial record

Copy this sheet per run. Keep failed and interrupted attempts. Retain a private copy of the exact endpoint with the host. Remove IP addresses, room codes, names, account IDs and launch commands from shared evidence.

**Decision pending.** Only evidence from two friends playing over separate networks can clear [14](issues/14-prove-unarmed-pursuit-with-friends.md). Local replay and loopback results belong in the individual tickets.

## Before the chase

| Record | Server | Pilot A | Pilot B |
| --- | --- | --- | --- |
| UTC start, build revision, PCK SHA-256 | | | |
| OS version, CPU, GPU and launch result | | | |
| Region and network type | | | |
| Tuning name and input device | | | |
| Join, mutual movement, role swap and rejoin | | | |
| Observed latency and corrections | | | |

Use the [host instructions](../../SETUP.md#host-on-a-linux-vps). Record the endpoint alias, provider, elapsed rental, actual cost and teardown outcome. For [10](issues/10-join-a-private-session-across-networks.md), confirm both Windows players joined with a private code without editing their routers. Restart after checking reconnect so the chase has a fresh clock.

### Network check per attempt

| UTC and endpoint alias | Provider, rate and billing increment | Duration, estimate and final charge | Teardown verified |
| --- | --- | --- | --- |
| | | | |

| Pilot and join order | Distinct network, no forwarding confirmed | Movement observed and roles before → after | Disconnect and reconnect time, outcome | Reviewed log lines |
| --- | --- | --- | --- | --- |
| A | | | | |
| B | | | | |
| Server | | | | |

## Chase

1. Have each pilot finish all eight gates. Record time, any assistance and missed gates. Confirm equal movement settings.
2. Try both an air route and a ground route. Run free pursuit followed by tag. Compare impacts enabled and disabled in separate runs with the same tuning. Record any unavailable setting.
3. Record at least 15 minutes of pursuit. Match each observation with the time and route on both clients. Keep catches, resets, deaths, defensive engagements, escapes and assigned role swaps separate.
4. Count a reversal only when the pursued pilot gains positional advantage and starts pursuing the former pursuer. Describe how the advantage changed. Flag disagreement for review.

| Elapsed | Mode and damage | Route | Event | Pursuer before → after | Evidence from A and B |
| --- | --- | --- | --- | --- | --- |
| | | | | | |

## Independent feedback

Ask each player privately before comparing answers. Would you choose another 15 minutes? Where did you feel a correction, lose control or get trapped? What happened immediately before that?

| Pilot | Confirmed reversals initiated | Would continue | Feedback |
| --- | --- | --- | --- |
| A | | | |
| B | | | |

Record the decision and evidence links. Require at least two genuine reversals per pilot, two independent yes answers, and resolution of reproducible traps and persistent disagreement. If the run falls short, record the single variable to change and link the next attempt. Leave the gate open until a passing run is recorded.
