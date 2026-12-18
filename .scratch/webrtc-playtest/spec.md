# WebRTC playtest

## Final playtest

Track both checks in [owner ticket #45](../private-playtest/issues/45-final-playtest.md).

- [Verify public TURN reachability](issues/01-relay.md). Neither public endpoint returned a relay candidate on the original Windows network. Repeat the [endpoint probe](relay.gd) from an independent network with `-- 0` and `-- 1` in separate runs.
- [Test Pursuit across two networks](../../SETUP.md#verify-a-session-across-networks) with matching builds. Record movement, role swaps and rejoining in the [trial sheet](../private-playtest/trial.md). Keep room codes and credentials private.

## Evidence from 17 December 2026

Public signaling, movement, role swaps, room recovery and rejoining passed with two peers on one Windows PC. A [private TURN relay](../../SETUP.md#optional-private-turn-relay) under WSL passed an authenticated ping and a relay-only gameplay session. Public relay access and gameplay between independent networks remain unverified.

## Regression tests

- [Room sessions](../../game/tests/room_session.gd) cover movement, rejoining and map changes. Use `--interrupt-signaling` to exercise recovery or `--relay-only` with a private TURN profile.
- [Room recovery](../../game/tests/room_recovery.gd) covers failed publication, outages and disconnects.
- [Team communications](../../game/tests/communications.gd) checks message and voice delivery across team boundaries.
