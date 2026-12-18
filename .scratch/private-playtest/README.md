# Private playtest backlog

[Parent spec](spec.md) · [Build hashes](release.md#build-identity) · [Windows evidence](../overnight/windows-acceptance.md)

## Integration progress

**One owner ticket** remains. Use [#45 · Run the final private playtest](issues/45-final-playtest.md) for all field checks, retests and the release decision.

Earlier tickets are available in [Git history](../overnight/open.md#historical-evidence). Local verification does not establish field acceptance. [ADR 0002](../../docs/adr/0002-private-team-trial.md) keeps controller work on hold.

## Local evidence

The [local results](release.md#local-results) cover public room setup on one computer, guest arena synchronization and eight-pilot loopback. Cloudflare STUN responded. The TURN checks timed out, so relay use remains unverified. The release record separates source tests from packaged runs and outstanding field checks.

The [network exercise](../../game/tests/team_network.gd) on intermediate revision `47723dd` used eight pilots in one SceneTree on loopback. ENet and WebRTC reached live play and restored a guest in both modes with a playing host and with a dedicated server. The playing host occupies one of the eight slots. One SCTP teardown warning was observed during local WebRTC testing.

| Sample | Host time per tick (microseconds) | Snapshot bytes per 60 ticks |
| --- | ---: | ---: |
| ENet host, Last Team Standing | 1,909 | 272,384 |
| ENet dedicated, Elimination | 1,745 | 309,060 |
| WebRTC host, Last Team Standing | 2,114 | 269,724 |
| WebRTC dedicated, Elimination | 2,147 | 305,220 |

These samples exclude transport overhead. They measure host work and serialized payloads on the development machine. WAN latency, wire bandwidth and player frame times remain unknown.
