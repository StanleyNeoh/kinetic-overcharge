# 09: Recover a private room after disconnects

**What to build:** As a host, I want to admit compatible guests and reclaim abandoned slots, so that we can resume practice after a failed join.

**Blocked by:** None (can start immediately)

**Status:** ready-for-agent

**Parent:** [Private playtest spec](../spec.md) · Story 9

## Acceptance criteria

- [ ] Verify wrong code, incompatible version, aborted handshake and a full room each give a clear outcome without exhausting capacity.
- [ ] A guest can leave and rejoin with clean inputs. Host departure returns guests to a usable menu. Repeat simultaneous disconnects without send errors.
- [ ] Run host and dedicated variants with no credentials in logs.

## Comments
