# Kinetic Overcharge prototype

The [design decisions](design-decisions.md) and [glossary](../GLOSSARY.md) define the intended behaviour. The recommendations below fill remaining gaps under blanket approval. They are provisional and have yet to be playtested.

## First playable

Two friends on separate networks should be able to chase each other in a Windows build without configuring their routers. Test identical movement kits first. Save class abilities, combat, player collision damage and team scoring for later. Terrain impacts, instant respawns, free pursuit, optional tag and a timed course belong in the first playable.

## Movement

Use metres and seconds. Store tuning values together so a playtest can change one variable at a time.

| Setting | First trial | What to watch |
| --- | --- | --- |
| Run / sprint / walk or crouch | 8 / 14 / 4 m/s | Ground shortcuts can intercept flight |
| Gravity | 20 m/s² | Players have time to respond to a fall |
| Forward glide | 58 m/s² thrust up to 96 m/s | Hold W while aligned. Coasting or braking cuts thrust |
| Launch channel | 60 m/s upward minimum | Retain lateral momentum |
| Rear and forward blast | 36 and 50 m/s along the impulse (Quick rear 40.5 m/s) | Compare speed after redeploying from the same approach |
| Terrain bonus | 1.35× within 1 m of a solid surface at the pulse origin | An intentional wall pass beats an open-air boost |
| Boost cost | 10 HP per pulse, no cooldown | Basic gliding can sustain altitude with timing |
| Soft and absolute speed limits | 155 and 220 m/s | Drag applies on the same tick as the cap |
| Wing deployment and retraction | 0.15 s each | Fast sequences remain controllable |
| Safe and lethal normal impact speed | 10 and 40 m/s at 100 HP | At 25 m/s, expect 25 damage |
| Jump and traversal buffers | 0.1 s | One input produces one action |

Use the [current keyboard and mouse layout](../PLAY.md#first-flight). Use movement input relative to the view during free glide. Allow air brakes and steering together. Start with limited air strafing and test speed gain separately.

Calculate deployed alignment as the absolute dot product of unit wing and travel vectors. At negligible speed display full alignment. Preserve the previous turn direction at an exact steering tie, using recent mouse motion if needed. With wing lock released, perpendicular wings remain in unstable equilibrium. Recompute alignment when wings open. Show a hollow arc while retracted. Test both backwards coasting and a return flick.

## Build and test order

1. Build a local test space with a slope, wall, pillar gap and launch channel. Verify equal forward and backwards glide, independent camera rotation, ground transitions, repeated boosts and impact thresholds.
2. Connect two players as soon as basic movement works. Exercise corrections during a boost, wing deployment and shallow collision before expanding the arena.
3. Follow the [greybox build order](design-decisions.md#greybox-build-order). Time crossings between opposite edges from rest on equivalent routes. Compare several clean runs in both directions against the 8–12 second goal. Record the route and final speed.
4. Run free pursuit before tag. For tag, start with a 2 m unobstructed catch radius. Count one catch per entry and require separation before another. Log role swaps, resets and catches separately from observed reversals.
5. Repeat with terrain damage enabled and disabled. Test respawning after a fatal dive. Start with a three-second boundary warning. In training, return out-of-bounds players to the last checkpoint.

## Online play

The prototype runs on Godot 4.8 Standard with GDScript and 60 simulation ticks per second. Keep movement simulation independent of rendering and transport. Profile fast collisions and bandwidth before changing the rate.

The original plan considered a relay. The current build uses direct ENet connections on UDP 39125 with a room code. One player can [host on a LAN](../SETUP.md#play-on-a-lan). For the [two-network test](../SETUP.md#verify-a-session-across-networks), both players join a reachable dedicated Linux server. Neither client needs port forwarding. The prototype has no managed relay or NAT traversal.

The host owns movement, cooldowns, impacts, catches and respawns. Predict local movement, reconcile against host state and interpolate remote motion. Reject incompatible builds before joining. Allow a dropped guest to rejoin the room. On host departure return to the menu with an explanation.

Run a clean connection and a simulated 100 ms round trip with jitter and 2% loss. Compare both players’ views during pillar passes and rapid turns. Record corrections, duplicate catches, missed inputs and divergent impact outcomes. A local test alone cannot establish internet connectivity.

## Decision to advance

Advance when both players can join without router changes, finish the course, use ground and air routes, and each produce at least two genuine reversals during a 15-minute chase. Ask each player independently whether they would play another 15 minutes. If either declines, record what broke the chase and repeat after a focused change. Resolve reproducible collision traps or persistent network disagreement before adding combat.

## After pursuit

- Compare Rogue redirection against standard movement from identical starting speeds. Start with 90% speed retention and a 16 m/s minimum launch speed.
- Introduce the six provisional loadouts from the [handoff](initial-draft/Kinetic_Overcharge_Handoff_v3.md#6-classes-and-provisional-loadouts) in pairs. Compare engagement length, successful escapes, hit clarity and airborne versus grounded outcomes. Keep the same movement kit and test one balance change per session.
- Retain the Operator’s three temporary lightning charges during Armor Overcharge. Expire unused charges when protection ends. Keep the second ability from the handoff as a separate experiment with readable feedback and a movement-based escape opportunity. Evaluate whether opponents can respond before finalising balance.
- Start with 0.35 seconds of boost protection. For simultaneous boosts, apply both protections before resolving interactions. Test opponent contact separately from tag. Keep friendly fire off.
- If EMP ends during a freeze, wait until movement returns before honouring a buffered wing deployment. If both end together, restore movement once, then process the request. Test both expiry orders and simultaneous expiry.
- Record build, settings, route, connection conditions, observations and one proposed change for each test. Revisit match settings after movement and combat feel dependable.
