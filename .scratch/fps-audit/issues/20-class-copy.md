# 20 · Make a class selection an informed choice

Status: ready-for-agent
Claimed by: Codex
Resolution: Closed as consolidated. Outstanding checks moved to [final playtest #45](../../private-playtest/issues/45-final-playtest.md).

P2 · Rendered and source

## Evidence and player impact

Rogue copy omits the shared resource and smoke cost. Operator explains the 10 HP transformation but omits no healing, vent recovery and the reach change. Hacker describes multipliers without specifying who benefits. Pursuit still invites combat class selection. Choosing a class immediately saves it.

[Evidence](../frames/operator.png) · [hangar.gd:20](../../../game/hangar.gd#L20) · [hangar.gd:244](../../../game/hangar.gd#L244) · [inventory.gd:12](../../../game/inventory.gd#L12) · [team_combat.gd:827](../../../game/team_combat.gd#L827)

## Proposed change

Show playstyle, primary input, survival tradeoff and one counter in the first layer. Put exact ranges and timing in details. Explain default, current and next-spawn choice. Suppress irrelevant kit controls during unarmed play. Offer a direct try-this-kit route.

## Acceptance test

Ask an unfamiliar player which action consumes dashes, who gets amplified damage and when armor is risky. Switch roles in lobby, play and respawn. Verify the selected default and preview agree after restart.

## Comments

2026-12-17 — Clarified owner-only Hacker amplification, Operator transformation and healing lock, Rogue shared charges and friendly smoke. Preview text fitting and first-time comprehension remain open.

- 2026-12-18. [Windows ko-27 test record](../../overnight/windows-acceptance.md). Windows First Flight verified class copy and lobby navigation. Unfamiliar players have not answered the comprehension questions.
