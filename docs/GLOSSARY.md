# Kinetic Overcharge

[Documentation](README.md) · [Play V2](../v2/game/README.md#play) · [Entry format](agents/domain.md#glossary-entries)

Armoured infantry use momentum and terrain to chase opponents and reverse the advantage in team arena matches.

## Language

### Movement and pursuit

**Glide**:
Wing-assisted flight in which a player trades altitude for speed or speed for altitude. Forward input steers without adding thrust.
_Avoid_: Hover

**Wing vector**:
The direction used for glide steering and alignment. Reversing the vector leaves glide behaviour unchanged.

**Wing alignment**:
How closely the **Wing vector** lines up with the flight path in either direction. At 0% drag from misalignment peaks, while retracted wings read 100% and provide no lift.

**Backwards glide**:
An efficient **Glide** with the player looking opposite the direction of travel, allowing the player to watch a pursuer while coasting.

**Free-fall**:
Airborne motion with the wings retracted. Gravity curves the player’s path while **Air strafing** provides limited control.

**Glide steering**

While jump is held in the air, the **Wing vector** turns towards the nearer of parallel or antiparallel alignment with the view.

**Air brake**:
A control available with deployed wings that adds braking force to drag from **Wing alignment** while preserving some steering control.

**Glide stall**:
A loss of lift and steering at low speed during a **Glide**. The pilot descends and regains control as speed builds.

**Boost**:
A propulsion pulse from behind the player that adds momentum towards the crosshair. Each paid boost costs 10 HP and delays healing for at least 0.55 seconds. Pulses stack without a cooldown and can kill the player.
_Avoid_: Jet thrust

**Rocket jump**:
A launch away from a nearby rocket impact.

**Grapple**:
The slot 3 movement tool that tethers a pilot to terrain or another pilot. The line stretches slightly. Long lines pull harder. The reel eases below 20 m and stops at 4 m. A closer attachment leaves slack. Reeling pulls both pilots together. Open wings perpendicular to the line resist the pull most.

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

**Hacker**:
A sniper who reveals enemies with Beacon Rounds and carries a pump shotgun and smoke decoy.

**Beacon Round**:
A sniper shot that plants a 45 HP sensor on terrain or eliminates a pilot on direct hit and leaves the sensor at the impact position. It shares enemy positions within 60 m until recall, destruction or the Hacker’s respawn.

**Operator**:
A class with a rocket launcher and a minigun. Holding Aim takes control of the latest airborne rocket in third person and freezes the Operator in place until release, impact or expiry.

**Sentry**:
An **Operator** minigun deployed on the floor. It fires from the same magazine at visible enemies within 65 m. Spotting it marks it for the opposing team. It clicks when empty. The owner can select slot 2 within 3 m to pick it up with the remaining rounds. Destruction disables the minigun for 30 seconds.

**Rogue**:
A class that fights with a katana in slot 1 and a revolver in slot 2. Guard with the katana to reflect incoming shots, or use **Dash slash** to close the gap. In V2, a fresh guard reflects frontal shots for one second, then halves frontal damage. A single revolver shot deals 45 body damage or 135 on a direct headshot (Super Crit).

**Heavy cut**:
In V2, a normal katana cut deals 45 damage within 4.2 m. Hold Fire for 0.5 seconds and release to crit for 90 damage within 6.5 m. The charged cut also sends out an energy wave that deals 45 body damage and skips pilots already struck by the blade.

**Fan fire**:
Hold Aim with the revolver to queue up to six rounds. Release to fire them in sequence. In V2, each round deals 35 body damage or 105 on a direct headshot.

**Dash slash**:
A **Rogue** ability that spends a charge to turn towards the crosshair, gain speed and cut through nearby enemies. Dashing leaves the Rogue visible and targetable.

**Ricochet Coin**:
A coin tossed by a **Rogue**. Each hit from its owner's revolver returns one round, kicks the coin into another arc and redirects the shot to the nearest visible enemy in range. In V2, the coin inherits the pilot’s full velocity at release. Coasting at that velocity keeps the usual aiming arc. Later changes in speed or direction leave the coin’s flight unchanged. The coin becomes a target after 0.2 seconds. Ricochets within 28 m deal 45 damage per single shot or 35 per fan round. After 1.5 seconds of continuous airtime, a gold ring signals a crit for 90 or 70 damage respectively. Kicks and wall or ceiling bounces preserve airtime. Landing ends it. V1 uses a 25 m range.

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
