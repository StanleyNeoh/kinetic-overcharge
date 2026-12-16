# Kinetic Overcharge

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

**Auto-alignment**:
The default steering mode in which the wings settle towards the nearer of two equivalent orientations, parallel or antiparallel to travel. A perpendicular orientation is an unstable equilibrium.

**Wing lock**:
A steering mode, toggled or held, that turns the **Wing vector** towards the nearer of parallel or antiparallel alignment with the view.

**Air brake**:
A control available with deployed wings that adds braking force to drag from **Wing alignment** while preserving some steering control.

**Glide stall**:
A loss of lift and steering at low speed during a **Glide**. The pilot descends and regains control as speed builds.
_Avoid_: Targeted stall (the Hacker ability)

**Boost**:
A propulsion pulse from behind the player that adds momentum towards the crosshair. Each press costs 10 HP and restarts the three-second healing delay. Pulses stack without a cooldown and can kill the player.
_Avoid_: Jet thrust

**Rocket jump**:
A launch away from a nearby movement launcher impact. Crouching at impact increases the impulse.

**Grapple**:
An optional movement tool that tethers a pilot to terrain or another pilot. The line stretches slightly. Reeling pulls both pilots together. Open wings perpendicular to the line resist the pull most.

**Melee**:
A short strike with either movement tool. In teams a clear hit instantly eliminates an unprotected opponent.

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

**Slide**:
A crouched manoeuvre that lets a moving pilot carve along the ground. Entering a slide on touchdown retains part of the speed up to sprint pace.

**Bunny hopping**:
A sequence of jumps that carries momentum across successive landings. Hold jump with wings folded to repeat on landing.

**Wall run**:
A deliberate run along a wall sustained by entry speed as gravity pulls the player down.

**Wall jump**:
A jump that redirects momentum away from a wall with less propulsion than a **Boost**.

**Vault**:
A momentum-preserving traversal over a low obstacle during a jump.

**Impact damage**:
Nonlethal health loss from hitting a wall, steep surface or ceiling. Landings cause no fall damage.

**Surfing**:
Movement along a surface that carries speed through a glancing impact.
_Avoid_: Wall running

### Classes

**Hacker**:
A class that disrupts enemy movement to create opportunities for interception.

**Targeted stall**:
A **Hacker** ability that fixes an opponent in place on the ground or in the air. The target resumes movement with part of their previous momentum.
_Avoid_: Glide stall

**EMP**:
A single area pulse from the **Hacker** that temporarily disables enemy wings, class ability activation and enemy outlines. On its own, **EMP** leaves momentum and ordinary boosts intact.

**Operator**:
A class that uses temporary invulnerability to sustain pressure on dangerous approaches.

**Armor Overcharge**:
An **Operator** ability that temporarily prevents damage while preserving physical displacement and susceptibility to disruption. Health regeneration pauses during the effect and its recovery period.

**Rogue**:
A class that uses rapid redirection and temporary outline suppression to escape or reverse a **Pursuit**.

**Redirect**:
A **Rogue** ability that spends a charge to turn towards the crosshair, gain speed and trigger **Outline suppression**.

**Outline suppression**:
A temporary loss of the enemy-visible outline while the player remains visible in direct view.
_Avoid_: Invisibility

**Blinding smoke**:
A stationary cloud the **Rogue** creates by spending all available rocket charges. It limits enemy vision and obscures outlines along affected sightlines.

### Arena

**Room code**:
An eight-character value generated when a host creates an online room. Guests enter the same code to join while the room is open. Share it privately.

**Arena**:
A playable map selected at home for offline modes and hosted rooms. The host’s choice applies to all guests.

**Modifier**:
A single private room rule affecting movement or equipment for everyone in the room.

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
A team mode with no respawns in which the last team with a surviving player wins the round.
