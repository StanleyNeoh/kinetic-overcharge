extends RefCounted

signal wave_destroyed_core(attacker: int, kind: String)

# Compact public event arrays, ordered by per-player sequence number.
enum Shot { SEQ, ORIGIN, END, KIND, HIT, CHARGED }
enum Damage { SEQ, POSITION, AMOUNT, CRITICAL, TARGET, MULTIPLIER }
enum Burst { SEQ, POSITION, KIND, TRAIL }
const MAX_BURSTS := 8
const HEALTH_VISIBLE := 120
const HEALTH_FADE := 30
# Cover ten 20 Hz snapshots, even when several fragmented updates are lost.
const BURST_TICKS := 30
var combat_tick := 0

const Pilot = preload("res://pilot.gd")
const Assets = preload("res://assets.gd")
const Mirage = preload("res://mirage.gd")
const Demolisher = preload("res://demolisher.gd")
const Marksman = preload("res://marksman.gd")
const Autocannon = preload("res://autocannon.gd")
const PISTOL := {"name":"Revolver","reach":200,"power":25,"delay":12,"capacity":15,"reload":72,"pistol":true}
const FANGS := {"name":"Twin Fangs","reach":3.2,"power":30,"delay":11,"capacity":1,"reload":0}
# Trial values in metres, HP and host ticks. Air and ground use the same profile.
const SPIN_START := 15
const SPIN_MAX := 75
const SENTRY_RANGE := 65.
const SENTRY_HP := 75
const SENTRY_REBUILD := 30*60
const SENTRY_DELAY := 9
const SENTRY_TURN_RATE := deg_to_rad(180.)
const BULLET_SPEED := 210.
const BULLET_RADIUS := .12
const BLADE_DAMAGE := 45.
var bullet_sweep := PhysicsShapeQueryParameters3D.new()
const KITS := {
	"Hacker":[
		{"name":"Sniper","reach":245,"power":85,"delay":48,"capacity":4,"reload":108},
		{"name":"Shotgun","reach":25,"charged_reach":60,"power":9,"delay":24,"capacity":6,"reload":66}],
	"Operator":[
		{"name":"Rocket launcher","reach":360,"power":Pilot.Utility.ROCKET_DAMAGE,"delay":Pilot.Utility.ROCKET_DELAY,"capacity":Pilot.Utility.MAGAZINE,"reload":Pilot.Utility.RELOAD_TICKS},
		{"name":"Minigun","reach":110,"power":7,"delay":3,"capacity":120,"reload":120}],
	"Rogue":[
		{"name":"Katana","reach":4.2,"power":BLADE_DAMAGE,"delay":18,"capacity":1,"reload":0},
		{"name":"Revolver","reach":300,"power":45,"delay":30,"capacity":6,"reload":90}],
}
const ARMOR_TICKS := 30*60
const BURN_INTERVAL := 20 # Three ticks per second at 60 Hz.
const BURN_TICKS := 10*60
const BURN_DAMAGE := 1
const ARMOR_COOLDOWN := 30*60
const VENT_TICKS := 4*60
const CHARGE_TICKS := 48
const SALVO_LOAD_TICKS := 24
const SALVO_INTERVAL := 7
const SALVO_LIMIT := 3
const BLADE_TICKS := 30
const FOLLOW_TICKS := 40
const WAVE_HALF_WIDTH := 1.45
const WAVE_SPEED := 90.
const SCOPE_TICKS := 180
const MINI_CRIT_MULTIPLIER := 1.5
const CRITICAL_MULTIPLIER := 2.
const SUPER_CRIT_MULTIPLIER := 3.

static func crit_label(multiplier: float) -> String:
	match multiplier:
		SUPER_CRIT_MULTIPLIER: return "SUPER CRIT"
		CRITICAL_MULTIPLIER: return "CRIT"
		MINI_CRIT_MULTIPLIER: return "MINI CRIT"
	return "HIT"
const PARRY_WINDOW := 60
const PARRY_DELAY := 60
const FAN_LOAD_TICKS := 8
const FAN_INTERVAL := 5
const SHOT_VISIBLE_TICKS := 10
const FAN_DAMAGE := 35.
const DISC_HP := 30
const DISC_DELAY := 120
const DISC_CAPACITY := 3
const DISC_ARM_TICKS := 12
const DISC_CRIT_TICKS := 90
const BULLSEYE_TICKS := 12
const BULLSEYE_CONE := 3.
const BULLSEYE_WINDOW := 60
const BULLSEYE_CD := 10*60
const FLASH_TICKS := 48
const FLASH_HOLD := 10
const FLASH_IMMUNITY := 120
const DISC_LIFE := 180
const DISC_RADIUS := Pilot.Utility.DISC_RADIUS
const DISC_RANGE := 28.
const DISC_GRAVITY := 10.
const DISC_RESTITUTION := 0.75
const DISC_THROW_SPEED := 6.0
const DISC_MIN_FORWARD := 4.0
# Local to the original throw, independent of subsequent aim or target changes.
const DISC_KICKS := [Vector3(3.75,5,0),Vector3(-3.75,5,0),Vector3(0,6,0)]

const SMOKE_DELAY := 1200
const PROJECTILE_RADIUS := {"Shell":.14,"Sentry":BULLET_RADIUS,"Pellet":.18,"Rocket":Pilot.Utility.ROCKET_RADIUS,"Missile":.34}
const BLAST_RADIUS := {"Shell":Autocannon.SPLASH,"Grenade":Demolisher.SPLASH,"Rocket":Pilot.Utility.DAMAGE_RADIUS,"Missile":8.0,"Hammer":5.0}
const LEAP_SPEED := 48.
const THROW_SPEED := 72.
const RETURN_TICKS := 900
# Keyed by the team whose hammer was stolen, like TeamMatch.carriers.
var loose_hammers := {}
const HAMMER_DELAY := 84
const HAMMER_REACH := 4.5
const LOCK_DOT := cos(deg_to_rad(25.))
const TRACK_DOT := cos(deg_to_rad(35.))
const LOCK_TICKS := 12
const MISSILE_SPEED := 78.0
const MISSILE_TURN_RATE := deg_to_rad(210.)
const MISSILE_DAMAGE := 45.
const MISSILE_COOLDOWN := 240
const BEACON_MISSILE_SPEED_SCALE := .25
const MELEE_TICKS := 36
const MELEE_REACH := 2.5
const TIMERS := ["reload","cooldown","melee_cd","melee_buffer","shield","smoke_blind","flash","flash_immunity","armor","recovery","armor_cd",
	"marked","mark_cd","barrier_cd","influence","redirect","dash","parry","swing","follow","cut_buffer","parry_cd","reflect","mine_cd","mirage_cd","smoke_cd","disc_cd","beacon_cd","sentry_cd","bull_cd","pulse_cd","evade_cd"]
signal kill_scored(team: int)
var players: Dictionary
var settings: Dictionary
var clouds := []
const BEACON_RADIUS := 60.
const BEACON_HP := 45
const BEACON_PLANT_RECOVERY := 24
const BEACON_HIT := "Beacon round"
const BEACON_REVEAL := 5*60
const BEACON_RETRIEVE := 15*60
const BEACON_REBUILD := 30*60
const DECOY_LIFE := 240
const DECOY_RUN := 45
const DECOY_JUMP := 12
const STALL_FULL := 5*60
var beacons := []
var sentries := []
var barriers := []
var orbs := []
var live := []

func register(p: Dictionary):
	p.dome_hp = float(Autocannon.HP)
	p.merge({"hit_seq":0,"headshot_seq":0,"incoming_seq":0,"pulse_seq":0,"redirect_seq":0,
		"shot_seq":0,"refund_seq":0,"refund_fan":false,"burst_seq":0,"hit_multiplier":1.,"hit":"","amount":0,"received":"","loss":0,"incoming":Vector3.ZERO,
		"armor_cd":0,"missile":0,"loadout":{},"mirage":null,"switch_seq":0,"switch_view":Vector2.ZERO,"coins":DISC_CAPACITY,"charges":3,"recharge":0,"recovery":0})
	spawn(p)

static func has_mirage(p: Dictionary) -> bool:
	return p.role == "Hacker" and p.loadout.get("shotgun") == "Mirage"

static func primary_kit(role: String, loadout: Dictionary) -> Dictionary:
	if role == "Hacker" and loadout.get("sniper") == "Marksman rifle": return Marksman.GUN
	if role == "Operator" and loadout.get("launcher") == "Demolisher": return Demolisher.GUN
	if role == "Rogue" and loadout.get("katana") == "Twin Fangs": return FANGS
	return KITS[role][0]

static func secondary_kit(role: String, loadout: Dictionary) -> Dictionary:
	if role == "Hacker" and loadout.get("shotgun") == "Mirage": return Mirage.GUN
	if role == "Operator" and loadout.get("minigun") == "Autocannon": return Autocannon.GUN
	if role == "Rogue" and loadout.get("revolver",Assets.REVOLVERS[0]) == "Flashpoint": return PISTOL
	return KITS[role][1]

static func weapon_kit(p: Dictionary) -> Dictionary:
	return secondary_kit(p.role,p.loadout) if p.slot else primary_kit(p.role,p.loadout)

func full_ammo(role: String, loadout := {}) -> Array:
	return [primary_kit(role,loadout).capacity,secondary_kit(role,loadout).capacity]

# Switching cancels the previous kit's actions without granting
# a spawn, healing, clearing hostile effects or refilling spent magazines.
func switch_role(p: Dictionary, choices: Dictionary):
	var primary := primary_kit(p.next,choices)
	var secondary := secondary_kit(p.next,choices)
	var old_primary := primary_kit(p.role,p.loadout)
	var old_secondary := secondary_kit(p.role,p.loadout)
	var same_revolver: bool = p.role != "Rogue" or choices.get("revolver",Assets.REVOLVERS[0]) == p.loadout.get("revolver",Assets.REVOLVERS[0])
	p.loadout = choices
	p.body.equip_mobility(Assets.mobility(p.next,choices),true)
	if p.role == p.next and old_primary == primary and old_secondary == secondary and same_revolver:
		return
	p.beacon_loaded = false
	p.reflect = 0
	_clear_deployables(p)
	# Store each magazine separately, including the two sidearms.
	p.magazines[old_primary.name] = p.ammo[0]
	p.magazines["Flashpoint" if old_secondary.has("pistol") else old_secondary.name] = p.ammo[1]
	p.role = p.next
	p.body.combat_role = p.role
	p.ammo = [p.magazines.get(primary.name,primary.capacity),p.magazines.get("Flashpoint" if secondary.has("pistol") else secondary.name,secondary.capacity)]
	p.kit_revision = p.get("kit_revision",0)+1
	_reset_equipment(p)

func _clear_focus(p: Dictionary):
	p.bullseye = {}
	p.locked = []
	p.scan = 0
	p.lock_age = 0
	p.auto_rounds = 0
	p.auto_index = 0

func _reset_equipment(p: Dictionary):
	_clear_focus(p)
	p.blade_hit = {}
	p.edge_ticks = 0
	p.slot = 0
	p.scoped = false
	p.body.scoped = false
	p.guard_held = false
	p.blocking = false
	p.dash = 0
	p.mine_loaded = false
	p.swing = 0
	p.follow = 0
	p.cut_buffer = 0
	p.parry = 0
	p.ready_target = 0
	p.bullseye = {}
	p.charging = 0
	p.spray = 0
	p.salvo = 0
	p.reload = 0
	p.casting = ""
	p.windup = 0
	p.target = 0
	if p.armor: _vent(p)
	p.armor = 0
	p.body.armored = false
	p.commands.clear()
	p.melee_buffer = 0

func _vent(p: Dictionary, before_timers := true):
	_burst(p,p.body.position,"Vent")
	# Class switches and automatic shutdown happen before timers advance.
	p.recovery = VENT_TICKS+int(before_timers)
	p.armor_cd = ARMOR_COOLDOWN+int(before_timers)
	p.armor = 0
	p.body.healing_blocked = true

func spawn(p: Dictionary):
	p.erase("death")
	_clear_focus(p)
	p.edge_ticks = 0
	p.blade_hit = {}
	p.buffer_heavy = false
	p.imprint = {}
	p.blind = 0
	p.disc_used = false
	p.disc_bank_hit = false

	p.airshot_until = 0
	p.mark_team = -1
	p.mine_loaded = false
	p.snared = 0
	if p.body:
		p.body.web_lines.clear()
		p.body.equip_mobility(Assets.mobility(p.role,p.loadout),true)
	p.salvo_size = 0
	p.burn_until = 0
	p.burn_owner = 0
	p.beacon_loaded = false
	p.salvo = 0
	_clear_deployables(p)
	for timer in TIMERS:
		if timer not in ["recovery","armor_cd","mark_cd","barrier_cd","mine_cd","mirage_cd","smoke_cd","disc_cd","beacon_cd","sentry_cd","parry_cd","bull_cd","pulse_cd","evade_cd"] or not p.has(timer):
			p[timer] = 0
	p.merge({"slow":0,"freeze":0,"tracked":false,"scoped":false,"guard_held":false,"blocking":false,"link":0.,"cut":0,"dash_hits":{},"slot":0,"ready_target":0,"charging":0,"spray":0,"receipts":[],"focus":{},"bullseye":{},"ammo":full_ammo(p.role,p.loadout),"magazines":{},"shot_ticks":0,"bursts":[],
		"casting":"","target":0,"windup":0,"warning":"",
		"buffer":false,"attacker":0,"cause":0,"commands":{},"obscured":[],"smoked":[]},true)
	if p.body:
		p.body.frozen = false
		p.body.motion_rate = 1.
		p.body.armored = false
		p.body.healing_blocked = p.recovery > 0 or p.armor > 0

func reset():
	loose_hammers.clear()
	clouds.clear()
	beacons.clear()
	sentries.clear()
	barriers.clear()
	orbs.clear()
	live.clear()
	for p in players.values():
		Mirage.discard(p)
		for key in ["mark_cd","barrier_cd","marked","beacon_cd","sentry_cd","mine_cd","mirage_cd","smoke_cd","disc_cd","parry_cd","bull_cd","pulse_cd","evade_cd"]: p[key] = 0
		p.dome_hp = float(Autocannon.HP)
		p.armor_cd = 0
		p.missile = 0
		p.recovery = 0
		p.recharge = 0
		p.charges = 3
		p.coins = DISC_CAPACITY

func public_state(p: Dictionary) -> Dictionary:
	var state := {"armor":p.armor/60.0,"recovery":p.recovery/60.0,"freeze":p.freeze,"slow":float(p.slow)/STALL_FULL,"tracked":p.tracked,
		"shield":p.shield/60.0,
		"casting":p.casting,"windup":p.windup/60.0,"target":p.target,
		"pulse_seq":p.pulse_seq,"pulse_origin":p.body.pulse_origin if p.body else Vector3.ZERO,"redirect_seq":p.redirect_seq}
	if p.body and not p.body.hammer:
		state.mobility = Assets.mobility(p.role,p.loadout)
		state.prop = "grapple" if p.body.tool_equipped else Assets.weapon_key(weapon_kit(p).name)
		if state.prop in p.loadout: state.skin = p.loadout[state.prop]
		elif state.prop == "revolver": state.skin = Assets.REVOLVERS[0]
	if p.role == "Rogue" and p.slot == 0 and p.body and not p.body.hammer and not p.body.tool_equipped:
		state.blade = blade_state(p)
	if p.role == "Operator" and p.slot and p.charging:
		state.spin = float(p.charging)/SPIN_MAX
	# Repeat recent events over a few unreliable snapshots. Never transmit idle traces.
	if p.shot_ticks: state.shot = p.shot
	if p.body and p.body.web_lines: state.web = p.body.web_lines
	if p.mirage: state.clone = p.mirage.public_state()
	if p.alive and p.burn_until > combat_tick:
		state.burning = (p.burn_until-combat_tick)/60.
	if p.bursts:
		state.bursts = []
		for entry in p.bursts: state.bursts.append(entry.event)
	return state

func _burst(p: Dictionary, at: Vector3, kind: String, trail := PackedVector3Array()):
	p.burst_seq += 1
	if p.bursts.size() >= MAX_BURSTS: p.bursts.pop_front()
	var event := [p.burst_seq,at,kind]
	if not trail.is_empty(): event.append(trail)
	p.bursts.append({"expires":combat_tick+BURST_TICKS,"event":event})

func blade_state(p: Dictionary) -> Dictionary:
	return {"scissors":p.get("scissors",false) and p.swing > 0,"draw":minf(1.,p.charging/float(BLADE_TICKS)),"follow":smoothstep(0.,20.,p.follow),"link":p.link,"guard":p.blocking,"cut":p.cut,"swing":p.swing/16.,"parry":p.parry/10.,"dash":p.dash/15.}

func charge_ticks(weapon: String) -> int:
	match weapon:
		"Revolver": return FAN_LOAD_TICKS*(KITS.Rogue[1].capacity-1)
		"Minigun": return SPIN_MAX
		"Katana","Twin Fangs": return BLADE_TICKS
		"Sniper": return SCOPE_TICKS
		"Rocket launcher": return SALVO_LOAD_TICKS * (SALVO_LIMIT-1)
	return CHARGE_TICKS

func salvo_size(p: Dictionary) -> int:
	return mini(p.ammo[0],1 + floori(float(p.charging)/SALVO_LOAD_TICKS))

func fan_size(p: Dictionary) -> int:
	return mini(p.ammo[1],1+floori(float(p.charging)/FAN_LOAD_TICKS))

func _frontier(p: Dictionary) -> bool:
	return p.role == "Rogue" and p.slot == 1 and p.loadout.get("revolver") == "Frontier"

# Test current positions both while sighting and on release. A lock never
# bypasses normal hitscan, which still resolves cover, guards and damage.
func _bullseye(p: Dictionary, aim: Vector3) -> Dictionary:
	if p.blind: return {}
	var eye: Vector3 = p.start+p.body.eye_offset
	var best := cos(deg_to_rad(BULLSEYE_CONE))
	var lock := {}
	for coin in orbs:
		if coin.kind != "Disc" or coin.owner != p.id or coin.history.is_empty(): continue
		var point: Vector3 = coin.history[0]
		var score := aim.dot(eye.direction_to(point))
		if score <= best or eye.distance_to(point) > KITS.Rogue[1].reach: continue
		if p.body.ray(eye,point) or _smoke(p,eye,point) or _trace(p,eye,point): continue
		best = score
		lock = {"point":point,"coin":true,"key":coin.token}
	if lock: return lock
	for q in live:
		if q.team == p.team or q.body.hp <= 0 or q.id in p.obscured: continue
		var point: Vector3 = q.start
		var score := aim.dot(eye.direction_to(point))
		if score <= best or eye.distance_to(point) > KITS.Rogue[1].reach: continue
		if p.body.ray(eye,point) or _smoke(p,eye,point): continue
		if _trace(p,eye,point).get("player",{}).get("id") != q.id: continue
		best = score
		lock = {"point":point,"coin":false,"key":q.id,"life":q.get("spawn_id",0)}
	return lock

# Lock identity includes the target's life. Never acquire a replacement in a volley.
func _track_point(p: Dictionary, lock: Dictionary) -> Vector3:
	if lock.coin:
		for coin in orbs:
			if coin.kind == "Disc" and coin.owner == p.id and coin.token == lock.key and not coin.history.is_empty():
				return coin.history[0]
	else:
		var q := _combatant(lock.key)
		if q and q.body and q.body.hp > 0 and q.team != p.team and q.get("spawn_id",0) == lock.life:
			return q.start
	return Vector3.INF

func _scan(p: Dictionary) -> bool:
	if p.blind or not settings.abilities:
		_clear_focus(p)
		return true
	p.scan -= 1
	var candidate := _bullseye(p,p.look)
	if not candidate or p.bullseye.get("key") != candidate.key or p.bullseye.get("coin") != candidate.coin:
		p.lock_age = 0
	p.bullseye = candidate
	if candidate:
		p.lock_age += 1
		if p.lock_age == BULLSEYE_TICKS and p.locked.size() < mini(3,p.ammo[1]):
			var exists := false
			for lock in p.locked:
				if lock.key == candidate.key and lock.coin == candidate.coin: exists = true
			if not exists: p.locked.append(candidate)
	for lock in p.locked.duplicate():
		var at := _track_point(p,lock)
		var eye: Vector3 = p.start+p.body.eye_offset
		if not at.is_finite() or covered(p,eye,at) or _smoke(p,eye,at):
			p.locked.erase(lock)
		else:
			lock.point = at
			if not lock.coin: _combatant(lock.key).warning = "Bullseye"
	if p.scan > 0 and p.locked.size() < mini(3,p.ammo[1]): return true
	if not p.locked:
		_clear_focus(p)
		return true
	p.scan = 0
	p.auto_rounds = p.ammo[1]
	p.salvo = p.auto_rounds
	p.bull_cd = BULLSEYE_CD
	return false

func _tracking_aim(p: Dictionary, eye: Vector3) -> Vector3:
	var lock: Dictionary = p.locked[p.auto_index%p.locked.size()]
	p.auto_index += 1
	var at := _track_point(p,lock)
	if p.blind or not at.is_finite() or covered(p,eye,at) or _smoke(p,eye,at): return Vector3.ZERO
	return eye.direction_to(at)

func private_state(p: Dictionary) -> Dictionary:
	var kit := weapon_kit(p)
	var damage := []
	for receipt in p.receipts: damage.append(receipt.event)
	var health := {}
	if p.alive and p.body:
		for id in p.focus:
			var q = _combatant(id)
			if not q or not q.body or not q.alive or q.team == p.team or q.body.hp <= 0: continue
			if id in p.obscured or p.focus[id].spawn != q.get("spawn_id",0): continue
			if p.body.ray(p.body.position+p.body.eye_offset,q.body.position): continue
			var left: int = p.focus[id].until-combat_tick
			if left > 0: health[id] = Vector2(ceili(q.body.hp),smoothstep(0.,HEALTH_FADE,left))
	var weapon: String = "Power hammer" if p.body and p.body.hammer else kit.name
	var prop := "grapple" if p.body and p.body.tool_equipped else Assets.weapon_key(weapon)
	var ammo: int = p.ammo[p.slot]
	var capacity: int = kit.capacity
	var sentry := _owned(p,"Sentry")
	var beacon := _owned(p,"Beacon")
	var disc := _owned(p,"Disc")
	var primary: int = p.missile if p.role == "Operator" else (p.beacon_cd if p.role == "Hacker" else p.redirect)
	if p.role == "Operator" and p.loadout.get("launcher") == "Demolisher": primary = p.mine_cd
	var secondary: int = p.sentry_cd if p.role == "Operator" else (p.disc_cd if p.role == "Rogue" else p.smoke_cd)
	if has_mirage(p): secondary = p.mirage_cd
	var cannon : bool = p.role == "Operator" and p.loadout.get("minigun") == "Autocannon"
	var barrier_count := 0
	var barrier_hp := floori(p.dome_hp)
	if cannon:
		secondary = p.barrier_cd
		var nearest := INF
		for dome in barriers:
			if dome.owner != p.id or dome.team != p.team: continue
			barrier_count += 1
			var distance: float = p.body.position.distance_squared_to(dome.position) if p.body else 0.
			if distance < nearest:
				nearest = distance
				barrier_hp = dome.hp
	if p.role == "Hacker" and p.loadout.get("sniper") == "Marksman rifle": primary = p.mark_cd
	var frontier := _frontier(p)
	if p.role == "Rogue": secondary = p.bull_cd if p.loadout.get("revolver") == "Frontier" else p.evade_cd
	var duration := charge_ticks(kit.name)
	return {"sentry":not sentry.is_empty(),"pickup":_can_pickup(p,sentry),"sentry_ammo":sentry.get("ammo",-1),"beacon_loaded":p.beacon_loaded,"placed":not beacon.is_empty(),
		"coins":p.coins,"skin":p.loadout.get(prop,Assets.REVOLVERS[0] if prop=="revolver" else ""),
		"clone":p.mirage.hud() if p.mirage else {},"switch_seq":p.switch_seq,"switch_view":p.switch_view,
		"lock_progress":float(p.lock_ticks)/Marksman.LOCK,"tag_time":Marksman.remaining(players,p),
		"cannon":cannon,"barrier_hp":barrier_hp,"barrier_count":barrier_count,
		"mine_loaded":p.mine_loaded,"snared":p.snared/60.,"web_flying":not _owned(p,"Web").is_empty(),
		"disc_active":disc.get("age",0) >= DISC_ARM_TICKS,"reflect":p.reflect,"parry_cd":p.parry_cd/60.,
		"blade":blade_state(p) if weapon in ["Katana","Twin Fangs"] else {},"health":health,"ready_target":p.ready_target,"damage":damage,"charge":minf(1.,float(p.charging)/duration),"weapon":weapon,"slot":p.slot,"ammo":ammo,"capacity":capacity,
		"airshot_hit":p.airshot_until > combat_tick,
		"melee_cd":p.melee_cd/60.0,"salvo":salvo_size(p) if weapon == "Rocket launcher" and p.charging else 0,
		"bullseye":p.bullseye,"focusing":frontier and p.scan > 0,
		"locks":p.locked,"imprint":p.imprint,"pulse_cd":p.pulse_cd/60.,"dwell":p.lock_age/float(BULLSEYE_TICKS),
		"fan":fan_size(p) if weapon == "Revolver" and p.charging and frontier else 0,
		"refund_seq":p.refund_seq,"refund_fan":p.refund_fan,
		"fanning":weapon == "Revolver" and (p.salvo > 0 or (p.shot_ticks > SHOT_VISIBLE_TICKS-FAN_INTERVAL and p.shot[Shot.KIND] == "Revolver" and p.shot[Shot.CHARGED])),
		"reload_duration":kit.reload/60.0,"reload":p.reload/60.0,"cooldown":p.cooldown/60.0,"cd1":primary/60.0,"cd2":secondary/60.0,
		"charges":p.charges,"recharge":p.recharge/60.0,
		"blind":p.smoke_blind/60.0,"flash":p.flash/60.0,"warning":p.warning,"obscured":p.obscured.duplicate(),"smoked":p.smoked.duplicate(),
		"hit":p.hit,"hit_multiplier":p.hit_multiplier,"hit_seq":p.hit_seq,"amount":p.amount,"incoming":p.incoming,
		"incoming_seq":p.incoming_seq,"received":p.received,"loss":p.loss,
		"headshot_seq":p.headshot_seq,"contact":p.get("last_damage_kind","") == "Contact",
		"beacon_recharge":p.beacon_cd/60.}

func _can_pickup(p: Dictionary, gun: Dictionary) -> bool:
	return not gun.is_empty() and p.alive and p.body != null \
		and p.body.position.distance_to(gun.position) <= 3. and not p.body.ray(p.body.position,gun.position)

func equip_hammer(p: Dictionary):
	_reset_equipment(p)
	_clear_deployables(p)

	p.beacon_loaded = false
	p.cooldown = 0
	p.body.hammer = true
	p.body.tethered = false
	p.body.hook_flying = false
	p.body.tool_equipped = false
	p.body.remote_index = -1
	p.body.deployed = false
	p.body.velocity = p.body.velocity.limit_length(Pilot.SPRINT_SPEED)

func _throw_hammer(p: Dictionary):
	loose_hammers[1-p.team] = {
		"owner":p.id,"position":p.start+p.body.eye_offset,
		"velocity":p.commands.throw_hammer*THROW_SPEED,"landed":false,
		"falling":false,"ticks":360,
	}
	p.body.hammer = false
	p.cooldown = 12

func _advance_hammers():
	for team in loose_hammers.keys():
		var hammer: Dictionary = loose_hammers[team]
		hammer.ticks -= 1
		if hammer.ticks <= 0:
			loose_hammers.erase(team)
			continue
		if hammer.landed: continue
		var p: Dictionary = players.get(hammer.owner,{})
		if not p or not p.body:
			loose_hammers.erase(team)
			continue
		var start: Vector3 = hammer.position
		hammer.previous = start
		hammer.velocity.y -= p.body.gravity*Pilot.DT
		var end: Vector3 = start + hammer.velocity*Pilot.DT
		var wall: Dictionary = p.body.ray(start,end)
		if wall: end = wall.position
		# A direct hit spends the throw. Drop vertically until we find a floor.
		if not hammer.falling:
			var hit := _trace(p,start,end,.65,false)
			if hit:
				var q: Dictionary = hit.player
				_damage(p,q,ceilf(q.body.hp/q.body.damage_taken(1.)),false,false,false,"Hammer throw")
				_burst(p,hit.point,"hammer-impact")
				hammer.position = hit.point
				hammer.velocity = Vector3.DOWN*6.
				hammer.falling = true
				continue
		hammer.position = end
		if wall:
			hammer.position += wall.normal*.1
			hammer.velocity = Vector3.DOWN*6.
			hammer.falling = true
			if wall.normal.y > .65:
				hammer.landed = true
				hammer.ticks = RETURN_TICKS
				_burst(p,hammer.position,"hammer-impact")

func _hammer_actions(p: Dictionary):
	if p.body.hp <= 0 or p.freeze: return
	# Preserve horizontal momentum and leave the rest of the arc to Pilot.step.
	if p.commands.has("super_jump") and p.body.ground:
		p.body.velocity.y = LEAP_SPEED
		p.body.ground = false
		p.body.jump_buffer = 0.
	if p.cooldown: return
	if p.commands.has("throw_hammer"):
		_throw_hammer(p)
		return
	if not p.commands.has("fire"): return
	p.cooldown = HAMMER_DELAY
	var aim: Vector3 = p.commands.fire
	var at: Vector3 = p.start + aim * HAMMER_REACH
	var wall: Dictionary = p.body.ray(p.start,at)
	if wall: at = wall.position + wall.normal * .05
	var direct := {}
	var nearest := HAMMER_REACH
	for q in live:
		if q == p or q.body.hp <= 0 or (q.team == p.team and not settings.friendly): continue
		var offset: Vector3 = q.start - p.start
		if offset.length() > nearest or offset.normalized().dot(aim) < .7: continue
		if p.body.ray(p.start,q.start): continue
		nearest = offset.length()
		direct = q
	if direct: at = direct.start
	_burst(p,at,"Hammer")
	var radius: float = BLAST_RADIUS.Hammer
	for q in live:
		if q == p or q.body.hp <= 0 or (q.team == p.team and not settings.friendly): continue
		var target: Vector3 = q.start
		var distance := at.distance_to(target)
		if distance >= radius or p.body.ray(at,target): continue
		var damage := 40. * (1. - distance / radius)
		if q == direct:
			damage = ceilf(q.body.hp / q.body.damage_taken(1.))
		_damage(p,q,damage,false,false,false,"Power hammer")

func queue(p: Dictionary, command: String, data := {}) -> String:
	if p.body and p.body.hammer:
		if command not in ["fire","super_jump","throw_hammer"]: return "Hammer equipped"
		p.commands[command] = p.look
		return ""
	if p.body and p.body.controlling_rocket(): return "Controlling rocket"
	if command == "melee":
		# Reliable presses can precede the matching slot flag in the movement stream.
		# Timers decrement before the next step, including the initial buffer tick.
		if p.melee_cd <= 1 and not p.melee_buffer:
			p.melee_buffer = 12 + 1
			p.melee_look = p.look
		return ""
	if command in ["slot_1","slot_2","swap"]:
		p.beacon_loaded = false
		p.melee_buffer = 0
		var current: int = p.commands.get("slot",p.slot)
		p.commands.slot = 1-current if command == "swap" else int(command == "slot_2")
		if p.commands.slot and p.role == "Operator" and p.sentry_cd and p.loadout.get("minigun") != "Autocannon":
			p.commands.erase("slot")
			return "Minigun rebuilding"
		var gun := _owned(p,"Sentry")
		if p.commands.slot and gun:
			if not _can_pickup(p,gun):
				p.commands.erase("slot")
				return "Sentry deployed"
			sentries.erase(gun)
			p.ammo[1] = gun.ammo
			_burst(p,gun.position,"Pickup")

		return ""
	if command == "body_switch":
		if not p.mirage or p.mirage.wait > 1 or p.slot != 1 or p.body.tool_equipped: return ""
		p.commands.body_switch = true
		return ""
	if command == "ability":
		var primary: bool = p.commands.get("slot",p.slot) == 0
		command = "ability1" if primary and not p.armor else "ability2"
	if command in ["scope","unscope"]:
		p.commands.scope = command == "scope"
		return ""
	if command in ["guard","unguard"]:
		p.commands.guard = command == "guard"
		return ""
	if command == "sidearm_alt":
		if settings.abilities and p.role == "Rogue" and p.slot and not p.body.tool_equipped:
			p.commands.sidearm_alt = p.look
		return ""
	if command == "ability2" and p.role == "Rogue":
		var x = data.get("x",0)
		var y = data.get("y",0)
		if not x is int or not y is int: return "Invalid direction"
		p.commands.evade = Vector2(clampi(x,-100,100),clampi(y,-100,100)).normalized()
	if command not in ["charge","release_charge","cancel_charge","fire","reload","practice","ability1","ability2"]:
		return "Unknown action"
	if command in ["ability1","ability2"] and not settings.abilities:
		return "Abilities off"
	# Reliable actions can arrive ahead of the movement stream.
	p.commands[command] = p.look
	return ""

func before():
	combat_tick += 1
	live.clear()
	for b in beacons.duplicate():
		var owner = players.get(b.owner)
		if not owner or owner.team != b.team or owner.role != "Hacker":
			beacons.erase(b)
		elif owner.body and (combat_tick-b.created)%180 == 0:
			_burst(owner,b.position,"Beacon")
	for cloud in clouds.duplicate():
		cloud.time -= 1
		if cloud.has("decoy"): _move_decoy(cloud)
		if cloud.time <= 0:
			clouds.erase(cloud)
	for p in players.values():
		for id in p.focus.keys():
			if p.focus[id].until <= combat_tick or not _combatant(id): p.focus.erase(id)
		while p.receipts and p.receipts.front().expires <= combat_tick:
			p.receipts.pop_front()
		while p.bursts and p.bursts.front().expires <= combat_tick:
			p.bursts.pop_front()
		if p.missile > 0: p.missile -= 1
		if p.recharge > 0: p.recharge -= 1
		if p.shot_ticks > 0: p.shot_ticks -= 1
		if p.charges < 3 and not p.recharge:
			p.charges += 1
			if p.charges < 3:
				p.recharge = 180
		if p.body and p.armor and (p.armor == 1 or p.body.hp <= 1):
			_vent(p)
			p.cooldown = 0
		for key in TIMERS:
			if p[key] > 0: p[key] -= 1
		if p.imprint:
			p.imprint.time -= 1
			if p.imprint.time <= 0: p.imprint = {}
		Autocannon.repair(self,p)
		p.blind = maxi(p.smoke_blind,p.flash)
		if p.coins < DISC_CAPACITY and not p.disc_cd:
			p.coins += 1
			if p.coins < DISC_CAPACITY: p.disc_cd = DISC_DELAY
		if p.body and p.alive:
			live.append(p)
			p.start = p.body.position
			p.body.equip_mobility(Assets.mobility(p.role,p.loadout),p.slot == 0)
			var right: Vector3 = p.look.cross(Vector3.UP)
			if right.length_squared() > .000001: p.body.wing_right = right.normalized()
			p.warning = ""
			p.tracked = false
	# Resolve changes of control before acquiring targets, regardless of seat order.
	# Only the player bodies can trigger abilities, score or capture objectives.
	var count := live.size()
	for i in count:
		var p: Dictionary = live[i]
		if p.mirage or has_mirage(p):
			_update_mirage(p)
			if p.mirage: live.append(p.mirage.actor)
	for i in count:
		var p: Dictionary = live[i]
		p.ready_target = 0
		if settings.abilities and not p.body.hammer: _abilities(p)
		if p.role == "Hacker" and p.loadout.get("sniper") == "Marksman rifle": Marksman.track(self,p)
	_update_exposure()
	for p in live:
		if p.casting == "Lock":
			_cast(p)
	for p in live:
		_visibility(p)
		p.body.frozen = false
		p.body.motion_rate = 1.
		p.body.armored = p.armor > 0
		p.body.healing_blocked = p.recovery > 0 or p.armor > 0
		p.snared = p.body.web_lines[0].ticks if p.body.web_lines else 0
		# Resolve shared reflect and held guard before any projectile advances.
		if p.role != "Rogue" or p.slot != 0 or p.commands.get("slot",0) != 0 or p.body.tool_equipped or p.body.hammer:
			p.guard_held = false
			p.reflect = 0
		elif p.commands.has("guard"):
			if p.commands.guard and not p.guard_held and not p.parry_cd and not p.swing and not p.dash:
				p.reflect = PARRY_WINDOW
				p.parry_cd = PARRY_WINDOW + PARRY_DELAY
			p.guard_held = p.commands.guard
			if not p.guard_held: p.reflect = 0
		p.blocking = p.guard_held and not p.dash and not p.swing
		if p.guard_held: p.charging = 0
		if p.blocking or p.body.tool_equipped or p.commands.get("slot",p.slot) != p.slot:
			p.follow = 0
			p.cut_buffer = 0
	_advance_hammers()
	_projectiles()
	_update_sentries()
	for p in live:
		if p.has("image_of"): continue
		if p.body.hammer: _hammer_actions(p)
		else: _equipment(p)
		var focusing: bool = _frontier(p) and p.scan > 0
		p.body.scoped = (p.scoped or focusing) and not p.reload
		if settings.abilities and not p.body.hammer and not p.casting and not p.body.tool_equipped:
			if _missile_ready(p):
				p.ready_target = _target(p,"Lock",p.look)
		p.commands.clear()
	# Supply only hostile cores to the authoritative rocket sweep.
	for p in live:
		p.body.rocket_beacons.clear()
		if p.body.rockets:
			for b in _cores():
				if b.team != p.team: p.body.rocket_beacons.append(b)
	for q in live:
		if q.burn_owner: q.body.healing_blocked = true

func after():
	for p in live:
		if p.mirage and p.body.hp > 0: p.mirage.move(self)
	for p in live:
		# A successful boost extinguishes fire before damage due on this tick.
		if p.burn_owner: _burn(p)
		if p.body.tool_cue: _burst(p,p.start,p.body.tool_cue)
		if p.body.boosted:
			p.pulse_seq += 1
			if settings.protection:
				p.shield = 21
	for p in live:
		if p.has("image_of"): continue
		if p.edge_ticks > 0 and p.body.hp > 0: _fang_hits(p)
		if p.dash and not p.freeze and p.body.hp > 0: _dash_hits(p)
		if p.melee_buffer and p.body.tool_equipped and p.body.hp > 0:
			_melee(p)
		if p.body.boosted:
			_pulse(p)
		for blast in p.body.tool_blasts:
			_tool_blast(p,blast)
	if settings.contact and not live.is_empty() and live[0].body.team_mode:
		for i in live.size():
			for j in range(i+1,live.size()):
				_contact(live[i],live[j])
	# Shots resolve against the last visible position before coins advance.
	for disc in orbs:
		if disc.kind != "Disc" or disc.has("rest_normal"): continue
		var body: Pilot = players[disc.owner].body
		if body.hp > 0 and body.step_event.is_empty(): _move_disc(disc,body)
	for p in live:
		if p.has("image_of"): continue
		if p.mirage:
			var copy: Pilot = p.mirage.actor.body
			if p.body.hp <= 0 or p.body.tool_equipped or copy.hp <= 0 or copy.step_event or copy.boundary_expired():
				Mirage.discard(p)
		if p.body.hp <= 0:
			var source = players.get(p.attacker)
			p.received = "ELIMINATION"
			p.incoming_seq += 1
			if source and source.team != p.team:
				source.kills += 1
				kill_scored.emit(source.team)
				source.hit_seq += 1
				source.hit = "ELIMINATION"

func _melee(p: Dictionary):
	p.melee_buffer = 0
	p.melee_cd = MELEE_TICKS
	# Use pre-step positions like fire so a boost through the target still connects.
	var nearest := MELEE_REACH
	var target := {}
	for q in live:
		if q.id == p.id or q.body.hp <= 0 or (q.team == p.team and not settings.friendly):
			continue
		var offset: Vector3 = q.start - p.start
		var distance := offset.length()
		if distance > nearest or offset.normalized().dot(p.melee_look) < cos(PI/4):
			continue
		if not p.body.ray(p.start,q.start):
			nearest = distance
			target = q
	if target:
		_burst(p,target.start,"Strike")
		var scale := _guard(target,p.start.direction_to(target.start))
		_damage(p,target,target.body.hp*scale,false,target.shield > 0 or not scale,false,"Melee")

func _equipment(p: Dictionary):
	var kit := weapon_kit(p)
	if p.body.tool_equipped or p.armor or p.commands.get("slot",p.slot) != p.slot or "reload" in p.commands:
		p.salvo = 0
		_clear_focus(p)
		p.edge_ticks = 0
	if p.body.tool_equipped:
		p.scoped = false
		p.charging = 0
		p.reload = 0
	elif p.reload == 1:
		p.ammo[p.slot] = kit.capacity
	if "practice" in p.commands:
		_damage(p,p,99,false,false,false,"Practice hit")
	if p.commands.get("slot",p.slot) != p.slot:
		p.slot = p.commands.slot
		p.scoped = false
		p.charging = 0
		p.reload = 0
		p.cooldown = maxi(12,p.cooldown)
		return
	if kit.name == "Mirage" and not p.cooldown and not "fire" in p.commands:
		p.spray = maxi(0,p.spray-1)
	if kit.name == "Minigun":
		var reload_requested: bool = ("reload" in p.commands and p.ammo[1] < kit.capacity) or (not p.ammo[1] and "fire" in p.commands)
		if p.body.tool_equipped or p.reload or reload_requested:
			p.charging = 0
			if not p.body.tool_equipped and not p.reload: p.reload = kit.reload
			return
		if "fire" not in p.commands and "spin" not in p.commands:
			p.charging = maxi(0,p.charging-3)
			return
		p.charging = mini(SPIN_MAX,p.charging+1)
		if "fire" in p.commands and p.charging >= SPIN_START and not p.cooldown:
			p.ammo[1] -= 1
			p.cooldown = kit.delay+ceili((SPIN_MAX-p.charging)/10.)
			_hitscan(p,p.start+p.body.eye_offset,p.commands.fire,kit,false)
			if not p.ammo[1]:
				p.reload = kit.reload
				p.charging = 0
		return
	if p.body.tool_equipped and "fire" not in p.commands and "reload" not in p.commands:
		return
	if p.scan and _scan(p): return
	var draw := 0.
	var charged := false
	var rounds := 1
	if p.salvo:
		if p.cooldown: return
		p.commands.fire = p.look if kit.name == "Revolver" else p.salvo_aim
		rounds = p.salvo
	elif kit.name == "Sniper":
		p.scoped = p.commands.get("scope",p.scoped)
		if not p.scoped or p.reload or "reload" in p.commands:
			p.charging = 0
		else:
			p.charging = mini(SCOPE_TICKS,p.charging+1)
			charged = p.charging == SCOPE_TICKS
	elif "cancel_charge" in p.commands or "reload" in p.commands or "fire" in p.commands:
		p.charging = 0
		if kit.name == "Shotgun": p.commands.erase("fire")
	elif kit.name in ["Shotgun","Revolver","Katana","Twin Fangs","Rocket launcher"] and not p.body.tool_equipped and not p.blocking:
		if "charge" in p.commands and p.ammo[p.slot] and not kit.has("pistol"):
			p.reload = 0
			p.charging = maxi(1,p.charging)
		elif p.charging and (kit.name == "Katana" or "release_charge" not in p.commands):
			p.charging = mini(charge_ticks(kit.name),p.charging+1)
		if "release_charge" in p.commands and p.charging:
			draw = 0. if p.charging == 1 else float(p.charging)/charge_ticks(kit.name)
			charged = p.charging == charge_ticks(kit.name)
			if kit.name == "Rocket launcher": rounds = salvo_size(p)
			p.commands.fire = p.commands.release_charge
			if _frontier(p): rounds = fan_size(p)
			p.charging = 0
	if kit.name in ["Katana","Twin Fangs"]:
		if kit.name == "Twin Fangs" and p.dash: return
		if p.guard_held or p.body.tool_equipped or "cancel_charge" in p.commands:
			p.cut_buffer = 0
		elif "fire" in p.commands and p.cooldown > 0 and p.cooldown <= 6:
			p.cut_buffer = p.cooldown+1
			p.buffer_heavy = charged
		elif not p.cooldown and ("fire" in p.commands or p.cut_buffer):
			if p.cut_buffer: charged = p.buffer_heavy
			p.cut_buffer = 0
			_slash(p,p.commands.get("fire",p.look),charged,kit)
		return
	if p.reload > 0:
		if "fire" not in p.commands or not p.ammo[p.slot]:
			return
		p.reload = 0
	if not p.ammo[p.slot] or ("reload" in p.commands and p.ammo[p.slot] < kit.capacity):
		p.reload = kit.reload
	elif "fire" in p.commands and p.cooldown == 0:
		p.ammo[p.slot] -= 1
		if not p.ammo[p.slot]:
			p.reload = kit.reload
		p.charging = 0
		p.cooldown = kit.delay
		var eye: Vector3 = p.start + p.body.eye_offset
		if kit.name == "Autocannon":
			Autocannon.fire(self,p,eye,p.commands.fire)
			return
		if kit.name == "Demolisher":
			Demolisher.fire(self,p,eye,p.commands.fire)
			return
		if kit.name == "Rocket launcher":
			if not p.salvo: p.salvo_size = rounds
			p.salvo = rounds-1
			if p.salvo:
				p.salvo_aim = p.commands.fire
				p.cooldown = SALVO_INTERVAL
			var muzzle := _rocket_spawn(p,eye,p.commands.fire)
			if Pilot.Utility.launch(p.body,muzzle,p.commands.fire,p.salvo_size):
				if p.has("range_stats"): p.range_stats.shots += 1
				_burst(p,muzzle,"Launch")
			return
		if kit.name == "Revolver":
			# On the final round, rounds is one but the previous salvo is still active.
			var multiple: bool = p.salvo > 0 or rounds > 1
			var aim: Vector3 = p.commands.fire
			var automatic: bool = p.auto_rounds > 0
			if automatic:
				aim = _tracking_aim(p,eye)
			elif multiple:
				aim = _spread_aim(p,aim,1.)
			p.salvo = rounds-1
			if p.salvo: p.cooldown = FAN_INTERVAL
			if not aim.is_zero_approx():
				_hitscan(p,eye,aim,kit,multiple or automatic,false,(45 if p.auto_index == 1 else 12) if automatic else 0)
			if automatic and not p.salvo: _clear_focus(p)
		elif kit.name == "Mirage":
			var spread := lerpf(.12,2.1,minf(1.,p.spray/9.))
			p.spray = mini(9,p.spray+1)
			_hitscan(p,eye,_spread_aim(p,p.commands.fire,spread),kit,false)
		elif kit.name == "Shotgun":
			_shotgun(p,eye,p.commands.fire,draw)
		elif p.beacon_loaded:
			_beacon_round(p,eye,p.commands.fire)
		else:
			_hitscan(p,eye,p.commands.fire,kit,charged)

func _guard(q: Dictionary, direction: Vector3, reflected := false) -> float:
	if not q.blocking or q.look.dot(-direction) < (.17 if q.reflect else .5): return 1.
	if not q.reflect or reflected: return .5
	if not q.parry: _blade_arc(q,q.look,"Parry",1.25)
	q.parry = 10
	return 0.

func _shot(p: Dictionary, eye: Vector3, end: Vector3, kind: String, impact: bool, charged: bool):
	p.shot_seq += 1
	p.shot_ticks = SHOT_VISIBLE_TICKS
	p.shot = [p.shot_seq,eye,end,kind,impact,charged]

# Each round samples a fresh direction within a fixed cone, independent of movement.
func _spread_aim(p: Dictionary, aim: Vector3, degrees: float) -> Vector3:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([p.slot_id,p.shot_seq,combat_tick])
	var axis := aim.cross(Vector3.RIGHT if absf(aim.y) > .99 else Vector3.UP).normalized()
	var angle := deg_to_rad(degrees)*sqrt(rng.randf())
	return aim.rotated(axis,angle).rotated(aim,rng.randf()*TAU)

func _hitscan(p: Dictionary, eye: Vector3, aim: Vector3, kit: Dictionary, charged: bool, reflected := false, auto_damage := 0):
	if kit.name == "Minigun" and not reflected: aim = _spread_aim(p,aim,1.8)
	var end: Vector3 = eye + aim * kit.reach
	var wall: Dictionary = p.body.ray(eye,end)
	if wall: end = wall.position
	var hit := _trace(p,eye,end)
	var disc := {}
	var bounce := Vector3.INF
	if kit.name == "Revolver" and not kit.has("pistol") and not reflected:
		# Clip the ray at the first solid hit. Prefer the most recent position
		# across all coins, then the closest coin on that ray.
		var limit: Vector3 = hit.get("point",end)
		var newest := 7
		for coin in orbs:
			if coin.kind != "Disc" or coin.owner != p.id: continue
			for age in mini(newest+1,coin.history.size()):
				var point: Vector3 = coin.history[age]
				var nearest := Geometry3D.get_closest_point_to_segment(point,eye,limit)
				if point.distance_to(nearest) > DISC_RADIUS or p.body.ray(eye,point): continue
				if age < newest or eye.distance_squared_to(point) < eye.distance_squared_to(bounce):
					disc = coin
					bounce = point
					newest = age
				break
	var ricochet := bounce.is_finite()
	_shot(p,eye,bounce if ricochet else hit.get("point",end),kit.name,ricochet or not hit.is_empty() or not wall.is_empty(),charged)
	if p.has("range_stats"): p.range_stats.shots += 1
	var amount: float = kit.power
	if charged: amount = FAN_DAMAGE if kit.name == "Revolver" else 100.
	if auto_damage: amount = auto_damage
	if ricochet:
		# Return only the fired round, even when the coin finds no target.
		p.ammo[1] = mini(p.ammo[1]+1,kit.capacity)
		p.reload = 0
		p.refund_seq += 1
		# A snapshot may arrive after the last hammer stroke has finished.
		p.refund_fan = charged
		hit = _ricochet(p,disc,bounce)
		if not hit: return
		aim = bounce.direction_to(hit.point)
	if hit.has("beacon"):
		_damage_beacon(p,hit.beacon,amount)
	elif hit:
		var q: Dictionary = hit.player
		var scale := _guard(q,aim,reflected)
		if not scale:
			_damage(p,q,0,false,true)
			_hitscan(q,q.start+q.body.eye_offset,q.look,kit,charged,true,auto_damage)
			return
		if p.has("range_stats"): p.range_stats.hits += 1
		# Coins use the head for visibility. Only airtime earns a ricochet crit.
		var critical: bool = disc.age >= DISC_CRIT_TICKS if ricochet else Pilot.Utility.head_hit(hit.point,q.start,q.body)
		_damage(p,q,amount*scale,critical and (not auto_damage or ricochet),false,false,"Flashpoint" if kit.has("pistol") else kit.name,ricochet)

func _shotgun(p: Dictionary, eye: Vector3, aim: Vector3, draw: float):
	var side := aim.cross(Vector3.UP).normalized()
	if side.is_zero_approx(): side = Vector3.RIGHT
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([p.slot_id,p.shot_seq,combat_tick])
	var rotation := rng.randf_range(0,TAU)
	var spread := deg_to_rad(lerpf(6.,.32,draw))
	var speed := lerpf(82.,140.,draw)
	var reach := lerpf(KITS.Hacker[1].reach,KITS.Hacker[1].charged_reach,draw)
	_shot(p,eye,eye+aim,"Shotgun",false,draw >= 1.)
	if p.has("range_stats"): p.range_stats.shots += 1
	var volley := {"hit":false,"charged":draw >= 1.}
	# A central pellet, five close to aim and four covering a wider ring.
	for i in 10:
		var direction := aim
		if i:
			var inner := i <= 5
			var offset := rotation + TAU*(i-1)/(5. if inner else 4.)
			var cone := spread*(.29 if inner else 1.)
			direction = (aim+side.rotated(aim,offset)*tan(cone*rng.randf_range(.86,1.))).normalized()
		_launch(p,"Pellet",eye,direction*speed,ceili(reach*60./speed))
		orbs.back().merge({"remaining":reach,"volley":volley})

func _pellet(p: Dictionary, orb: Dictionary, hit: Dictionary, scale: float):
	var power: float = KITS.Hacker[1].power
	if hit.has("player"):
		var q: Dictionary = hit.player
		var head := Pilot.Utility.head_hit(hit.point,q.start,q.body)
		_damage(p,q,power*scale,head,false,false,"Shotgun")
		hit.player.last_volley_charged = orb.volley.get("charged",false)
		if p.has("range_stats") and not orb.volley.hit: p.range_stats.hits += 1
		orb.volley.hit = true
	elif hit.has("beacon"): _damage_beacon(p,hit.beacon,power)

func _owned(p: Dictionary, kind: String) -> Dictionary:
	if kind in ["Beacon","Sentry","Barrier"]:
		var objects := barriers if kind == "Barrier" else (sentries if kind == "Sentry" else beacons)
		for b in objects:
			if b.owner == p.id: return b
	else:
		for orb in orbs:
			if orb.owner == p.id and orb.kind == kind and not orb.has("rest_normal"): return orb
	return {}

func _cores() -> Array:
	var cores := beacons + sentries + barriers
	for orb in orbs:
		if orb.kind == "Disc" and orb.age >= DISC_ARM_TICKS and not orb.has("rest_normal"): cores.append(orb)
	return cores

func clear_coins(p: Dictionary):
	for i in range(orbs.size()-1,-1,-1):
		if orbs[i].kind == "Disc" and orbs[i].owner == p.id: orbs.remove_at(i)

func _clear_deployables(p: Dictionary):
	for i in range(orbs.size()-1,-1,-1):
		if orbs[i].kind == "Web" and orbs[i].owner == p.id: orbs.remove_at(i)
	Mirage.discard(p)
	p.lock_ticks = 0
	p.tag_id = 0
	p.tag_spawn = -1
	sentries.erase(_owned(p,"Sentry"))
	clear_coins(p)
	var beacon := _owned(p,"Beacon")
	if beacon: beacons.erase(beacon)

static func _disc_velocity(forward: Vector3) -> Vector3:
	var toss := forward * DISC_THROW_SPEED + Vector3.UP * 6.0
	return toss + forward * maxf(0.0, DISC_MIN_FORWARD - toss.dot(forward))

# Free flight over whole ticks, with gravity applied before each movement.
static func disc_travel(velocity: Vector3, ticks: int) -> Vector3:
	var time := ticks * Pilot.DT
	return velocity*time - Vector3.UP*(.5*DISC_GRAVITY*time*(time+Pilot.DT))

static func _disc_offset(body: Pilot, eye: Vector3) -> Vector3:
	var offset := Vector3.DOWN*.32
	return Vector3.ZERO if body.ray(eye,eye+offset) else offset

func _toss_disc(p: Dictionary):
	var forward: Vector3 = p.commands.get("sidearm_alt",p.look)
	var right := forward.cross(Vector3.UP).normalized()
	if right.is_zero_approx(): right = p.body.wing_right
	var eye: Vector3 = p.start+p.body.eye_offset
	var offset := _disc_offset(p.body,eye)
	var motion: Vector3 = p.body.velocity
	_launch(p,"Disc",eye+offset,motion+_disc_velocity(forward),DISC_LIFE)
	var disc: Dictionary = orbs.back()
	disc.token = p.burst_seq
	disc.throw_motion = motion
	disc.hp = DISC_HP
	disc.history = []
	disc.age = 0
	disc.kick = 0
	disc.yaw = atan2(-right.z,right.x)
	p.coins -= 1
	_burst(p,disc.position,"coin-flick")
	if not p.disc_cd: p.disc_cd = DISC_DELAY

func _flash_pulse(p: Dictionary):
	if p.pulse_cd: return
	p.pulse_cd = 150
	var at: Vector3 = p.start+p.body.eye_offset
	_burst(p,at+p.look,"Flash")
	for q in live:
		if q.team == p.team or q.body.hp <= 0 or q.flash_immunity: continue
		var eye: Vector3 = q.start+q.body.eye_offset
		var range_m := eye.distance_to(at)
		var facing: float = q.look.dot(eye.direction_to(at))
		if range_m > 15. or facing < .5 or p.look.dot(at.direction_to(eye)) < .707: continue
		if covered(p,at,eye) or _smoke(p,at,eye): continue
		q.flash = roundi(FLASH_TICKS*facing*(1.-.4*range_m/15.))
		q.flash_immunity = FLASH_IMMUNITY
		q.imprint = {"at":p.start,"owner":p.id,"life":p.spawn_id,"yaw":atan2(-p.look.x,-p.look.z),"time":60,"active":false}

func _evade(p: Dictionary):
	if p.evade_cd or p.freeze or p.body.frozen: return
	var move: Vector2 = p.commands.get("evade",Vector2.ZERO)
	var aim: Vector3 = p.look
	var right := aim.cross(Vector3.UP).normalized()
	if right.is_zero_approx(): right = p.body.wing_right
	var direction := (right*move.x - aim*move.y).normalized()
	if direction.is_zero_approx(): direction = right
	p.evade_cd = 360
	p.body.evade_ticks = 11
	p.body.evade_velocity = direction*(6./(11*Pilot.DT))
	for q in live:
		if q.imprint and q.imprint.owner == p.id and q.imprint.life == p.spawn_id: q.imprint.active = true

func _ricochet(p: Dictionary, disc: Dictionary, origin: Vector3) -> Dictionary:
	var banked: bool = disc.get("banked",false)
	disc.banked = false
	var kick: Vector3 = DISC_KICKS[disc.kick]
	# Keep the original throw frame even if the pilot has reversed since release.
	disc.velocity = disc.throw_motion + kick.rotated(Vector3.UP,disc.yaw)
	disc.kick = (disc.kick+1)%DISC_KICKS.size()
	disc.time = DISC_LIFE
	# A historical hit redirects the round there without rewinding the coin.
	disc.history.clear()
	disc.trail = PackedVector3Array([disc.position])
	var nearest := DISC_RANGE
	var target := {}
	var head := Vector3.ZERO
	for q in live:
		if q.team == p.team or q.body.hp <= 0: continue
		var aim: Vector3 = Pilot.Utility.head_center(q.start,q.body)
		var distance := origin.distance_to(aim)
		if distance > nearest or covered(p,origin,aim) or _smoke(p,origin,aim): continue
		target = q
		nearest = distance
		head = aim
	if not target:
		_burst(p,origin,"Ricochet")
		return {}
	p.disc_used = true
	p.disc_bank_hit = banked
	_burst(p,origin,"Ricochet",PackedVector3Array([head]))
	return {"player":target,"point":head}

func _beacon_round(p: Dictionary, eye: Vector3, aim: Vector3):
	var end := eye+aim*KITS.Hacker[0].reach
	var wall: Dictionary = p.body.ray(eye,end)
	if wall: end = wall.position
	var ready: bool = settings.abilities and not p.beacon_cd and not _owned(p,"Beacon")
	var hit := _trace(p,eye,end,0.,false) if ready else {}
	if ready:
		var panel := _panel_hit(p,eye,hit.get("point",end))
		if panel:
			_shot(p,eye,panel.point,"Sniper",true,false)
			p.beacon_loaded = false
			_damage_beacon(p,panel.beacon,KITS.Hacker[0].power)
			return
	_shot(p,eye,hit.get("point",end),"Sniper",not hit.is_empty() or not wall.is_empty(),false)
	p.beacon_loaded = false
	# Beacon placements and direct eliminations are ability uses. Exclude
	# both numerator and denominator from training weapon accuracy.
	if not ready or (not hit and not wall): return
	var at: Vector3
	var normal := Vector3.UP
	if hit:
		# Snapshot the pilot's world position. The core stays there even in midair.
		var target: Dictionary = hit.player
		at = target.start
		_damage(p,target,target.body.hp,false,false,false,BEACON_HIT)
	else:
		normal = wall.normal
		at = wall.position+normal*.18
		# A utility placement lets the Hacker transition to the shotgun sooner.
		# Misses and lethal direct hits keep normal sniper recovery.
		p.cooldown = BEACON_PLANT_RECOVERY
	beacons.append({"owner":p.id,"team":p.team,"position":at,"hp":BEACON_HP,
		"created":combat_tick,"normal":normal,"discovery":{}})
	p.beacon_cd = BEACON_RETRIEVE
	_burst(p,at,"radar-double" if hit else "Beacon")

static func cut_axis(aim: Vector3, cut: int) -> Vector3:
	var side := aim.cross(Vector3.UP)
	if side.length_squared() < .001: side = Vector3.RIGHT
	return side.normalized().rotated(aim,cut*3.*PI/4.)

func _blade_arc(p: Dictionary, aim: Vector3, kind: String, radius: float):
	if kind != "Parry":
		p.link = smoothstep(0.,20.,p.follow)
		p.follow = FOLLOW_TICKS
	p.cut = (p.cut+1)%8
	var side := cut_axis(aim,p.cut)
	var points := PackedVector3Array()
	for i in 11:
		var angle := (i-5)*.2
		points.append(p.start+Vector3.UP*.3+radius*(aim*cos(angle)+side*sin(angle)))
	var end := points[-1]
	points.resize(10)
	_burst(p,end,kind,points)

func _slash(p: Dictionary, aim: Vector3, charged: bool, kit: Dictionary):
	if kit.name == "Twin Fangs":
		p.edge_ticks = 12 if charged else 5
		p.scissors = charged
		p.edge_aim = aim
		p.blade_hit.clear()
		p.cooldown = 36 if charged else kit.delay
		p.swing = 16 if charged else 10
		_blade_arc(p,aim,"Heavy slash" if charged else "Slash",3.5 if charged else 2.2)
		return
	var reach: float = 6.5 if charged else kit.reach
	p.cooldown = 27 if charged else kit.delay
	p.swing = 16
	_blade_arc(p,aim,"Heavy slash" if charged else "Slash",reach*.7)
	var struck := {}
	for b in _cores():
		var target := core_point(b,p.start)
		var delta: Vector3 = target-p.start
		if delta.length() <= reach and delta.normalized().dot(aim) >= .5 and not p.body.ray(p.start,target):
			_damage_beacon(p,b,kit.power*(CRITICAL_MULTIPLIER if charged else 1.))
	for q in live:
		if p == q or (q.team == p.team and not settings.friendly): continue
		var delta: Vector3 = q.start-p.start
		if delta.length() > reach or delta.normalized().dot(aim) < .5: continue
		if p.body.ray(p.start,q.start).is_empty():
			var scale := _guard(q,delta.normalized())
			_damage(p,q,kit.power*scale,charged,not scale,false,kit.name)
			struck[q.id] = true
	if charged:
		_launch(p,"Wave",p.start+p.body.eye_offset,aim*WAVE_SPEED,60)
		orbs.back().axis = cut_axis(aim,p.cut)
		orbs.back().struck = struck

static func fang_damage(speed: float, heavy: bool) -> float:
	var tier := int(speed >= 15.)+int(speed >= 30.)+int(speed >= 45.)+int(speed >= 60.)
	return [45.,55.,70.,85.,100.][tier] if heavy else [30.,35.,40.,50.,60.][tier]

func _fang_hits(p: Dictionary):
	p.edge_ticks -= 1
	var reach := 5. if p.scissors else 3.2
	for q in live:
		if q == p or p.blade_hit.has(q.id) or (q.team == p.team and not settings.friendly): continue
		var delta: Vector3 = q.start-p.start
		var travel: Vector3 = q.body.position-p.body.position-delta
		var u := clampf(-delta.dot(travel)/maxf(.00001,travel.length_squared()),0.,1.)
		var approaching := delta.normalized()
		if (delta+travel*u).length() > reach: continue
		if maxf(approaching.dot(p.edge_aim),(delta+travel*u).normalized().dot(p.edge_aim)) < (.25 if p.scissors else .5): continue
		if p.body.ray(p.start.lerp(p.body.position,u),q.start.lerp(q.body.position,u)): continue
		p.blade_hit[q.id] = true
		var scale := _guard(q,approaching)
		var damage := fang_damage(p.body.velocity.dot(approaching),p.scissors)
		_damage(p,q,damage*scale,false,not scale,false,"Scissor Cut" if p.scissors else "Twin Fangs")
	for core in _cores():
		var point := core_point(core,p.start)
		var delta: Vector3 = point-p.start
		if delta.length() > reach or delta.normalized().dot(p.edge_aim) < .5 or p.body.ray(p.start,point): continue
		if not p.blade_hit.has(point):
			p.blade_hit[point] = true
			_damage_beacon(p,core,fang_damage(p.body.velocity.dot(delta.normalized()),p.scissors))

func _dash_hits(p: Dictionary):
	# Sweep relative motion so two fast pilots can cross between simulation ticks.
	for q in live:
		if p == q or q.id in p.dash_hits or (q.team == p.team and not settings.friendly): continue
		var start: Vector3 = p.start-q.start
		var travel: Vector3 = p.body.position-q.body.position-start
		var t := clampf(-start.dot(travel)/maxf(.00001,travel.length_squared()),0.,1.)
		if (start+travel*t).length() > 1.8: continue
		var at: Vector3 = q.start.lerp(q.body.position,t)
		if p.body.ray(p.start.lerp(p.body.position,t),at): continue
		p.dash_hits[q.id] = true
		var scale := _guard(q,p.body.velocity.normalized())
		_damage(p,q,70.*scale,false,not scale,false,"Dash slash")
		_burst(p,at,"Slice")

func _sentry_round(p: Dictionary, origin: Vector3, aim: Vector3):
	_shot(p,origin,origin+aim,"Sentry",false,false)
	_launch(p,"Sentry",origin,aim*BULLET_SPEED,ceili(SENTRY_RANGE/(BULLET_SPEED*Pilot.DT)))
	orbs.back().remaining = SENTRY_RANGE
	if p.has("range_stats"): p.range_stats.shots += 1

# Sweep the full round against terrain, including cover beside its centre line.
func _bullet_wall(body: Pilot, start: Vector3, motion: Vector3) -> Dictionary:
	if not bullet_sweep.shape:
		var shape := SphereShape3D.new()
		shape.radius = BULLET_RADIUS
		bullet_sweep.shape = shape
		bullet_sweep.collision_mask = 1
	bullet_sweep.transform = Transform3D(Basis.IDENTITY,start)
	bullet_sweep.motion = motion
	var fractions := body.get_world_3d().direct_space_state.cast_motion(bullet_sweep)
	if fractions[0] < 1.: return {"position":start+motion*fractions[0]}
	return body.ray(start,start+motion)

# The planner previews the same footprint as the actual deployment. Placement
# is validated again at the pilot's authoritative position on the cast tick.
static func sentry_position(body: Pilot, start: Vector3, look: Vector3) -> Vector3:
	var at := start+Vector3(look.x,0,look.z).normalized()*1.6
	if body.ray(start,at): return Vector3.INF
	var floor_hit := body.ray(at,at+Vector3.DOWN*4.)
	if not floor_hit or floor_hit.normal.y < .7: return Vector3.INF
	var origin: Vector3 = floor_hit.position+Vector3.UP
	return Vector3.INF if body.ray(start,origin) else origin

func _deploy_sentry(p: Dictionary):
	if p.sentry_cd or not p.slot or p.commands.get("slot",p.slot) != 1 or p.body.tool_equipped or p.reload or not p.ammo[1] or _owned(p,"Sentry"): return
	var origin := sentry_position(p.body,p.start,p.look)
	if not origin.is_finite(): return
	sentries.append({"owner":p.id,"team":p.team,"kind":"Sentry","position":origin,"hp":SENTRY_HP,
		"ammo":p.ammo[1],"spotted":{},"next":combat_tick+SPIN_START,"aim":p.look})
	_burst(p,origin,"Sentry")
	p.commands.slot = 0

static func core_point(core: Dictionary, origin: Vector3) -> Vector3:
	if core.get("kind") == "Barrier": return Autocannon.surface(origin,core)
	return core.position

# A map marker alone never authorizes a shot. Check from the actual observer,
# which can be far from the Operator who deployed the gun.
func core_visible(observer: Dictionary, origin: Vector3, core: Dictionary) -> bool:
	if core.team == observer.team or core.hp <= 0: return false
	if core.get("kind") == "Barrier" and not Autocannon.contact(origin,core.position,core,0.).is_finite(): return false
	var point := core_point(core,origin)
	return not observer.body.ray(origin,point) and not _smoke(observer,origin,point)

func select_core(observer: Dictionary, origin: Vector3, reach: float, bot := false, current := {}) -> Dictionary:
	var best := {}
	var best_score := -INF
	for core in _cores():
		if core.team == observer.team or core.hp <= 0: continue
		var point := core_point(core,origin)
		var distance := origin.distance_to(point)
		if distance > reach: continue
		if bot and observer.look.dot(origin.direction_to(point)) < .6: continue
		# Bias toward working guns and nearby discs. A small commitment
		# bonus keeps a strafing bot from alternating between similar targets.
		var score := -distance
		match core.get("kind","Beacon"):
			"Sentry": score += 46. if core.ammo else -30.
			"Disc": score += 65. if distance <= 15. else 18.

			_: score += 12.
		if is_same(core,current): score += 10.
		if score <= best_score or not core_visible(observer,origin,core): continue
		best_score = score
		best = core
	return best

func _update_sentries():
	for gun in sentries.duplicate():
		var owner: Dictionary = players.get(gun.owner,{})
		if not owner or not owner.alive or not owner.body or owner.body.hp <= 0 or owner.team != gun.team or owner.role != "Operator":
			sentries.erase(gun)
			continue
		var target := {}
		var nearest := SENTRY_RANGE
		for q in live:
			if q.team == gun.team or q.body.hp <= 0: continue
			var eye: Vector3 = q.start+q.body.eye_offset
			if not gun.spotted.has(q.team) and not q.blind and q.look.dot(eye.direction_to(gun.position)) >= .6:
				if not q.body.ray(eye,gun.position) and not _smoke(q,eye,gun.position):
					gun.spotted[q.team] = true
			var distance: float = gun.position.distance_to(q.start)
			if gun.ammo and distance <= nearest and _visible(owner,q,gun.position):
				target = q
				nearest = distance
		if not gun.hp: continue
		if not gun.ammo:
			if combat_tick >= gun.next:
				_burst(owner,gun.position,"Empty")
				gun.next = combat_tick+120
			continue
		var point: Vector3
		if target:
			point = _intercept(gun.position,target,BULLET_SPEED)
		else:
			var core := select_core(owner,gun.position,SENTRY_RANGE)
			if not core: continue
			point = core_point(core,gun.position)
			if core.get("kind") == "Disc":
				point += core.velocity * (point.distance_to(gun.position)/BULLET_SPEED)
		var aim: Vector3 = gun.position.direction_to(point)
		if aim.is_zero_approx(): continue
		var heading: Vector3 = gun.aim
		var step := SENTRY_TURN_RATE*Pilot.DT
		if heading.angle_to(aim) > step:
			var axis := heading.cross(aim)
			# Directly behind, either turn is equally short.
			if axis.is_zero_approx():
				axis = heading.cross(Vector3.RIGHT if absf(heading.x) < .99 else Vector3.UP)
			gun.aim = heading.rotated(axis.normalized(),step).normalized()
			continue
		gun.aim = aim
		if combat_tick < gun.next: continue
		gun.next = combat_tick+SENTRY_DELAY
		_sentry_round(owner,gun.position,gun.aim)
		gun.ammo -= 1
		owner.ammo[1] = gun.ammo

func _burn(q: Dictionary):
	var elapsed: int = BURN_TICKS-(q.burn_until-combat_tick)
	var source: Dictionary = players.get(q.burn_owner,{})
	var extinguished: bool = q.body.boosted or source.is_empty() or q.body.hp <= 0 or (source.team == q.team and not settings.friendly)
	if not extinguished and elapsed <= BURN_TICKS:
		if elapsed > 0 and elapsed % BURN_INTERVAL == 0:
			_damage(source,q,BURN_DAMAGE,false,false,true)
		if elapsed < BURN_TICKS: return
	q.burn_owner = 0
	q.burn_until = 0
	q.body.healing_blocked = q.recovery > 0 or q.armor > 0

func _damage_beacon(p: Dictionary, b: Dictionary, amount: float):
	if b.team == p.team or b.hp <= 0 or amount <= 0: return
	b.hp = maxi(0,b.hp-roundi(amount))
	p.hit_seq += 1
	p.hit = "HIT"
	p.hit_multiplier = 1.
	p.amount = amount
	if not b.hp:
		if b.get("kind") == "Barrier":
			barriers.erase(b)
			if players.has(b.owner):
				players[b.owner].dome_hp = 0.
				players[b.owner].barrier_cd = Autocannon.RECHARGE
			_burst(p,b.position,"Barrier broken")
		elif b.get("kind") == "Sentry":
			sentries.erase(b)
			if players.has(b.owner):
				var owner: Dictionary = players[b.owner]
				owner.sentry_cd = SENTRY_REBUILD
				owner.ammo[1] = KITS.Operator[1].capacity
			_burst(p,b.position,"Sentry destroyed")
		elif b.get("kind") == "Disc":
			orbs.erase(b)
			_burst(p,b.position,"Disc destroyed")
		else:
			beacons.erase(b)
			if players.has(b.owner): players[b.owner].beacon_cd = BEACON_REBUILD
			_burst(p,b.position,"Beacon destroyed")

func _panel_hit(p: Dictionary, start: Vector3, end: Vector3) -> Dictionary:
	var hit := {}
	for panel in barriers:
		if panel.team == p.team: continue
		var point := Autocannon.contact(start,end,panel,0.)
		if point.is_finite():
			end = point
			hit = {"point":end,"beacon":panel}
	return hit

func covered(p: Dictionary, start: Vector3, end: Vector3) -> bool:
	return not p.body.ray(start,end).is_empty() or not _panel_hit(p,start,end).is_empty()

func _trace(p: Dictionary, start: Vector3, end: Vector3, radius := 0., include_cores := true) -> Dictionary:
	var hit := {}
	for q in live:
		if p == q or (p.team == q.team and not settings.friendly):
			continue
		var contact := Pilot.Utility.pilot_contact(start,end,q.start,q.body,radius)
		if contact.is_finite() and Pilot.Utility.clear_shot(p.body,start,contact,q.start,q.body):
			end = contact
			hit = {"player":q,"point":end}
	if not include_cores: return hit
	for b in _cores():
		if b.team == p.team: continue
		var contact := Pilot.Utility.core_contact(start,end,b,radius)
		if contact.is_finite() and (b.get("kind") == "Barrier" or not p.body.ray(start,b.position)):
			end = contact
			hit = {"beacon":b,"point":end}
	return hit

func _launch(p: Dictionary, kind: String, origin: Vector3, velocity: Vector3, lifetime: int):
	orbs.append({"trail":PackedVector3Array([origin]),"position":origin,"velocity":velocity,"team":p.team,"owner":p.id,
		"kind":kind,"time":lifetime,"target":p.target})

func _wave(p: Dictionary, orb: Dictionary, end: Vector3, stopped: bool):
	var panel := _panel_hit(p,orb.position,end)
	if panel:
		end = panel.point
		stopped = true
	var span: Vector3 = orb.axis*WAVE_HALF_WIDTH
	for q in live:
		if q == p or q.id in orb.struck or (q.team == p.team and not settings.friendly): continue
		var center := Geometry3D.get_closest_point_to_segment(q.start,orb.position,end)
		var contact := Pilot.Utility.pilot_contact(center-span,center+span,q.start,q.body,.18)
		if not contact.is_finite() or p.body.ray(center,contact): continue
		if not Pilot.Utility.clear_shot(p.body,center,contact,q.start,q.body): continue
		orb.struck[q.id] = true
		var scale := _guard(q,orb.velocity.normalized(),orb.get("reflected",false))
		if not scale:
			_reflect(orb,q)
			return
		var head := Pilot.Utility.head_hit(contact,q.start,q.body)
		_damage(p,q,BLADE_DAMAGE*scale,head,false,false,"Katana wave")
		_burst(p,contact,"Slice")
	# Project onto the traveled segment, then test the full width of the cut.
	for core in _cores():
		if core.team == p.team or core.get("kind") == "Barrier": continue
		var center := Geometry3D.get_closest_point_to_segment(core.position,orb.position,end)
		var contact := Pilot.Utility.core_contact(center-span,center+span,core,.18)
		if contact.is_finite() and not p.body.ray(orb.position,core.position):
			_damage_beacon(p,core,BLADE_DAMAGE)
			if not core.hp: wave_destroyed_core.emit(p.id,core.get("kind","Beacon"))
	if panel: _damage_beacon(p,panel.beacon,BLADE_DAMAGE)
	orb.position = end
	if stopped or orb.time <= 0:
		if stopped: _burst(p,end,"Slice")
		orbs.erase(orb)

func _missile_speed(team: int, position: Vector3) -> float:
	for b in beacons:
		if b.team != team and b.position.distance_squared_to(position) <= BEACON_RADIUS*BEACON_RADIUS:
			return MISSILE_SPEED * BEACON_MISSILE_SPEED_SCALE
	return MISSILE_SPEED

# Lead the rising pilot, then correct as gravity, steering or a beacon changes the intercept.
func _intercept(origin: Vector3, q: Dictionary, speed: float) -> Vector3:
	var aim: Vector3 = q.start
	for i in 2:
		var t := minf(origin.distance_to(aim)/speed,.5)
		aim = q.start + q.body.velocity*t
		if not q.body.ground and not q.body.deployed and not q.freeze:
			aim.y -= .5*q.body.gravity*t*t
	return aim

func _steer_missile(orb: Dictionary, q: Dictionary):
	var speed := _missile_speed(orb.team,orb.position)
	# Once guidance is lost, keep the last heading through impact.
	if speed < MISSILE_SPEED or q.is_empty():
		orb.target = 0
		orb.velocity = orb.velocity.normalized()*speed
		return

	var heading: Vector3 = orb.velocity.normalized()
	var aim: Vector3 = orb.position.direction_to(_intercept(orb.position,q,speed))
	var angle := heading.angle_to(aim)
	if angle > 0.:
		heading = heading.slerp(aim,minf(1.,MISSILE_TURN_RATE*Pilot.DT/angle))
	orb.velocity = heading*speed

func _missile_damage(distance: float, direct: bool) -> float:
	return MISSILE_DAMAGE if direct else roundf(30.*(1.-distance/BLAST_RADIUS.Missile))

func _reflect(orb: Dictionary, q: Dictionary):
	orb.owner = q.id
	orb.team = q.team
	orb.target = 0
	orb.reflected = true
	orb.position = q.start+q.body.eye_offset
	orb.trail = PackedVector3Array([orb.position])
	orb.velocity = q.look*orb.velocity.length()
	if orb.kind == "Wave":
		orb.axis = cut_axis(q.look,q.cut)
		orb.struck = {}
	if orb.kind == "Missile": orb.guided = false

func _move_disc(disc: Dictionary, body: Pilot):
	disc.previous = disc.position
	var end: Vector3 = disc.position + disc.velocity * Pilot.DT
	var wall := body.ray(disc.position,end)
	if wall:
		var normal: Vector3 = wall.normal
		if normal.y > 0.65:
			disc.rest_normal = normal
			disc.position = wall.position + normal * DISC_RADIUS * 0.2
			disc.velocity = Vector3.ZERO
			# Retire every past shot position as soon as the coin lands.
			disc.history.clear()
			return
		if absf(normal.y) <= 0.65: disc.banked = true
		disc.velocity -= normal * (1.0 + DISC_RESTITUTION) * disc.velocity.dot(normal)
		end = wall.position + normal*.04
	disc.position = end
	# Count completed flight ticks. Kicks refresh the lifetime, never the age.
	disc.age += 1
	# Launch positions must never become valid through the shot history.
	if disc.age < DISC_ARM_TICKS: return
	disc.history.push_front(end)
	if disc.history.size() > 7: disc.history.pop_back()

func _projectiles():
	for orb in orbs.duplicate():
		if orb.get("hp",1) <= 0: continue
		var p = players.get(orb.owner)
		if not p or not p.body or (orb.kind == "Disc" and (not p.alive or p.role != "Rogue" or p.team != orb.team)):
			orbs.erase(orb)
			continue

		orb.time -= 1
		if orb.kind in ["Grenade","Web"]:
			Demolisher.step(self,p,orb)
			continue
		if orb.kind == "Disc" and orb.time <= 0:
			orbs.erase(orb)
			continue
		if orb.has("rest_normal"): continue
		var bullet: bool = orb.kind == "Sentry"
		if bullet:
			orb.trail = PackedVector3Array([orb.position])
		elif orb.kind != "Wave" and orb.time%4 == 0 and orb.trail[-1] != orb.position:
			orb.trail.append(orb.position)
			if orb.trail.size() > 6: orb.trail.remove_at(0)
		if orb.kind == "Missile" and not orb.get("reflected",false):
			var target = _combatant(orb.target)
			if not target or not target.body or not target.alive or not _visible(p,target,orb.position):
				target = {}
			_steer_missile(orb,target)
			if orb.target: target.warning = "Missile"
		if orb.kind == "Disc":
			orb.velocity.y -= DISC_GRAVITY*Pilot.DT
			continue # Sweep after this tick's shots and kicks.
		var travel: Vector3 = orb.velocity*Pilot.DT
		if bullet or orb.kind == "Pellet":
			travel = travel.limit_length(orb.remaining)
			orb.remaining -= travel.length()
		var end: Vector3 = orb.position+travel
		var wall: Dictionary = _bullet_wall(p.body,orb.position,travel) if bullet else p.body.ray(orb.position,end)
		if wall: end = wall.position if bullet else wall.position+wall.normal*.04
		if orb.kind == "Wave":
			_wave(p,orb,end,not wall.is_empty())
			continue
		var hit := _trace(p,orb.position,end,PROJECTILE_RADIUS.get(orb.kind,0.))
		orb.position = hit.point if hit else end
		if not hit and not wall and orb.time > 0: continue
		var scale := 1.
		if hit.has("player"):
			scale = _guard(hit.player,orb.velocity.normalized(),orb.get("reflected",false))
			if not scale:
				_damage(p,hit.player,0,false,true)
				_reflect(orb,hit.player)
				continue
		orbs.erase(orb)
		match orb.kind:
			"Shell":
				if hit or wall: Autocannon.explode(self,p,orb,hit,scale)
			"Sentry":
				if hit.has("player"):
					if p.has("range_stats"): p.range_stats.hits += 1
					var q: Dictionary = hit.player
					_damage(p,q,KITS.Operator[1].power*scale,false,false,false,orb.kind)
					hit.player.incoming = -orb.velocity.normalized()
				elif hit.has("beacon"): _damage_beacon(p,hit.beacon,KITS.Operator[1].power)
			"Pellet":
				_pellet(p,orb,hit,scale)
			"Rocket":
				var q = hit.get("player",{})
				_tool_blast(p,{"at":orb.position,"tail":orb.trail[0],"target":q.get("body"),"beacon":hit.get("beacon"),
					"critical":not q.is_empty() and Pilot.Utility.head_hit(hit.point,q.start,q.body),
					"direction":orb.velocity.normalized(),"push":orb.push,"reflected":true})
			"Missile":
				_burst(p,orb.position,orb.kind,orb.trail)
				for q in live:
					if p != q and (p.team != q.team or settings.friendly):
						var distance: float = orb.position.distance_to(q.start)
						if distance <= BLAST_RADIUS.Missile and not covered(p,orb.position,q.start):
							var direct: bool = q == hit.get("player")
							var damage := _missile_damage(distance,direct)*(scale if direct else 1.)
							if damage > 0: _damage(p,q,damage,false,false,false,"Missile")
				for b in _cores():
					var point := core_point(b,orb.position)
					var distance: float = orb.position.distance_to(point)
					var direct := is_same(b,hit.get("beacon"))
					if direct or (distance <= BLAST_RADIUS.Missile and not p.body.ray(orb.position,point)):
						_damage_beacon(p,b,_missile_damage(distance,direct))

func _damage(p: Dictionary, q: Dictionary, amount: float, critical := false, blocked := false, burning := false, cause := "", ricochet := false):
	if q.body.hp <= 0:
		return
	var direct_headshot := critical and not ricochet and cause in ["Marksman rifle","Sniper","Revolver"]
	var multiplier := 1.
	if critical and not blocked:
		if cause in ["Shotgun","Minigun","Mirage","Katana wave"]: multiplier = MINI_CRIT_MULTIPLIER
		elif direct_headshot: multiplier = SUPER_CRIT_MULTIPLIER
		else: multiplier = CRITICAL_MULTIPLIER
	var kind := crit_label(multiplier)
	if burning: kind = "BURN"
	if blocked:
		kind = "PROTECTED"
		amount = 0
	else:
		# Direct beacon hits consume the remaining HP, including through armor.
		if cause != BEACON_HIT: amount = q.body.damage_taken(amount*multiplier)
		# Collision damage stays nonlethal after armor scaling.
		if cause == "Contact": amount = minf(amount,maxf(0.,q.body.hp-1.))
		if q.has("range_stats"): q.range_stats.damage += amount
		q.body.hp -= amount
		q.body.heal = Pilot.HEAL_DELAY
		if q.body.hp <= 0:
			q.attacker = p.id
			# Preserve the fatal hit before elimination feedback replaces the hit kind.
			if burning: cause = "Burn"
			elif not cause: cause = weapon_kit(p).name
			q.death = {"source":p.id,"slot":p.slot_id,"cause":cause,
				"critical":critical,"multiplier":multiplier,"overkill":roundi(-q.body.hp)}
	q.incoming = Vector3.ZERO if burning else q.start.direction_to(p.start)
	q.incoming_seq += 1
	q.received = kind
	q.loss = amount
	q.last_damage_kind = cause
	p.hit_seq += 1
	p.amount = amount
	p.hit = kind
	p.hit_multiplier = multiplier
	if amount > 0 and p != q:
		if p.team != q.team:
			if direct_headshot: p.headshot_seq += 1
			p.focus[q.id] = {"until":combat_tick+HEALTH_VISIBLE+HEALTH_FADE,"spawn":q.get("spawn_id",0)}
		# Repeat individual hits over unreliable snapshots, including lethal criticals.
		if p.receipts.size() >= 12: p.receipts.pop_front()
		var at: Vector3 = q.start + Vector3.UP*.85
		p.receipts.append({"expires":combat_tick+12,"event":[p.hit_seq,at,amount,critical,q.id,multiplier]})

func _update_mirage(p: Dictionary):
	if not settings.abilities or p.body.hammer or p.body.tool_equipped or not has_mirage(p) or p.commands.get("slot",p.slot) != 1:
		Mirage.discard(p)
		return
	if p.mirage and p.mirage.ticks >= Mirage.LIFE: Mirage.discard(p)
	if not p.mirage and not p.mirage_cd and p.slot == 1 and p.commands.has("ability2"):
		p.mirage = Mirage.new()
		p.mirage.deploy(p,self)
	if p.mirage: p.mirage.prepare(p,self)

func _abilities(p: Dictionary):
	var first: bool = p.commands.has("ability1")
	var second: bool = p.commands.has("ability2")
	match p.role:
		"Rogue":
			if p.body.tool_equipped: return
			if p.slot and p.commands.get("slot",1) == 1:
				if p.commands.has("sidearm_alt"):
					if not _frontier(p): _flash_pulse(p)
					elif p.coins: _toss_disc(p)
				if second:
					if not _frontier(p): _evade(p)
					elif not p.bull_cd and not p.scan and not p.salvo and not p.reload and p.ammo[1]:
						p.charging = 0
						p.scan = BULLSEYE_WINDOW
			elif weapon_kit(p).name == "Twin Fangs":
				if "reload" in p.commands:
					p.body.tethered = false
					p.body.hook_flying = false
				elif first: Pilot.Utility.transfer(p.body,p.look)
			elif first and not p.slot and p.charges and not p.redirect and not p.reflect:
				p.charges -= 1
				if not p.recharge: p.recharge = 180
				p.redirect = 18
				p.dash = 15
				p.dash_hits.clear()
				p.redirect_seq += 1
				var aim: Vector3 = p.commands.ability1
				_burst(p,p.start,"Redirect")
				_blade_arc(p,aim,"Slash",2.)
				p.body.velocity = aim*clampf(p.body.velocity.length()+24.,48.,p.body.MAX_SPEED)
				if p.body.deployed: p.body.axis = aim
		"Operator":
			if second:
				if p.loadout.get("minigun") == "Autocannon": Autocannon.deploy(self,p)
				else: _deploy_sentry(p)
			if first and not p.slot and weapon_kit(p).name == "Demolisher":
				var flying := _owned(p,"Web")
				if flying: Demolisher.detonate(self,p,flying)
				elif not p.mine_cd and not p.body.tool_equipped: p.mine_loaded = not p.mine_loaded
			elif first and not p.windup and _missile_ready(p):
				_acquire_missile(p,p.commands.ability1)
		"Hacker":
			if second and p.slot == 1 and not has_mirage(p) and not p.smoke_cd:
				_deploy_smoke(p)
			elif first and not p.slot and weapon_kit(p).name == "Sniper" and not p.beacon_cd:
				var beacon := _owned(p,"Beacon")
				if beacon:
					beacons.erase(beacon)
					p.beacon_loaded = false
				else: p.beacon_loaded = not p.beacon_loaded

func _deploy_smoke(p: Dictionary):
	_burst(p,p.start,"Smoke")
	var flying: bool = not p.body.ground
	var direction: Vector3 = p.commands.ability2
	if not flying: direction.y = 0.0
	clouds.append({"owner":p.id,"team":p.team,"position":p.start,"radius":15.,
		"time":360,"life":DECOY_LIFE,"decoy":{"position":p.start,"flying":flying,"jumping":false,
		"velocity":direction.normalized()*(36. if flying else Pilot.SPRINT_SPEED)}})
	p.smoke_cd = SMOKE_DELAY

func _move_decoy(cloud: Dictionary):
	cloud.life -= 1
	var owner = players.get(cloud.owner)
	if not cloud.life or not owner or not owner.body:
		cloud.erase("decoy")
		return
	var decoy: Dictionary = cloud.decoy
	var at: Vector3 = decoy.position
	var age: int = DECOY_LIFE-cloud.life
	if not decoy.flying and not decoy.jumping and age >= DECOY_RUN:
		_decoy_jump(decoy,age)
	if decoy.jumping:
		decoy.velocity.y -= owner.body.gravity*Pilot.DT
		if age >= decoy.deploy_at:
			decoy.jumping = false
			decoy.flying = true
			decoy.velocity = decoy.velocity.normalized()*36.
	elif decoy.flying:
		# Ease out of the climb into a shallow glide.
		decoy.velocity.y = move_toward(decoy.velocity.y,-2.,16.*Pilot.DT)
	for turn in 4:
		var step: Vector3 = decoy.velocity*Pilot.DT
		var hit: Dictionary = owner.body.ray(at,at+step+step.normalized()*.45)
		if hit:
			if absf(hit.normal.y) > .65:
				decoy.velocity.y = 4. if hit.normal.y > 0 else -2.
				if Vector2(step.x,step.z).length_squared() < .001:
					decoy.velocity.z = -36.
			else:
				decoy.velocity = decoy.velocity.rotated(Vector3.UP,PI*.5)
			continue
		at += step
		if not decoy.flying and not decoy.jumping:
			var floor_hit: Dictionary = owner.body.ray(at+Vector3.UP*.4,at+Vector3.DOWN*1.5)
			if floor_hit:
				at.y = floor_hit.position.y+.9
			else:
				_decoy_jump(decoy,age)
		decoy.position = at
		return
	# If boxed in, keep the decoy alive so it can jump clear.
	if not decoy.flying and not decoy.jumping: _decoy_jump(decoy,age)

func _decoy_jump(decoy: Dictionary, age: int):
	decoy.jumping = true
	decoy.deploy_at = age+DECOY_JUMP
	decoy.velocity.y = Pilot.JUMP_SPEED

func _in_range(b: Dictionary, q: Dictionary) -> bool:
	if b.position.distance_squared_to(q.body.position) > BEACON_RADIUS*BEACON_RADIUS: return false
	for cloud in clouds:
		if q.body.position.distance_to(cloud.position) < cloud.radius and q.body.ray(cloud.position,q.body.position).is_empty():
			return false
	return true

func _update_exposure():
	for b in beacons:
		for q in players.values():
			# A learned position survives exit. Only incomplete discoveries reset.
			if b.discovery.get(q.id,0) < BEACON_REVEAL:
				if q.alive and q.body and b.position.distance_squared_to(q.body.position) <= BEACON_RADIUS*BEACON_RADIUS:
					b.discovery[q.id] = b.discovery.get(q.id,-1)+1
				else:
					b.discovery.erase(q.id)

func scan_state(viewer: Dictionary) -> Dictionary:
	var contacts := []
	var sources := []
	var scanned := false
	for gun in sentries:
		var side: int = viewer.get("team",-1)
		sources.append({"team":gun.team,"position":gun.position,"radius":SENTRY_RANGE,"hp":gun.hp,
			"aim":gun.aim,"empty":gun.ammo == 0,"revealed":side == gun.team or gun.spotted.has(side),"own":gun.owner == viewer.get("id",0)})
	for b in beacons:
		sources.append({"team":b.team,"position":b.position,"radius":BEACON_RADIUS,"hp":b.hp,"normal":b.get("normal",Vector3.UP),
			"revealed":viewer.get("team",-1)==b.team or b.discovery.get(viewer.get("id",0),0)>=BEACON_REVEAL,
			"own":b.owner==viewer.get("id",0),"time":(combat_tick-b.created)/60.})
		if viewer.is_empty(): continue
		for q in players.values():
			if not q.alive or not q.body or q.team == b.team or not _in_range(b,q): continue
			if viewer.team == b.team and q.id not in contacts: contacts.append(q.id)
			if q.id == viewer.id: scanned = true
	var marked := false
	for q in players.values():
		if not q.marked or not q.alive or not q.body or q.team == q.mark_team: continue
		if q.mark_team == viewer.get("team",-1) and q.id not in contacts: contacts.append(q.id)
		if q.id == viewer.get("id",0): marked = true
	return {"beacons":sources,"contacts":contacts,"scanned":scanned or marked,"marked":marked,
		"barriers":Autocannon.snapshot(barriers)}

func _missile_ready(p: Dictionary) -> bool:
	# Lock during primary recovery, but never spend ammunition promised to a salvo.
	return p.role == "Operator" and p.slot == 0 and weapon_kit(p).name == "Rocket launcher" and not p.armor and not p.missile \
		and p.ammo[0] > 0 and not p.reload and not p.charging and not p.salvo \
		and not p.body.tool_equipped and p.commands.get("slot",0) == 0 \
		and not p.commands.has("reload") and not p.commands.has("charge") and not p.commands.has("fire")

func _acquire_missile(p: Dictionary, look: Vector3):
	p.target = _target(p,"Lock",look)
	if not p.target: return
	p.casting = "Lock"
	_burst(p,p.start,"Lock")
	p.windup = LOCK_TICKS+1
	p.acquisition = look

func _target(p: Dictionary, kind: String, look: Vector3) -> int:
	var best := LOCK_DOT
	var id := 0
	for q in live:
		if q.team == p.team or q.body.hp <= 0: continue
		var alignment: float = p.start.direction_to(q.start).dot(look)
		if alignment > best and _visible(p,q,p.start):
			id = q.id
			best = alignment
	return id

func _combatant(id: int) -> Dictionary:
	if id >= 0: return players.get(id,{})
	var owner: Dictionary = players.get(-id,{})
	return owner.mirage.actor if owner.get("mirage") else {}

func _cast(p: Dictionary):
	var q := _combatant(p.target)
	var acquiring := p.has("acquisition")
	var look: Vector3 = p.get("acquisition",p.look)
	p.erase("acquisition")
	var valid: bool = q and q.body and q.alive and settings.abilities
	p.windup -= 1
	if not valid or not _missile_ready(p) or not _visible(p,q,p.start) or p.start.direction_to(q.start).dot(look) < TRACK_DOT:
		p.missile = 15
	elif p.windup:
		q.warning = p.casting
		return
	else:
		_burst(p,p.start,"Launch")
		p.missile = MISSILE_COOLDOWN
		p.cooldown = Pilot.Utility.ROCKET_DELAY
		p.ammo[0] -= 1
		if not p.ammo[0]: p.reload = Pilot.Utility.RELOAD_TICKS
		var speed := _missile_speed(p.team,p.start)
		var aim := _intercept(p.start,q,speed)
		_launch(p,"Missile",p.start,p.start.direction_to(aim)*speed,180)
	p.casting = ""
	p.windup = 0
	p.target = 0

func _visible(p: Dictionary, q: Dictionary, origin: Vector3) -> bool:
	return origin.distance_to(q.start) <= 90 and p.body.ray(origin,q.start).is_empty() and not _smoke(p,origin,q.start)

func _smoke(p: Dictionary, origin: Vector3, dest: Vector3) -> bool:
	for cloud in clouds:
		if cloud.get("owner",0) == p.id: continue
		var near := Geometry3D.get_closest_point_to_segment(cloud.position,origin,dest)
		if near.distance_to(cloud.position) < cloud.radius and p.body.ray(cloud.position,near).is_empty():
			return true
	return false

func _visibility(p: Dictionary):
	p.obscured.clear()
	p.smoked.clear()
	if clouds.is_empty(): return
	for cloud in clouds:
		if cloud.get("owner",0) == p.id: continue
		if p.start.distance_to(cloud.position)<cloud.radius and p.body.ray(p.start,cloud.position).is_empty():
			p.smoke_blind = 60
			p.blind = p.smoke_blind
	for q in live:
		if p.id == q.id: continue
		if _smoke(p,p.start,q.start):
			p.smoked.append(q.id)
			p.obscured.append(q.id)

func _pulse(p: Dictionary):
	var origin: Vector3 = p.body.pulse_origin
	for q in live:
		if p.id == q.id or (p.team == q.team and not settings.friendly):
			continue
		var distance: float = origin.distance_to(q.start)
		if distance > 9 or not p.body.ray(origin,q.start).is_empty() or not p.body.ray(p.start,origin).is_empty():
			continue
		_damage(p,q,45,false,q.shield>0,false,"Boost pulse")
		if not q.shield and settings.knockback:
			var direction := origin.direction_to(q.start) if distance > 0.001 else Vector3(p.start).direction_to(origin)
			_push(p,q,direction*(15-distance))

# Resolve each pair on the swept relative path, so a fast crossing cannot
# tunnel through another body. The vertical spine belongs to the capsule.
func _contact(a: Dictionary, b: Dictionary):
	if a.has("image_of") or b.has("image_of"): return
	if a.dash or b.dash or a.team == b.team or (a.freeze and b.freeze):
		return
	var from: Vector3 = b.start-a.start
	var to: Vector3 = b.body.position-a.body.position
	# Reject disjoint swept bounds before allocating the closest-point pair.
	# Both ends must be outside on the same side, even at high speed.
	if (minf(from.x,to.x) > .76 or maxf(from.x,to.x) < -.76
			or minf(from.z,to.z) > .76 or maxf(from.z,to.z) < -.76): return
	var low: float = -1.04 + b.body.stance_drop
	var high: float = 1.04 - a.body.stance_drop
	var pair := Geometry3D.get_closest_points_between_segments(from,to,Vector3.UP*low,Vector3.UP*high)
	if pair[0].distance_to(pair[1]) > 0.76 or not a.body.ray(a.start,b.start).is_empty():
		return
	var normal := (from-Vector3.UP*clampf(from.y,low,high)).normalized()
	var approach: float = (a.body.velocity*a.body.motion_rate-b.body.velocity*b.body.motion_rate).dot(normal)
	if approach <= 0:
		return
	var impulse := normal*approach*(1.5 if a.freeze or b.freeze else 0.75)
	_push(a,b,impulse)
	_push(b,a,-impulse)
	# Back up to contact along each pilot's already traversed segment.
	var depth := maxf(0,0.76-to.dot(normal))
	var fraction := clampf(depth/maxf(0.001,(from-to).dot(normal)),0,1)
	for p in [a,b]:
		if not p.freeze and not p.armor:
			p.body.position = p.body.position.lerp(p.start,fraction)
	if approach > 20 and settings.impact:
		var amount := Pilot.impact(approach*0.5)
		if b.body.hp > 1:
			_damage(a,b,minf(amount,b.body.hp-1),false,false,false,"Contact")
		if a.body.hp > 1:
			_damage(b,a,minf(amount,a.body.hp-1),false,false,false,"Contact")

func _rocket_spawn(p: Dictionary, eye: Vector3, aim: Vector3) -> Vector3:
	var muzzle := eye + aim * 1.0
	var wall: Dictionary = p.body.ray(eye,muzzle)
	if wall:
		muzzle = eye + aim * maxf(0.,eye.distance_to(wall.position)-.04)
	# Keep point-blank targets in the projectile's first collision sweep.
	for panel in barriers:
		if panel.team == p.team: continue
		var contact := Autocannon.contact(eye,muzzle,panel,Pilot.Utility.ROCKET_RADIUS)
		if contact.is_finite(): muzzle = contact
	for q in live:
		if q == p or q.body.disabled: continue
		var contact := Pilot.Utility.pilot_contact(eye,muzzle,q.start,q.body,Pilot.Utility.ROCKET_RADIUS)
		if contact.is_finite(): muzzle = contact
	return muzzle

func _tool_blast(p: Dictionary, blast: Dictionary):
	var scale := 1.
	for defender in live:
		if blast.target != defender.body or defender == p: continue
		scale = _guard(defender,blast.direction,blast.get("reflected",false))
		if not scale:
			_launch(defender,"Rocket",defender.start+defender.body.eye_offset,defender.look*Pilot.Utility.PULSE_SPEED,Pilot.Utility.PULSE_TICKS)
			orbs.back().merge({"push":blast.push,"reflected":true})
			_damage(p,defender,0,false,true)
			return
	if p.has("range_stats"):
		if blast.target and blast.target != p.body: p.range_stats.hits += 1
		if blast.target and blast.target != p.body and not blast.target.ground:
			p.range_stats.airshots += 1
			p.range_stats.streak += 1
			p.range_stats.peak = maxi(p.range_stats.streak,p.range_stats.peak)
		else: p.range_stats.streak = 0
	_burst(p,blast.at,"Rocket",PackedVector3Array([blast.tail]))
	var origin: Vector3 = blast.at
	var direct_hit := ""
	var direct_amount := 0.
	var direct_multiplier := 1.
	for q in live:
		if q.body.hp <= 0 or (p != q and p.team == q.team and not settings.friendly): continue
		var direct: bool = blast.target == q.body
		if not direct and covered(p,origin,q.body.position): continue
		# The firing pilot already predicted the impulse in apply_tool_blast.
		if p != q and settings.knockback and not q.shield:
			var impulse: Vector3 = blast.direction*32. if direct else Pilot.Utility.impulse(q.body.position-origin)
			var offset: Vector3 = q.body.position-origin
			if q.body.ground and offset.y >= .4 and offset.length_squared() <= 6.25 and not q.armor and not q.freeze:
				# Low direct hits otherwise drive the pilot into the floor.
				var away := Vector3(offset.x,0.,offset.z).normalized()
				impulse = (Vector3.UP + away*.4).normalized()*impulse.length()
			if not impulse.is_zero_approx(): _push(p,q,impulse*blast.push)
		var damage := Pilot.Utility.damage(blast,q.body)*(scale if direct else 1.)
		# An airborne direct hit and a headshot share a single crit.
		var airshot: bool = direct and p != q and not q.body.ground and not q.shield
		if airshot: p.airshot_until = combat_tick+24
		if p == q: damage = roundf(damage*Pilot.Utility.SELF_DAMAGE_SCALE)
		if damage > 0:
			_damage(p,q,damage,direct and (blast.critical or airshot),q.shield>0,false,"Rocket launcher")
			if direct and p != q:
				q.last_damage_kind = "Direct rocket"
				direct_hit = p.hit
				direct_amount = p.amount
				direct_multiplier = p.hit_multiplier
	for b in _cores():
		if is_same(b,blast.get("beacon")):
			_damage_beacon(p,b,Pilot.Utility.ROCKET_DAMAGE)
		else:
			var point := core_point(b,origin)
			var splash := Pilot.Utility.splash_damage(origin.distance_to(point))
			if splash > 0 and not p.body.ray(origin,point):
				_damage_beacon(p,b,splash)
	# Splash can resolve after the direct hit, including on the shooter.
	# Preserve every receipt but show the target's result on the reticle.
	if direct_hit:
		p.hit = direct_hit
		p.amount = direct_amount
		p.hit_multiplier = direct_multiplier

func _push(p: Dictionary, q: Dictionary, impulse: Vector3):
	if q.armor or q.freeze or q.body.controlling_rocket() or q.body.hp <= 0:
		return
	q.body.velocity += impulse
	_attribute(p,q,impulse)

func _attribute(p: Dictionary, q: Dictionary, impulse: Vector3):
	# Last tick wins. For simultaneous pushes prefer larger, then lower slot.
	if q.influence == 45:
		if q.impulse.length_squared() > impulse.length_squared():
			return
		if q.impulse.length_squared() == impulse.length_squared() and q.source_slot < p.slot_id:
			return
	q.influence = 45
	q.impulse = impulse
	q.cause = p.id
	q.source_slot = p.slot_id
