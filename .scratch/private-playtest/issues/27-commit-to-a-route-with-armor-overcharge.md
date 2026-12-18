# 27: Commit to a route with Armor Overcharge

**What to build:** As a Operator player, I want to survive a dangerous approach temporarily, so that I can trade short protection for delayed recovery.

**Blocked by:** 16 Choose a class and recognise opponents, 19 Recover during a moving engagement

**Status:** ready-for-agent

**Claimed by:** Codex

**Resolution:** Closed locally on ko-27. Field acceptance moved to [final playtest #45](45-final-playtest.md).

**Parent:** [Private playtest spec](../spec.md) · Story 27

## Acceptance criteria for ko-27

- [x] Verify activation thresholds, HP cost, damage reduction and healing lock during armor and venting.
- [x] Check the thirty-second cooldown and four-second recovery after shutdown.
- [x] Show active and recovery states on both peers.

## Comments

- 2026-12-16. Armor Overcharge sets protection without replacing motion or the collision body. The HUD marks the final half-second. The overlap test retained protection under EMP. Delayed healing after late damage and paired recovery cues remain unverified.

- 2026-12-18. [Windows ko-27 test record](../../overnight/windows-acceptance.md). Current armor reduces damage, vents and starts a 30-second cooldown. The earlier invulnerability and 20-second timing do not apply to this build. armor_kit passed.

- 2026-12-18. Owner discarded obsolete criteria. Both players saw armor activate and enter recovery. The host remained at 10 HP while venting. The armor kit suite checked the thirty-second cooldown. See the [ko-27 verification](../../overnight/windows-acceptance.md).
