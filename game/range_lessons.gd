extends RefCounted

# Each drill supplies a stable progress key, title, objective and starting slot.
# Combat drills add the target distance and a first-person defense prompt.
const CHAPTERS = [
	["Ground school","Hacker",[
		["crouch","Precision crouch","Move with {move}. Hold {crouch} on the ground to lower your profile and move at 4 m/s.",1],
		["run","Sprint","Hold {sprint} and move forward. Reach 20 m/s. Rest to refill the stamina bar.",1],
		["hop","Bunny hop","Sprint, tap {jump}, then hold {jump} just before landing. Chain two jumps to carry your speed.",1],
		["vault","Vault low cover","Run at the low barrier. Press {jump} within one metre of it to step up and over.",1],
		["strafe","Air strafe","Sprint and tap {jump}. Release forward, steer sideways and turn gently in the same direction.",1],
		["wall","Wall run","Sprint beside the right wall and hold {jump}. You attach automatically.",1],
		["kick","Wall jump","Hold {jump} alongside the right wall. Release {jump} and tap again within 0.16 s to kick away.",1],
		["recover","Boost and recover","Aim up and pulse {boost}. Wait for 100 HP. A boost delays healing for 0.55 s. At 16 HP it can kill you.",1]
	]],
	["Flight school","Hacker",[
		["boost","Pulse boost","Aim slightly up and press {boost}. Each pulse costs 16 HP. Close surfaces add 35% thrust.",1],
		["stack","Stack boosts","Aim upward. Pulse {boost} twice within one second. {reverse}",1],
		["launch","Launch channel","Run onto the cyan pad. Its upward draft launches you. Hold {jump} to glide at the top.",1],
		["glide","Deploy wings","Sprint off the edge, then hold {jump}. Steer toward the lime hoop with your view.",1],
		["look","Steer a glide","Hold {jump} in the air and aim down to steer your wings into a dive.",1],
		["brake","Glide brake","Hold {jump} off the edge. Hold {brake} to slow down. The blue circle shows travel direction.",1],
		["dive","Dive and recover","Hold {jump}, look down to dive, then pull up toward the horizon to level out.",1],
		["fold","Fold wings","Run off the deck. Hold {jump} to glide, then release in the air to return to free fall.",1]
	]],
	["Tools and impact","Operator",[
		["swap","Switch equipment","Select {slot_2} for the flamethrower, {slot_3} for the grapple and {slot_1} for rockets. You can also cycle slots.",1],
		["hook","Grapple","Aim up at the lime panel. Hold {fire} to attach. Release to detach.",3],
		["reel","Reel in","Hold {fire} on the overhead beam, then hold {aim} to shorten the rope.",3],
		["swing","Swing and release","Hook the beam with {fire}. Boost sideways with {boost}, swing and release in the air.",3],
		["pull","Pull a pilot","Hold {fire} on the bot, then hold {aim} to pull together. Wings resist the pull.",3,16,"The bot will hook and reel you in. Boost sideways or use your own grapple."],
		["melee","Grapple strike","Aim at the bot within 2.5 m. Tap {ability} in slot 3 for a lethal strike.",3,2,"Stay beyond 2.5 m or pulse {boost} just before a strike. The 0.35 s shield blocks melee, rockets and pulses."],
		["pulse","Blast damage","Turn away from the bot and press {boost}. The rear pulse deals 45 damage inside 9 m.",1,6,"Take cover or pulse {boost} to block. The shield does not stop bullets, blades, flame or homing missiles."],
		["jumpjet","Rocket jump","Aim straight down, jump with {jump} and tap {fire} to launch yourself. Splash costs HP.",1]
	]],
	["Hacker","Hacker",[
		["tap","Autocannon tap","Tap {fire} for an explosive 25 damage round. Burst four body hits or aim at the head for triple damage.",1,18,"Watch the directional hit cue. Four body hits eliminate a pilot. Strafe behind cover."],
		["charge","Explosive spread","Hold {fire} for 0.8 s and fire five explosive laser shots for 25 damage each. Reach up to 180 m.",1,36,"The cross marks five shots. High pellets can crit at range. Keep away from walls to avoid splash."],
		["reload","Magazine control","Fire a round, then press {reload}. Empty magazines reload automatically. Swap slots to cancel.",1,18],
		["laser","Laser tracking","Hold {fire} on the moving pilot. Track three hits. The laser reaches 36 m.",2,22,"The laser deals 12 per tick. Break line of sight behind a side barrier."],
		["beacon","Place a beacon","Tap {ability} to scan 90 m for 30 s. Body damage rises from 1.5x to 2x at 5 s and 3x at 15 s.",1,22,"Press {ability} for Rogue smoke. Stay inside to hide from scans and reset the damage bonus."],
		["throw","Throw a beacon","Hold {ability} for at least 0.25 s, aim and release. Keep up to three active. The field breaks missile guidance and cuts speed by 75%.",1,32,"Stay inside for 5 s to reveal the core until it expires. Two tap shots destroy it."],
		["stall","Stall and freeze","Aim at the upper chest or head. When it turns green, tap {ability} to freeze the bot. Keep aiming to hold it.",2,24,"Dodge the lock or take cover. If frozen, press {ability} for armor to break free immediately."],
		["core","Disable a scan","Look above the bot. Tap {fire} twice and hit the 45 HP beacon to stop its scan.",1,22]
	]],
	["Operator","Operator",[
		["rocket","Direct rocket","Tap {fire} for one rocket. Aim at the body for 45 damage or at the feet to launch the bot.",1,16,"Watch the rocket travel and feel the knockback. A grounded direct hit deals 45."],
		["salvo","Load a salvo","Hold {fire} for 0.8 s to load three rockets, then release. Each rocket has less push.",1,26,"The bot loads a three-round salvo. Move sideways before the rockets reach you."],
		["detonate","Remote detonation","Fire past the bot, then press {aim} before impact to detonate the newest rocket in flight.",1,48,"A rocket can explode before impact. Watch the airburst and move away from the blast."],
		["airshot","Manual airshot","Hit the jumping bot directly with {fire}. Airborne body hits deal 90. Try launching it with a foot shot too.",1,16,"The bot aims at your feet, then leads a second rocket. Boost sideways after launch."],
		["missile","Homing missile","Aim at the bot, press {ability} and track for 0.2 s. A missile costs one round and deals 45, even in flight.",1,32,"Press {ability} for smoke during lock. After launch, smoke cuts guidance. Sidestep the incoming missile."],
		["flame","Flame and afterburn","Hold {fire} within 12 m. A tank lasts 4 s. Press {reload} to refill. Hits ignite the target for 10 s.",2,9,"Watch for ON FIRE. Press {boost} to extinguish the burn before it deals 30 extra damage."],
		["armor","Armor Overcharge","Press {ability} to refill fuel and gain 80% resistance at 10 HP. Fire blue flames up to 24 m. Press again to vent before reloading.",2,9,"Take cover or back out of the 24 m blue flame cone. Attack when its tank runs dry."],
		["combo","Launch and lock","Tap {fire} at the feet. Follow the rise with {ability} during recovery. Land both hits using two rounds.",1,12,"Tap {ability} for a Hacker beacon before launch. It breaks guidance and cuts missile speed by 75%. Strafe to dodge."]
	]],
	["Rogue","Rogue",[
		["sniper","Snap shot","Fire {fire} at the bot for 85 body damage. Aim at the head for a lethal hit.",1,45,"Watch for the sniper tracer. A body hit leaves 15 HP. Move behind cover."],
		["scope","Charged scope","Use {aim} to scope. Hold the sight for 3 s before firing a 100 damage round. Zoom slows movement.",1,54,"The bot scopes for three seconds. Break sight or guard before the lethal shot."],
		["smoke","Smoke and decoy","Press {ability} to spend all charges on smoke and a running decoy. You see through it. Allies and enemies are blinded. Smoke breaks locks.",1,28,"Watch the decoy leave the smoke. Track its jump and wing deployment while the pilot stays hidden."],
		["slash","Katana combo","Tap {fire} twice within 4.2 m. Chain two 55 damage cuts. Queue the next swing just before recovery ends.",2,3,"Back out of the 4.2 m blade arc. Watch the alternating slashes."],
		["heavy","Heavy cut","Hold {fire} for 0.5 s and release within 6.5 m. A heavy slash deals 105 damage.",2,5,"The bot winds up a heavy slash. Boost away before release or take 105 damage."],
		["wave","Energy wave","Hold {fire} for 0.5 s and release at range. Hit the bot with the 55 damage wave. Walls stop it.",2,24,"Watch the blade wave approach. Sidestep or move behind a barrier."],
		["guard","Guard and deflect","Face the bot and hold {aim}. Deflect its shot in the front 120 degrees. Splash and flames bypass guard.",2,18,"The bot guards. Tap {fire} to see a deflection, then aim at the floor for splash."],
		["dash","Dash slash","Aim through the bot and tap {ability}. Dash deals 70. Smoke and dash share three charges, one returns every 3 s.",2,9,"Watch the Rogue cross your position. Its outline disappears for 4 s. Dodge sideways."]
	]]
]
