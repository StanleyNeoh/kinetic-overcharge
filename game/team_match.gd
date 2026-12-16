extends RefCounted

const Pilot = preload("res://pilot.gd")
const HOST_ACTIONS := ["sandbox","settings","start","rematch","pursuit"]
const DEFAULTS := {
	"mode":"lts", "size":4, "respawns":5, "duration":600, "friendly":false,
	"impact":true, "abilities":true, "balance":true, "contact":true,
	"knockback":true, "protection":true, "continuous":false,
}
const ROLES := ["Hacker","Operator","Rogue"]

var settings := DEFAULTS.duplicate()
var active := false
var phase := "pursuit"
var players := {}
var pool := [0,0]
var wins := [0,0]
var timer := 0
var result := ""
var combat := preload("res://team_combat.gd").new()

func _init():
	combat.players = players
	combat.settings = settings

func clear():
	for p in players.values():
		if is_instance_valid(p.body):
			p.body.team_mode = false
			p.body.disabled = false
			p.body.frozen = false
			p.body.motion_rate = 1.
			p.body.armored = false
			p.body.healing_blocked = false
			p.body.continuous = false
	players.clear()
	combat.reset()
	settings = DEFAULTS.duplicate()
	combat.settings = settings
	active = false
	phase = "pursuit"
	pool = [0,0]
	wins = [0,0]
	timer = 0
	result = ""

func _counts() -> Dictionary:
	var living := [0,0]
	var reserved := [0,0]
	var size := [0,0]
	var effective := [0,0]
	for p in players.values():
		size[p.team] += 1
		if p.alive:
			living[p.team] += 1
		elif p.respawn > 0:
			reserved[p.team] += 1
	for i in 2:
		if size[i]:
			effective[i] = living[i] + reserved[i] + pool[i]
	return {"living":living,"reserved":reserved,"size":size,"effective":effective}

func join(id: int, body: Pilot, token: String) -> String:
	if id in players:
		return "Already joined"
	var used := []
	for p in players.values():
		used.append(p.slot_id)
		if token != "" and token == p.token:
			if p.body != null:
				return "Slot in use"
			for other in players.values():
				if other.cause == p.id: other.cause = id
			players.erase(p.id)
			p.body = body
			p.id = id
			p.grace = 0
			body.restore(p.saved)
			body.is_operator = p.role == "Operator"
			if p.due:
				_spawn(p)
			if phase == "break":
				body.disabled = true
			players[id] = p
			return ""
	if phase not in ["sandbox","pursuit"]:
		return "Match in progress"
	if players.size() >= 2*settings.size:
		return "Room full"
	var slot := 1
	while slot in used:
		slot += 1
	var size: Array = _counts().size
	var p := {
		"id":id,"slot_id":slot,"token":token,"body":body,"team":int(size[0]>size[1]),
		"role":"Hacker","next":"Hacker","alive":true,"due":false,"respawn":0,"grace":0,
		"kills":0,"deaths":0,"look":Vector3.FORWARD,
	}
	players[id] = p
	combat.register(p)
	if active:
		_spawn(p)
	return ""

func leave(id: int):
	if not id in players:
		return
	var p: Dictionary = players[id]
	if phase in ["pursuit","sandbox","result"]:
		players.erase(id)
	elif p.body != null:
		p.commands.clear()
		p.saved = p.body.snapshot()
		p.body = null
		p.grace = 1800

func _spawn(p: Dictionary):
	var body: Pilot = p.body
	p.alive = true
	p.respawn = 0
	p.due = body == null
	if p.due:
		return
	p.spawn_id = p.get("spawn_id",0)+1
	p.role = p.next
	combat.spawn(p)
	body.is_operator = p.role == "Operator"
	body.team_mode = true
	body.disabled = false
	body.safe = not settings.impact
	body.spawn = p.get("practice_spawn",Vector3((p.slot_id-4.5)*3,12.903,96 if p.team == 0 else -96))
	body.continuous = settings.continuous
	body.reset()
	body.forward_blast = false
	body.step_event = ""

func aim(id: int, yaw: float, pitch: float):
	if id in players:
		players[id].look = -(Basis(Vector3.UP,yaw)*Basis(Vector3.RIGHT,pitch)).z

func action(id: int, command: String, data: Dictionary) -> String:
	if command in HOST_ACTIONS:
		return _host_action(command,data)
	if not active or not id in players:
		return "Enter team sandbox first"
	var p: Dictionary = players[id]
	match command:
		"team":
			if phase != "sandbox" or data.get("team") not in [0,1]:
				return "Team unavailable"
			if data.team != p.team:
				if _counts().size[data.team] >= settings.size:
					return "Team full"
				p.team = data.team
				_spawn(p)
		"class":
			if data.get("role") not in ROLES:
				return "Unknown class"
			p.next = data.role
			if phase == "sandbox" and p.alive and p.role != p.next:
				combat.switch_role(p)
		_:
			if phase in ["break","result"] or not p.alive or not p.body:
				return "Spectating"
			if phase != "sandbox" and command == "practice":
				return "Practice only"
			return combat.queue(p,command)
	return ""

func _configure(data: Dictionary) -> String:
	var next := settings.duplicate()
	for key in data:
		if not settings.has(key) or typeof(data[key]) != typeof(settings[key]):
			return "Invalid setting"
		next[key] = data[key]
	if next.mode not in ["lts","elimination"]:
		return "Invalid mode"
	if next.mode != settings.mode and not data.has("duration"):
		next.duration = 600 if next.mode == "lts" else 180
	if next.size < 1 or next.size > 4 or players.size() > next.size*2:
		return "Invalid team size"
	if next.duration < 10 or next.duration > 3600 or next.respawns < 0 or next.respawns > 20:
		return "Invalid duration or pool"
	settings = next
	combat.settings = settings
	for p in players.values():
		if p.body:
			p.body.safe = not settings.impact
			p.body.continuous = settings.continuous
	return ""

func _host_action(command: String, data: Dictionary) -> String:
	if command == "pursuit":
		if players.size() > 2:
			return "Pursuit needs at most two players"
		var i := 0
		for p in players.values():
			if not p.body:
				return "Waiting for reconnect"
		for p in players.values():
			p.alive = true
			p.respawn = 0
			p.body.team_mode = false
			p.body.spawn = Pilot.Arena.START + Vector3(3,0,4)*i
			p.body.disabled = false
			p.body.frozen = false
			p.body.motion_rate = 1.
			p.body.armored = false
			p.body.healing_blocked = false
			p.body.continuous = false
			p.body.safe = false
			p.body.reset()
			i += 1
		phase = "pursuit"
		active = false
		return ""
	if command == "sandbox":
		active = true
		phase = "sandbox"
	elif phase not in ["sandbox","result"]:
		return "Settings locked"
	elif command == "settings":
		return _configure(data)
	else:
		var size: Array = _counts().size
		if players.size() < 2:
			return "Need two players"
		for p in players.values():
			if not p.body:
				return "Waiting for reconnect"
		if settings.balance:
			for p in players.values():
				if size[p.team] > size[1-p.team]+1:
					size[p.team] -= 1
					p.team = 1-p.team
					size[p.team] += 1
		if size.min() == 0 or size.max() > settings.size:
			return "Choose two valid teams"
		phase = "live"
	for p in players.values():
		if not p.body:
			players.erase(p.id)
			continue
		p.kills = 0
		p.deaths = 0
	wins = [0,0]
	combat.reset()
	_round()
	return ""

func _round():
	combat.clouds.clear()
	combat.beacons.clear()
	combat.orbs.clear()
	result = ""
	pool = [0,0]
	timer = 0 if phase == "sandbox" else settings.duration*60
	for p in players.values():
		if phase == "live" and settings.mode == "lts":
			pool[p.team] += settings.respawns
		_spawn(p)

func _death(p: Dictionary):
	p.alive = false
	p.deaths += 1
	p.body.disabled = true
	if phase == "sandbox":
		p.respawn = 180
	elif phase == "live" and pool[p.team] > 0:
		pool[p.team] -= 1
		p.respawn = 180

func _resolve():
	var counts := _counts()
	var score: Array = counts.effective
	if score.min() > 0:
		if timer > 0 or phase == "sudden":
			return
		if settings.mode == "lts" and score[0] == score[1]:
			pool = [0,0]
			phase = "sudden"
			return
	phase = "result"
	timer = 0
	var winner := int(score[1]>score[0])
	var tie: bool = score[0] == score[1]
	result = "Draw" if tie else "Team %d wins" % (winner+1)
	if settings.mode == "elimination" and counts.size.min() > 0:
		if not tie:
			wins[winner] += 1
		if wins.max() < 5:
			phase = "break"
			timer = 300
			result = "Replay tied round" if tie else "Team %d wins round" % (winner+1)
	for p in players.values():
		if p.body:
			p.body.disabled = true
		elif phase == "result":
			players.erase(p.id)

func before_tick():
	if not active or phase == "result":
		return
	for p in players.values():
		if not p.body:
			p.grace -= 1
			if p.grace <= 0:
				players.erase(p.id)
		if phase != "break" and p.respawn > 0:
			p.respawn -= 1
			if p.respawn == 0:
				_spawn(p)
	if phase == "break":
		timer -= 1
		if timer == 0:
			phase = "live"
			_round()
	if phase != "break":
		combat.before()

func after_tick():
	if not active or phase in ["result","break"]:
		return
	combat.after()
	# Allocate the last return by stable slot, independent of reconnect order.
	var order := players.values()
	order.sort_custom(func(a,b): return a.slot_id < b.slot_id)
	for p in order:
		if p.alive and p.body and (p.body.hp <= 0 or p.body.boundary_expired()):
			_death(p)
	if phase != "sandbox":
		timer = maxi(0,timer-1)
		_resolve()

func state_for(id: int) -> Dictionary:
	var state := _counts()
	state.merge(combat.scan_state(players.get(id,{})))
	state.merge({"active":active,"phase":phase,"settings":settings.duplicate(),
		"timer":timer/60.0,"pool":pool.duplicate(),"wins":wins.duplicate(),"result":result,
		"players":{},"me":{},"clouds":[],"orbs":[]})
	for p in players.values():
		state.players[p.id] = {
			"team":p.team,"slot_id":p.slot_id,"role":p.role,"next":p.next,
			"online":p.body != null,"alive":p.alive,"grace":p.grace/60.0,
			"respawn":p.respawn/60.0,"kills":p.kills,"deaths":p.deaths,
		}
		state.players[p.id].merge(combat.public_state(p))
		if p.id == id:
			state.me = combat.private_state(p)
			state.me.spawn_id = p.get("spawn_id",0)
	for cloud in combat.clouds:
		state.clouds.append({"own":cloud.get("owner",0)==id,"position":cloud.position,"team":cloud.team,
			"time":cloud.time/60.0,"radius":cloud.radius})
		if cloud.has("decoy"): state.clouds.back().decoy = cloud.decoy.duplicate()
	for orb in combat.orbs:
		state.orbs.append({"position":orb.position,"team":orb.team,"kind":orb.kind,"velocity":orb.velocity,"trail":orb.trail.duplicate()})
		if orb.kind == "Wave": state.orbs.back().axis = orb.axis
	return state
