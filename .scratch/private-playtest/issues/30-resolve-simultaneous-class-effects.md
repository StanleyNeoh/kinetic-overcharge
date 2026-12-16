# 30: Resolve simultaneous class effects

**What to build:** As a player, I want to understand overlapping disruptions, so that I can predict which actions return first.

**Blocked by:** 17 Resolve opposing player contact, 18 Play a close boost encounter, 24 Trade Rogue mobility for blinding smoke, 25 Freeze and release a moving opponent, 26 Disrupt a group with EMP, 27 Commit to a route with Armor Overcharge, 28 Exercise Operator temporary charges, 29 Trial the second Operator ability

**Status:** ready-for-agent

**Resolution:** Implemented for the friends build. Acceptance pending.

**Parent:** [Private playtest spec](../spec.md) · Story 30

## Acceptance criteria

- [ ] Test both stall and EMP orders, both expiry orders and simultaneous expiry. Freeze holds position, shutdown retracts wings, and buffered requests run once when allowed.
- [ ] Allow smoke and Overcharge during stall alone. EMP prevents new activations while ongoing protection, concealment and clouds persist. Check smoke breaks acquisition.
- [ ] Check frozen opponent contact, boost displacement, immunity and paused healing separately. Display individual countdowns and preserve recharge throughout.

## Comments

- 2026-12-16. The rules test covers Targeted stall followed by Armor Overcharge and EMP. Freeze ended first, wings stayed retracted during EMP and deployment resumed on recovery. Reverse and simultaneous expiries, smoke, displacement and healing need separate cases.
