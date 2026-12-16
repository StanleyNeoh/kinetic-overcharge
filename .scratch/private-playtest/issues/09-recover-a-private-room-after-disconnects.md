# 09: Recover a private room after disconnects

**What to build:** As a host, I want to admit compatible guests and reclaim abandoned slots, so that we can resume practice after a failed join.

**Blocked by:** None (can start immediately)

**Status:** ready-for-agent

**Resolution:** Closed after verification on `4a007db`.

**Parent:** [Private playtest spec](../spec.md) · Story 9

## Acceptance criteria

- [x] Verify wrong code, incompatible version, aborted handshake and a full room each give a clear outcome without exhausting capacity.
- [x] A guest can leave and rejoin with clean inputs. Host departure returns guests to a usable menu. Repeat simultaneous disconnects without send errors.
- [x] Run host and dedicated variants with no credentials in logs.

## Comments

- Linux headless Godot 4.8, build `39b2158`, `scripts/test.sh`. The original wrong-code attempt showed a generic disconnect and a full room left the guest connecting. Direct and dedicated ENet loopback now report incorrect code, incompatible version, handshake timeout (3 seconds) and full room separately. A compatible guest joined after failures.
- Three departure and rejoin cycles per host variant used forward movement and blast inversion. The first solo transition retained inversion before the fix. Both variants now reset velocity and blast direction, including simultaneous departures on the dedicated host. Host exit reopened guest menus and a guest successfully hosted again. No send errors or test room credentials appeared in recovery logs.
- Both existing catch exercises recorded one catch per approach. All 70 movement checks passed. Recovery uses independent Godot multiplayer roots in one process with loopback sockets. Internet and Windows trials remain separate.
- Integration regression at `98d058a`. A silent peer received a tag mode event before registration. The direct recovery check now verifies that the waiting peer receives no chase events and still times out. The check passed after limiting event delivery to the admitted roster.
