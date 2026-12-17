# Reduce the late grapple speed spike
Status: ready-for-agent
Claimed by: Codex
Resolution: Closed

The pilot can gain excessive speed near the end of a grapple and carry it through release. The existing reel limit controls rope shortening. Check total pilot speed around the tension correction in `game/movement_utility.gd` (`swing`).

Measure speed gained per tick against rope length with and without reeling. The reel already brakes near minimum length. Try starting that taper earlier if shortening the rope drives the spike. If the tension correction itself adds excess speed, address that directly. Preserve steering and braking without clamping pilot speed. Keep host and client prediction consistent.

Keep MAX_SPEED at 400 m/s in `game/pilot.gd`. Allow earned momentum to carry through detachment and decay under normal drag. Avoid an automatic speed award on release.

## Acceptance checks

- Record a reproducible route approaching 400 m/s from normal play. Compare with the same approach using continuous reeling, mistimed pulls and poor release angles. Only a well-executed swing sequence should approach the limit.
- Verify speed stays within 400 m/s during the swing and after release. Check thin obstacles, gates, collision damage and multiplayer reconciliation at high speed.

- Extend `game/tests/utility.gd` to record peak and release speeds during a long off-axis reel to minimum length. Release just before, at and after the end. Repeat with chained grapples and a moving pilot anchor.
- Compare identical runs before and after tuning. The last few ticks should give a smaller speed advantage over releasing slightly earlier, including across repeated grapples.
- Verify a 40 m/s swing retains momentum, a slack line leaves velocity unchanged and a fast diving approach carries smoothly into the swing.
- Check rope stretch and host/guest agreement at tight turns. Playtest the same route before and after the change.

## Comments

The winch tapers under lateral load. The utility test measured a peak of 381 m/s on a wide boosted arc and 212 m/s at minimum rope length.
