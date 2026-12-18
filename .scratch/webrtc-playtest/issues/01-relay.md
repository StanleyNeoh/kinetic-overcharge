# Neither configured TURN endpoint provided a relay candidate

Status: needs-triage

Claimed by: Codex

Resolution: Closed as consolidated. Outstanding checks moved to [final playtest #45](../../private-playtest/issues/45-final-playtest.md).

On Windows, game/tests/public_ice_live.gd gathered a direct STUN candidate but no relay candidate. The separate [relay probes](../relay.gd) also returned no candidate for Metered UDP 80 and UDP 443. Live PeerJS signaling and same-machine gameplay passed.

Players whose networks prevent a direct connection may fail to join. The test does not distinguish provider availability, credentials, local filtering or client compatibility.

Verify on an independent network. Check an authorized TURN service with temporary credentials and prove bidirectional gameplay over a relay-only path before closing. A successful direct join is insufficient.

## Comments

The follow-up test also ran Pursuit through local coturn with only relay candidates forwarded. Movement, swaps, reconnect and a map change passed. A local relay cannot establish availability of the public provider.

17 December 2026, ko-23. The public service did not respond to initial allocation requests on either configured port. Kept public defaults per user preference. Added optional local TURN credentials, timeout guidance and a relay-only round-trip test. Two authenticated allocations and a ping and reply succeeded against temporary coturn in WSL. No third-party relay was provisioned. Public relay reachability remains open.

- 2026-12-18. [Windows ko-27 test record](../../overnight/windows-acceptance.md). Local WebRTC room and team sessions passed with the private Windows checkout. The run did not contact public services or test an independent relay path. Bidirectional relay gameplay remains open.
