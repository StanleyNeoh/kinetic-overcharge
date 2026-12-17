extends RefCounted

const Pilot = preload("res://pilot.gd")
const Combat = preload("res://team_combat.gd")
const START := 120
const PERIOD := {
	"tap":20,"charge":72,"heavy":78,"wave":78,"salvo":108,"laser":60,"flame":60,"armor":60,
	"beacon":300,"throw":300,"smoke":360,"missile":255,"combo":270,"stall":450,"dash":90,
	"rocket":40,"sniper":54,"airshot":82,"detonate":54,"scope":210,"slash":24,"guard":180,
	"melee":60,"pull":120,"pulse":105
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
var rope := 0.
var prior_height := 0.

var had_beacon := false
var loaded := false
var detonating := false
var opened := false
var saw_missile := false
var hits := 0
var last_incoming := 0
var attack_seen := false

func _init(main, data: Array, side: bool):
	game = main
	row = data
	key = row[0]
	receiving = side
	last_incoming = game.teams.players[2].incoming_seq

func status() -> String:
	if receiving:
		if ticks < next_attack: return "BOT IN   %.1f s"%((next_attack-ticks)/60.)
		return ("SEEN" if complete else "INCOMING")+"   /   "+game.teams.players[2].role.to_upper()
	if complete: return "DRILL COMPLETE"

	if key == "laser": return "HITS   %d / 3"%mini(hits,3)
	if key == "hop": return "JUMPS   %d / 2"%mini(jumps,2)
	if key == "swap": return "SLOTS   %d / 3"%switches
	if key == "stall": return "STALL READY" if game.teams.players[1].ready_target else "AIM AT CHEST"
	return "PRACTICE   /   "+game.active_role.to_upper()

func act(action: String):
	game.teams.action(2,action,{})

func bot(id: int) -> Array:
	var idle := [PI,0.,Vector2.ZERO,0]
	var p: Dictionary = game.teams.players[id]
	if receiving and id == 2 and (not p.alive or not game.teams.players[1].alive):
		next_attack = ticks+61
	if not p.alive: return idle
	if id == 3:
		# A second moving target stays outside the main firing lane.
		return [PI,0.,Vector2.RIGHT*signf(sin(ticks*.029)),0]
	var b = p.body
	if not receiving and key not in ["guard","core"]:
		if key == "airshot" and ticks%105 == 45: idle[3] = Pilot.JUMP
		if key == "laser": idle[2] = Vector2.RIGHT*signf(cos(ticks*.032))
		return idle
	var t := ticks-next_attack
	if receiving:
		if p.slot != mini(row[3]-1,1): act("slot_2" if row[3] == 2 else "slot_1")
		if t >= 0: t %= int(PERIOD[key])
	var aim: Vector3 = game.pilot.position-b.position-b.eye_offset
	var distance := aim.length()
	if key in ["combo","airshot"] and t <= 0: aim.y -= .9
	if key in ["rocket","salvo","detonate","airshot"] or (key == "combo" and t == 0):
		aim += game.pilot.velocity*distance/Pilot.Utility.PULSE_SPEED

	if key == "pulse": aim = -aim
	if key == "stall":
		aim += game.pilot.eye_offset+Combat.STALL_CHEST_OFFSET
		if t >= 120: aim = -aim
	var yaw := atan2(-aim.x,-aim.z)
	var pitch := asin(aim.normalized().y)
	game.teams.aim(id,yaw,pitch)
	var flags := 0
	if not receiving:
		if key == "guard" and t >= 0 and t%90 == 0:
			act("charge")
			act("release_charge")
		if key == "core" and ticks == 10: act("ability1")
		return [yaw,pitch,Vector2.ZERO,flags]
	if key == "stall" and t == -60: act("ability1")
	if t < 0: return [yaw,pitch,Vector2.ZERO,0]
	if t == 0: volleys += 1
	var move := Vector2.ZERO
	var reach: float = {"melee":2.1,"slash":3.,"heavy":4.5,"dash":9.,"pulse":6.,"flame":9.,"armor":18.,"guard":3.}.get(key,float(row[4])+3.)
	if distance > reach and not p.dash:
		move = Vector2.DOWN if key == "pulse" else Vector2.UP
		if distance > reach+5: flags |= Pilot.SPRINT
	match key:
		"tap":
			if t == 0:
				act("charge")
				act("release_charge")
		"charge","heavy","wave","salvo":
			if t == 0: act("charge")
			if t == 52: act("release_charge")
		"laser","flame","armor":
			if key == "armor":
				if p.armor and not p.ammo[1]: act("ability2")
				elif not p.armor and not p.reload and p.ammo[1]:
					# Re-arm only the instructor after venting and finishing a real reload.
					p.armor_cd = 0
					b.hp = 100.
					act("ability2")
			if p.cooldown <= 1 and not p.reload: act("fire")
		"missile":
			if not p.windup and not p.missile and not p.reload: act("ability1")
		"smoke":
			if t == 0: act("ability1")
			if t >= 90 and t%90 == 0: act("fire")
		"beacon","throw":
			if t == 0: act("ability1" if key == "beacon" else "charge_beacon")
			if key == "throw" and t == 60: act("throw_beacon")
			if t == 160:
				act("charge")
				act("release_charge")
		"stall":
			if t == 0 and volleys > 1: act("ability1")
			if t < 120 and t%30 == 0 and not p.casting: act("ability2")
		"dash":
			if t == 0: act("ability2")

		"rocket","sniper","combo","airshot","detonate":
			if t == 0: act("fire")
			if t == 10 and key == "combo": act("ability1")
			if t == 31 and key == "airshot": act("fire")
			if t == 21 and key == "detonate": act("detonate")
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
			flags = Pilot.UTILITY | Pilot.REEL
			if t == 0: flags |= Pilot.USE_TOOL
			if t == 90: flags |= Pilot.RELEASE_TOOL
		"pulse":
			if t == 0: flags = Pilot.BOOST | Pilot.REAR
	return [yaw,pitch,move,flags]

func before_tick():
	var p: Dictionary = game.teams.players[1]
	detonating = p.commands.has("detonate") and not game.pilot.rockets.is_empty()
	if key == "stall" and not receiving and ticks == 2: game.teams.action(1,"ability1",{})

func observe(cmd: Array) -> bool:
	ticks += 1
	if complete: return false
	var p: Dictionary = game.teams.players[1]
	var q: Dictionary = game.teams.players[2]
	var combat = game.teams.combat
	var b = game.pilot
	if receiving:
		# A successful dodge or interruption counts too. Never require a death.
		var duration: int = {"scope":210,"stall":150,"beacon":190,"throw":125,"smoke":150}.get(key,105)
		if ticks > START:
			attack_seen = attack_seen or q.shot_ticks or q.swing or q.dash or q.armor or q.blocking or q.casting \
				or q.body.boosted or q.body.hook_flying or q.body.tethered or q.melee_cd or q.body.rockets.size() \
				or combat.beacons.size() or combat.clouds.size() or combat.orbs.size()
		complete = ticks >= START+duration and (attack_seen or q.deaths > 0 or key in ["missile","combo"])
		return complete
	var flags: int = cmd[3]
	var struck: bool = q.incoming_seq > last_incoming and q.loss > 0
	last_incoming = q.incoming_seq
	if struck and p.slot == 1: hits += 1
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
		"look": complete = b.deployed and not flags & Pilot.LOCK
		"brake": complete = b.deployed and bool(flags & Pilot.BRAKE)
		"dive":
			if b.deployed and b.velocity.y < -12: dived = true
			complete = dived and b.deployed and b.velocity.y > -5
		"fold": complete = glided and not b.deployed and not b.ground
		"hook": complete = b.tethered
		"reel","pull":
			if b.tethered and not hooked: rope = b.rope_length
			complete = b.tethered and b.rope_length < rope-.3 and (key == "reel" or b.anchor_id == 2)
		"swing": complete = hooked and not b.tethered and not b.ground and b.velocity.length() > 5
		"melee": complete = p.melee_cd > 0 and not q.alive
		"pulse": complete = b.boosted and struck
		"jumpjet": complete = b.velocity.y > 22 and b.hp < 100 and p.ammo[0] < 6
		"tap","charge","scope","sniper": complete = struck and not shot.is_empty() and charged == (key in ["charge","scope"]) and p.slot == 0
		"reload":
			if p.reload: loaded = true
			complete = loaded and not p.reload and p.ammo[0] == 6
		"laser": complete = p.slot == 1 and hits >= 3
		"beacon","throw":
			for core in combat.beacons:
				if core.owner == 1 and (key == "beacon" or core.velocity != Vector3.ZERO): complete = true
		"stall": complete = q.body.frozen
		"core":
			if not combat.beacons.is_empty(): had_beacon = true
			complete = had_beacon and combat.beacons.is_empty() and ticks < 1800
		"rocket": complete = struck and p.ammo[0] < 6 and p.slot == 0 and not p.missile
		"salvo": complete = p.get("salvo_size",0) == 3 and not p.salvo and p.ammo[0] <= 3
		"detonate": complete = detonating and b.rockets.is_empty()
		"airshot": complete = p.airshot_until > combat.combat_tick
		"missile": complete = p.missile > 15
		"flame": complete = q.burn_owner == 1
		"armor": complete = b.armored and charged and not shot.is_empty()
		"combo":
			if q.body.velocity.y > 15 and struck: opened = true
			if opened and p.missile > 15: saw_missile = true
			complete = saw_missile and struck and p.amount == 45 and not q.body.ground
		"smoke": complete = not combat.clouds.is_empty()
		"slash": complete = p.slot == 1 and hits >= 2
		"heavy": complete = not q.alive and p.swing > 0
		"wave": complete = struck and p.slot == 1 and p.amount == 55 and b.position.distance_to(q.body.position) > 6.5
		"guard": complete = p.parry > 0
		"dash": complete = p.dash > 0 and struck
	was_ground = b.ground
	was_wall = b.wall_running or b.wall_grace > 0
	glided = b.deployed
	hooked = b.tethered
	prior_height = b.position.y
	return complete
