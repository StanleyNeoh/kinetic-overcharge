# Kinetic Overcharge prototype

The [design decisions](design-decisions.md) and [glossary](../GLOSSARY.md) define the intended behaviour. The recommendations below fill remaining gaps under blanket approval. They are provisional and have yet to be playtested.

## First playable

Two friends on separate networks should be able to chase each other in a Windows build without configuring their routers. Test identical movement kits first. Save class abilities, combat, player collision damage and team scoring for later. Terrain impacts, instant respawns, free pursuit, optional tag and a timed course belong in the first playable.

## Offline modes

[Offline play](../PLAY.md#offline-play) uses the same movement kit without opening a room. Solo training and Bot match use the team rules and local [practice bots](../game/practice_bot.gd). The [practice checks](../game/tests/practice.gd) exercise target respawns, all class abilities, bot combat and returning home. The [trial checks](../game/tests/trials.gd) follow the three Overcharge courses, reload records and compare an assisted finish against a clean best.

The [arena tests](../game/tests/worlds.gd) cover the other nine timed routes, launch channels and records. Hosts choose a map and one [modifier](../PLAY.md#private-room-modifiers) before opening a room. Compare the [modifier tests](../game/tests/modifiers.gd) with [guest synchronisation](../game/tests/world_network.gd) when changing either rule.

## Movement

Use metres and seconds. Store tuning values together so a playtest can change one variable at a time.

| Setting | First trial | What to watch |
| --- | --- | --- |
| Walk / sprint / slow walk or crouch | 8 / 14 / 4 m/s | Ground shortcuts can intercept flight |
| Gravity | 30 m/s² normally, 15 m/s² in Orbit or with Low gravity | Players have time to respond to a fall |
| Forward glide | No engine thrust | W steers. Dive or boost to accelerate |
| Launch channel | 60 m/s upward minimum | Retain lateral momentum |
| Boost towards the crosshair | 12 m/s on Baseline, 13.5 m/s on Quick | Compare speed after redeploying from the same approach |
| Terrain bonus | 1.35× within 1 m of a solid surface at the pulse origin | An intentional wall pass beats an open-air boost |
| Boost cost | 10 HP per pulse, no cooldown | Pulses stack and are fatal at 10 HP or less |
| Soft and absolute speed limits | 180 and 400 m/s | Extra drag above the soft limit gradually reduces speed |
| Wing deployment and retraction | 0.15 s each | Fast sequences remain controllable |
| Wall and ceiling damage | 0.1 HP per m/s of normal speed above 10 m/s, capped at 8 HP | Leave at least 1 HP. Landings cost nothing |
| Jump and traversal buffers | 0.1 s | One input produces one action |

During a glide, lift and steering act perpendicular to travel. Gravity along the flight path reduces speed uphill and adds it downhill. Drag always costs speed. Lift and steering fade as speed falls from 15 to 3 m/s. In the [flight checks](../game/tests/boost.gd), compare the initial climb after a boost, the stall with forward held and the speed recovered in a dive.

The [Overcharge arena](../PLAY.md#exploring-the-arena) is a 1.6 km cube. **Backspace** resets the active time trial or training encounter. With wings folded, hold **Space** through landing to bunny hop. With wings open, hold **S** to brake while steering.

**Q** is the only default boost key and works in any slot. There is no reverse boost. In teams, **E** activates the selected weapon’s ability in slot **1** or **2**.

Select **3** for a [movement tool](../PLAY.md#movement-tools). Compare the following with the same approach speed.

- **Launcher** — Left-click to fire. Hold **Ctrl** to crouch at impact and raise the maximum rocket jump impulse from 22.2 to 27.1 m/s. The impulse falls off with distance.
- **Grapple** — Enable **Slot 3 / Grapple instead of launcher** in **Esc → Controls** and save. Hold left-click to fire a 540 m/s hook with 252 m range. Terrain anchors stay fixed. Hold right-click with the grapple equipped to reel at up to 38 m/s. The line stretches slightly and draws both pilots together. Compare folded wings with open wings aligned with the line, then turn perpendicular for maximum resistance. Release left-click while equipped to detach. Switching slots first keeps the tether.
- **Melee** — Press **E** with either tool selected. Try it while reeling and boosting. A clear strike within 2.5 m eliminates an unprotected opponent in teams. Allow 0.6 seconds between strikes. Solo training offers two passive targets and Pursuit remains unarmed.

Calculate deployed alignment as the absolute dot product of unit wing and travel vectors. At negligible speed display full alignment. Preserve the previous turn direction at an exact steering tie, using recent mouse motion if needed. With wing lock released, perpendicular wings remain in unstable equilibrium. Recompute alignment when wings open. Show a hollow arc while retracted. Test both backwards coasting and a return flick.

## Build and test order

1. Build a local test space with a slope, wall, pillar gap and launch channel. Verify equal forward and backwards glide, independent camera rotation, ground transitions, repeated boosts and impact thresholds.
2. Connect two players as soon as basic movement works. Exercise corrections during a boost, wing deployment and shallow collision before expanding the arena.
3. Follow the [greybox build order](design-decisions.md#greybox-build-order). Time crossings between opposite edges from rest on equivalent routes. Compare several clean runs in both directions against the 8–12 second goal. Record the route and final speed.
4. Run free pursuit before tag. For tag, start with a 2 m unobstructed catch radius. Count one catch per entry and require separation before another. Log role swaps, resets and catches separately from observed reversals.
5. Repeat with terrain damage enabled and disabled. Check that a vertical dive costs no health and a head-on wall hit leaves at least 1 HP. Start with a three-second boundary warning. In training, return out-of-bounds players to the last checkpoint.

## Online play

The prototype runs on Godot 4.8 Standard with GDScript and 60 simulation ticks per second. Keep movement simulation independent of rendering and transport. Profile fast collisions and bandwidth before changing the rate.

Friends can exchange [private Internet invites](../SETUP.md#private-internet-invites) over chat to negotiate a direct WebRTC connection using STUN. Direct ENet rooms use UDP 39125 and an optional room code. One player can [host on a LAN](../SETUP.md#play-on-a-lan). For the [two-network test](../SETUP.md#verify-a-session-across-networks), both players join a reachable dedicated Linux server. Neither client needs port forwarding. The prototype has no built-in relay.

The host owns movement, cooldowns, impacts, catches and respawns. Predict local movement, reconcile against host state and interpolate remote motion. Reject incompatible builds before joining. Allow a dropped guest to rejoin the room. On host departure return to the menu with an explanation.

Run a clean connection and a simulated 100 ms round trip with jitter and 2% loss. Compare both players’ views during pillar passes and rapid turns. Record corrections, duplicate catches, missed inputs and divergent impact outcomes. A local test alone cannot establish internet connectivity.

## Decision to advance

Advance when both players can join without router changes, finish the course, use ground and air routes, and each produce at least two genuine reversals during a 15-minute chase. Ask each player independently whether they would play another 15 minutes. If either declines, record what broke the chase and repeat after a focused change. Resolve reproducible collision traps or persistent network disagreement before adding combat.

## After pursuit

- Compare Rogue redirection against standard movement from identical starting speeds. Check the [Redirect speed limits](../PLAY.md#class-abilities) from rest and through a reversal.
- Introduce the six provisional loadouts from the [handoff](initial-draft/Kinetic_Overcharge_Handoff_v3.md#6-classes-and-provisional-loadouts) in pairs. Compare engagement length, successful escapes, hit clarity and airborne versus grounded outcomes. Keep the same movement kit and test one balance change per session.
- Retain the Operator’s three temporary lightning charges during Armor Overcharge. Expire unused charges when protection ends. Keep the second ability from the handoff as a separate experiment with readable feedback and a movement-based escape opportunity. Evaluate whether opponents can respond before finalising balance.
- Start with 0.35 seconds of boost protection. For simultaneous boosts, apply both protections before resolving interactions. Test opponent contact separately from tag. Keep friendly fire off.
- If EMP ends during a freeze, wait until movement returns before honouring a buffered wing deployment. If both end together, restore movement once, then process the request. Test both expiry orders and simultaneous expiry.
- Record build, settings, route, connection conditions, observations and one proposed change for each test. Revisit match settings after movement and combat feel dependable.
