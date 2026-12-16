# Kinetic Overcharge design decisions

These decisions refine the [original handoff](initial-draft/Kinetic_Overcharge_Handoff_v3.md). See the [glossary](../GLOSSARY.md) for pursuit terminology.

These notes capture the design interview. The [prototype defaults and acceptance tests](prototype.md) cover remaining choices under blanket approval. Treat tuning values as starting points and revisit them after playtests.

## First playable

Two friends on separate networks can join a private, unarmed pursuit session without manual port forwarding. Use one greybox arena, shared movement, unlimited respawns, a position reset and a way to swap starting roles. Include terrain impact damage, immediate respawning after death and a damage-free training option. Leave weapon combat, class abilities and match scoring for later builds.

Watch for repeated reversals by both players across air and ground routes. Ask whether both would voluntarily keep chasing for another fifteen minutes. A reset or assigned role swap provides no evidence of a reversal.

## Movement and camera

- Use first-person throughout play. Reserve third-person views for spectators, replays and promotion. Keep the horizon stable and camera roll adjustable.
- Let players look directly behind them while retaining their trajectory. View direction can influence subsequent steering.
- Use a dedicated wing input to deploy or retract wings in the air. Landing retracts them automatically. Players can choose to free-fall.
- Give gliding a high speed ceiling. Diving builds speed and climbing spends it. Tune the ceiling through playtests.

## Awareness

Start with continuous enemy outlines through walls. Cover can interrupt sight while the outline still reveals position. Preserve Rogue's temporary outline suppression when classes arrive. Compare a reduced-information variant in playtests before locking in visibility rules.

## Core combat

A typical engagement should allow several movement decisions after the first hit. Test whether either player can disengage, reposition and reverse a pursuit.

- Keep all traversal actions available while attacking, reloading or switching equipment. Airborne and grounded players have the same inherent accuracy.
- Ordinary hits preserve momentum and flight control. Only explicit movement effects such as class abilities, terrain impacts or boost knockback should disrupt movement.

### Health and recovery

Start all three classes at 100 HP. After 3 seconds without taking damage, regenerate 25 HP per second up to full health. Any health loss, including minor impact damage, interrupts healing and restarts the full delay. A fully blocked hit causes no health loss. Movement, boosting, gliding and attacking leave recovery uninterrupted.

A player at 1 HP can recover fully in about 7 seconds after the last hit. Preserve movement, vision and aiming at low health. Start without health pickups, permanent health loss or separate shield pools.

- Integrate a subtle countdown into the health bar. Use peripheral cues and restrained audio for low health.
- Keep exact enemy health hidden. Enable optional damage numbers by default during development.
- Tune the delay and healing rate separately. Compare continuous regeneration only as a playtest alternative. Check whether scattered hits still matter during a chase and whether breaking contact gives the defender a chance to recover and reverse it.

### Combat feedback

- Confirm each successful hit immediately with a crisp hitmarker and a sound audible over flight noise. Distinguish ordinary hits, critical hits and protected targets. Give eliminations their own brief visual and audio cues that leave the view clear.
- Show incoming damage direction, including whether it came from above or below where practical. Damage never shakes the camera or displaces aim.
- Show brief armour flashes, particles and subtle hit reactions on other players. These effects leave movement and collision unchanged.

### Boost interactions

Use these rules for the initial boost combat playtest.

- Measure proximity from the pulse origin. Intervening solid geometry blocks damage and knockback. Teammates are immune to both by default.
- Apply knockback as an impulse added to existing momentum. Displaced players immediately retain steering, wing control, air brakes with deployed wings and any available boost.
- Boost protection prevents self-damage while preserving propulsion. It also blocks damage and knockback from enemy boosts. Ordinary incoming damage still applies. Protection expires before the shared boost cooldown ends.
- Signal active protection to opponents through the wings or outline. Make the cue visually distinct from Operator invulnerability.
- Standard boosts use their shared cooldown independently of health, ammunition and class resources.

Test opponent knockback and brief protection against other players’ boosts as separate experiments. In a close pursuit, compare the same encounter with each effect enabled separately and then together. Watch whether both players retain a chance to reverse the chase.

## Classes and abilities

Hacker, Operator and Rogue share baseline acceleration, gravity, drag, boost strength and speed limits. Every class can use every traversal technique, including forward blasts, surfing, backwards gliding, air strafing, wall jumps and short taps of wing lock. Convey the Operator’s weight through animation, sound and visual effects.

- Hacker disrupts enemy manoeuvres to create interception opportunities.
- Operator uses temporary invulnerability to take dangerous approaches and sustain pressure.
- Rogue uses sharp changes of direction and temporary outline suppression to escape or reverse a pursuit.

Start with two dedicated abilities per class and no passive bonuses. Abilities recharge through cooldowns or class resources independently of eliminations, damage dealt and pickups. Allow activation during all movement states by default, including during a boost.

For each ability, demonstrate at least one response available to every class through ordinary movement, timing or terrain. Test the response without using a class ability.

### Overlapping abilities

Apply compatible effects together. Resolve movement conflicts in descending priority.

1. Positional freeze
2. Equipment and wing shutdown
3. Forced wing deployment or retraction
4. Player movement input
5. Passive aerodynamics

Resolve damage protection independently. Only actual health loss restarts the ordinary regeneration delay. Cooldowns and resource recharge continue throughout disruption. Show a separate compact icon and radial countdown for each active restriction.

Targeted stall and EMP can apply in either order. Each has its own duration and subsequent immunity window. EMP retracts the wings even during a freeze.

| First effect to expire | Remaining restrictions |
| --- | --- |
| Targeted stall | Resume at 50% of pre-freeze velocity. Airborne players enter free-fall with ordinary boosts available. EMP still blocks wings and class abilities. |
| EMP | Stay frozen until stall ends. Non-movement class abilities become available again. |

During stall alone, an Operator may activate Armor Overcharge and a Rogue may deploy smoke if they have a charge. EMP blocks both activations but leaves ongoing Overcharge, smoke and Rogue outline suppression on their original timers.

### Hacker targeted stall

Require 0.6 seconds of uninterrupted tracking of a visible opponent. Give the target a visual and audio warning during acquisition. Solid cover or smoke breaks acquisition. An interrupted attempt incurs a two-second retry delay.

Freeze grounded and airborne opponents in place for 1.5 seconds. Suspend gravity, drift and external displacement. Disable boosts and movement abilities. Players can still attack and use non-movement abilities. Reduce look sensitivity to 70% without adding input latency.

Unless EMP retracts the wings, preserve wing deployment and the wing vector throughout the freeze, even when the target turns the camera. On release restore 50% of incoming velocity along the original trajectory and return normal look sensitivity. Start with a 12-second cooldown and three seconds of immunity to further targeted stalls after release.

Show fragmented geometric outlines and suspend wing animations. Make the effect clear to the affected player and observers. Prototype the frozen player as an immovable obstacle for opponents. Teammates still pass through.

Test a stationary target, a ground sprint, a fast dive and a sideways glide. Check for unwanted displacement during the freeze, accidental collision deaths and a fair chance to recover on release. Treat all values as initial playtest settings.

### Hacker EMP

After a 0.4-second audiovisual warning, emit one instantaneous pulse from the Hacker’s current position. The Hacker moves freely during the warning. Start with an 18 m radius, three seconds of disruption, an 18-second cooldown and three seconds of EMP immunity after disruption ends. Tune the radius against arena scale.

Only opponents within range and unobstructed by solid geometry at emission are affected. The Hacker, teammates and later arrivals are unaffected.

- Retract wings immediately and preserve velocity. Airborne targets enter free-fall unless frozen. Disable wings and air brakes for the duration. Buffer requested wing deployment until recovery, using the cursor direction at deployment.
- Disable both class ability inputs and enemy outlines. Keep cooldowns and resource recharge running. Existing effects, including Armor Overcharge and deployed smoke, continue.
- Retain ordinary forward and rear blasts, ground traversal, attacking, aiming and reloading.
- Show brief digital distortion followed by clear disabled-equipment indicators and a recovery countdown. Keep navigation, health, vision and camera control readable throughout.

### Operator Armor Overcharge

Activate immediately during any ordinary movement state. Start with three seconds of invulnerability and a 20-second cooldown. Activation preserves velocity, wing alignment and movement controls. Impacts still remove momentum and knockback still applies. Targeted stall, EMP and smoke still affect the Operator. An active Overcharge continues on its original timer through disruption.

Disable healing throughout Overcharge and for four seconds after expiry. Run the ordinary three-second regeneration delay concurrently. Healing resumes once both timers have expired. For example, activating at second 0 allows healing at second 7 if undamaged. Taking damage at second 6 delays healing until second 9.

Signal activation at range with bright emissive armour seams, angular energy effects and distinct mechanical audio. In the last half-second, show the effect destabilising. During recovery, show fading thermal vents and dimmer armour accents so opponents can recognise the healing restriction.

### Rogue rocket manoeuvre

Spend one charge to redirect velocity immediately towards the cursor, including through a 180° reversal. Preserve most incoming speed and provide a minimum launch speed for stationary or slow starts. Align deployed wings with the new trajectory. Tune the minimum speed and retention through playtests.

Store up to three charges. Restore one charge every four seconds, sequentially. Start with a 0.2-second minimum interval between manoeuvres. Standard boosts retain their own cooldown and remain available during recharge. The manoeuvre produces no standard boost pulse.

Each use suppresses the enemy-visible outline for three seconds. Subsequent uses refresh the timer to three seconds without stacking durations. Attacking and ordinary boosting preserve suppression. The Rogue remains visible and leaves a distinctive temporary trail.

Test activations at 0 and 4 seconds. The outline should return between seconds 3 and 4. With stored charges, activating at 0 and 2 seconds should instead suppress the outline continuously until second 5. Stored charges can bridge gaps temporarily. Sustained use cannot maintain permanent suppression.

### Rogue blinding smoke

Require at least one rocket charge. Consume all available charges and restart the four-second recharge timer from zero. Use these initial values for playtesting.

| Charges spent | Radius | Cloud duration |
| --- | --- | --- |
| 1 | 6 m | 3 s |
| 2 | 9 m | 5 s |
| 3 | 12 m | 7 s |

Deploy instantly around the Rogue in any movement state. The cloud stays at its deployment position and altitude. Solid walls block its effects on players behind them. Give the cloud a clear boundary so approaching players can react.

Enemies inside retain nearby visibility, readable HUD elements and full control. Restore their visual range over about one second after exit. Impact damage still applies. The Rogue and teammates can see the cloud but are immune to blindness.

Obscure enemy outlines when looking through the cloud or from within it. Test a fly-through, a pass behind the cloud without entering, and a player separated from the cloud by a solid wall. Check close-range legibility and recovery at high speed.

## Team matches (provisional defaults)

Design around 4v4 and support smaller private games down to 1v1. Allow duplicate classes on a team. Revisit restrictions only if playtests reveal a balance problem.

Last Team Standing is the primary mode because shared respawns encourage experimentation and repeated engagements. Elimination is the higher-stakes alternative.

In Last Team Standing, start with five shared respawns per team member, excluding initial spawns. Reserve one immediately on death if available, including after fatal impacts and boundary eliminations. Respawn after three seconds. Surviving players and reserved respawns remain in play when the pool runs out.

At ten minutes compare effective lives. A tie triggers sudden death with no further respawns until one team is eliminated. In Elimination, play three-minute rounds to five round wins.

Allow class changes between lives in Last Team Standing and between rounds in Elimination. Preserve relevant ability cooldown progress across switches. Identify classes through silhouettes and outline symbols.

Private hosts can adjust mode, team size, shared respawns, duration, friendly fire, impact damage, ability availability and automatic team balancing. Defer further mode tuning until core gameplay has been tested.

## Pursuit exercises

Offer free pursuit and an optional tag exercise. Register a catch when the pursuer enters a small proximity radius. Track catches separately from reversals. Two equally fast players on a straight route can remain equally far apart. Closing the gap requires route choice, altitude, timing or anticipation. Give neither player a pursuit speed bonus.

## Flight and propulsion

- At higher speed, widen the turning circle. Efficient gliding has low drag. Sharp manoeuvres, climbing and impacts cost speed. Looking backwards during auto-alignment with no movement input preserves glide efficiency and direction.
- Reduce acceleration progressively near a high soft speed ceiling. Keep a separate absolute safety limit.
- Both blast directions add momentum. An opposing impulse brakes first and a sideways impulse adds lateral speed. Rogue retains sharper redirection and rechargeable rockets.
- Allow a boost from a standstill on the ground, including horizontal launches into slides. Skilled players can sustain flight indefinitely by timing boosts and managing their glide.
- Both directions work in open air. Either receives a terrain bonus when the pulse originates near a solid surface. Cursor placement controls the direction and therefore where the pulse originates.
- Align boosts with velocity for the greatest speed gain. Skilled players can chain well-timed boosts to travel substantially faster than ordinary cruising speed. Keep sustained flight accessible with rear blasts and gliding.

### Blast direction

Name the blast for its origin. Rear blast propels the player towards the crosshair. Forward blast propels them away from it with a stronger impulse. Both share a short fixed cooldown. Default to rear blast with a direction toggle. Also offer hold-to-invert and separate bindings. Show the active direction on the HUD.

Keep the selected direction across boosts until the player switches it. Start playtesting with a forward blast impulse 45% stronger than a rear blast under identical conditions. The resulting speed depends on existing momentum, alignment, the terrain bonus, wing drag and the soft speed ceiling. Allow these effects to combine.

Reward expert execution with a substantial advantage in retained speed. A mistimed or misaligned forward blast can cost more speed than a rear blast or send the player into an obstacle. Rear blasts preserve a clear view of the route and allow immediate acceleration towards it.

### Wing control

Deployed wings provide lift and stronger steering. Retracted wings reduce drag, remove wing lift and limit steering to air strafing. Use short physical transitions with no separate toggle cooldown initially. Redeploying along the trajectory preserves speed. An aggressive course change costs speed. During auto-alignment, looking around alone carries no penalty.

During auto-alignment the wings gradually follow the flight path. Movement inputs can steer while the camera remains free. Hold the wing lock key to steer with the view. Looking up pulls out of a dive, looking down pitches into a dive, and looking left or right steers through a turn. Release the key to resume auto-alignment. Momentum limits how quickly the flight path follows the wings.

A tap of wing lock starts a partial turn. Varying the length and spacing of taps regulates the average steering rate. Larger corrections turn the wings faster. Releasing the key ends the command immediately. Residual steering and drag persist as the wings gradually realign with the flight path.

### Wing lock and front-to-back symmetry

Represent the wings with one unit vector. The vector and its negative give identical flight behaviour. Visible wing poses follow the simulation and can be animated independently.

Wing lock steers the wing vector towards the nearer of the view direction and its opposite. Auto-alignment uses the direction of travel instead. The meter always measures alignment with travel, so the HUD needs no separate wing facing indicator.

For a fixed view, the requested turn never exceeds 90°. Test that 0° and 180° request no turn, 10° and 170° each request a 10° correction, and 90° requests the maximum correction. At exactly 90° either turn is equally short. The choice of turn direction remains open.

### Wing alignment

With wing lock released, parallel (0°) and antiparallel (180°) wings are equally stable. Both give 100% alignment and identical lift, drag and handling under the same conditions. The camera can turn freely. Show alignment on a thin arc around the crosshair alongside the optional flight-path marker.

At 90° to travel, alignment is 0%. At a given speed, deceleration from misalignment peaks here and directly opposes travel. This is an unstable equilibrium. Auto-alignment alone applies no turning force at exactly 90°. A small disturbance selects the nearer equilibrium. The flight path can still change under gravity and other forces.

Test at a fixed travel direction with wing lock released. At 89° the wings turn towards 0°, at 91° towards 180°. Check that mirrored offsets recover at the same rate and that both settled orientations give the same glide performance.

With wings retracted, set alignment to 100% and remove wing lift and wing drag. Preserve existing velocity. Gravity bends the path into an arc, so a climbing player can still rise before falling. Air strafing remains limited.

On every deployment, orient the wings towards the crosshair, even with wing lock released. Preserve incoming velocity and calculate alignment from the opening orientation and current flight path. Recalculate alignment as the wings open.

After a forward blast, open facing along the new trajectory to see the route ahead or directly opposite it to coast backwards while watching a pursuer. Both preserve speed. Opening roughly 90° across the flight path deliberately brakes. Once open, the wings resume auto-alignment unless wing lock is held.

### Aerodynamics

Keep gravity consistent across movement states. Model lift and drag separately and tune them for responsive play. Allow exaggerated lift, momentum retention, air strafing and propulsion when they improve control.

- Retracting the wings in a dive allows greater speed with less control. After deploying, a sweeping pull-up carries most of that speed into horizontal flight. Abrupt pull-ups cost more speed.
- With default bindings, hold crouch during a glide to apply the air brake. It works even at 100% alignment and leaves the wing vector under normal steering control. The meter continues to show actual alignment. Partial steering remains available. Air braking adds to drag from misalignment. At a given speed, braking at 0% alignment produces maximum deceleration. Retracting the wings disables the air brake. There is no cooldown or usage limit.
- At low speed, let lift fade into a gentle glide stall. Preserve control and camera orientation as the player descends and recovers speed.

### Wing resistance and timing

One advanced sequence is to flick to face opposite the intended acceleration, retract the wings before the pulse, use a forward blast, flick back, align with the resulting trajectory and redeploy. Test how wing timing affects retained speed while keeping free look independent of steering.

Deployed wings resist rapid speed changes during a boost. A change of heading alone adds no extra boost resistance. Sharp steering still has its usual energy cost. Drag is lowest when the wing vector is parallel or antiparallel to travel and highest when it is perpendicular.

Keep the initial impulse identical for the same blast type regardless of wing state. Compare retained speed after redeployment with the same approach and blast using deployed wings throughout. Check whether retraction rewards timing or becomes compulsory on every boost.

## Ground movement and surfaces

- Sprint automatically at full movement input. Offer a walk modifier. At ordinary running speeds, grounded players can change direction and brake substantially faster than airborne players.
- A deliberate slide preserves most horizontal speed on a shallow landing. Ordinary landings apply stronger friction. Continue sliding until crouch is released or momentum runs out. Friction, slope and entry speed determine distance. Allow gradual carving and reduce speed on sharp turns.
- Steep descents can keep accelerating a slide up to the shared soft speed ceiling.
- Hold jump to repeat jumps on landing. Retained momentum depends on landing quality and movement technique.
- Jumping towards a low, clearable obstacle automatically triggers a vault. Preserve entry momentum and keep the player in control.
- A shallow landing or glancing wall contact is safe when the speed into the surface stays within the safe threshold. Preserve momentum along the surface and remove the component into it. Ground friction applies after contact.
- Hold jump and move towards a suitable wall to initiate a wall run. Release jump to detach. Press jump again within a short grace period to wall jump. Passing close to a pillar alone must leave the player free to continue flying. Entry speed determines how long the run can last as gravity pulls the player down. Use no fixed timer.
- Prototype wall jumps that redirect momentum away from the wall with less propulsion than a boost.
- Allow immediate wing deployment after jumping, sliding off an edge, vaulting or leaving a wall run. Carry velocity into flight.

### Impact damage

This supersedes the initial handoff’s no-fall-damage assumption. Hard landings and direct impacts with walls can injure players. A sufficiently fast head-on collision can kill a player at full health immediately. Speed along the surface remains useful for surfing.

Use the incoming speed perpendicular to the surface immediately before contact. Motion parallel to the surface contributes no damage. Apply the same quadratic damage curve to falls and other terrain impacts.

Subtract the safe speed before squaring so small overruns cause little damage. Use `damage = k × max(0, v_perp − v_safe)²`. Here `v_safe` is the highest safe impact speed and `k` sets the damage scale. Doubling the excess speed quadruples damage. Test at the threshold, just above it and at the intended lethal speed.

Test a fast shallow landing, a glancing wall pass, a hard vertical landing and a high-speed head-on wall impact. Hold approach speed constant while varying the angle. Check both health loss and retained speed. Tune the thresholds through playtests. At the same impact velocity, standing, crouching and sliding take equal damage. Sliding changes speed retention after contact.

### Player collision

Use identical body collision dimensions across all three classes. Only the body collides with terrain. Deployed wings cannot take damage or catch on obstacles. Animate them around nearby geometry independently of the aerodynamic wing vector.

Teammates pass through each other. Prototype physical contact between opponents that redirects momentum. Compare glancing passes and head-on collisions at high relative speed. Check that two teammates can cross a narrow doorway and that every class can glide through the same gap with wings deployed.

### Impact interactions in matches

- Prototype collision damage between opponents at high relative speeds. Teammates cannot damage each other through direct contact.
- Credit an opponent who causes a fatal terrain impact when responsibility can be established. Test a forced collision and an unrelated crash during pursuit.
- After the Hacker’s targeted stall ends, impact damage still applies. Give the released player an opportunity to recover before a collision.
- The Operator takes no impact damage while Armor Overcharge grants invulnerability. Test impacts just before and after expiry.

## Movement training

Aim for a large movement skill gap while keeping basic flight approachable. Give players a way to practise advanced techniques independently.

Include a repeatable traversal course with timed checkpoints alongside the first greybox pursuit arena. Players can compare routes and techniques independently of an opponent. Provide an optional speedometer and velocity direction indicator, both enabled by default during development.

## Controls

Prioritise keyboard and mouse in the first playable. Make every action rebindable and support controller mappings from the outset. Test controller flicks separately. The full layout reserves inputs for combat and match features in later builds.

| Default input | Action |
| --- | --- |
| WASD | Move and air strafe |
| Mouse movement | Look and aim |
| Space | Jump, bunny hop, vault, wall run and wall jump |
| Left Shift | Deploy or retract wings |
| Left Ctrl | Crouch, slide or apply air brakes |
| Left Alt | Hold wing lock |
| Mouse 4 | Boost |
| Mouse 5 | Toggle blast direction |
| Left / right mouse button | Primary fire / aim |
| Q / E | First / second class ability |
| R | Reload |
| F | Interact |
| 1 / 2 | Select weapon |
| Scroll wheel | Switch weapon |
| Tab | Scoreboard |

Provide keyboard alternatives for both side buttons. See the [prototype controls](prototype.md#movement) for initial bindings.

Holding crouch in the air prepares a slide on landing. With the default shared binding it also applies the air brake while wings are deployed. Allow separate air brake and crouch bindings so a player can prepare a slide without braking.

Use short, configurable input buffers for jumping, sliding, wing deployment and boosting. Verify that holding jump through a landing repeats the jump without deploying wings and that passing a wall without directional input towards it leaves flight uninterrupted.

## First arena

Build a static, indestructible greybox with a roughly square footprint, rounded corners and 180° rotational symmetry. Use distinct landmarks and colours to distinguish the two sides while keeping equivalent routes. Start with an 8–12 second crossing for an experienced player using efficient movement. Tune dimensions from timed runs through the playable geometry.

### Connected layers

- Ground streets, interiors, tunnels, ramps and cover give players protected routes. Some ground shortcuts should beat flight between the same points so a player can intercept a pursuer.
- Mid-altitude rooftops, bridges, pillars and flight corridors link the streets to higher routes.
- At high altitude, the sky village supports sustained foot combat with accessible interiors, connected rooftops, bridges, cover and multiple exits into open air. Suspended platforms connect to open flight routes.

### Routes and hazards

A monumental hollow ring complex spans multiple layers and interrupts direct cross-arena flights. Support foot combat on its foundations and upper surfaces. Provide several openings, internal routes and room to weave through surrounding pillars. Vary pillar height, thickness and spacing to support both forgiving routes and tight, technical ones.

Integrate curved ramps, banked surfaces and sloped foundations for surfing. Put open-topped launch channels in selected hollow pillars with ground entrances and intermediate side entrances and exits. Keep steering available and let players choose their exit trajectory. Preserve horizontal momentum while adding vertical speed so fast arrivals can exit diagonally.

Use soft horizontal and vertical boundaries. Warn players and allow time to return before elimination. Preserve momentum across the boundary. Keep the first arena free of additional hazards such as moving machinery and damaging barriers.

### Greybox checks

Time equivalent crossings from both sides. Compare a ground shortcut and a flight route between the same endpoints. Test stationary and high-speed entries into launch channels, then run a pursuit through all three layers in both directions. Check that the boundary warning leaves time for a high-speed turn back into play.

### Circuits and shortcuts

Connect continuous perimeter loops, figure-eight routes through the central rings and vertical circuits through launch channels and elevated structures. Each circuit should support repeated laps without forced reversals.

- Accessible routes have wide openings and generous clearance.
- Intermediate routes combine pillar weaving, banked turns and elevation changes.
- Advanced routes reward precise surfing and timed wing transitions with faster shortcuts through narrow gaps.

Add a compact underground network of broad tunnels, maintenance passages and occasional large chambers. Keep players close to surface engagements. Reaching the sky village requires a deliberate ascent via boosts, launch channels or elevated routes. An ordinary jump from ground level cannot reach it.

### Readability

Use large numbers, colour and distinctive landmarks to identify sectors for team callouts. Start without a minimap and check whether players can navigate by geometry, markings and outlines. Simplify collision surfaces around decorative pipes, trim and small protrusions so players can judge clearance at speed.

### Greybox build order

Develop geometry alongside movement. Use each stage to test scale before expanding the layout.

1. Start with a flat movement test area.
2. Add walls, ramps and surfing surfaces.
3. Build a pillar weaving course.
4. Add launch channels and elevated platforms.
5. Connect ground and aerial pursuit routes.
6. Complete the symmetrical arena around the central ring complex.
7. Add the sky village and underground network.
