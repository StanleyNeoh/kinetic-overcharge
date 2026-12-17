# 04 · Exercise movement and secondary weapons in real decisions

Status: ready-for-agent
Claimed by: Unclaimed
Resolution: Open
Blocked by: 02

[Overnight spec](../spec.md) · [Execution handoff](../../../ASTRA_HANDOFF.md)

## Work

Extend the bot work in FPS 15. Add controlled encounters for sprint, wings, fold, grappling, escape and counterplay. Define a small viable decision policy for each kit. An opportunity that falls on a missed exact tick should have an explicit retry or expiry. Count eligibility separately from use. Respect the same cooldowns, visibility, reactions and movement limits as players.

## Acceptance

Observe real slot transitions and outcomes for beacon into Stall, armor and vent, smoke vs dash, guard and slash. Verify bots can decline an unsafe Boost. Include one negative test per decision. Report slot time, opportunities, successes and blocked reasons with replay keys.

## Comments
