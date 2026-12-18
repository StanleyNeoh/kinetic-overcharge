# 15 · Preserve a mute when a reserved pilot reconnects

Status: ready-for-agent
Claimed by: Codex
Resolution: Closed

## Comments

18 December · Two local scenes and three successive guest IDs reproduced nine failures. A muted player could speak again by rejoining the same reserved team slot. Former speakers retained audio players after leaving. See build/deep/voice/before.log.

A successful reserved-slot recovery now sends the previous and current transport IDs with the reliable names update. No credentials are transmitted to other players. Audio from an unknown ID is ignored until the update arrives. Disconnect releases the playback stream. Protocol ko-27 requires all peers to update together. voice_rejoin.gd passed 17 checks. The four-scene communications test passed over both guarded ENet and WebRTC. Two listeners retained mutes, an unmuted spectator received match voice and one listener could unmute independently. The application uses room-scoped mutes. A new room or a pilot joining without a reserved slot has no verified identity link.
