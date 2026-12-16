# Kinetic Overcharge • Play with friends

Extract the **whole ZIP** into a new folder. Keep the game, PCK and WebRTC library together. Launch `KineticOvercharge.exe` on Windows or `KineticOvercharge.x86_64` on Linux. Use matching revisions from `BUILD.txt` on all peers. No editor, Steam or Epic account required.

On the home screen pick a mode, class and starting slot. Slot 3 is always the grappling hook. The game saves inventory separately for each class. Check your controls and equipment on the **Flight brief**, then choose **Enter arena**.

## Choose an arena

At home, select **Choose arena** on the preview and pick one of ten maps. The game remembers your choice for Solo training, Bot match, Time trial and rooms you host. In **Time trial** the course list changes with the map. Overcharge has three courses and each other arena has one.

In **Join room**, the host chooses the map. Your own choice returns when you leave. Press **Esc** to check the current arena and modifier. The host can select **Esc → Return to lobby** to end the current match and keep everyone connected. Choose a mode and arena, then select **Launch game**. The room code and modifier stay the same. Pursuit supports two pilots. Competitive modes require pilots on both teams.

## Offline play

All three modes run locally. **Esc** pauses play. Choose **Home** to change modes or set up a room.

### Solo training

Choose **Solo training → Start training** to face two passive targets that respawn after elimination. Aim at one, select **1** or **2**, then left-click to fire or press **E** for that slot’s ability. Try both abilities on each class using **Esc → Pilot class** to switch immediately. As Operator, press **E** in slot 1 for Armor Overcharge, then press it again to spend a lightning charge. See the [class abilities](#class-abilities) below.

Impact damage starts off. Press **T** to toggle it. **Backspace** or **Esc → Restart training** resets the encounter and keeps your impact setting.

### Bot match

Choose **Bot match → Start bot match** to fight alongside one bot against two others. The bots fight in the central lane using their primary weapons and first abilities. Each team shares two respawns. Eliminate the opposing team or lead on living pilots plus reserved and unused respawns after two minutes. If the score is tied when time expires, sudden death begins with no new respawns.

Change class in **Esc → Pilot class** for your next spawn. Choose **Esc → Rematch** for a fresh match.

### Time trial

Choose **Time trial**, select a course, then choose **Start trial**. Move to start the clock and pass the lime gates in order. Your movement tool works throughout the run. Class abilities are disabled.

| Arena | Course | Difficulty | Gates | Route |
| --- | --- | --- | ---: | --- |
| Overcharge | Underpass | Easy | 6 | Run the ramps under the hub. |
| Overcharge | Hub Circuit | Hard | 8 | Start on the runway and glide around the launch channel. |
| Overcharge | Sky Dive | Expert | 10 | Dive from the high deck through the skyline. |
| Vertigo | Skyline Drop | Expert | 8 | Dive through the sky lobby at sunrise. |
| Freefall | Freefall | Hard | 10 | Weave between floating limestone islands. |
| Velocity | Freight Line | Easy | 7 | Carry speed through the loading bays. |
| Rift | Rift | Medium | 10 | Bank under the broken canyon crossing. |
| Reactor | Reactor | Hard | 10 | Spiral down the containment shaft. |
| Undertow | High Tide | Hard | 7 | Skim the waterfront and land on the pier. |
| Avalanche | Avalanche | Easy | 9 | Follow the flags down the snowy valley. |
| Orbit | Slingshot | Medium | 8 | Thread the transfer rings at half gravity. |
| Neon District | Night Shift | Hard | 8 | Cut between the illuminated towers. |

Press **Backspace** or choose **Esc → Restart trial** to retry. **T** turns off impact damage and enables checkpoint recovery after three seconds outside the arena. Assisted runs cannot set records. Turn impact damage back on and restart for a clean attempt. Personal bests persist locally for each course and movement preset. Choose **Esc → Home → Time trial** to compare records or change courses.

## In the arena

Press **Esc** to open **Controls**. Outside Time trial, you can also change class. Under **Pilot class**, choose **Hacker**, **Operator** or **Rogue**. Check the saved starting slot for that class. In Solo training and Pursuit the selection applies immediately. See **Team matches** below for respawn timing.

**Online** play continues while the menu is open. Choose **Teams / Tab** for team settings. **Home** leaves the session and ends it for everyone if you host.

## Private room modifiers

At home, choose **Pursuit**, **Team sandbox**, **Last team standing** or **Elimination**. Select **Modifier** repeatedly to cycle through the rules before hosting. Pick one rule for everyone. Offline modes use Standard.

| Modifier | How it plays |
| --- | --- |
| Standard | Use normal movement and your saved equipment. Orbit always has half gravity. |
| Low gravity | Gravity falls from 30 to 15 m/s². Orbit stays at 15 m/s². |
| Unlimited boost | **Q** costs no health and leaves healing uninterrupted. |
| Permanent wings | Wings open automatically in the air. |
| Grapple only | Everyone stays in slot 3 with the grapple. |

Both tool restrictions disable weapon fire and class abilities. Melee remains available in teams. Your saved loadout returns after leaving.

## Play with friends

Use the same steps on any network. Everyone needs Internet access for room setup.

1. **Host** — Choose Pursuit for two pilots or a team mode for up to eight. Pick an arena and modifier. Select **Host room** and wait for the eight-character code on the flight brief.
2. **Host** — Select **Copy code** and send the same code privately to each friend. You can copy it again in the arena with **Esc → Copy code**.
3. **Guests** — Choose **Join room** at home. Type or paste the eight-character code and press **Enter**. Wait for **Connected**.
4. **Everyone** — Choose **Enter arena** on the flight brief. The host keeps the room open by staying in the session.

**Keep the code private.** Anyone with it can try to join. Hide it in screenshots and streams. Room setup uses PeerJS Cloud for signaling and Cloudflare STUN to find a direct connection. The game can also try Metered Open Relay. These services and other players may see network addresses.

If joining fails, check that the host is still in the room, compare revisions in `BUILD.txt` and copy the current code again. If the host starts another room, use its new code. A public service outage or network restriction can prevent connection. Relay use and play across separate networks remain unverified. Offline modes still work.

## First flight

Choose **Overcharge** and start **Time trial → Hub Circuit** on the runway. Sprint with **W + Shift**, jump with **Space** and release both Shift and Space. Look slightly up, press **Q** to boost and tap **Shift** in the air to open your wings. Aim at the lime gate to steer. Hold **Space** to look around freely and release to resume steering. The flight-path marker shows where you are going. The arc below the crosshair fills as your wings align with your motion.

**W** steers during a glide without adding thrust. Dive to gain speed, then pull up gently. Climbing spends that speed. Aim up and press **Q** for an initial climb. Keep pointing up and you’ll stall as lift and steering fade. Let the glide tip into a descent, then steer down to rebuild speed before pulling up. Hold **S** to brake. At high speed, start steering early and sweep the view through the turn. Above **180 m/s**, extra drag gradually bleeds off excess speed. The hard limit is **400 m/s**.

With wings folded, hold **Space** through each landing to bunny hop. Only a held jump carries full horizontal speed. Release before touchdown to return to walking (8 m/s) or sprinting (34 m/s). A full stamina bar gives six seconds of sprinting. Stop sprinting to refill it in about four seconds. For an air strafe, release **W**, hold **D** and sweep the mouse right, then switch to **A** and sweep left. Turn more gently at higher speeds.

| Default input | Action |
| --- | --- |
| Mouse / WASD | Look / move. Hold S during a glide to brake |
| Hold Shift / Caps Lock on the ground | Sprint / slow walk |
| Space | Jump, hold to bunny hop, vault low cover or run along a wall. Release and press again to jump off |
| Tap Shift in the air | Open or close wings. Release sprint first |
| Hold Space while gliding | Free look. Release to restore wing lock |
| Q | Boost toward the crosshair with any slot equipped |
| 1 / 2 / 3 or scroll | Select the two weapon slots or your movement tool. Weapons work in Solo training, Bot match and online teams |
| Left-click / right-click | Fire / zoom, or use the equipped tool |
| R | Reload your weapon |
| E | In combat modes, use the ability in slot 1 or 2, or strike with the tool in slot 3 |
| F9 / H | Toggle field of view / show or hide controls |
| Esc / Tab | Session, class and controls / settings and online teams |

Outside Unlimited boost rooms and Armor Overcharge, **each boost costs 16 HP and can kill you at 16 HP or less**, even in practice. Pulses stack without a cooldown. In team combat, a pulse deals 45 damage within 9 m unless blocked by cover or protection. Boosting delays healing by 0.55 seconds. Taking damage still delays healing by three seconds. A nearby surface within 1 m of the blast adds 35% to its impulse. Landings cost no health. Hard wall and ceiling hits can cost up to 8 HP when impact damage is enabled and always leave at least 1 HP.

On the full HUD, check health and recovery at lower left, speed and movement state in the centre and blast direction at lower right. **LETHAL** means the next boost will kill you.

Old defaults migrate and custom bindings can carry over. Check **Esc → Controls** if your keys differ. Select an action and press a new input, then **Save**. **Defaults → Save** replaces your layout with the bindings above. During play, close the menu and open **Tab → Comfort**. **Reduced flashes** dims bursts and tracers. **Less intel** cuts down on trails and sparks and hides indicators through cover. **Reduced shake** steadies the camera. Adjust **Wind** for flight noise and **Cues** for sounds such as boosts and hits.

### Movement tools

Press **3** in any mode to equip the grappling hook. Every class uses it.

- **Rocket jump (Operator only, slot 1)** — Jump, look down and left-click the ground just behind you. The closer you are to the blast, the harder it pushes. To compare heights from a standstill, aim straight down and fire without jumping. Expect about 17 m. A single **Q** aimed straight up from the ground gives about 9.6 m on Baseline. The launcher holds four rockets and fires every half second. The fourth shot starts a 1.5-second reload. Press **R** to reload early. Nearby pilots are pushed by the blast. Your own rockets push you without hurting you.
- **Grapple** — Hold **left-click** to send a hook toward terrain or another pilot within 252 m. Swing around the anchor. Hold **right-click** to reel in and release it to stop shortening the line. Release left-click to detach.
- **Pull together** — Reel in a pilot and the line pulls both of you together with a little spring. To resist the pull, open your wings and steer perpendicular to the line. Fold them or align them with the line to offer the least resistance.
- **Keep swinging** — Switch to **1** or **2** before releasing left-click to keep the tether. Return to **3** and click to detach. **Q** still works while tethered or reloading.
- **Melee** — With the grapple in **3**, aim at a nearby opponent and tap **E**. You can keep holding both grapple buttons and boost with **Q**. In combat modes a clear hit within **2.5 m** instantly eliminates an unprotected opponent. The tool takes **0.6 seconds** to recover, even on a miss. Try it on a target in Solo training. Pursuit stays unarmed.

## Two pilots

Stay in unarmed Pursuit to chase a friend. The host uses **G** for tag and **X** to swap roles. A clear pass within 2 m scores one Catch until separation. A Reversal happens when the defender gains position and starts pursuing the former pursuer. Record those moments on the [trial sheet](.scratch/private-playtest/trial.md).

## Team matches • 1v1 to 4v4

1. Host **Team sandbox**, **Last team standing** or **Elimination** from home, or switch to **Tab → Team sandbox** in a hosted session. Wait for everyone to join before starting. Each player presses **Tab** to choose **Delta** or **Square** and uses **Esc → Pilot class** to pick a class. Duplicates are allowed.
2. Under **Match rules**, the host clicks the current mode to switch modes, adjusts team size, returns and timer, and checks the switches. Turn off **Auto balance** to keep chosen teams. Try **P** in the sandbox to test hit feedback.
3. With pilots on both sides, choose **Start match**. Use **Tab → Rematch** after the result. To change the roster, return to **Team sandbox**.

| Mode | Default rules |
| --- | --- |
| Last team standing | Five shared returns per pilot. A reserved return takes three seconds. At ten minutes, living pilots plus reserved and unused returns decide the winner. A tie starts sudden death with existing reservations honoured. |
| Elimination | No returns. The team with more survivors after three minutes wins the round. Replay ties. First to five wins. |

In **Team sandbox**, you switch class in place immediately. Health stays the same and each class keeps its remaining ammunition. During a match, select a class at any time and check **Current** and **Next** in the menu. The change applies at your next spawn in Last team standing, next round in Elimination or on rematch after a result. If disconnected, reopen **Join room** in the same game and enter the current code immediately. The match holds the slot for 30 seconds. Closing the host ends the session.

## Weapon damage

These counts assume a fresh 100 HP target, no protection or healing, and close range. Headshots deal triple damage and show a gold marker and damage number. An enemy you hit shows their remaining HP for two seconds, then the bar fades over half a second.

| Weapon | Body hits | Headshots |
| --- | ---: | ---: |
| Autocannon | 2 | 1 |
| Autocannon, fully charged | 2 | 1 |
| Laser gun (Hacker slot 2) | 8 | 3 |
| Rocket launcher, direct (Operator slot 1) | 2 | 1 |
| Shotgun (Operator slot 2, close range) | 2 | 1 |
| Flamethrower | 5 ticks | No bonus |
| Lightning grenade | 2 to 3 | No bonus |
| Sniper | 2 | 1 |
| Sniper, fully charged | 1 | 1 |
| Katana | 2 | No bonus |
| Katana, fully charged | 1 | No bonus |
| Katana energy wave | 2 | No bonus |
| Dash slash | 2 | No bonus |

Tap **left-click** to fire the Autocannon, or hold for 0.65 seconds and release for a charged shot. A fully charged shot deals 95 body damage and doubles the blast radius from 3.5 m to 7 m. Shotgun damage drops beyond about 8 m. The Autocannon holds four rounds, hits for 55 and splashes nearby pilots within 3.5 m. Operator rockets travel at 120 m/s, hit for 55 and splash within 6 m. Left-click to launch and right-click to detonate your newest airborne rocket, even during reload. Airbursts deal splash damage and apply knockback. Hold fire to sustain the laser. The Rogue sniper deals 95 on a body hit and 285 on a headshot. Stay scoped for 1.5 seconds until **Full power** appears, then fire to deal 100 body damage. Shooting or leaving the scope resets the charge.

Empty magazines reload automatically. Press **R** for an early reload. Switch slots to cancel, or fire during a partial reload to spend a remaining round.

## Class abilities

In Solo training, Bot match or online teams, choose **1** or **2**, then press **E** to use that weapon's ability. Green **E** brackets appear over a valid Stall or missile target. Keep aiming through the lock. During Armor Overcharge, hold left-click for a 12 m flame cone and right-click to throw a lightning grenade in either weapon slot. Press **E** to end armor. You start with two and recover one per second up to two. They deal 95 damage within 6 m, falling to 45 at 21 m. Right-click toggles zoom by default. With the Rogue sniper scope open, scroll to adjust magnification from 2x to 10x. You can also set **Sniper zoom** under **Tab → Comfort**. Clear **Tap to zoom** in **Esc → Controls** for hold-to-zoom.

| Class | Slot 1 + E | Slot 2 + E |
| --- | --- | --- |
| Hacker | Track a scanned opponent to slow and freeze them | Deploy an aerial beacon above you |
| Operator | Toggle armor with **E**. It reduces damage by 70%, drains 10 HP per second and gives free boosts. Turn it off manually or it shuts down at 1 HP. The three-second cooldown and four-second healing pause begin together | Hold aim for half a second to launch a lethal homing missile. Ready again after seven seconds. |
| Rogue | Sniper deploys smoke and a moving decoy | Katana dashes through enemies |

**Hacker** can keep three aerial beacons active. Equip the laser gun and press **E** to place one overhead. Each scans a 150 m sphere for 30 seconds. Each charge returns after 15 seconds. If three beacons are active, the next placement replaces the oldest. Both teams see the range. A warning tells opponents when they are scanned.

For **Stall**, switch to the Autocannon, aim at an opponent inside any friendly scan and hold **E** or tap repeatedly. Each press gives 0.2 seconds of tracking. Once locked, you can drift about 15 degrees off target. Keep the opponent in sight for five seconds to freeze them in place. Maintain tracking to hold the freeze.

Breaking sight with cover or smoke, leaving the scan or outlasting the pulse starts recovery. A half-stalled pilot recovers in 2.5 seconds and a frozen pilot in five. Momentum returns gradually. You can still look around and fire. Armor Overcharge clears Stall immediately.

The minimap rotates with your aim. Green marks you, cyan marks teammates and orange marks enemies spotted by allied beacons. Hackers also see arrows pointing to spotted enemies. Scans work through walls and smoke but do not grant a weapon lock.

Enemies inside **your own** beacon range take double damage from you as Hacker. A laser hit deals 28 damage and an Autocannon body hit deals 110. Overlapping scans never stack. Headshots still deal triple damage.

**Rogue** shares three charges between both skills. One charge returns every three seconds.

- **Sniper + E** spends all remaining charges. Your smoke appears as a translucent violet cloud to you. It blocks sight and lock-on for everyone else. At three charges it lasts 11 seconds and covers a 20 m radius. A decoy runs or flies away in a random direction for up to four seconds.
- **Katana + E** spends one charge. Dash toward your crosshair, dealing 80 damage once to each enemy you pass during the first quarter-second. Gain 24 m/s with a minimum launch speed of 48 m/s and a maximum of 400 m/s. Your outline disappears for four seconds. Enemies can still see you directly.
- **Katana left-click** cuts for 60 damage within 4.2 m. Hold for 0.5 seconds and release to deal 115 within 6.5 m and launch a 90 m energy wave along the cut. It deals 65 damage to each additional enemy it passes and stops at walls. Consecutive cuts alternate direction across four angles. Tap up to 0.1 seconds before recovery ends to queue the next cut.
- **Hold right-click** to guard a 120-degree frontal arc. The katana deflects direct Autocannon, laser, sniper and shotgun shots. Explosives, flames, melee and attacks from behind still hit.

## Exploring the arena

Overcharge spans **1.6 km on each side** with a **1,600 m ceiling**. Hub Circuit stays in the central district. For free flight, follow the coloured lines out past the start runway. Cyan pads with rising arrows launch you upward.

- Fly north or south through the three rising octagons. The larger cyan octagons above them trace two crossing climbs from 650 to 1,350 m.
- Fly east or west under the bridges, or touch down on their launch decks at 140 and 320 m.
- Follow the square lanes through the four tower districts. Each corner has a ground launcher and a floating launch platform at 820 or 1,220 m.

Orange rails mark the limits every 400 m up. Turn back when the return countdown appears.

**Reporting a problem** — Send the organiser your build revision, arena, modifier, mode, last actions and what each player saw. Remove network addresses, room codes and personal information. Keep the ZIP private. Godot and WebRTC notices accompany the game in `Godot-Licenses.txt` and `LICENSE.*`.
