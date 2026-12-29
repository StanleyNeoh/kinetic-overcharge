# Kinetic Overcharge

[Documentation](README.md) · [Play V2](../v2/game/README.md#play) · [Entry format](agents/domain.md#glossary-entries)

Armoured infantry use momentum and terrain to chase opponents and reverse the advantage in team arena matches.

## Language

### Movement and pursuit

**Glide**:
Wing-assisted flight in which a player trades altitude for speed or speed for altitude. Forward input steers without adding thrust.
_Avoid_: Hover

**Wing vector**:
The direction the wings point during a **Glide**. In V2 the nose follows the pilot’s view.

**Wing alignment**:
How closely the **Wing vector** lines up with the flight path. In V2, flying nose first gives 100% alignment. Sideways or reverse travel gives 0% and maximum drag from misalignment. Retracted wings read 100% and provide no lift.

**Backwards glide**:
In V1 only, an efficient **Glide** while looking opposite the direction of travel. In V2, turning to face a pursuer directly behind you causes a **Glide stall**.

**Free-fall**:
Airborne motion with the wings retracted. Gravity curves the player’s path while **Air strafing** provides limited control.

**Glide steering**

Hold Jump in the air and aim along the intended flight path. In V2, faster turns require more room.

**Air brake**:
A control available with deployed wings that adds braking force to drag from **Wing alignment** while preserving some steering control.

**Glide stall**:
A loss of lift and steering during a **Glide**. In V2, a pilot who runs out of speed in a steep climb or turns against the flight path starts to fall. Aim down to build speed, then level out to recover.

**Boost**:
A propulsion pulse from behind the player that adds momentum towards the crosshair. Each paid boost costs 10 HP and delays healing for at least 0.55 seconds. Pulses stack without a cooldown and can kill the player.
_Avoid_: Jet thrust

**Rocket jump**:
A launch away from a nearby rocket impact.

**Grapple**:
In V2, every pilot has Grapple in slot 3 and can use it during a Glide. Grapple tethers a pilot to terrain or another pilot. Reeling pulls both pilots together. The forecast shows the swing if you stop reeling at the current line length. Opening or folding the wings keeps the tether attached.

**Melee**:
A short strike with the grapple equipped. In teams a clear hit instantly eliminates an unprotected opponent.

**Boost protection**:
A short window after a **Boost** that prevents self-damage (excluding the 10 HP propulsion cost) and blocks damage and knockback from enemy boosts. The player retains their own propulsion.

**Terrain bonus**:
Additional propulsion from a **Boost** whose origin is near a solid surface.

**Air strafing**:
Limited airborne steering with the wings retracted.

**Pursuit**:
A chase in which one player tries to close on or intercept another.

**Reversal**:
A change in **Pursuit** where the pursued player gains the positional advantage and begins pursuing their former pursuer.
_Avoid_: Turnaround

**Defensive engagement**:
Fighting back while remaining the pursued player in a **Pursuit**.

**Disengagement**:
An escape that ends a **Pursuit** without a **Reversal**.

**Catch**:
A proximity tag during an optional **Pursuit** exercise. A catch can occur without a **Reversal**.
_Avoid_: Kill

**Sprint**
A stamina-powered ground run. In [V2](../v2/game/pilot.gd), sprint speed is 22 m/s and a full bar lasts six seconds.

**Bunny hopping**:
A sequence of jumps that carries momentum across successive landings. Hold jump through touchdown to repeat on landing.

**Wall run**

Moving alongside a nearby wall while holding jump automatically folds the wings and maintains height until friction slows the pilot below 6 m/s. Continuing past the edge resumes the glide.

**Vault**:
A momentum-preserving traversal over a low obstacle during a jump.

**Impact damage**:
Nonlethal health loss from hitting a wall, steep surface, ceiling or another pilot at speed. Landings cause no fall damage.

**Surfing**:
Movement along a surface that carries speed through a glancing impact.

### Classes

**Pilot**
A playable character. In V2, Iris Vale is the Hacker, Bram Ward is the Operator and Ren Calder is the Rogue. A player’s callsign identifies who controls the pilot.

**Hacker**:
A pilot who reveals enemies with a sniper’s Beacon Round or a marksman rifle’s Mark for Death. Choose a pump shotgun with Smoke decoy or the Mirage SMG with Body switch.

**Marksman rifle**
Hacker’s semi-automatic primary. Its open sight gives 1.8× magnification. In V2, body shots deal 70 damage and headshots deal 210.

**Mark for Death**
Track the bracketed enemy with the marksman rifle for half a second after pressing Ability. A lock reveals that pilot to the team for 20 seconds and starts an eight-second cooldown. Several marks can overlap. Each marked death halves the caster’s remaining cooldown.

**Mirage**
Hacker’s fully automatic secondary weapon. Body hits deal 10 damage and headshots deal 15. Ammo and health stay with each body when switching.

**Body switch**
Deploy one identical Hacker for 15 seconds with Mirage. Press Aim to switch bodies, with 0.5 seconds between switches. Only the body you control can fire. Losing the AI body or stowing Mirage leaves the controlled body alive. Losing the controlled body ends both lives.

**Beacon Round**:
A sniper shot that plants a 45 HP sensor on terrain or eliminates a pilot on direct hit and leaves the sensor at the impact position. It shares enemy positions within 60 m until recall, destruction or the Hacker’s respawn.

**Operator**:
A pilot who pairs a rocket launcher or Demolisher with a minigun or Autocannon. Holding Aim takes control of the latest airborne rocket in third person and freezes the Operator in place until release, impact or expiry.

**Autocannon**
Operator’s automatic secondary fires explosive shells. A direct hit deals 24 damage. Other enemies within 4.5 m take up to 14 splash damage.

**Barrier dome**
The Autocannon places one 5 m radius dome with 250 HP. Allies can shoot through it. Recall becomes available 10 seconds after placement. Press Ability to recall the dome and repair 12.5 HP per second in storage. Destruction triggers a 30-second rebuild.

**Demolisher**
Operator’s grenade launcher. Fire up to five grenades as fast as you can tap Fire. An empty drum reloads in 1.9 seconds. A direct hit deals 55 damage, doubled against an airborne pilot. After ground contact, a hit or the 1.5-second fuse triggers a weaker explosion.

**Proximity Mine**
With Demolisher drawn, tap Ability to launch a mine. It arms half a second after landing and triggers within 3.5 m of an exposed enemy. Hold Ability for 0.4 seconds to detonate all your mines. A sixth launch detonates the oldest. Shooting a hostile mine for 20 damage disarms it safely.

**Sentry**:
An **Operator** minigun deployed on the floor. It fires from the same magazine at visible enemies within 65 m. Spotting it marks it for the opposing team. It clicks when empty. The owner can select slot 2 within 3 m to pick it up with the remaining rounds. Destruction disables the minigun for 30 seconds.

**Rogue**:
A class that fights with a katana or Twin Fang in slot 1 and the Frontier revolver or Flashpoint pistol in slot 2.

**Reflect**:
Hold Aim with the katana to reflect frontal shots. The Reflect and Catch meter drains in one second with guard raised and refills at the same rate with guard lowered. Any remaining charge works immediately. Holding an empty guard halves frontal damage.

**Twin Fang**
Rogue’s paired swords in V2. Hold Fire to alternate blades six times per second. Each strike deals 45 damage to one target within 7 m.

**Vaulting Cut**
Press Ability with Twin Fang to vault 20 m from rest in half a second. Steer left or right at takeoff. The arc peaks 3.5 m above and 3 m to the side of your aim line. Each exposed opponent within 5 m as you pass takes 60 damage. Chain up to three vaults. One charge returns every two seconds.

**Catch (Twin Fang)**
Hold Aim with Twin Fang to absorb frontal shots while the meter lasts. Release to refill. As with Reflect, an empty guard halves frontal damage. Gold blades signal a second strike for 45 extra damage on the next Vaulting Cut. Repeated catches store only one extra strike.

**Heavy cut**:
In V2, a normal katana cut deals 55 damage within 4.2 m. Hold Fire for 0.5 seconds and release to crit for 110 damage within 6.5 m. The charged cut also sends out an energy wave that deals 45 body damage and skips pilots already struck by the blade.

**Fan fire**

Hold Aim with Frontier to queue up to six loaded rounds. Release Aim to fire them in sequence along the crosshair. In V2, a fan round deals 35 damage to the body or through a coin and 105 on a direct headshot.

**Dash slash**:
A **Rogue** katana ability that spends a charge to turn towards the crosshair, gain speed and cut through nearby enemies. Dashing leaves the Rogue visible and targetable.

**Flash Pulse and Afterimage**

In V2, press Ability with Flashpoint to blind facing enemies in a 90-degree cone within 15 m. Flash Pulse blocks sight for 0.8 seconds, then fades over 0.35 seconds. Tap Aim for Afterimage to move up to 9 m in 0.15 seconds once per second. Opponents flashed during the previous second see an image at the original position.

**Ricochet Coin**:
In V2, press Ability with Frontier to toss a coin. The coin inherits your velocity and can bounce off walls and ceilings. Steep throws drift right. The blue ring marks a shootable coin from 0.2 seconds after launch until it lands or leaves play, at any angle. Each hit returns one round and redirects it to the nearest visible enemy within 28 m. A single shot deals a 90-damage crit and kicks the coin away. A fan round deals 35 damage and leaves the coin on its arc. Keep tracking it for each round. V1 uses a 25 m range.

**Smoke decoy**:
A stationary cloud the **Hacker** deploys with the shotgun. The double sprints along the Hacker's heading, jumps and glides. An airborne double flies immediately along the Hacker's aim. Its dense core blocks vision, outlines and lock-on for everyone except the pilot who deployed it.

### Arena

**Room code**:
An eight-character value generated when a host creates an online room. Guests enter the same code to join while the room is open. Share it privately.

**Arena**:
A playable map selected at home for offline modes and hosted rooms. The host’s choice applies to all guests.

**Modifier**:
A rule that changes movement, damage or equipment. The host can combine several rules in a private room.

**Sector**:
A named or numbered area of the arena used for navigation and team callouts.

**Launch channel**:
An upward propulsion route inside a hollow pillar. It adds vertical speed while preserving horizontal momentum.

**Sky village**:
An elevated district of connected buildings, rooftops and bridges where players can fight on foot or launch into open flight.

### Team modes

**Shared respawn pool**:
The team’s remaining supply of unreserved respawns. Initial spawns are free.

**Reserved respawn**:
A return to play already allocated to a fallen player from the **Shared respawn pool**.

**Effective lives**:
The sum of living team members, **Reserved respawns** and the remaining **Shared respawn pool**.

**Last Team Standing**:
A team mode in which players draw from a **Shared respawn pool** until it runs out.

**Elimination**:
A round of **Last Team Standing** with zero shared respawns. In an Elimination series, the first team to win five rounds wins the match.

**Capture the Hammer**:
Steal the opposing team's **Power hammer** and carry or throw it into the marked home ring on your launch deck. Scoring is automatic. If your own hammer is away, the ring shows LOCKED. Keep the enemy hammer inside to score as soon as yours returns. Death or disconnect returns a carried hammer. The first team to three captures wins. At timeout the higher score wins, with equal scores producing a draw.

**Power hammer**:
The carrier's only weapon. Fire swings the hammer for a lethal direct hit and explosive splash. Aim triggers a grounded super jump that preserves momentum. The carrier can air strafe, wall run and wall kick. Flight, boosts, grappling and class abilities stay disabled while carrying.

**Hammer throw**:
The ability button throws the hammer and restores the thrower's equipment. The first direct hit kills and the hammer falls to the ground. Attackers can retrieve it and defenders can send it home by touching it. An unclaimed hammer resets to its base after 15 seconds on the ground. A team cannot score while its own hammer is away.

**Deathmatch**:
A timed team match scored by enemy kills. Each pilot respawns after three seconds.

**King of the Hill**:
A timed team match scored by holding the central zone. Each full second of uncontested control earns one point regardless of how many teammates are inside. Pilots respawn after three seconds. Like **Deathmatch**, the higher score wins and ties are draws.
