# 40: Read class motion and audio in pursuit

**What to build:** As a player, I want to recognise classes and movement from their silhouettes and cues, so that I can follow a fast reversal.

**Blocked by:** 16 Choose a class and recognise opponents

**Status:** ready-for-agent

**Resolution:** Closed as consolidated. Outstanding checks moved to [final playtest #45](45-final-playtest.md).

**Parent:** [Private playtest spec](../spec.md) · Story 40

## Acceptance criteria

- [x] Replace placeholder pilots with distinct original armoured infantry and animated mechanical wings. Match deployed, retracted, crouching and wall-running motion on both clients.
- **Moved to #45.** Distinguish discrete boost pulses, wind, landings and gliding through sound and motion. Test glancing passes and backwards flight with unchanged body clearance.

## Comments

- 2026-12-16. Procedural class suits animate wing deployment and body posture. The movement mix includes pulse, wind, landing and Glide cues. Local views leave paired motion, glancing passes and backwards-flight recognition unverified.

- 2026-12-18. [Windows ko-27 test record](../../overnight/windows-acceptance.md). Windows rendered suits and flight effects at 1680x720. The fixtures reported SUITS OK and FLIGHT FX COMPLETE. Human recognition of glancing passes, backwards flight and physical audio remains open.

- 2026-12-18. Wall running previously looked like falling to observers. The public roster now includes the contact normal only during an active wall run. The animated suit strides and leans away from the surface, then returns upright on release. Pilot collision and movement are unchanged. [Two ENet peers](../../overnight/package_motion.gd) checked glide, fold, crouch, both wall directions and wall release for each class. All 36 checks passed. The current low stance is crouch. No separate slide mechanic was introduced.
