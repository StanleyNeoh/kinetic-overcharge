# DR 0011 · Glide stalls in V2

**Scope and standing** — Accepted for V2 by the owner on 26 December 2026. V1 retains its Backwards glide.

## Context

Pilots could face a pursuer and glide away at full efficiency. The owner chose an Elytra-style stall for this maneuver.

## Decision

Turning against the flight path or exhausting speed in a steep climb causes the wings to lose lift and steering. The pilot falls with the wings open. Diving builds speed for recovery.

## Consequences and evidence

The [Glide checks](../../../v2/game/tests/glide.gd) cover reverse drift, climbing, diving and leveling out. [Retreating bots](../../../v2/game/tests/bot_flight.gd) fold their wings to fire back.
