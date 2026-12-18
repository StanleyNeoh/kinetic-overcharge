# 29: Trial the second Operator ability

**What to build:** As an opposing pilot, I want to recognise and respond to the Operator’s second ability, so that ordinary movement offers counterplay for every class.

**Blocked by:** 16 Choose a class and recognise opponents, 19 Recover during a moving engagement

**Status:** ready-for-agent

**Claimed by:** Codex

**Resolution:** Closed locally on ko-27. Field acceptance moved to [final playtest #45](45-final-playtest.md).

**Parent:** [Private playtest spec](../spec.md) · Story 29

## Acceptance criteria

- [x] Prototype the handoff’s second Operator ability independently with clear acquisition, warning, cancellation and cooldown states.
- [x] Demonstrate an escape through ordinary traversal and cover for each class. Test interrupted sightlines and confirm both peers agree on resolution.

## Comments

- 2026-12-16. The Operator lock-on uses a separate acquisition timer, target warning and cooldown. Breaking sight during acquisition cancels the lock. Each class still needs a paired escape run.

- 2026-12-18. [Windows ko-27 test record](../../overnight/windows-acceptance.md). paired_cover acquired a real lock on each of the three classes. Lateral travel at 12 m/s behind a wall interrupted the sightline. Both peers cleared the lock, ammo stayed unchanged, no missile launched and the target retained 100 HP.
