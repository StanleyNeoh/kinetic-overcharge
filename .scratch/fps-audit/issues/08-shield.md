# 08 · Explain what Pulse Shield actually blocks

Status: ready-for-agent
Claimed by: Codex
Resolution: Closed

P1 · Measured risk

## Evidence and player impact

With shield active, 100 HP became 88 against laser, 15 against sniper body, 94 against flame and 45 against katana. Grapple melee left 100. Rockets and enemy pulses check the shield. The homing missile damage path does not. A single PULSE SHIELD timer gives little help predicting this.

[Evidence](../measurements.txt) · [team_combat.gd:375](../../../game/team_combat.gd#L375) · [team_combat.gd:824](../../../game/team_combat.gd#L824) · [team_combat.gd:1152](../../../game/team_combat.gd#L1152) · [team_combat.gd:1251](../../../game/team_combat.gd#L1251) · [hud.gd:723](../../../game/hud.gd#L723)

## Proposed change

Decide whether rockets and missiles share protection. Use a narrow label and a blocked-hit cue consistent with actual coverage. Teach the exceptions in School. Avoid adding universal immunity by accident.

## Acceptance test

Build a damage and knockback table for every attack on the first and last shield tick. Show identical outcomes to shooter, victim and spectator. Check fire extinguish separately from immunity to a new hit.

## Comments

2026-12-18 — game/tests/combat_coverage.gd checks the activation phase, the first full protected tick (20), last protected tick (1) and expiry (0). See build/overnight/objective.E4YpzI1q/run.log. Damage is raw HP loss, including excess lethal damage, with no armor. Push is the victim’s velocity change in m/s. Each row agreed at both active endpoints.

| Attack | Protected loss / push | Expired loss / push |
|---|---|---|
| Direct rocket grounded | 0 / 0 | 45 / 32 |
| Direct rocket airborne | 0 / 0 | 90 / 32 |
| Rocket splash at 1 m | 0 / 0 | 37 / 32 |
| Pulse at 2 m | 0 / 0 | 45 / 13 |
| Grapple strike | 0 / 0 | 100 / 0 |
| Laser | 12 / 0 | 12 / 0 |
| Sniper body / charged body | 85 or 100 / 0 | 85 or 100 / 0 |
| Regular / blue flame | 6 or 15 / 0 | 6 or 15 / 0 |
| Burn tick | 1 / 0 | 1 / 0 |
| Cannon / close spread / splash at 1 m | 25, 100 or 8 / 0 | 25, 100 or 8 / 0 |
| Light / heavy blade | 55 or 105 / 0 | 55 or 105 / 0 |
| Dash / wave | 70 or 55 / 0 | 70 or 55 / 0 |
| Missile hit / splash at 4 m | 45 or 15 / 0 | 45 or 15 / 0 |
| Head-on contact at 200 m/s | 8 / 150 | 8 / 150 |

The five blocked cases also passed when Boost granted protection during movement resolution. A real Boost cleared burning, and a new flame hit reignited during protection. Attacker and victim damage feedback matched. Public life, death count and shield agreed in attacker, victim and observer state. This does not verify remote presentation. The first fixture YDYqpNeF leaked a previous Boost event through manually skipped movement. Clearing per-step events before every sample fixed the harness. No immunity changes.

2026-12-18 · The 21 attack cases, re-ignition and shared state checks cover the rule. hit_cues also counts protected, burn and simultaneous pellet sounds. Remote perception remains a field check. See [follow-up evidence](../../overnight/followup.md).
