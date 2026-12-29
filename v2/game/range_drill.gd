extends RefCounted

const Assets = preload("res://assets.gd")
const Pilot = preload("res://pilot.gd")
const Combat = preload("res://team_combat.gd")
const START := 120
# Repeat every two seconds unless the lesson calls for a different cadence.
const DEFAULT_PERIOD := 120
const EVASION_DRILLS := [
	"crouch","run","hop","vault","strafe","wall","kick","recover",
	"boost","stack","launch","glide","look","brake","dive","fold"
]
const PERIOD := {
	"tap":24,"charge":72,"heavy":78,"wave":78,"salvo":108,"minigun":60,"sentry":60,
	"beacon":300,"revolver":84,"disc":420,"flash":420,"smoke":360,"missile":255,"combo":270,"dash":90,
	"rocket":40,"sniper":54,"airshot":82,"guide":54,"scope":210,"slash":24,"guard":180,
	"melee":60,"pulse":105,"reload":180,"disarm":78,"mark":240,"mirage":240,
	"mine":Combat.Demolisher.MINE_COOLDOWN,"bank":240,"coin_hit":180,"coin_fan":180,"afterimage":180,
	"vault_cut":Combat.TwinFang.RECHARGE,"fang_catch":Combat.TwinFang.CATCH_DELAY,"vault_combo":Combat.TwinFang.RECHARGE,"jumpjet":210
}
var game
var next_attack := START
var volleys := 0
var row: Array
var key: String
var receiving: bool
var complete := false
var ticks := 0
var jumps := 0
var pulses := 0
var last_pulse := -60
var switches := 0
var was_ground := false
var was_wall := false
var glided := false
var dived := false
var hooked := false
var blocked_shot := false
var rope := 0.
var prior_height := 0.

var had_beacon := false
var loaded := false
var rocket_heading := Vector3.ZERO
var steered := false
var minigun_hit := false
var opened := false
var saw_missile := false
var hits := 0
var last_refund := 0
var last_incoming := 0
var player_incoming := 0
var attack_seen := false
var shot_target := Vector3.ZERO
var destroyed := {}

func on_wave_hit(attacker: int, kind: String):
	if attacker == 1: destroyed[kind] = true

func _init(main, data: Array, side: bool):
	game = main
	row = data
	key = row[0]
	if key == "disarm" and not side: game.teams.combat.wave_destroyed_core.connect(on_wave_hit)
	receiving = side
	last_incoming = game.teams.players[2].incoming_seq
	player_incoming = game.teams.players[1].incoming_seq

func status() -> String:
	if receiving:
		if ticks < next_attack: return "BOT IN   %.1f s"%((next_attack-ticks)/60.)
		return ("SEEN" if complete else "INCOMING")+"   /   "+Assets.pilot_label(game.teams.players[2].role).to_upper()
	if complete: return "DRILL COMPLETE"
	if key in ["fang_catch","vault_combo"]:
		var player: Dictionary = game.teams.players[1]
		if player.primed or player.vault: return "VAULT THROUGH THE BOT"
		if player.catch_window: return "CATCH"
		var left := next_attack-ticks
		if left < 0: left = posmod(left,Combat.TwinFang.CATCH_DELAY)
		return "CATCH NOW" if left < Combat.TwinFang.CATCH_WINDOW else "SHOT IN   %.1f s"%(left/60.)
	if key == "vault_cut": return "CROSS THE BOT"
	if key == "mine":
		if game.team_state.me.mine_count: return "ARM OR HOLD TO DETONATE"
		return "AIM AT THE BOT’S FEET"
	if key == "mark": return "KEEP TRACKING" if game.team_state.me.lock_progress else "AIM AND MARK"
	if key in ["marksman","cannon","fang_strikes"]: return "HITS   %d / 2"%hits
	if key == "barrier":
		var me: Dictionary = game.team_state.me
		if not me.barrier_count: return "DEPLOY DOME"
		if not blocked_shot: return "BLOCK A SHOT"
		return "RECALL IN   %d s"%ceili(me.cd2) if me.cd2 else "RECALL DOME"
	if key == "mirage":
		if game.team_state.me.clone: return "SWITCH BODIES"
		if game.team_state.me.cd2: return "READY IN   %.1f s"%game.team_state.me.cd2
		return "DEPLOY A CLONE"
	if key in ["flash","afterimage"]:
		return "FLASH PULSE" if not game.team_state.me.cd2 else "REPOSITION"
	if key == "reel":
		if not game.pilot.tethered: return "HOOK THE BEAM"
		return "LINE   %.1f m   /   %.1f m/s"%[game.pilot.rope_length,game.pilot.reel_speed]
	if key == "coin_fan":
		var me: Dictionary = game.team_state.me
		if me.fanning: return "REDIRECTS   %d / 2"%hits
		if me.fan < 2: return "QUEUE 2 OR MORE"
		if me.disc_active: return "RELEASE AND TRACK"
		return "TRACK THE COIN" if game.teams.combat._owned(game.teams.players[1],"Disc") else "TOSS A COIN"
	if key == "bank":
		var coin: Dictionary = game.teams.combat._owned(game.teams.players[1],"Disc")
		if not coin: return "TOSS AT THE BLOCK"
		if not coin.get("banked",false): return "WAIT FOR BOUNCE"
		return "SHOOT NOW" if Combat.disc_ready(coin,game.pilot.position+game.pilot.eye_offset) else "TRACK THE COIN"

	if key == "guide":
		if steered: return "RELEASE AIM"
		if game.pilot.controlling_rocket(): return "STEER"
		return "TAKE CONTROL" if game.pilot.rockets else "FIRE A ROCKET"
	if key == "minigun":
		if not minigun_hit: return "HIT THE TARGET"
		return "REACH FULL SPEED"
	if key == "sentry":
		var me: Dictionary = game.team_state.me
		if me.sentry: return "PICK UP SENTRY" if me.pickup else "RETURN TO SENTRY"
		return "DEPLOY SENTRY"
	if key == "disarm": return "BEACON   %d / 1"%destroyed.size()
	if key == "hop": return "JUMPS   %d / 2"%mini(jumps,2)
	if key == "swap": return "SLOTS   %d / 3"%switches
	return "PRACTICE   /   "+Assets.pilot_label(game.active_role).to_upper()

func act(action: String):
	game.teams.action(2,action,{})

func instructor_slot(t := 0) -> int:
	if key == "swap": return int(t >= 30 and t < 96)
	return int(row[3] == 2)

func sniper_drill(p: Dictionary, t: int) -> Array:
	# Commit to a point before firing so movement can beat a hitscan shot.
	if t <= -24 or (t > 0 and t <= DEFAULT_PERIOD-24):
		shot_target = game.pilot.position
		if key == "crouch":
			shot_target = Pilot.Utility.head_center(shot_target,game.pilot)+Vector3.UP*game.pilot.stance_drop
	var aim: Vector3 = shot_target-p.body.position-p.body.eye_offset
	var yaw := atan2(-aim.x,-aim.z)
	var pitch := asin(aim.normalized().y)
	game.teams.aim(p.id,yaw,pitch)
	if t == 0: act("fire")
	return [yaw,pitch,Vector2.ZERO,0]

func bot(id: int) -> Array:
	var idle := [PI,0.,Vector2.ZERO,0]
	var p: Dictionary = game.teams.players[id]
	if receiving and id == 2 and (not p.alive or not game.teams.players[1].alive):
		next_attack = ticks+61
	if not p.alive: return idle
	if key == "disarm" and not receiving:
		if id != 2: return idle
		var kind := "Beacon"
		if not destroyed.has(kind) and ticks%120 == 10 and not game.teams.combat._owned(p,kind):
			game.teams.aim(id,PI,-.14)
			p.beacon_cd = 0
			game.teams.action(id,"ability",{})
			game.teams.action(id,"fire",{})
		return idle
	if id == 3:
		# A second moving target stays outside the main firing lane.
		return [PI,0.,Vector2.RIGHT*signf(sin(ticks*.029)),0]
	var b = p.body
	if key in ["flash","afterimage"] and not receiving:
		game.teams.aim(id,PI,0.)
		return idle
	if not receiving and key not in ["guard","core","barrier","fang_catch","vault_combo"]:
		if key == "airshot" and ticks%105 == 45: idle[3] = Pilot.JUMP
		return idle
	if key == "barrier" and blocked_shot: return idle
	var t := ticks-next_attack
	if receiving:
		if t >= 0: t %= int(PERIOD.get(key,DEFAULT_PERIOD))
		if t == 0: volleys += 1
		var slot := instructor_slot(t)
		if not (key == "sentry" and game.teams.combat.sentries) and p.slot != slot: act("slot_2" if slot else "slot_1")
		if key in EVASION_DRILLS: return sniper_drill(p,t)
	var aim: Vector3 = game.pilot.position-b.position-b.eye_offset
	var distance := aim.length()
	if key in ["combo","airshot"] and t <= 0: aim.y -= .9
	if key in ["rocket","salvo","guide","airshot"] or (key == "combo" and t == 0):
		aim += game.pilot.velocity*distance/Pilot.Utility.PULSE_SPEED

	if key == "guide" and receiving:
		if t == 0: aim = aim.rotated(Vector3.UP,.14)
		elif b.controlling_rocket():
			aim = game.pilot.position-b.rockets[b.remote_index][0]
	if key == "pulse": aim = -aim
	if key == "disarm":
		var beacon: Dictionary = game.teams.combat._owned(game.teams.players[1],"Beacon")
		if beacon: aim = beacon.position-b.position-b.eye_offset
	if key == "jumpjet" and t == 0: aim = Vector3.DOWN
	if key == "mine": aim.y -= .75
	var yaw := atan2(-aim.x,-aim.z)
	var pitch := asin(aim.normalized().y)
	game.teams.aim(id,yaw,pitch)
	var flags := 0
	if not receiving:
		if key in ["fang_catch","vault_combo"] and t >= 0 and t%Combat.TwinFang.CATCH_DELAY == 0 and not complete and not game.teams.players[1].primed:
			act("fire")
		if key in ["guard","barrier"] and t >= 0 and t%90 == 0:
			act("fire")
		if key == "core" and ticks%120 == 10 and not complete and not game.teams.combat._owned(p,"Beacon"):
			p.beacon_cd = 0
			game.teams.aim(id,yaw,-.15)
			act("ability1")
			act("fire")
		return [yaw,pitch,Vector2.ZERO,flags]
	if t < 0: return [yaw,pitch,Vector2.ZERO,0]
	var move := Vector2.ZERO
	var reach: float = {"melee":2.1,"slash":3.,"heavy":4.5,"dash":9.,"pulse":6.,"minigun":9.,"sentry":18.,"guard":3.,"fang_strikes":6.}.get(key,float(row[4])+3.)
	if distance > reach and not p.dash:
		move = Vector2.DOWN if key == "pulse" else Vector2.UP
		if distance > reach+5: flags |= Pilot.SPRINT
	match key:
		"swap":
			if t == 0 or instructor_slot(t): act("fire")
		"jumpjet":
			if t == 0: flags |= Pilot.JUMP
			if t == 0 or t == 36: act("fire")
		"reload":
			if t == 0: act("fire")
			if t == 50: act("reload")
		"mirage":
			if t == 0 and not p.mirage:
				p.mirage_cd = 0
				act("ability2")
			if t == 36: act("body_switch")
			if t in [12,17,22,48,53,58]: act("fire")
		"mark":
			if t == 0: act("ability1")
			if t == 45: act("fire")
		"marksman","pistol","cannon","fang_strikes":
			if t == 0 or t == Combat.weapon_kit(p).delay: act("fire")
		"mine":
			if t == 0: act("ability1")
		"barrier":
			if t == 0 and not game.teams.combat._owned(p,"Barrier"): act("ability2")
			if t == 30 or t == 45: act("fire")
		"vault_cut":
			if t == 0: act("ability1")
		"fang_catch","vault_combo":
			if t == 0: act("catch")
			if t == Combat.TwinFang.CATCH_WINDOW+8: act("fire" if key == "fang_catch" else "ability1")
		"tap":
			if t == 0:
				act("charge")
				act("release_charge")
		"revolver":
			if t == 0: act("fire")
		"charge","heavy","wave","salvo","disarm":
			if t == 0: act("charge")
			if t == 52: act("release_charge")
		"minigun": act("fire")
		"sentry":
			var gun: Dictionary = game.teams.combat._owned(p,"Sentry")
			if gun and not gun.ammo: act("slot_2")
			elif p.slot and not gun:
				if not p.ammo[1]: act("reload")
				elif not p.reload: act("ability2")
		"missile":
			if not p.windup and not p.missile and not p.reload: act("ability1")
		"smoke":
			if t == 0:
				p.smoke_cd = 0
				act("ability2")
		"beacon","core":
			if t == 0 and not game.teams.combat._owned(p,"Beacon"):
				p.beacon_cd = 0
				game.teams.aim(id,yaw,-.15)
				act("ability1")
				act("fire")
		"flash","afterimage":
			if t == 0: act("ability2")
			if t == 5: act("sidearm_alt")
			if key == "afterimage" and t == 65: act("fire")
		"disc","bank","coin_hit","coin_fan":
			if t == 0:
				if key == "bank": game.teams.aim(id,-.66,.22)
				p.coins = Combat.DISC_CAPACITY
				p.disc_cd = 0
				act("ability2")
			var fan := key == "coin_fan"
			if fan and t == 10: act("charge")
			var fire_at: int = {"bank":84,"coin_hit":36,"coin_fan":22}.get(key,48)
			if t == fire_at or (fan and p.salvo):
				var disc: Dictionary = game.teams.combat._owned(p,"Disc")
				if disc:
					aim = disc.position-b.position-b.eye_offset
					yaw = atan2(-aim.x,-aim.z)
					pitch = asin(aim.normalized().y)
					game.teams.aim(id,yaw,pitch)
					if t == fire_at: act("release_charge" if fan else "fire")
				elif fan and p.charging: act("cancel_charge")
		"dash":
			if t == 0: act("ability1")

		"rocket","sniper","combo","airshot","guide","hook","reel","swing","pill":
			if t == 0: act("fire")
			if t == 10 and key == "combo": act("ability1")
			if t == 31 and key == "airshot": act("fire")
			if key == "guide" and t > 0 and b.rockets: flags |= Pilot.GUIDE
		"scope":
			if t == 0: act("scope")
			if t == Combat.SCOPE_TICKS: act("fire")
		"slash":
			if t == 0: act("fire")
		"guard":
			if t == 0: act("guard")
			if t == 135: act("unguard")
			if t == 136: act("fire")
		"melee":
			flags |= Pilot.UTILITY
			if t == 0: act("melee")
		"pull":
			flags = Pilot.REEL | Pilot.UTILITY
			if t == 0: flags |= Pilot.USE_TOOL
			if t == 90: flags |= Pilot.RELEASE_TOOL
		"pulse":
			if t == 0: flags = Pilot.BOOST | Pilot.REAR
	return [yaw,pitch,move,flags]

func before_tick():
	if receiving or key != "guide" or complete: return
	var body = game.pilot
	if not body.controlling_rocket() and body.rockets:
		rocket_heading = body.rockets.back()[1]

func observe(cmd: Array) -> bool:
	ticks += 1
	if complete: return false
	var p: Dictionary = game.teams.players[1]
	var q: Dictionary = game.teams.players[2]
	var combat = game.teams.combat
	var b = game.pilot
	if receiving:
		# A successful dodge or interruption counts too. Never require a death.
		var duration: int = {"disc":355,"scope":210,"beacon":190,"smoke":150}.get(key,105)
		# Only the instructor's shots, effects and actions count. A defender
		# can place a beacon or fire a projectile before the bot attacks.
		if volleys and not attack_seen:
			attack_seen = q.shot_ticks or not q.bursts.is_empty() or q.blocking or q.body.boosted \
				or q.melee_cd or q.mirage or q.lock_ticks
		var denied_lock := volleys > 0 and key in ["missile","combo"]
		complete = ticks >= START+duration and (attack_seen or q.deaths > 0 or denied_lock)
		return complete
	var flags: int = cmd[3]
	var struck: bool = q.incoming_seq > last_incoming and q.loss > 0
	var source: String = q.get("last_damage_kind","") if struck else ""
	last_incoming = q.incoming_seq
	if source == "Katana": hits += 1
	var shot: Array = p.shot if p.shot_ticks else []
	var charged: bool = shot.size() > Combat.Shot.CHARGED and shot[Combat.Shot.CHARGED]
	match key:
		"crouch": complete = b.crouched and b.velocity.length() > 1.
		"run": complete = b.sprinting and b.velocity.length() >= 20.
		"hop":
			if was_ground and not b.ground and b.velocity.y > 10.: jumps += 1
			complete = jumps >= 2
		"vault": complete = was_ground and b.position.y-prior_height > .65 and b.velocity.y > 10.
		"strafe": complete = not b.ground and not b.deployed and absf(cmd[2].x) > .5 and absf(cmd[2].y) < .2 and absf(b.velocity.x) > 2.
		"wall": complete = b.wall_running
		"kick": complete = was_wall and not b.wall_running and b.velocity.x < -7 and b.velocity.y > 8.
		"boost","stack","recover":
			if b.boosted:
				pulses = pulses+1 if ticks-last_pulse <= 60 else 1
				last_pulse = ticks
			complete = pulses >= (2 if key == "stack" else 1) and (key != "recover" or b.hp == 100)
		"swap":
			if game.equipped_slot == [2,3,1][switches]: switches += 1
			complete = switches == 3
		"launch": complete = b.launch > 0 and b.velocity.y > 40
		"glide": complete = b.deployed
		"look": complete = b.deployed and b.axis.y < -.3
		"brake": complete = b.deployed and bool(flags & Pilot.BRAKE)
		"dive":
			if b.deployed and b.velocity.y < -12: dived = true
			complete = dived and b.deployed and b.velocity.y > -5
		"fold": complete = glided and not b.deployed and not b.ground
		"hook": complete = b.tethered
		"reel":
			if b.tethered and not hooked: rope = b.rope_length
			complete = b.tethered and rope > Pilot.Utility.MIN_LENGTH and b.rope_length == Pilot.Utility.MIN_LENGTH
		"pull":
			if b.tethered and not hooked: rope = b.rope_length
			complete = b.tethered and b.rope_length < rope-.3 and b.anchor_id == 2
		"swing": complete = hooked and not b.tethered and not b.ground and b.velocity.length() > 5
		"melee": complete = p.melee_cd > 0 and not q.alive
		"pulse": complete = b.boosted and source == "Boost pulse"
		"jumpjet": complete = b.velocity.y > 22 and b.hp < 100 and p.ammo[0] < 6
		"tap","charge": complete = source == "Shotgun" and q.last_volley_charged == (key == "charge")
		"scope","sniper": complete = source == "Sniper" and not shot.is_empty() and charged == (key == "scope") and p.slot == 0
		"marksman","cannon":
			if source == ("Marksman rifle" if key == "marksman" else "Autocannon"):
				hits += 1
				complete = hits >= 2 or (key == "marksman" and p.hit_multiplier == Combat.SUPER_CRIT_MULTIPLIER)
		"mark": complete = q.marked > 0 and q.id in game.team_state.contacts
		"barrier":
			for dome in combat.barriers:
				if dome.owner == p.id and dome.hp < Combat.Autocannon.HP:
					blocked_shot = true
					break
			complete = blocked_shot and not p.barrier_cd and not combat._owned(p,"Barrier") and p.dome_hp > 0.
		"reload":
			if p.reload and p.slot == 0: loaded = true
			complete = loaded and not p.reload and p.ammo[0] == Combat.KITS.Hacker[0].capacity
		"beacon": complete = source == Combat.BEACON_HIT or q.id in game.team_state.contacts
		"revolver": complete = source == "Revolver"
		"coin_fan":
			if p.charging: hits = 0
			if p.refund_seq != last_refund and p.refund_fan and source == "Revolver": hits += 1
			last_refund = p.refund_seq
			complete = hits >= 2
		"coin_hit": complete = source == "Revolver" and p.disc_used and p.hit_multiplier == Combat.CRITICAL_MULTIPLIER
		"fang_strikes":
			if source == Combat.TWIN_FANG.name: hits += 1
			complete = hits >= 2
		"vault_cut": complete = source == "Vaulting Cut"
		"fang_catch": complete = p.primed
		"vault_combo": complete = source == "Vaulting Cut" and p.vault.get("double",false)
		"afterimage": complete = q.imprint.get("active",false)
		"pistol":
			if source == "Flashpoint": hits += 1
			complete = hits >= 2
		"disarm": complete = destroyed.has("Beacon")
		"disc": complete = p.get("disc_used",false)
		"bank": complete = p.disc_bank_hit
		"flash": complete = q.flash > 0
		"core":
			if combat._owned(q,"Beacon"): had_beacon = true
			complete = had_beacon and q.beacon_cd == Combat.BEACON_REBUILD
		"rocket": complete = source == "Direct rocket"
		"salvo": complete = p.get("salvo_size",0) == 3 and not p.salvo and p.ammo[0] <= 3
		"guide":
			if b.controlling_rocket():
				var heading: Vector3 = b.rockets[b.remote_index][1]
				steered = steered or (not rocket_heading.is_zero_approx() and rocket_heading.angle_to(heading) >= deg_to_rad(2.))
			complete = steered and not (flags & Pilot.GUIDE) and not b.controlling_rocket()
		"airshot": complete = p.airshot_until > combat.combat_tick
		"missile": complete = p.missile > 15
		"minigun":
			minigun_hit = minigun_hit or source == "Minigun"
			complete = minigun_hit and p.slot == 1 and p.charging == Combat.SPIN_MAX
		"sentry":
			complete = p.slot == 1 and p.bursts.any(func(entry): return entry.event[Combat.Burst.KIND] == "Pickup")
		"combo":
			if q.body.velocity.y > 15 and source in ["Direct rocket","Rocket launcher"]: opened = true
			if opened and p.missile > 15: saw_missile = true
			complete = saw_missile and source == "Missile" and p.amount == Combat.MISSILE_DAMAGE and not q.body.ground
		"smoke": complete = not combat.clouds.is_empty()
		"mirage": complete = p.mirage != null and p.mirage.side_b
		"slash": complete = p.slot == 0 and hits >= 2
		"heavy": complete = source == "Katana" and p.hit_multiplier == Combat.CRITICAL_MULTIPLIER
		"wave": complete = source == "Katana wave"
		"guard": complete = p.blocking and p.incoming_seq > player_incoming and p.loss > 0
		"pill": complete = source == "Direct grenade"
		"mine": complete = source == "Proximity Mine"
		"dash": complete = source == "Dash slash"
	player_incoming = p.incoming_seq
	was_ground = b.ground
	was_wall = b.wall_running or b.wall_grace > 0
	glided = b.deployed
	hooked = b.tethered
	prior_height = b.position.y
	return complete
