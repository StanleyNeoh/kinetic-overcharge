# A signaling outage prevents further joins

Status: needs-triage

Claimed by: Codex

Resolution: Closed

After losing the signaling socket, the host could lose an empty room or permanently lose the ability to invite more players.

## Comments

The host retries with increasing delays up to 30 seconds, keeps existing peer IDs, and only exposes the code once publication succeeds. Verified with the local outage fixture and live PeerJS. The live guest stayed connected through the interruption.
