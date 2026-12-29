extends RefCounted

# Each drill supplies a stable progress key, title, objective and starting slot.
# The last two fields give the instructor distance and the defense prompt.
const CHAPTERS = [
	["Ground school","Hacker",[
		["crouch","Precision crouch","Move with {move}. Hold {crouch} on the ground to lower your profile and move at 4 m/s.",1,24,"The sniper aims at standing head height. Hold {crouch} before the shot to duck under it."],
		["run","Sprint","Hold {sprint} and move forward. Reach 20 m/s. Rest to refill the stamina bar.",1,32,"The sniper aims where you were a moment ago. Sprint across the lane with {sprint} to dodge the shot."],
		["hop","Bunny hop","Sprint, tap {jump}, then hold {jump} just before landing. Chain two jumps to carry your speed.",1,32,"Keep moving across the lane. Hold {jump} through touchdown to hop past the next shot."],
		["vault","Vault low cover","Run at the low barrier. Press {jump} within one metre of it to step up and over.",1,24,"The sniper watches the low barrier. Run up and press {jump} just before the shot to vault out of its sights."],
		["strafe","Air strafe","Sprint and tap {jump}. Release forward, steer sideways and turn gently in the same direction.",1,32,"Jump as the sniper lines up a shot. Release forward and steer sideways in the air."],
		["wall","Wall run","Sprint beside the right wall and hold {jump}. You attach automatically.",1,36,"Sprint along the right wall and hold {jump}. Use the wall run to rise above the shot."],
		["kick","Wall jump","Hold {jump} alongside the right wall. Release {jump} and tap again within 0.16 s to kick away.",1,36,"Run along the right wall. Release and tap {jump} again to kick sideways as the sniper fires."],
		["recover","Boost and recover","Aim up and pulse {boost}. Wait for 100 HP. Boosts cost 10 HP and delay healing. Landing is safe. Avoid hitting walls.",1,32,"Pulse {boost} sideways to dodge the shot. Keep moving while your health recovers."]
	]],
	["Flight school","Hacker",[
		["boost","Pulse boost","Aim slightly up and press {boost}. Each pulse costs 10 HP. Close surfaces add 35% thrust.",1,32,"The sniper tracks your position. Aim to one side and press {boost} just before the shot."],
		["stack","Stack boosts","Aim upward. Pulse {boost} twice within one second. {reverse}",1,32,"Use {boost} to rise, then pulse sideways before the sniper fires again. Watch your HP."],
		["launch","Launch channel","Run onto the cyan pad. Its upward draft launches you. Hold {jump} to glide at the top.",1,36,"Sprint onto the cyan pad. Ride the updraft to escape the shot, then glide away with {jump}."],
		["glide","Deploy wings","Sprint off the edge, then hold {jump}. Steer toward the hoop. Open wings take body hits.",1,15,"The sniper fires from the deck. Sprint off the edge, hold {jump} and glide away from the firing line."],
		["look","Steer a glide","Hold {jump} in the air and aim down to dive. Aim steadies over 1.5 s of gliding or falling. Boosting resets it.",1,15,"Glide off the deck with {jump}. Turn and dive as the sniper lines up a shot behind you."],
		["brake","Glide brake","Hold {jump} off the edge. Hold {brake} to slow down. Fold your wings to reduce your target size.",1,15,"Glide off the deck. Hold {brake} and turn to change speed and direction before the next shot."],
		["dive","Dive and recover","Looking back or climbing too long stalls your wings. Hold {jump}, dive to gain speed, then level out.",1,15,"Glide off the deck and dive under the shot. Pull up toward the horizon to recover."],
		["fold","Fold wings","Run off the deck. Hold {jump} to glide, then release in the air to return to free fall.",1,15,"Glide off the deck. Release {jump} before the sniper fires to fold your wings and drop out of sight."]
	]],
	["Tools and impact","Operator",[
		["swap","Switch equipment","Select {slot_2} for the minigun, {slot_3} for the grapple and {slot_1} for rockets. You can also cycle slots.",1,24,"The bot switches from rockets to a minigun. Dodge the rocket, then get behind cover before the gun spins up."],
		["hook","Grapple","Aim up at the lime panel. Hold {fire} to attach. Hold {jump} to glide while tethered. Release {fire} to detach.",3,24,"Hold {fire} on the lime panel to attach. Move sideways on the line to dodge the incoming rocket."],
		["reel","Reel in","Hold {fire} on the lime panel. Add {aim} to reel. The forecast shows your swing if you stop reeling. The pull eases below 20 m and stops at 4 m.",3,24,"Hold {fire} on the lime panel, then hold {aim} to reel above the incoming rocket."],
		["swing","Swing and release","Hold {fire} on the beam. Boost sideways with {boost}. Release {fire} on the wide arc to carry speed.",3,24,"Hold {fire} to hook the beam. Pulse {boost} sideways and release the line to swing clear of the rocket."],
		["pull","Pull a pilot","Hold {fire} on the bot, then hold {aim} to pull together. Wings resist the pull.",3,16,"The bot will hook and reel you in. Boost sideways or use your own grapple."],
		["melee","Grapple strike","Aim at the bot within 2.5 m. Tap {ability} in slot 3 for a lethal strike.",3,2,"Stay beyond 2.5 m or pulse {boost} just before a strike. The 0.35 s shield blocks melee, rockets and pulses."],
		["pulse","Blast damage","Turn away from the bot and press {boost}. The rear pulse deals 20 damage inside 9 m.",1,6,"Take cover or pulse {boost} to block. The shield does not stop bullets, blades or homing missiles."],
		["jumpjet","Rocket jump","Aim straight down, jump with {jump} and tap {fire} to launch yourself. Splash costs HP.",1,24,"The bot rocket jumps and fires from above. Track its rise and move sideways before the second rocket lands."]
	]],
	["Hacker","Hacker",[
		["sniper","Snap shot","Fire {fire} at the bot for 85 body damage. Aim at the head for a lethal hit.",1,45,"Watch for the sniper tracer. A body hit leaves 15 HP. Move behind cover."],
		["scope","Charged scope","{scope} to zoom. Stay scoped for 3 s, then hit the bot for 100 body damage. Headshots always deal 3x.",1,54,"The bot scopes for three seconds. With the katana, face the shot and hold {aim} for the last second to reflect it."],
		["reload","Magazine control","Fire a round, then press {reload}. Empty magazines reload automatically.",1,18,"The sniper reloads after one shot. Dodge or take cover, then return fire during the reload."],
		["beacon","Beacon round","Press {ability} to load. Hit the bot to kill and plant a beacon, or shoot nearby to scan 60 m. Recall after 15 s.",1,22,"Press {ability} for smoke to hide from scans. Shoot the 45 HP core or cut it with a katana wave."],
		["core","Disable a scan","Shoot the glowing core on the floor between you and the bot. Destroying it prevents reuse for 30 s.",1,22,"The bot plants a beacon between you. Destroy the glowing core to stop the scan."],
		["tap","Pump shotgun","Tap {fire} to hit the bot. Each of ten pellets deals 9 damage or 13.5 on a headshot. Range 25 m. Lead moving targets.",2,12,"Strafe out of the spread."],
		["charge","Tighten spread","Hold {fire} for 0.8 s and release to hit the bot. The tight spread reaches 60 m.",2,36,"Strafe before the pellets arrive."],
		["smoke","Smoke and decoy","Press {ability} for a 6 s cloud and a 4 s decoy. Smoke hides you from scans and blinds teammates too.",2,28,"Watch for the bot's name tag on the decoy as it leaves the smoke."],
		["mirage","Body switch","Press {ability} to create a clone. Only you can fire. Press {aim} to switch bodies every 0.5 s. Keep Mirage equipped. If your body dies, both die.",2,16,"The bot creates a double and switches bodies. Follow the gunfire to find the pilot in control."],
		["marksman","Follow-up shot","{scope} to use the open sight. Tap {fire} twice, 0.4 s apart, to land two body hits for 70 damage each. One headshot deals 210 damage and clears the drill.",1,38,"Take cover after the first rifle shot. The bot can fire again in 0.4 s."],
		["mark","Mark for Death","Press {ability} and track the bot for 0.5 s. Your team sees it for 20 s. Mark another after 8 s. A broken lock costs nothing.",1,30,"Break sight within half a second to prevent the mark. Expect a rifle shot after the lock attempt."]
	]],
	["Operator","Operator",[
		["rocket","Direct rocket","Tap {fire} for one rocket. Hit the bot directly for 45 body damage. Low hits launch it.",1,16,"Watch the rocket travel and feel the knockback. A grounded direct hit deals 45."],
		["salvo","Load a salvo","Hold {fire} for 0.8 s to load three rockets, then release. Each rocket has less push.",1,26,"The bot loads a three-round salvo. Move sideways before the rockets reach you."],
		["guide","Rocket cam","Fire high with {fire}. Hold {aim}, steer with {look}, then release {aim}. Your Operator stays still.",1,48,"The Operator is stationary while steering a rocket. Dodge late or move behind cover."],
		["airshot","Manual airshot","Hit the jumping bot directly with {fire}. Airborne body hits deal 90. Try launching it with a foot shot too.",1,16,"The bot aims at your feet, then leads a second rocket. Boost sideways after launch."],
		["missile","Homing missile","Aim at the bot, press {ability} and track for 0.2 s. Launch one missile for 45 direct damage, even in flight.",1,32,"Press {ability} for smoke during lock. After launch, smoke cuts guidance. Sidestep the incoming missile."],
		["minigun","Minigun","Hold {fire} to full speed and hit the bot. Aim directly at moving targets. Hits deal 7 damage or 10.5 on a headshot.",2,9,"Break sightlines before the minigun reaches full speed."],
		["sentry","Deploy and retrieve","Press {ability} on level ground. Pick it up with {slot_2} within 3 m. It keeps the rounds left, even at zero.",2,9,"Look at the sentry to mark it for your team. Shoot the core to disable the minigun for 30 seconds."],
		["combo","Launch and lock","Tap {fire} at the feet. Follow the rise with {ability} during recovery. Land both hits using two rounds.",1,12,"Load a beacon with {ability} and fire into the floor. It breaks guidance and slows missiles by 75%. Strafe to dodge."],
		["pill","Demolisher","Tap {fire} up to five times without waiting. Hit the bot directly for 55 damage or 110 in the air. Rollers explode on contact or after 1.5 s.",1,12,"Sidestep the grenade and keep clear of the bounce. A direct hit in the air deals double damage."],
		["mine","Proximity Mine","Tap {ability} to launch at the bot’s feet. Mines arm in 0.5 s. Hold {ability} to detonate all. A sixth launch pops the oldest mine.",1,12,"Shoot the mine’s light to disarm it before you get within 3.5 m. It has 20 HP. Cover blocks the blast."],
		["cannon","Explosive shells","Hold {fire} and land two shells. Lead moving targets. Direct hits deal 24 damage. Nearby pilots take up to 14 splash damage.",2,26,"Dodge both shells and keep away from walls. The explosions can hit you around the impact point."],
		["barrier","Hold the line","Deploy a 5 m dome with {ability} and block a shot. Recall it with {ability} 10 s after placement. It repairs 12.5 HP/s in storage.",2,20,"The bot fires through its dome. Take cover, then break the dome or move inside to return fire."]
	]],
	["Rogue","Rogue",[
		["revolver","Frontier","Tap {fire} for 45. Hold {aim} and release to fan for 35 per round or 105 on a direct headshot. Fan hits on a coin deal 35 and leave it on course.",2,22,"Strafe between shots. A full cylinder takes 1.5 s to reload."],
		["disc","Ricochet Coin","Tap {ability}. When the blue ring appears, tap {fire} on the coin for a refund and a 90 crit on the nearest visible bot within 28 m.",2,20,"Shoot down the coin or take cover. A wall bounce keeps it live until it lands."],
		["bank","Coin wall bounce","Tap {ability} to toss at the white block on the right. After the bounce, tap {fire} on the blue ring before the coin lands.",2,20,"Watch the coin bounce off the white block. Shoot it before the bot does or break sight with the coin."],
		["flash","Flash Pulse","Point Flashpoint at the facing bot within 15 m. Press {ability} to flash it. Move and tap {aim} for Afterimage.",2,10,"Turn away or use cover to avoid the pulse. Keep tracking the real pilot through the fading image."],
		["slash","Katana combo","Tap {fire} twice within 4.2 m. Each cut deals 55 damage. Queue the next swing just before recovery ends.",1,3,"Back out of the 4.2 m blade arc. Watch the alternating slashes."],
		["heavy","Heavy cut","Hold {fire} for 0.5 s and release within 6.5 m. A fully charged cut crits for 110 damage.",1,5,"The bot winds up a heavy slash. Boost away before release or take 110 damage."],
		["wave","Energy wave","Hold {fire} for 0.5 s and release at range. Body hits deal 45 damage. Headshots deal 67.5 (mini-crit). Walls stop it.",1,24,"Watch the blade wave approach. Sidestep or move behind a barrier."],
		["guard","Katana guard","Hold {aim} early. When the Reflect meter empties, block a frontal shot for half damage. Release to refill.",1,18,"Wait for the Reflect meter to drain or flank the guarding bot."],
		["disarm","Break a beacon","Aim at the beacon. Hold {fire} for 0.5 s and release a katana wave to destroy it.",1,26,"The bot charges a katana wave. Sidestep it or put cover between you and the blade."],
		["dash","Dash slash","Aim through the bot and tap {ability}. Dash deals 70. One of three charges returns every 3 s.",1,9,"Dodge sideways to avoid the slash. The Rogue can chain up to three dashes."],
	]],
	["Interception","Rogue",[
		["fang_strikes","Twin Fang melee","Hold {fire} to alternate blades. Land two strikes within 7 m for 45 damage each.",1,5,"The bot alternates blades. Move beyond 7 m before it closes."],
		["vault_cut","Vaulting Cut","Aim past the bot. Hold left or right and tap {ability} to vault 20 m for 60 damage. One of three charges returns every 2 s.",1,10,"Track the bot’s curved approach. Move away from its path before the blades cross."],
		["fang_catch","Catch a shot","Face the bot. Hold {aim} to catch frontal shots until the meter empties. Release to refill. Look for gold blades.",1,6,"Wait out the crossed blades before firing. Catching a shot powers the bot’s next vault."],
		["vault_combo","Double cut","Hold {aim} before the shot. Once the blades glow gold, aim through the bot and tap {ability}. The second blade adds 45 damage.",1,10,"Hold fire while the bot crosses its blades. Dodge the vault. Feeding it a shot powers a second blade."],
		["coin_hit","Quick ricochet","Toss a coin toward the bot with {ability}. Tap {fire} on the blue ring before the coin reaches the bot to land a 90 damage crit.",2,7,"The bot shoots its coin at close range. Shoot the coin first or use cover to block the ricochet."],
		["coin_fan","Fan the coin","Hold {aim} to queue rounds. Toss with {ability}. Release {aim} on the blue ring and track it. Redirect two rounds in one fan for 35 each.",2,14,"The bot tracks the same coin for two shots. Shoot it or break the line between you and the coin."],
		["afterimage","Afterimage","Press {ability} to flash the bot. Within a second, move sideways and tap {aim} to leave a fading silhouette behind. You can sidestep every second.",2,10,"Turn away from Flash Pulse. Watch where the bot sidesteps and ignore the fading image it leaves behind."],
		["pistol","Flashpoint","Tap {fire} twice to hit with two pistol rounds. Each body shot deals 25 damage.",2,14,"The bot fires two quick Flashpoint rounds. Strafe into cover before the second shot."]
	]]
]
