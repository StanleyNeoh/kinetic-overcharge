# Kinetic Overcharge — Game Design & Development Handoff

**Status:** Revision 3 — approved visual direction and aerial pursuit design, 16 December 2026. Godot preferred; Windows PC first. Values marked approximate are recollections, not verified source-code constants. No original map or assets were inspected.

## 1. Vision
A fast, team-based science-fiction arena shooter where armored infantry use mechanical wings and controlled explosive pulses to traverse expansive three-dimensional arenas. Mobility is a weapon, defense and positioning tool. Ground and aerial engagements must be equally viable; neither should dominate. The propulsion feels violent and discrete, but the overall movement is fluid. The game is a standalone original work, not a Minecraft recreation.

## 2. Origins
Originally built in Minecraft 1.9.4 using command blocks, then updated to 1.19.2 with most logic migrated to datapack functions. Before firework-assisted elytra flight, dropping a bow spawned an instantly detonating charged creeper behind the player, with temporary blast protection. The blast propelled the player and could kill nearby opponents who had not recently boosted. The original Power 255 bow was effectively lethal in one hit. The update replaced it with automatically reloaded crossbows for rapid fire; low damage and rapid regeneration made hits more frequent and satisfying without necessarily shortening fights. Bows and crossbows were substitutes for firearms, not intended standalone weapons. Historical baseline included Jump Boost IV, Regeneration IV, universal glowing outlines and no fall damage; exact effect levels and durations require verification. The later version introduced three symmetric classes with a second-slot item whose use and drop actions triggered different abilities.

## 3. Design pillars
- Explosive, momentum-driven movement with a high skill ceiling.
- **Dynamic Pursuit and Reversal (confirmed):** the hunter can become the hunted at any moment; manoeuvring, terrain use and momentum management should be as decisive as aim.
- Seamless transitions between air, ground and elevated platforms; no dominant environment.
- Distinct class identities and readable counterplay.
- Open but purposeful arenas with obstacles to weave around.
- Shared-life team pressure and satisfying hit feedback.
- Online play with friends from the first playable prototype.

## 4. Core loop and movement
Spawn, choose class, locate opponents, traverse, engage, use abilities, disengage or pursue, and manage team lives. All classes have baseline explosive propulsion, mechanical wings, sprinting, sliding, vaulting and wall running. No fall damage is the initial design intent. Preserve velocity across sprint-to-slide, takeoff, glide, landing, wall run and launch-pad transitions wherever compatible with collision and control. Standard boosts apply discrete impulses rather than continuous jet thrust; steering and inertia matter. Rogue rockets redirect movement much more sharply toward aim direction. Prototype slope surfing inspired by TF2 rocket-jump surfing: redirect velocity along surfaces rather than abruptly stopping. Wall jumping and grappling hooks are deferred options, not requirements. Define acceleration, drag, steering authority, collision response, boost cooldown, velocity limits and camera effects through testing. Avoid forced camera shake or motion sickness; provide adjustable effects. Proposed controls: WASD, mouse aim, jump, sprint, crouch/slide, context vault/wall run, boost, primary/secondary weapon swap, two dedicated class ability inputs. Exact bindings and automatic versus manual traversal remain open.

### 4.1 Dynamic pursuit and reversal
Capture the adrenaline of aerial dogfights in Delivery Must Complete and Project Wingman without turning infantry into aircraft or adopting aircraft simulation controls. The chase itself must be enjoyable, even without weapons. Pursuit advantage is temporary: a defender can force an overshoot, juke, trade altitude for speed, redirect momentum along a slope, weave through pillars, break line of sight or transition through ground routes and re-enter flight from a new angle. Standard explosive boosts require trajectory commitment and inertia; Rogue's sharper directional redirection is a distinct exception with a limited resource. Avoid automatic tracking or universal instant turns that trivialise pursuit. Ability timing should create opportunities for reversal rather than guarantee victory. Test two-player unarmed pursuit early, including whether both players can repeatedly reverse roles, whether terrain enables meaningful choices and whether movement remains enjoyable for a sustained session. Exact turning limits, braking, acceleration and pursuit metrics remain experimental.

## 5. Combat systems
Baseline boost should retain its offensive blast potential and brief self-protection; distinguish self-blast immunity from protection against other players. Prototype timing, radius, damage and friendly-fire policy. Universal opponent outlines through walls are inherited from the original; Rogue temporarily suppresses its own outline. Preserve clear hit feedback and regeneration as a pacing mechanic; exact health, resistance, regeneration delay/rate, damage and time-to-kill are open. Avoid translating Minecraft effect levels literally. Firearms should have distinct engagement roles; projectile versus hitscan behavior, reloads, ammunition, recoil and damage falloff require testing. All classes are available to both teams. No extra classes required initially.

## 6. Classes and provisional loadouts
| Class | Primary | Secondary | Identity |
|---|---|---|---|
| Hacker | Marksman repeater rifle | SMG | Disruption and medium-range precision |
| Operator | Heavy autocannon | Grenade pistol | Heavy pressure and explosive skill shots |
| Rogue | Sniper rifle | Shotgun | Precision positioning and close ambush |

These loadouts were accepted as provisional starting points. The repeater may reward two accurate shots; exact lethality is not decided. Secondary weapons should not duplicate primary roles. Grenade pistol replaces a full grenade launcher to limit heavy-weapon stacking; a full launcher remains a possible later prototype.

### Hacker
**Targeted stall:** originally throwing a snowball while aiming at an enemy interrupted elytra flight and immobilized them for roughly 3–5 seconds. No fall damage. Prototype clear targeting, duration, warning and counterplay; avoid unavoidable prolonged lockouts.

**EMP:** originally dropping the snowball emitted an area effect scrambling enemy equipment, removing wings and secondary ability access while allowing weapon fire and possibly ordinary boosting (uncertain). Unlike stall, it did not directly immobilize. Decide radius, duration, line-of-sight and whether boost remains available. No taser needed initially because disruption is already central.

### Operator
**Armor overcharge:** temporary invulnerability (historically Resistance V instead of IV), visible fire particles, followed by a regeneration-disabled vulnerability window. Later recollection suggests about 3 seconds active and 4 seconds without regeneration; earlier recollection was about 5 seconds active. During overcharge, grants three impact lightning grenades, originally XP bottles; limited range and small blast made them situational. Prototype readable activation and recovery, grenade expiry and damage.

**Homing missile:** aimed enemy lock, historically a tracking trident. Cover/walls were the primary counter; original felt overpowered. Prototype lock warning, line-of-sight rules, tracking limits and escape opportunities. No exact cooldown or damage established.

### Rogue
**Rocket maneuver:** three rechargeable rockets, roughly one per four seconds; original could sometimes chain three to five depending on recharge timing. Each use suppresses glowing/radar outline for roughly four seconds, not true invisibility. Visible rocket trail remains. No standard explosive blast; immediate directional redirection enables tight turns and tactical movement. Preserve both short dodges and longer traversals.

**Blinding smoke:** consumes all available rockets and creates a lingering particle cloud, historically around ten blocks in radius (approximate). Players entering receive temporary blindness. Can deploy in air or on ground, enabling aerial route denial and enclosed-space disengagement. Decide cloud duration, blindness persistence, team/self effects and minimum rocket requirement. Keep visual readability and accessibility in mind.

## 7. Modes
**Elimination:** no respawns; last surviving team wins. Intended quick rounds. **Last Team Standing:** shared team life pool, historically approximately 20; first team to exhaust its effective lives loses. Clarify whether the final active players must be eliminated after the pool reaches zero, and whether initial spawns count. Prototype proposed default: pool counts respawns, surviving players remain until eliminated. Team size, round length, ties, spawn protection, class switching and reconnect behavior remain open. Start with private team matches; no ranked progression required.

## 8. Arena
Original arena was roughly 256 × 256 Minecraft blocks, built over desert and jungle with a Titanfall-inspired village, tall and shorter buildings and evenly distributed thin pillars. Large portions were unfinished natural terrain. Standalone arena should be purpose-built, not a literal reconstruction or fixed metric conversion. Open flight corridors, pillar weaving, varied building heights, ground cover, interiors, ramps and elevated routes. Some pillars contain ground-accessible vertical launch channels; preserve incoming momentum where feasible. Sky village connects several pillars, allowing elevated foot combat and immediate flight transitions. No established lore for the village. Avoid empty air and overly dense obstacles. Test sightlines, spawn safety, route diversity, collision readability, ground/air viability and whether cover counters missiles. Build a graybox before detailed art.

## 9. Art and audio — approved direction

### 9.1 Visual identity
The latest concept iteration is the approved visual direction. Synthesise Neon White's crisp graphic readability, Manifold Garden's monumental geometric architecture and spatial repetition, and Marathon's bold synthetic colour blocking and industrial graphic design. Retain the angular, intentionally rough low-poly foundation explored through Out of Action and Due Process, and Titanfall's functional military equipment language. The earlier 40/20/20/20 reference mix is historical exploration, not a binding ratio for the new direction. Do not copy existing game assets, logos or character designs.

The target is a distinctive indie shooter, not photorealistic AAA concept art: visible polygonal facets, simple meshes, broad flat material regions, hard-edged shadows, selective roughness and restrained texture detail. Deliberate rawness is welcome; visual noise, poor readability and accidental asset inconsistency are not.

### 9.2 Environment and palette
- Monumental off-white and cool grey concrete forms, deep charcoal shadow masses and open cyan/blue skies.
- Large, saturated orange, acid yellow, magenta or red accent panels; use a restrained subset per arena zone. Exact palette is not locked.
- Repeating pillars, suspended bridges, oversized rings, ramps and intersecting geometric volumes create a surreal industrial megastructure. Keep navigable routes physically coherent; impossible gravity and floating-only maps are not requirements.
- Oversized sector numbers, directional symbols and industrial markings support navigation at speed. Use original typography and symbols.
- Preserve expansive flight corridors, thin pillar weaving, ground-level cover and elevated foot combat. Do not sacrifice ground viability for architectural spectacle.

### 9.3 Characters, weapons and effects
Human-scale armoured infantry with readable angular silhouettes and deployable mechanical wings, informed by Marvel Falcon. Hacker is lightweight, Operator heavy, Rogue agile; these are silhouette proposals rather than fixed model sheets. All weapons are firearms. Use chunky, simplified gun geometry and strong material separation. Project Orion remains the conceptual propulsion reference: discrete concussive detonations, short shockwaves and subsequent coasting, not continuous jet thrust. The latest mockups depict elongated exhaust trails; interpret these as brief stylised motion accents or Rogue-specific rocket effects, not a change to baseline propulsion. One exploratory image depicts aircraft-like silhouettes; these are not approved player forms. Players remain infantry, not aircraft.

### 9.4 HUD, audio and implementation
Use crisp graphic HUD typography, sparse high-contrast indicators, readable team outlines, ammo, health, ability charges and team lives. First-person remains a proposed gameplay camera; third-person is useful for promotional views. Distinct boost impulses, glide wind, weapon hits, EMP, missile warnings and overcharge recovery should communicate state without overwhelming the player. Provide adjustable FOV, reduced shake/flash and colour-independent team cues. Prototype flat-shaded or selectively cel-shaded Godot materials, modular low-poly meshes and inexpensive effects; exact shaders, polygon budgets and performance targets require profiling. Prioritise readable silhouettes at high speed over decorative detail.

## 10. Technical architecture (proposed)
Godot 4.x preferred, exact version and language to be selected after a movement/network spike. Windows PC first. Separate input, movement simulation, combat, abilities, match state, presentation and networking. Data-driven class/weapon/ability resources; shared movement rules with class-specific modifiers. Fixed simulation tick, timestamped input commands, authoritative host/server validates movement, damage, cooldowns, life pool and spawn state. Client prediction and reconciliation for local movement; interpolation for remote players; bounded lag compensation for appropriate weapon types. Avoid trusting client hit/damage reports. Test high-speed collisions, packet loss, jitter and correction artifacts. Profile physics and network bandwidth before choosing tick rate. Player-hosted private matches initially; internet connectivity without manual port forwarding is a requirement, so evaluate relay/NAT traversal or a hosted server. Steam lobbies, invitations and relay integration are candidates, not assumed available before Steamworks setup. Dedicated servers later. No claim that any networking solution is implemented. Keep transport/session abstraction to support later Steam distribution. Establish reproducible builds, version compatibility, logging, crash reporting and basic abuse controls.

## 11. Prototype milestones and acceptance
1. Movement graybox: boost, glide, slide, vault, wall run, slope interactions and launch pads. Verify transitions retain intended velocity, collisions do not trap players, and Rogue turns are measurably sharper.
2. Internet multiplayer spike: two PCs on separate networks join a private match without port forwarding; validate prediction, reconciliation, disconnects and authoritative state. Test simulated latency/loss as well as real connections.
3. Unarmed online pursuit gate: test two players chasing, juking, forcing overshoots and reversing roles through air and ground routes. Iterate movement and arena geometry before committing to weapon balance.
4. Combat sandbox: implement six provisional firearms, boost damage, health/regeneration, outlines and all six class abilities. Verify cooldowns, targeting, counterplay and readable feedback.
5. Match loop: both modes, team life accounting, round reset, class selection and victory. Test simultaneous deaths and disconnects.
6. Arena vertical slice: purposeful open space, pillars, varied buildings, launch channels and sky village. Playtest ground and air engagement rates, outcomes, travel times and class/weapon balance; no numeric balance target established yet.
7. Presentation pass: original placeholder-to-production asset pipeline, class silhouettes, effects, audio, HUD and accessibility. Package a friend-playable Windows build; Steam store release is a future goal, not first prototype dependency.

## 12. Test matrix and open decisions
Automated tests: movement state transitions and velocity invariants; ability resource consumption and expiry; smoke entry/exit; outline restoration; damage immunity boundaries; missile occlusion; team life atomicity; respawn and round reset; invalid network inputs. Multiplayer integration tests: latency, jitter, packet loss, reconnect, host departure, simultaneous kills and version mismatch. Manual tests: comfort, aiming while flying, terrain surfing, class readability, ground/air balance and weapon role differentiation. Open: camera perspective, team size, controls, exact physics, damage/cooldowns, friendly fire, outline visibility, spawn rules, exact art palette and shader implementation, networking provider and budget. Treat historical numbers as approximate, not final tuning.

## 13. Promotional concepts and optional trailer brief
Create original concept art: (A) cinematic hero key art featuring three armored winged classes and explosive propulsion; (B) wide arena concept showing pillar weaving, ground village, launch channels and elevated sky village; (C) illustrative gameplay mockup with first-person firearm, readable HUD, airborne opponents and grounded routes. These are visual targets, not screenshots or evidence of implementation. Optional proof-of-concept trailer, not required for prototype: 30–45 seconds, opening wide arena shot, aerial pursuit with an unexpected role reversal, explosive launch and glide, ground slide/wall run transition, Hacker disruption, Operator overcharge, Rogue sharp turn and smoke, team clash, title card. Use original or properly licensed assets; do not imply cinematic footage is actual gameplay. No video production commissioned in this handoff.

## 14. Handoff guidance
Build the smallest online vertical slice before expanding scope. Keep decisions and tuning data versioned; record playtest findings and distinguish confirmed requirements from experiments. Do not assume the Minecraft source or any third-party assets are available. Preserve the experience rather than its historical implementation. The primary success criterion is that friends can play a responsive, distinctive movement-driven arena shooter together over the internet.


## 15. Approved visual references

The following latest concept images establish the approved art direction, not actual gameplay screenshots or final assets. Earlier gritty and polished fantasy-style mockups are superseded. The aircraft-like exploratory image is deliberately excluded from the approved reference package. Continuous-looking trails are subject to the propulsion guidance in section 9.

- [First-person gameplay and graphic HUD](assets/approved_gameplay.png)
- [Human-scale aerial pursuit and geometric arena](assets/approved_aerial_pursuit.png)

![First-person visual target](assets/approved_gameplay.png)

![Aerial pursuit visual target](assets/approved_aerial_pursuit.png)
