# Failed invitations discard the local lobby

Status: needs-triage

Claimed by: Codex

Resolution: Closed

Starting an invitation previously tore down the local session before the room service accepted it.

## Comments

The host now changes multiplayer peers only after publication. The recovery test rejects the first invitation and verifies that the same bot, map and modifier survive both failure and retry.
