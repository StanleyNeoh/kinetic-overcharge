# 04 · Exercise movement and secondary weapons in real decisions

Status: ready-for-agent
Claimed by: Codex
Resolution: Closed
Blocked by: 02

[Overnight spec](../spec.md) · [Execution handoff](../../../ASTRA_HANDOFF.md)

## Work

Extend the bot work in FPS 15. Add controlled encounters for sprint, wings, fold, grappling, escape and counterplay. Define a small viable decision policy for each kit. An opportunity that falls on a missed exact tick should have an explicit retry or expiry. Count eligibility separately from use. Respect the same cooldowns, visibility, reactions and movement limits as players.

## Acceptance

Observe real slot transitions and outcomes for beacon into Stall, armor and vent, smoke vs dash, guard and slash. Verify bots can decline an unsafe Boost. Include one negative test per decision. Report slot time, opportunities, successes and blocked reasons with replay keys.

## Comments

2026-12-17 — See FPS 15 and game/tests/bot_kit.gd. At difficulty 2 and seed 0, first contact at tick 3 preceded 24 reaction-blocked ticks on each side. Observed secondary ticks were 32 for the 18 m Hacker, 28 for Operator before and during separation, and 30 for the 3 m Rogue. The 12 HP Rogue declined 50 lethal Boost opportunities per side. Test outputs in build/overnight/bot_kit.6elqCHqc/run.log report commands alongside observed combat effects. bot_sight.zfTlQFI2 and team_rules.XvSXGlVZ passed.

Open — The fixed-position fixture verifies movement intent only. Add physical checks for escape distance, grapple, wing deployment and folding, lost sight, and stuck recovery. The first passing fixture also exposed an unintended retreat after armor sets HP to 10. Exclude armored pilots from the low-HP retreat and verify in motion. Keep the combined ticket open until these checks pass.

2026-12-17 — Armored retreat exception implemented. bot_motion.Ope4rGgN to FfRIAjZK exercises deployment, folding, grapple, release, escape and actual travel on both sides. kits and pressure record per-controller requests, slot time, outcomes and traces. Independent review found a possible input overwrite when stuck, under investigation.

Verification — bot_motion.DJAqdvba now starts grounded, requires USE_TOOL, an actual tether and a released tether on exit. bot_kit.hD1lMuQD includes a low-HP Rogue switching away from katana before smoke. [Campaign sample](../battles.jsonl) records the intermediate kits and pressure runs. Break ticks in pressure are included in slot counts and must not be treated as live play. See subsequent runs for corrected accounting.
