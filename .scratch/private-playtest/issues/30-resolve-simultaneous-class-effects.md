# 30: Resolve simultaneous class effects

**What to build:** As a player, I want to understand overlapping disruptions, so that I can predict which actions return first.

**Blocked by:** 17 Resolve opposing player contact, 18 Play a close boost encounter, 24 Trade Rogue mobility for blinding smoke, 25 Freeze and release a moving opponent, 27 Commit to a route with Armor Overcharge, 29 Trial the second Operator ability

**Status:** ready-for-agent

**Claimed by:** Codex

**Resolution:** Closed locally on ko-27. Field acceptance moved to [final playtest #45](45-final-playtest.md).

**Parent:** [Private playtest spec](../spec.md) · Story 30

## Acceptance criteria for ko-27

- [x] Check smoke and Overcharge while frozen and verify that they interrupt Stall.
- [x] Verify frozen contact, boost displacement, continued recharge and blocked healing during venting.

## Comments

- 2026-12-16. The rules test covers Targeted stall followed by Armor Overcharge and EMP. Freeze ended first, wings stayed retracted during EMP and deployment resumed on recovery. Reverse and simultaneous expiries, smoke, displacement and healing need separate cases.

- 2026-12-18. [Windows ko-27 test record](../../overnight/windows-acceptance.md). The original overlap matrix needs EMP, absent from the current Hacker kit. Do not count the current beacon and Stall tests as EMP coverage.

- 2026-12-18. Owner discarded obsolete criteria. The frozen pilot deflected contact, resisted pulse displacement and kept recharging. Smoke ended the freeze. The existing effects test confirmed armor also breaks Stall. See the [ko-27 verification](../../overnight/windows-acceptance.md).
