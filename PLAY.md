# Kinetic Overcharge • Play with friends

Extract the **whole ZIP** into a new folder. Keep the game, PCK and WebRTC library together. Launch `KineticOvercharge.exe` on Windows or `KineticOvercharge.x86_64` on Linux. Use matching revisions from `BUILD.txt` on all peers. This build uses protocol `ko-12`. No game account or editor required.

On the home screen pick a mode, class and starting slot. Choose **Launcher** or **Grapple** for slot 3. The game saves inventory separately for each class. Check your controls and equipment on the **Flight brief**, then choose **Enter arena**.

## Choose an arena

At home, select **Choose arena** on the preview and pick one of ten maps. The game remembers your choice for Solo training, Bot match, Time trial and rooms you host. In **Time trial** the course list changes with the map. Overcharge has three courses and each other arena has one.

In **Join room**, the host chooses the map. Your own choice returns when you leave. Press **Esc** to check the current arena and modifier. To switch maps, return **Home** and choose again. Hosting a different arena starts a new room, so everyone must rejoin.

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

Press **Esc** to open **Controls**. Outside Time trial, you can also change class. Under **Pilot class**, choose **Hacker**, **Operator** or **Rogue**. Check the saved starting slot and movement tool for that class. In Solo training and Pursuit the selection applies immediately. See **Team matches** below for respawn timing.

**Online** play continues while the menu is open. Choose **Teams / Tab** for team settings. **Home** leaves the session and ends it for everyone if you host.

## Private room modifiers

At home, choose **Pursuit**, **Team sandbox**, **Last team standing** or **Elimination**. Select **Modifier** repeatedly to cycle through the rules before hosting or creating an invite. Pick one rule for everyone. Offline modes use Standard.

| Modifier | How it plays |
| --- | --- |
| Standard | Use normal movement and your saved equipment. Orbit always has half gravity. |
| Low gravity | Gravity falls from 30 to 15 m/s². Orbit stays at 15 m/s². |
| Unlimited boost | **Q** costs no health and leaves healing uninterrupted. |
| Permanent wings | Wings open automatically in the air. EMP can still interrupt them. |
| Grapple only | Everyone stays in slot 3 with the grapple. |
| Launcher only | Everyone stays in slot 3 with the launcher. |

Both tool restrictions disable weapon fire and class abilities. Melee remains available in teams. Your saved loadout returns after leaving.

## Internet • different networks

At home the host first selects a multiplayer mode. On both PCs open **Internet invites / WebRTC → Internet / Private invite**. Get a private chat ready. By default the game contacts Cloudflare STUN to discover a route. Invites and replies contain network addresses and temporary connection credentials. Share them only with the intended friend.

1. **Host** selects **Create invite**, waits for **Copy invite**, then sends the entire copied text privately.
2. **Guest** copies that message, selects **Paste invite**, waits for **Copy reply** and sends the reply back. Stay in the menu.
3. **Host** copies the reply and selects **Paste reply** before the **120-second countdown** ends. If the exchange stays open after connecting, select **Back to menu → Resume**.
4. If hosting Pursuit, before a third pilot joins select **Tab → Team sandbox**. For each additional friend, the Internet host opens **Esc → Internet invites → Create invite**. Complete one exchange at a time. **Replace invite** invalidates the outstanding invitation.

A direct connection may fail across some routers. There is no built-in relay. Try a fresh exchange, then use a trusted LAN or a reachable dedicated server if necessary. Play across separate networks still needs live verification.

## LAN • same network

- **Direct** — From home choose **Pursuit** for two pilots or a team mode for up to eight. Select **Host room** and share your LAN address privately. Guests choose **Join room**, enter that address and select **Join room**. Both sides select **Enter arena** when ready. This uses UDP 39125. For an optional room code, open **Internet invites / WebRTC** from home, enter the code under **LAN / Direct** and choose **Host on this PC**. Guests enter the same code. The code provides no encryption.
- **WebRTC** — From **Home → Internet invites / WebRTC → LAN / Direct**, the host leaves `127.0.0.1` and a blank code, chooses **WebRTC Create**, then opens **Esc → Copy LAN invite**. Send the text privately. Guests copy it and select **Paste LAN invite**. If the wrong network adapter was chosen, enter the host's LAN address and room code manually and choose **WebRTC Join**. Signaling uses TCP 9080.

## First flight

Choose **Overcharge** and start **Time trial → Hub Circuit** on the runway. Sprint with **W + Shift**, jump with **Space** and release both Shift and Space. Look slightly up, press **Q** to boost and tap **Shift** in the air to open your wings. Hold **Space** to steer toward the lime gate, then release to look around freely. The flight-path marker shows where you are going. The arc below the crosshair fills as your wings align with your motion.

**W** steers during a glide without adding thrust. Dive to gain speed, then pull up gently. Climbing spends that speed. Aim up and press **Q** for an initial climb. Keep pointing up and you’ll stall as lift and steering fade. Let the glide tip into a descent, then steer down to rebuild speed before pulling up. Hold **S** to brake. At high speed, start steering early and sweep the view through the turn. Above **180 m/s**, extra drag gradually bleeds off excess speed. The hard limit is **400 m/s**.

With wings folded, hold **Space** through each landing to bunny hop. Only a held jump carries full horizontal speed. Release before touchdown to return to walking (8 m/s) or sprinting (14 m/s). Landing with **Ctrl** alone keeps 60% of your speed up to 14 m/s. For an air strafe, release **W**, hold **D** and sweep the mouse right, then switch to **A** and sweep left. Turn more gently at higher speeds.

| Default input | Action |
| --- | --- |
| Mouse / WASD | Look / move. Hold S during a glide to brake |
| Hold Shift / Caps Lock on the ground | Sprint / slow walk |
| Hold Ctrl | Crouch or slide at speed |
| Space | Jump, hold to bunny hop, vault low cover or run along a wall. Release and press again to jump off |
| Tap Shift in the air | Open or close wings. Release sprint first |
| Middle click | Toggle wing lock to steer with the mouse |
| Hold Space while gliding | Temporarily reverse the lock setting. With lock on, hold for free look |
| Q | Boost toward the crosshair with any slot equipped |
| 1 / 2 / 3 or scroll | Select the two weapon slots or your movement tool. Weapons work in Solo training, Bot match and online teams |
| Left-click / right-click | Fire / zoom, or use the equipped tool |
| R | Reload your weapon or launcher |
| E | In combat modes, use the ability in slot 1 or 2, or strike with the tool in slot 3 |
| F9 / H | Toggle field of view / show or hide controls |
| Esc / Tab | Session, class and controls / settings and online teams |

Except in Unlimited boost rooms, **each boost costs 10 HP and can kill you at 10 HP or less**, even in practice. Pulses stack without a cooldown. Each paid boost restarts the normal three-second wait before healing at 25 HP per second. A nearby surface within 1 m of the blast adds 35% to its impulse. Landings cost no health. Hard wall and ceiling hits can cost up to 8 HP when impact damage is enabled and always leave at least 1 HP.

On the full HUD, check health and recovery at lower left, speed and movement state in the centre and blast direction at lower right. **LETHAL** means the next boost will kill you.

Old defaults migrate and custom bindings can carry over. Check **Esc → Controls** if your keys differ. Select an action and press a new input, then **Save**. **Defaults → Save** replaces your layout with the bindings above. During play, close the menu and open **Tab → Comfort**. **Reduced flashes** dims bursts and tracers. **Less intel** cuts down on trails and sparks and hides indicators through cover. **Reduced shake** steadies the camera. Adjust **Wind** for flight noise and **Cues** for sounds such as boosts and hits.

### Movement tools

Press **3** in any mode. Pick a tool under **Inventory** at home. To change tools in the arena, open **Esc → Controls**, select **Slot 3 / Grapple instead of launcher** and **Save**. Clear the checkbox to switch back.

- **Rocket jump** — Jump, look down and left-click the ground just behind you. The closer you are to the blast, the harder it pushes. Hold **Ctrl** at impact for a stronger push. To compare heights from a standstill, aim straight down and fire without jumping. Expect about 8 m standing or 12 m crouched. A single **Q** aimed straight up from the ground gives about 4 m on Baseline. Press **R** to refill the four-shot launcher. Reload takes 1.5 seconds.
- **Grapple** — Hold **left-click** to send a hook toward terrain or another pilot within 252 m. Swing around the anchor. Hold **right-click** to reel in and release it to stop shortening the line. Release left-click to detach.
- **Pull together** — Reel in a pilot and the line pulls both of you together with a little spring. To resist the pull, open your wings and steer perpendicular to the line. Fold them or align them with the line to offer the least resistance.
- **Keep swinging** — Switch to **1** or **2** before releasing left-click to keep the tether. Return to **3** and click to detach. **Q** still works while tethered or reloading.
- **Melee** — With either tool in **3**, aim at a nearby opponent and tap **E**. You can keep holding both grapple buttons and boost with **Q**. In combat modes a clear hit within **2.5 m** instantly eliminates an unprotected opponent. The tool takes **0.6 seconds** to recover, even on a miss. Try it on a target in Solo training. Pursuit stays unarmed.

## Two pilots

Stay in unarmed Pursuit to chase a friend. The host uses **G** for tag and **X** to swap roles. A clear pass within 2 m scores one Catch until separation. A Reversal happens when the defender gains position and starts pursuing the former pursuer. Record those moments on the [trial sheet](.scratch/private-playtest/trial.md).

For a dedicated Linux host, run `./KineticOvercharge.x86_64 --headless -- --server --room=example` from the extracted folder with a fresh private code. Guests use **Join room** with the reachable server address and code. The first guest manages the room. Dedicated play starts in tag. Append `--arena=neon-district` to host Neon District. Omit the option for Overcharge.

## Team matches • 1v1 to 4v4

1. Host **Team sandbox**, **Last team standing** or **Elimination** from home, or switch to **Tab → Team sandbox** in a hosted session. Invite everyone before starting. Each player presses **Tab** to choose **Delta** or **Square** and uses **Esc → Pilot class** to pick a class. Duplicates are allowed.
2. Under **Match rules**, the host clicks the current mode to switch modes, adjusts team size, returns and timer, and checks the switches. Turn off **Auto balance** to keep chosen teams. Try **P** in the sandbox to test hit feedback.
3. With pilots on both sides, choose **Start match**. Use **Tab → Rematch** after the result. To change the roster, return to **Team sandbox**.

| Mode | Default rules |
| --- | --- |
| Last team standing | Five shared returns per pilot. A reserved return takes three seconds. At ten minutes, living pilots plus reserved and unused returns decide the winner. A tie starts sudden death with existing reservations honoured. |
| Elimination | No returns. The team with more survivors after three minutes wins the round. Replay ties. First to five wins. |

In **Team sandbox**, you switch class in place immediately. Health stays the same and each class keeps its remaining ammunition. During a match, select a class at any time and check **Current** and **Next** in the menu. The change applies at your next spawn in Last team standing, next round in Elimination or on rematch after a result. If disconnected, try rejoining the same host immediately from the same game. The match holds the slot for 30 seconds. Internet guests need a fresh invitation. Closing the host ends the session.

## Class abilities

In Solo training, Bot match or online teams, choose **1** or **2**, then press **E** to use that weapon's ability. With Armor Overcharge active, **E** in slot 1 spends a lightning charge. Right-click toggles zoom by default. Clear **Tap to zoom** in **Esc → Controls** for hold-to-zoom.

| Class | Slot 1 + E | Slot 2 + E |
| --- | --- | --- |
| Hacker | Targeted stall freezes a tracked opponent | EMP interrupts nearby enemy wings and class actions |
| Operator | Armor Overcharge protects health and grants three temporary lightning charges | Lock-on tracks a visible opponent |
| Rogue | Redirect momentum and briefly suppress your outline | Spend remaining charges on stationary Blinding smoke |

**Rogue Redirect** — Select **1**, aim along your escape route and press **E**. You turn immediately, even through 180°, and gain 16 m/s with a minimum launch speed of 35 m/s and a cap of 400 m/s. Each use spends one of three charges and hides your outline for three seconds. Other pilots can still see you directly. Charges return one at a time every four seconds. Slot 2 smoke spends all remaining charges.

## Exploring the arena

Overcharge spans **1.6 km on each side** with a **1,600 m ceiling**. Hub Circuit stays in the central district. For free flight, follow the coloured lines out past the start runway. Cyan pads with rising arrows launch you upward.

- Fly north or south through the three rising octagons. The larger cyan octagons above them trace two crossing climbs from 650 to 1,350 m.
- Fly east or west under the bridges, or touch down on their launch decks at 140 and 320 m.
- Follow the square lanes through the four tower districts. Each corner has a ground launcher and a floating launch platform at 820 or 1,220 m.

Orange rails mark the limits every 400 m up. Turn back when the return countdown appears.

**Reporting a problem** — Send the organiser your build revision, arena, modifier, mode, last actions and what each player saw. Remove network addresses, invites, replies, codes and personal information. Keep the ZIP private. Godot and WebRTC notices accompany the game in `Godot-Licenses.txt` and `LICENSE.*`.
