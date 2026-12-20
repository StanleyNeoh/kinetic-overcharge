# Kinetic Overcharge • Play with friends

Extract the **whole ZIP** into a new folder. For the browser build, open `index.html` in desktop Chrome. Use matching game versions when playing together.

For desktop builds, keep the game, PCK and WebRTC library together. Launch `KineticOvercharge.exe` on Windows, `KineticOvercharge.x86_64` on Linux or `Kinetic Overcharge.app` on macOS. Use matching revisions from `BUILD.txt` on all peers. No editor, Steam or Epic account required.

The Mac playtest build is ad hoc signed and unnotarized. macOS may block it on first launch. Verify the ZIP checksum and source before using **System Settings → Privacy & Security → Open Anyway**.

Choose **Create lobby**, **Join lobby** or **Practice** at Home. The range equips the class and slot for each drill automatically.

If **Invite friends** fails, your lobby stays local. Retry when the connection returns. If the room service drops during a match, the host automatically reconnects and the copy button returns when the code is ready. If you lose your connection to the host, select **Join lobby** again using the code left in the field. The host must still have the room open.

## Choose an arena

Choose **Create lobby** to play locally or invite friends. Choose a mode, map and modifiers in Room settings. Time trial offers three courses on Overcharge, one on each of the other nine arenas and two dedicated tracks.

In **Join lobby**, the host chooses the map. Your own choice returns when you leave. Press **Esc** to check the current arena and modifiers. The host can select **Esc → Return to lobby** to end the current match and keep everyone connected. Choose a mode and arena, then select **Launch game**. The room code and modifier stay the same. Pursuit supports two pilots. Competitive modes require pilots on both teams.

## Offline play

A new lobby starts locally. **Esc** pauses local play. **Quit to Home** leaves the session. Only **Quit** at Home closes the game.

### School

For a guided sprint, boost, glide and landing, select **Practice → First flight**. For 49 individual drills across six chapters, select **Practice → School**. Pick any drill and select **Start drill**. The banner gives an objective and shows when you complete it. Keep practicing as long as you like. Each exercise starts with fresh ammo, health and abilities. Progress saves locally.

| Chapter | Practice |
| --- | --- |
| Ground school | Crouch, sprint, bunny hop, vault, air strafe, wall run, wall jump and recover health |
| Flight school | Boost, stack pulses, ride the launch channel, deploy wings, steer, brake, dive and fold |
| Tools and impact | Switch slots, hook, reel, swing, pull another pilot, strike, blast and rocket jump |
| Hacker | Scope, reload, place and destroy a beacon, fire and charge the shotgun, deploy smoke |
| Operator | Fire rockets and salvos, steer a rocket in third person, land an airshot, lock a missile, hit a target and reach full minigun speed, deploy and retrieve a sentry and chain a launch into a lock |
| Rogue | Fire and fan the revolver, shoot a tossed coin, bank one off a wall, slash, launch a wave, parry, break a beacon and dash |

In **Tools and impact → [Reel in](docs/v1.0/field-kit/captures/reel-in.png)**, hold Fire on the lime panel and add Aim. Watch the line length and reel speed in the banner. Keep both held until the line reaches 4 m. Try **Swing and release** next to practice letting go earlier.

In **Rogue → Revolver**, land a hit with either a single shot or a fan burst. Restart to try the other. In **Ricochet Coin**, shoot the airborne coin to recover the round. To clear the drill, redirect the shot to the bot within 25 m of the coin.

In **[Coin wall bounce](docs/v1.0/field-kit/captures/coin-wall-bounce.png)**, start with the crosshair on the white block to your right. Toss without moving. Wait for **SHOOT NOW**, then hit the marked coin as it rebounds toward the lane. The coin needs a clear line to the bot. If it lands, toss again.

In **Rogue → Break a beacon**, hold fire for half a second and release to send a katana wave through the beacon.

Select **Receive attack** or **Replay defense** to face the bot using the class you selected in Practice. Return to Practice to change defenders. After a two-second countdown the bot attacks repeatedly. Try staying still once to see the warning, then practice the counter. As Hacker, press **E** with the shotgun equipped to hide from a beacon or break missile guidance. The range tracks these demonstrations separately.

Press **Esc** or controller **Start** to pause, restart, change drills, switch sides or quit to Practice. Keyboard shortcuts are **Backspace** to replay, **F** to swap sides when available and **N** to continue. During defense, **N** skips to the next incoming demonstration. Rebinding F or N to another action takes priority over that shortcut.

### Training

Select **Hacker**, **Operator** or **Rogue** beside **Start training**. This updates your saved class for Free World, aim drills and all five combat courses. School temporarily equips the class and weapon shown in the briefing.

Choose **Practice → Free World → Start training**. With the default population and Dummy enabled, two passive targets stand ahead. Turn around and cross the ramp for the moving target field. Choose up to 40 bots, adjust their speed or disable patterns before launching. Aim at one, select **1** or **2**, then left-click to fire or press **E** for that slot’s ability. Try both abilities on each class using **Esc → Change class** to switch immediately. As Operator, hold left-click in slot 2 to spin up the minigun. Press **E** to deploy it as a sentry. Even with Infinite ammo, a deployed sentry has one magazine. Return within 3 m and select **2** to recover it. See the [class abilities](#class-abilities) below.

Impact damage is on by default. In Free World, select **Modifiers → No impact damage** to disable it. **Backspace** or **Esc → Restart training** keeps your chosen modifiers.

Each combat course section has a Hacker with a sniper, an Operator with a rocket launcher and a Rogue with a revolver. Targets hold fire by default on every difficulty. Turn on **Enemy return fire** before starting to practice under fire. The HUD and results show which setting you used. Accuracy counts each shotgun shell once and each revolver round separately, including fan fire. Rockets require direct hits. Loading or firing a Beacon Round and tossing a coin do not count as shots.

Choose **Quit to Practice** in the pause menu to change course. **Backspace** restarts the entire run. Practice runs leave local records unchanged.

| Map | Goal |
| --- | --- |
| Airshot Academy | Choose one flight pattern or cycle through all five in 60 seconds. Aim directly with the sniper, revolver or handheld minigun. Lead rockets and shotgun pellets. |
| Target Frenzy | Pick Flick, Track, Switch, Precision, Reflex or Overload for 30, 60 or 120 seconds. |
| Evasion | Survive four Operators for 30, 60 or 120 seconds. Break missile locks with cover or smoke. |
| The Gauntlet | Vault, wall-run, balance and cross moving platforms. |
| Swing City | Hook distant cyan edges with slot 3. Watch the line length, release on a wide arc for speed or reel to 4 m to climb. Switch back to a weapon to clear the decks. |
| Terminal Velocity | Launch, dive and avoid moving hazards between aerial gates. |
| Kill House | Clear tight passages, ambushes and multilevel rooms. |
| Overdrive | Chain 16 sections from the four disciplines. |

The first four combat time trials have 10 sections each. Overdrive has 16. Each section requires **three eliminations**. Targets start with 20 HP on Easy, 40 on Normal and 65 on Expert. Follow the cyan gates in order, clear each group and cross the lime exit. An orange gate means enemies remain. Approach it to bring missed targets onto the exit deck. The timer continues through retries. Easy saves checkpoints every section, Normal every two and Expert every four. Practice gives a checkpoint every section. Scored runs share personal bests across classes and track separate times with and without return fire. Lobby time trials remain separate.

### Bot match

Choose **Create lobby** and a team mode. Volt is on the left and Ember on the right. Select **+ Add bot** under either team. For 2v2, add one ally and two opponents. Open the three-dot menu on a bot to change its class, difficulty or team, or remove it. Easy, Normal and Hard affect reaction time, aim and tracking.

Choose **Launch game** when both sides have pilots. Select **Spectate** to watch a match, including a bots-only game. Press Fire to cycle between living pilots.

### Time trial

Choose **Create lobby**, select **Time trial**, pick an arena and course, then choose **Launch game**. Move to start your clock and cross the lime gates in order. Each pilot can retry independently. The leaderboard shows progress and best times for this session. Class abilities are disabled.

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
| Sunset Slalom | Sunset Slalom | Medium | 7 | Carve between amber pylons. |
| Polar Express | Polar Express | Easy | 7 | Dive through the ice tunnel. |

Press **Backspace** to retry. Local runs also support **Esc > Restart trial**. Assisted runs and modifiers cannot set records. Personal bests persist locally for each course and movement preset. The host can choose **Esc > Return to lobby** to change courses.

## In the arena

Press **LB** to open the roster during team play. Press **A** in the callsign or room code field to open the controller keyboard. On a controller, use **RT** to boost forward and **LT** to boost backward in every mode. Use **RB** to sprint. Press **A** to jump and hold it to glide or wall run. **X** fires, **R3** uses the secondary action and **Y** reloads in combat or retries a trial. D-pad left, up and right select slots 1, 2 and 3. D-pad down uses the selected ability. Use **Start** to restart Training from its menu. Change bindings in **Settings → Controls → Gamepad**.

In a lobby, switching to Pursuit or Time trial temporarily removes bots. Return to a team mode to restore their classes, difficulty and teams in available seats. Launching Pursuit alone starts a warm-up. Return to the lobby to invite a second pilot.

### Graphics quality

Open **Settings > Graphics** and scroll below Anti-aliasing for lighting, surfaces and atmosphere. Changes apply immediately and save on this device. Presets leave display mode, VSync and frame limit alone.

**Render distance** limits how far the gameplay camera draws the world. Low uses 500 m, Balanced 1,000 m, High 2,000 m and Ultra 3,300 m. You can also select 250 m. Short distances can hide distant pilots and gates. Movement, collision and weapon range stay the same.

- **Low** uses 70% 3D resolution, simple smoke and basic materials. The separate **Small details** setting hides small decorations beyond 80 m without affecting solid geometry. Try 50% resolution or a 30 FPS limit on slower hardware.
- **Balanced** starts with distance fog, weather, ambient clouds, shadows, reflections, anti-aliasing, glow and water refraction off. Desktop uses 85% 3D resolution, nearby lights and low smoke detail. Web uses 70% 3D resolution, basic surfaces, 80 m small details, no local lights and simple smoke. Enemy smoke still blocks sight. Existing profiles keep saved choices. Select Balanced to apply the new defaults.
- **High** uses native resolution, 2× MSAA, full materials, near shadows and sky reflections. **Ultra** adds far shadows, glow, 8× MSAA, finer smoke and local reflections in Overcharge on desktop.
- **Custom** appears when you adjust individual quality options. Increase anisotropic filtering for sharper surfaces at shallow angles. Simple smoke still blocks sight in combat. The browser manages VSync and supports sky reflections only.

### Other settings

Press **Esc > Settings > Controls** to remap inputs. Settings also includes graphics, frame limit, field of view and reduced effects. Use **F11** or **Settings > Graphics > Display** to toggle fullscreen. Change your callsign under **Settings > Pilot** from home or the lobby. Both settings persist between sessions. Outside Time trial, you can also change class. Under **Pilot class**, choose **Hacker**, **Operator** or **Rogue**. In Training and Pursuit the selection applies immediately. See **Team matches** below for respawn timing.

**Online** play continues while the menu is open. Press **Tab** for team rosters, kills, deaths and respawn status. Select **Switch characters** to pick your next class. Hosts can open **Esc > Match rules**. **Quit to Home** leaves the session and ends it for everyone if you host.

## Private room modifiers

Open **Modifiers** in the lobby before launch. The host can check multiple rules for everyone. Select **Reset to standard** to clear them. The same menu is available in Free World.

| Modifier | How it plays |
| --- | --- |
| Standard | Use normal movement and your saved equipment. Orbit always has half gravity. |
| No impact damage | Prevent damage from hitting walls, ceilings and other pilots. Knockback still applies. |
| Low gravity | Gravity falls from 30 to 15 m/s². Orbit stays at 15 m/s². |
| Unlimited boost | **Q** costs no health and leaves healing uninterrupted. |
| Permanent wings | Wings open automatically in the air. |
| Grapple only | Everyone stays in slot 3 with the grapple. |
| Friendly fire | Teammates can damage each other. Your own rocket splash hurts you with any modifier. |

Grapple only disables weapon fire and class abilities. Melee remains available in teams. Your saved loadout returns after leaving.

## Play with friends

Use the same steps on any network. Everyone needs Internet access for room setup.

1. Choose **Create lobby**, then **Invite friends**. Wait for the eight-character code.
2. **Host** — Select **Copy code** and send the same code privately to each friend. You can copy it again in the arena with **Esc → Copy code**.
3. Guests choose **Join lobby**, enter the code and press **Enter**. New lobby arrivals start as spectators. Choose a team or **Play** for a non-team mode.
4. Pick a class. The host chooses **Launch game**. The host keeps the room open by staying in the session.

### Chat during play

Hold **V** to talk to your team or **B** for the entire match, including opponents and spectators. Release the key to stop transmitting. Voice uses the default microphone and requires system microphone permission. Press **Y** for team text or **Enter** for match text. Type a message and press **Enter** to send or **Esc** to cancel. Match chat includes spectators. Team voice and team text are available only to players on the same team in team modes. The host relays communications. Change the keys in **Settings > Controls**.

**Keep the code private.** Anyone with it can try to join. Hide it in screenshots and streams. Room setup uses PeerJS Cloud for signaling and Cloudflare STUN to find a direct connection. The game can also try Metered Open Relay. These services and other players may see network addresses.

If joining fails, check that the host is still in the room, compare revisions in `BUILD.txt` and copy the current code again. If the host starts another room, use its new code. A public service outage or network restriction can prevent connection. Relay use and play across separate networks remain unverified. Offline modes still work.

## First flight

Choose **Overcharge** and start **Time trial → Hub Circuit** on the runway. Sprint with **W + Shift**, hold **Space** to jump and open your wings, then look slightly up and press **Q** to boost. Aim at the lime gate to steer. Release **Space** to fold your wings. The flight-path marker shows where you are going. The arc below the crosshair fills as your wings align with your motion.

**W** steers during a glide without adding thrust. Dive to gain speed, then pull up gently. Climbing spends that speed. Aim up and press **Q** for an initial climb. Keep pointing up and you’ll stall as lift and steering fade. Let the glide tip into a descent, then steer down to rebuild speed before pulling up. Hold **S** to brake. At high speed, start steering early and sweep the view through the turn. Above **180 m/s**, extra drag gradually bleeds off excess speed. The hard limit is **400 m/s**.

To bunny hop, tap **Space** for the first jump, then press it again just before landing and hold through touchdown. Only a held jump carries full horizontal speed. Release before touchdown to return to walking (8 m/s) or sprinting (22 m/s). A normal jump rises about 5.3 m. A full stamina bar gives six seconds of sprinting. Stop sprinting to refill it in about four seconds. For an air strafe, release **W**, hold **D** and sweep the mouse right, then switch to **A** and sweep left. Turn more gently at higher speeds.

| Default input | Action |
| --- | --- |
| Mouse / WASD | Look / move. Hold S during a glide to brake |
| Hold Shift / Left Ctrl on the ground | Sprint / crouch for precise movement at 4 m/s. Crouching lowers your view and hitbox by 0.5 m. Release to stand when there is room |
| Space | Jump or vault low cover. Hold to glide in the air or bunny hop on landing. Release to fold your wings. |
| Hold Space beside a wall | Wall runs start automatically within 0.9 m on either side when moving at least 6 m/s along the wall. Keep holding past the edge to glide again. Release to detach and tap again within 0.16 seconds to kick away. |
| Q | Boost toward the crosshair with any slot equipped |
| 1 / 2 / 3 or scroll | Select the two weapon slots or your movement tool. Weapons work in Training, Bot match and online teams |
| Left-click / right-click | Fire / Aim. Aim zooms, steers a rocket, guards with the katana, queues revolver shots or reels in the grapple |
| R | Reload your weapon |
| E | In combat modes, use the ability in slot 1 or 2, or strike with the tool in slot 3 |
| F9 / H | Preview an alternate field of view / open Controls |
| Esc / Tab | Pause and settings / team scoreboard |

Outside Unlimited boost rooms, **each boost costs 10 HP and can kill you at 10 HP or less**, even in practice. Pulses stack without a cooldown. In team combat, a pulse deals 45 damage within 9 m unless blocked by cover or protection. Boosting delays healing by 0.55 seconds. Taking damage still delays healing by three seconds. A nearby surface within 1 m of the blast adds 35% to its impulse. Landings cost no health. Hard wall and ceiling hits can cost up to 8 HP when impact damage is enabled and always leave at least 1 HP.

On the full HUD, check health and recovery at lower left, speed and movement state in the centre and blast direction at lower right. **LETHAL** means the next boost will kill you.

Old defaults migrate and custom bindings can carry over. Check **Esc > Settings > Controls** if your keys differ. Select an action and press a new input, then **Save**. **Defaults → Save** replaces your layout with the bindings above. During play, close the menu and open **Esc > Settings > Pilot**. **Reduced flashes** dims bursts and tracers. **Reduced effects** cuts down on trails and sparks and hides indicators through cover. **Reduced shake** steadies the camera. Adjust **Wind** for flight noise and ambience and **Cues** for sounds such as boosts and hits. **Settings → Audio** includes master and incoming voice volume and a sound preview. Use **Settings → Comfort** to change weapon visibility. F9 leaves your saved field of view unchanged.

### Movement tools

Press **3** in any mode to equip the grappling hook. Every class uses it.

- **Rocket jump (Operator only, slot 1)** — Jump, look down and left-click the ground just behind you. The closer you are to the blast, the harder it pushes. To compare heights from a standstill, aim straight down and fire without jumping. Expect about 17 m. A single **Q** aimed straight up from the ground gives about 9.6 m on Baseline. The launcher holds six rockets. Emptying it starts a 1.5-second reload. Press **R** to reload early. Your own rocket splash deals up to 10 damage per rocket. Fire a single rocket for the strongest jump.
- **Grapple** — Hold **left-click** to hook terrain or another pilot within 252 m. Hold **right-click** to reel in. Release right-click to pause the reel or left-click to detach.
- **Reel speed** — Long lines pull hardest, reaching 38 m/s on a straight pull. The winch eases below 20 m and stops at 4 m. A closer hook leaves slack. Tight, fast turns also slow the winch. Release on a wide arc to carry speed through a corner.
- **Pull together** — Reel in a pilot and the line pulls both of you together with a little spring. To resist the pull, open your wings and steer perpendicular to the line. Fold them or align them with the line to offer the least resistance.
- **Keep swinging** — Switch to **1** or **2** before releasing left-click to keep the tether. Return to **3** and click to detach. **Q** still works while tethered or reloading.
- **Melee** — With the grapple in **3**, aim at a nearby opponent and tap **E**. You can keep holding both grapple buttons and boost with **Q**. In combat modes a clear hit within **2.5 m** instantly eliminates an unprotected opponent. The tool takes **0.6 seconds** to recover, even on a miss. Try it on a target in Training. Pursuit stays unarmed.

## Two pilots

Stay in unarmed Pursuit to chase a friend. The host uses **G** for tag and **X** to swap roles. A clear pass within 2 m scores one Catch until separation. A Reversal happens when the defender gains position and starts pursuing the former pursuer. Record those moments on the [trial sheet](docs/v1.0/research/private-playtest/trial.md).

## Team matches • 1v1 to 4v4

1. In the lobby, choose **Team sandbox** or one of the modes below. Choose a team and class. Duplicate classes are allowed.
2. Select **Launch game**. Lobby team assignments stay fixed. For custom rules, launch Team sandbox and open **Esc > Match rules** to edit the timer, returns and team options.
3. Use **Tab > Rematch** after the result or **Esc > Return to lobby** to change the roster.

| Mode | Default rules |
| --- | --- |
| Last team standing | Five shared returns per pilot. A reserved return takes three seconds. At ten minutes, living pilots plus reserved and unused returns decide the winner. A tie starts sudden death with existing reservations honoured. |
| Capture the hammer | Carry or throw the enemy hammer into your home ring. If the ring shows LOCKED, recover your own hammer first. First to three captures or the leader at timeout wins. |
| Elimination series | No returns. The team with more survivors after three minutes wins the round. Replay ties. First to five wins. Set Last team standing to zero returns for a single elimination match. |
| Deathmatch | Most enemy kills after three minutes wins. Respawn after three seconds. |
| King of the Hill | Hold the center uncontested to earn one point per second. Most points after three minutes wins. Respawn after three seconds. |

**Hammer controls** — Left-click for an explosive swing, right-click on the ground to super jump, or press **E** to throw the hammer for a lethal direct hit. A thrown hammer drops on impact. Retrieve it before a defender returns it or it resets after 15 seconds. While carrying, you can air strafe, wall run and wall kick. Flight, boosts, grappling and class abilities are disabled.

**Equipment targeting** — Sentries track visible pilots first. With no pilot in range, they can fire at enemy sentries, beacons and Ricochet Coins within 65 m. Bots also attack exposed equipment. Cover and smoke can break their sightlines.

In **Team sandbox**, you switch class in place immediately. Health stays the same and each class keeps its remaining ammunition. During a match, select a class at any time and check **Current** and **Next** in the menu. The change applies at your next spawn in Last team standing, next round in Elimination or on rematch after a result. If disconnected, reopen **Join lobby** in the same game and enter the current code immediately. The match holds the slot for 30 seconds. Closing the host ends the session.

## Weapon damage

Jumping starts the sniper, revolver, shotgun and handheld minigun at their full airborne spread penalty. The penalty fades over 1.5 seconds of continuous falling or gliding. Opening or folding the wings preserves progress. Boosts, Redirects, launch pads and wall kicks restart recovery. Ground movement adds spread with speed.

Airborne pilots are easier to hit. Gliding opens the wings into a wider target. Aim across the wings for body damage or lead the head for a critical hit. Fold your wings or turn sideways to expose less of your suit. Pellets, rockets and missiles can clip a wing even when the center of the projectile passes just outside it.

These counts assume a fresh 100 HP target, no protection or healing, and close range. Sniper headshots deal triple damage and direct revolver headshots deal double damage and show a gold marker and damage number. An enemy you hit shows their remaining HP for two seconds, then the bar fades over half a second.

| Weapon | Body hits | Headshots |
| --- | ---: | ---: |
| Shotgun, all ten direct hits | 2 | 1 |
| Revolver, single shot | 2 | 1 |
| Revolver, fan fire | 4 | 2 |
| Rocket launcher, direct against grounded pilots | 3 | 2 |
| Rocket launcher, direct against airborne pilots | 2 | 2 |
| Homing missile, direct at any altitude | 3 | No bonus |
| Handheld minigun | 15 hits | 10 hits |
| Sentry | 15 hits | No bonus |
| Sniper | 2 | 1 |
| Sniper, fully charged | 1 | 1 |
| Katana | 2 | No bonus |
| Katana, fully charged | 1 | No bonus |
| Katana energy wave | 3 | 2 |
| Dash slash | 2 | No bonus |

When Pulse Shield is enabled, boosting blocks enemy pulses, rockets and grapple strikes for 0.35 seconds. Homing missiles, firearms and blades still hit.

**Hacker** — The sniper deals 85 body damage. Stay scoped for three seconds to deal 100. Shooting or leaving the scope resets the charge. The pump shotgun fires ten projectiles per shell, each dealing 9 damage on direct contact. Tap every 0.4 seconds at close range. Hold fire for up to 0.8 seconds to narrow the spread from 6° to 0.32° and increase range from 25 to 60 m. Release to fire. Beyond 60 m, use the sniper.

**Operator** — Tap left-click for one rocket. Hold for 0.4 seconds to load two or 0.8 seconds to load three, then release to fire the salvo. Each gold rocket below the crosshair represents one loaded round. Each rocket deals full damage to opponents. A single rocket delivers full knockback. A two-rocket salvo delivers 35% per rocket and a three-rocket salvo delivers 20% per rocket. This also applies to your own recoil. Direct body hits deal 45 damage on the ground and 90 in the air. Splash damage falls from 40 at the center to 24 at 6 m, 8 at 12 m and zero at 15 m. Your own rockets can hurt you. With the launcher equipped, hold **right-click** to follow the latest airborne rocket in third person. Steer with the mouse. Your Operator stays in place and can still take damage. Release to return to your Operator and let the rocket continue straight. Impact or expiry also ends control.

Hold fire in slot 2 to spin up the **minigun**. The first shot takes 0.25 seconds. The gun accelerates to 20 rounds per second with a 1.8° spread from the crosshair. The handheld minigun uses hitscan up to 110 m. Aim directly at moving targets. Hits deal 7 damage to the body or 10.5 to the head. Walking adds up to 2° of spread, sprinting adds up to 4° and free fall adds 6°. Press **R** or empty the 120-round magazine to start a two-second reload.

Press **E** near the floor to deploy the minigun as a **sentry** and switch to rockets. Its rounds travel at 210 m/s with a 12 cm radius. It fires about 7 rounds per second from the remaining magazine with a tighter 0.65° spread. It tracks visible enemies within 65 m, turns at 180° per second and fires once lined up. When an opponent spots it, their whole team sees the marker. The sentry has 75 HP. Select **2** within 3 m to pick it up. It has only the rounds left in your magazine. When it runs dry, it stays deployed, clicks and alerts you. Picking it up preserves the remaining ammo, even at zero. Press **R** to reload. If an enemy destroys the sentry, slot 2 is unavailable for 30 seconds. The countdown continues through respawns. The replacement arrives with a full magazine.

**Rogue** — Use the katana up close. The revolver deals 50 damage per body hit, with 0.5 seconds between single shots. Hold Aim to queue up to six shots and release to fan the cylinder. Each fan shot deals 30 base damage. Reloading takes 1.5 seconds.

Empty magazines reload automatically. Press **R** for an early reload. Switch slots to cancel, or fire during a partial reload to spend a remaining round.

## Class abilities

In Training or team matches, choose **1** or **2**, then press **E** to use that weapon's ability. Green brackets appear over a valid missile target. For missiles, keep aiming through the lock. Right-click toggles zoom on weapons that support it. With the Hacker sniper scope open, scroll to adjust magnification from 2x to 10x. You can also set **Sniper zoom** under **Esc > Settings > Pilot**. Clear **Tap to zoom** in **Esc > Settings > Controls** for hold-to-zoom.

| Class | Slot 1 + E | Slot 2 + E |
| --- | --- | --- |
| Hacker | Load or recall a Beacon Round | Deploy smoke and a moving decoy |
| Operator | Press **E** and track for 0.2 seconds. A homing missile spends one launcher round on launch. Ready again after 4 seconds. | Deploy the minigun with **E**. Select **2** within 3 m to pick it up. |
| Rogue | Dash through enemies | Toss a Ricochet Coin |

**Operator airshot** — Fire a single rocket at a grounded enemy's feet or just in front of them to launch them upward. Lead their rise with a second manually aimed rocket. A direct body hit on any airborne pilot deals **90 damage**, enough to finish a 100 HP pilot after a 10-damage opener. Direct headshots also deal 90 damage. The bonuses do not stack. Splash damage stays the same.

For a guided follow-up, press **E** during rocket recovery and track the target for 0.2 seconds. A direct missile hit deals **45 damage** even in midair. Splash falls from 30 to zero at 8 m. Missiles lead moving targets at 78 m/s and turn up to 210° per second. Hostile beacons break guidance and cut speed to 19.5 m/s inside the field. Cover and enemy smoke also break tracking. Unguided missiles fly straight and explode on impact, so step out of their path. A lock interrupted before launch costs no ammo and lets you retry after 0.25 seconds. Reloading or changing weapons cancels the lock.

**Hacker**

- **Sniper + E** toggles a Beacon Round. A terrain placement lets you fire again after 0.4 seconds. Direct kills and misses take 0.8 seconds. An amber ring lights up around the eyepiece while loaded. When scoped, look for **BEACON LOADED** above the reticle. Shoot a surface or pilot within 245 m to place one 45 HP sensor. A direct hit kills the pilot, even through armor, and leaves the sensor at their position. An airborne sensor floats in place. It outlines enemies within 60 m for your team through walls. Enemies see **REVEALED**. After 15 seconds, press **E** to recall the sensor, then press **E** again to load another. A direct hit from the Rogue's energy wave destroys a full-health beacon. Destruction starts a 30-second rebuild. Respawning removes your beacon and keeps the remaining cooldown.
- **Shotgun + E** creates a 15 m smoke cloud for six seconds and a moving decoy for four. Smoke hides pilots from scans and breaks missile guidance. Only the owner sees through the cloud. The cooldown is 20 seconds.

The minimap rotates with your aim. Green marks you, cyan marks teammates and orange marks enemies seen by your team. After contact breaks, the last known position fades for two seconds. Hackers get direction arrows to scanned enemies.

**Rogue**

- **Katana + E** spends one of three charges to dash toward your crosshair. One charge returns every three seconds. Deal 70 damage once per enemy during the first quarter-second. Gain 24 m/s with a minimum launch speed of 48 m/s and a maximum of 400 m/s.
- **Katana left-click** cuts for 55 damage within 4.2 m. Hold for 0.5 seconds and release to deal 105 within 6.5 m and launch a 2.9 m wide wave. The wave travels up to 90 m and deals 45 damage per body hit or 67.5 per headshot (1.5× mini-crit).
- **Right-click** just before impact. The first 0.2 seconds reflect frontal shots toward your crosshair. Holding guard afterward halves incoming direct damage in the 120° frontal arc. Wait 0.65 seconds between parries. Rear attacks and splash bypass guard.
- **Revolver + E** tosses a Ricochet Coin. The toss inherits 25% of your velocity, capped at 6 m/s. It starts at least 4 m/s along your aim even when you backpedal. Carry up to three coins and recover one every two seconds.
- **Bank a coin** off a wall or ceiling and shoot it while the marker is visible. Enemies can shoot down the 30 HP coin. On landing it lies flat, loses its marker and stops working.
- **Recover a round** immediately every time you hit your own airborne coin, even without a target. A last-round hit avoids the automatic reload. The coin kicks right, left and then up on successive hits. Each hit renews its two-second lifetime.
- **Single shots** show the left hand [sliding a round into the closed cylinder](docs/v1.0/field-kit/captures/coin-reload.png) over 0.2 seconds. During fan fire the hand works the hammer. If all five shots in a burst hit a coin, all five rounds return without a reload animation.
- **Redirect a shot** to the nearest visible, unsuppressed enemy within 25 m of the coin. A single-shot ricochet deals 75 damage and a fan ricochet deals 45. Each round still counts toward accuracy.

## Exploring the arena

Overcharge spans **1.6 km on each side** with a **1,600 m ceiling**. Hub Circuit stays in the central district. For free flight, follow the coloured lines out past the start runway. Cyan pads with rising arrows launch you upward.

- Fly north or south through the three rising octagons. The larger cyan octagons above them trace two crossing climbs from 650 to 1,350 m.
- Fly east or west under the bridges, or touch down on their launch decks at 140 and 320 m.
- Follow the square lanes through the four tower districts. Each corner has a ground launcher and a floating launch platform at 820 or 1,220 m.

Orange rails mark the limits every 400 m up. Turn back when the return countdown appears.

**Reporting a problem** — Send the organiser your build revision, arena, modifier, mode, last actions and what each player saw. Remove network addresses, room codes and personal information. Keep the ZIP private. Godot and WebRTC notices accompany the game in `Godot-Licenses.txt` and `LICENSE.*`.
