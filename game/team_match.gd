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

func clear():
	for p in players.values():
		if is_instance_valid(p.body):
			p.body.team_mode = false
			p.body.disabled = false
			p.body.frozen = false
			p.body.emp = false
			p.body.armored = false
			p.body.healing_blocked = false
			p.body.continuous = false
	players.clear()
	settings = DEFAULTS.duplicate()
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
	if players.size() >= 2*settings.size:
		return "Room full"
	var slot := 1
	while slot in used:
		slot += 1
	var size: Array = _counts().size
	var p := {
		"id":id,"slot_id":slot,"token":token,"body":body,"team":int(size[0]>size[1]),
		"role":"Hacker","next":"Hacker","alive":true,"respawn":0,"grace":0,
		"kills":0,"deaths":0,"look":Vector3.FORWARD,
	}
	players[id] = p
	if active:
		_spawn(p)
	return ""

func leave(id: int):
	players.erase(id)

func _spawn(p: Dictionary):
	var body: Pilot = p.body
	p.alive = true
	p.respawn = 0
	p.role = p.next
	body.team_mode = true
	body.disabled = false
	body.safe = not settings.impact
	body.spawn = Vector3((p.slot_id-4.5)*3,12.903,96 if p.team == 0 else -96)
	body.reset()

func aim(id: int, yaw: float, pitch: float):
	if id in players:
		players[id].look = -(Basis(Vector3.UP,yaw)*Basis(Vector3.RIGHT,pitch)).z

func action(id: int, command: String, data: Dictionary) -> String:
	if command == "sandbox":
		active = true
		phase = "sandbox"
		for member in players.values():
			_spawn(member)
		return ""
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
			if phase != "sandbox" and phase != "break" and p.respawn <= 0:
				return "Class selection closed"
			p.next = data.role
			if phase == "sandbox":
				_spawn(p)
		_:
			return "Unknown action"
	return ""

func before_tick():
	pass

func after_tick():
	pass

func state_for(id: int) -> Dictionary:
	var state := _counts()
	state.merge({"active":active,"phase":phase,"settings":settings.duplicate(),
		"timer":timer/60.0,"pool":pool.duplicate(),"wins":wins.duplicate(),"result":result,
		"players":{},"me":{},"clouds":[],"orbs":[]})
	for p in players.values():
		state.players[p.id] = {
			"team":p.team,"slot_id":p.slot_id,"role":p.role,"next":p.next,
			"online":p.body != null,"alive":p.alive,"grace":p.grace/60.0,
			"respawn":p.respawn/60.0,"kills":p.kills,"deaths":p.deaths,
		}
	return state
