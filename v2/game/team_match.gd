extends RefCounted

const TEAM_NAMES := ["Volt","Ember"]
const Pilot = preload("res://pilot.gd")
const Assets = preload("res://assets.gd")
const HOST_ACTIONS := ["sandbox","settings","start","rematch","pursuit"]
const DEFAULTS := {
	"mode":"lts", "size":4, "respawns":5, "duration":600, "friendly":false,
	"impact":true, "abilities":true, "balance":true, "contact":true,
	"knockback":true, "protection":true, "continuous":false,
}
const MODES := ["lts","elimination","ctf","deathmatch","hill"]
const TIMED := ["deathmatch","hill"]
const HILL_RADIUS := 24.
var hill_ticks := [0,0]
var hill_owner := -1
const ROLES := ["Hacker","Operator","Rogue"]
const INSTANT_LOADOUT_PHASES := ["sandbox","pursuit","explore","trial"]

var settings := DEFAULTS.duplicate()
# Team rules and the loadout have separate lifetimes. Keep the race clock
# and Pursuit catch counter independent of team eliminations.
var active := false
var armed: bool:
	get: return active or not players.is_empty() and phase in ["pursuit","explore","trial"]
signal phase_changed
signal pilot_died(victim: Dictionary)
var phase := "pursuit":
	set(value):
		if value == phase: return
		phase = value
		phase_changed.emit()
var players := {}
var pool := [0,0]
var wins := [0,0]
const BASES := [Vector3(0,12.903,96),Vector3(0,12.903,-96)]
# The deck ends at the cover wall 5.5 m in front of the base.
const CAPTURE_RADIUS := 5.25
const CAPTURE_HEIGHT := 6.
const DECK_Y := 12.
const MEMORY_TICKS := 120
var sightings := {}
var sight_tick := 0
var carriers := [0,0]
var timer := 0
var round_id := 0 # Includes sandbox restarts and tied Elimination replays.
var result := ""
var final_mode := ""
var final_score := [0,0]
var end_reason := ""
var winning_team := -1
var combat := preload("res://team_combat.gd").new()

func _init():
	combat.players = players
	combat.kill_scored.connect(func(team: int):
		if phase == "live" and settings.mode == "deathmatch":
			wins[team] += 1)
	combat.settings = settings

func clear():
	sightings.clear()
	for p in players.values():
		combat.Mirage.discard(p)
		if is_instance_valid(p.body):
			p.body.hammer = false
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
	end_reason = ""
	winning_team = -1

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

func join(id: int, body: Pilot, token: String, practice_target := false) -> String:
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
				if other.burn_owner == p.id: other.burn_owner = id
			for b in combat._cores():
				if b.owner == p.id: b.owner = id
			players.erase(p.id)
			p.body = body
			p.id = id
			p.grace = 0
			body.restore(p.saved)
			body.combat_role = p.role
			if p.due:
				_spawn(p)
			if phase == "break":
				body.disabled = true
			players[id] = p
			return ""
	if phase not in ["sandbox","pursuit"]:
		return "Match in progress"
	if players.size() >= 2*settings.size and not practice_target:
		return "Room full"
	var slot := 1
	while slot in used:
		slot += 1
	var size: Array = _counts().size
	var p := {
		"id":id,"slot_id":slot,"token":token,"body":body,"team":int(size[0]>size[1]),
		"role":"Hacker","next":"Hacker","alive":true,"due":false,"respawn":0,"grace":0,
		"kills":0,"deaths":0,"captures":0,"look":Vector3.FORWARD,
	}
	players[id] = p
	combat.register(p)
	if active:
		_spawn(p)
	return ""

func leave(id: int):
	sightings.erase(id)
	for seen in sightings.values(): seen.erase(id)
	for team in 2:
		if carriers[team] == id: carriers[team] = 0
	if not id in players:
		return
	var p: Dictionary = players[id]
	combat.Mirage.discard(p)
	combat.clear_mines(p)
	if phase in ["pursuit","sandbox","result","trial"]:
		players.erase(id)
	elif p.body != null:
		p.commands.clear()
		p.body.hammer = false
		p.saved = p.body.snapshot()
		p.body = null
		p.grace = 1800

func _deck_spawn(p: Dictionary) -> Vector3:
	var base: Vector3 = BASES[p.team]
	var preferred: Vector3 = base + Vector3.RIGHT * ((p.slot_id-4.5)*3)
	if not p.has("death_site"):
		return preferred
	# Only score reserves. Opening positions must not depend on which bodies
	# have already been reset this round. Keep ties at the assigned slot.
	var best := preferred
	var least := INF
	var deck_exposure := players.size()
	var best_exposure := 0
	for i in 16:
		# Consider the lip only if the best deck position is exposed.
		# A tie keeps the wave together on the usual side of the wall.
		var fallback := i >= 8
		if fallback and deck_exposure == 0: break
		var at: Vector3 = base + Vector3.RIGHT * (((p.slot_id-1+i)%8-3.5)*3)
		if fallback: at.z = signf(base.z)*(Pilot.Arena.COVER_Z-1.25)
		var exposure := 0
		var exit_exposure := 0
		var risk: float = maxf(0.,10.-at.distance_to(p.death_site))
		for q in players.values():
			if q.id == p.id or not q.alive or not q.body: continue
			var delta: Vector3 = at-q.body.position
			var distance := delta.length()
			if distance < 1.: risk += 10000.
			if q.team == p.team:
				risk += maxf(0.,3.-distance)*10.
				continue
			var closing := maxf(Pilot.SPRINT_SPEED,q.body.velocity.dot(delta.normalized()))
			risk += maxf(0.,2.-distance/closing)*10.
			var eye: Vector3 = q.body.position+q.body.eye_offset
			if q.body.ray(eye,at+Vector3.UP*.6).is_empty():
				exposure += 1
				risk += 100.
			elif fallback:
				# Check whether a camper behind the wall gains a clear
				# shot as soon as the pilot advances down the ramp.
				var ahead := at+Vector3.UP*.6-Vector3.BACK*signf(base.z)*5.
				if q.body.ray(eye,ahead).is_empty(): exit_exposure += 1
		if fallback and exposure >= deck_exposure: continue
		if fallback and exposure: risk += exit_exposure*16.
		if risk < least:
			if not fallback: deck_exposure = exposure
			best_exposure = exposure
			best = at
			least = risk
	if best_exposure > 0:
		return _sheltered_return(p,best)
	return best

# When rifles cover both faces of the launch wall, the deck itself can
# screen a ground-level return. Overcharge needs room to clear the tunnel.
func _sheltered_return(p: Dictionary, fallback: Vector3) -> Vector3:
	var body: Pilot = p.body
	var side := signf(BASES[p.team].z)
	var width := 30.5 if body.arena_id == Pilot.Arena.Catalog.OVERCHARGE else 21.5
	var best := fallback
	var clearance := 0.
	for i in 4:
		var lane: int = (p.slot_id-1+i)%4
		var x := (width+1.5*(lane >> 1))*(1 if lane%2 == 0 else -1)
		var at := Vector3(x*side,.903,BASES[p.team].z)
		if body.out_of_bounds(at): continue
		var floor_hit := body.ray(at+Vector3.UP,at-Vector3.UP)
		if floor_hit.is_empty() or absf(floor_hit.position.y) > .05: continue
		# A ray inside Avalanche's snowbank can still hit the buried floor.
		# Count initial overlaps and sweep to standing height if killed crouching.
		if body.test_move(Transform3D(Basis.IDENTITY,at),Vector3.UP*body.stance_drop,null,body.safe_margin,true): continue
		# Prefer a different return site, but never rule out the only free
		# covered lane just because the pilot died there on a prior life.
		var space := maxf(1.,at.distance_to(p.death_site))
		for other in players.values():
			if other.id == p.id or not other.alive or not other.body: continue
			space = minf(space,at.distance_to(other.body.position))
			if other.team == p.team: continue
			var eye: Vector3 = other.body.position+other.body.eye_offset
			if body.ray(eye,at+Vector3.UP*.75).is_empty():
				space = 0.
				break
		if space >= 1. and space > clearance:
			clearance = space
			best = at
	return best

func ready_kit(p: Dictionary):
	p.spawn_id = p.get("spawn_id",0)+1
	p.role = p.next
	if p.has("next_loadout"):
		p.loadout = p.next_loadout
		p.erase("next_loadout")
	combat.spawn(p)
	p.body.combat_role = p.role

func _spawn(p: Dictionary):
	var body: Pilot = p.body
	p.alive = true
	p.respawn = 0
	p.due = body == null
	if p.due:
		return
	ready_kit(p)
	body.team_mode = true
	body.disabled = false
	body.safe = not settings.impact
	body.spawn = p.practice_spawn if p.has("practice_spawn") else _deck_spawn(p)
	body.continuous = settings.continuous
	body.reset()
	body.forward_blast = false
	body.step_event = ""

static func aim_direction(yaw: float, pitch: float) -> Vector3:
	return -(Basis(Vector3.UP,yaw)*Basis(Vector3.RIGHT,pitch)).z

func aim(id: int, yaw: float, pitch: float):
	if id in players:
		players[id].look = aim_direction(yaw,pitch)

func action(id: int, command: String, data: Dictionary) -> String:
	if command in HOST_ACTIONS:
		return _host_action(command,data)
	if not armed or not id in players:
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
			var choices: Dictionary = p.get("next_loadout",p.loadout).duplicate()
			choices.merge(Assets.valid_loadout(data),true)
			if phase in INSTANT_LOADOUT_PHASES and p.alive:
				p.erase("next_loadout")
				combat.switch_role(p,choices)
			elif Assets.valid_loadout(choices,true) != Assets.valid_loadout(p.loadout,true):
				p.next_loadout = choices
			else:
				p.erase("next_loadout")
		_:
			if phase in ["break","result"] or not p.alive or not p.body:
				return "Spectating"
			if phase != "sandbox" and command == "practice":
				return "Practice only"
			return combat.queue(p,command,data)
	return ""

func _configure(data: Dictionary) -> String:
	var next := settings.duplicate()
	for key in data:
		if not settings.has(key) or typeof(data[key]) != typeof(settings[key]):
			return "Invalid setting"
		next[key] = data[key]
	if next.mode not in MODES:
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
		combat.reset()
		sightings.clear()
		carriers = [0,0]
		for p in players.values():
			p.team = i
			p.alive = true
			p.respawn = 0
			p.body.hammer = false
			p.body.team_mode = false
			p.body.spawn = Pilot.Arena.START + Vector3(3,0,4)*i
			p.body.disabled = false
			p.body.frozen = false
			p.body.motion_rate = 1.
			p.body.armored = false
			p.body.healing_blocked = false
			p.body.continuous = false
			p.body.safe = not settings.impact
			p.body.reset()
			ready_kit(p)
			i += 1
		phase = "pursuit"
		result = ""
		end_reason = ""
		winning_team = -1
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
		p.captures = 0
		p.deaths = 0
	wins = [0,0]
	_round()
	return ""

func _round():
	round_id += 1
	sightings.clear()
	carriers = [0,0]
	hill_ticks = [0,0]
	hill_owner = -1
	# Elimination rounds start with the same resources as a fresh match.
	# Individual LTS and flag returns still use the ordinary spawn rules.
	combat.reset()
	result = ""
	end_reason = ""
	winning_team = -1
	pool = [0,0]
	timer = 0 if phase == "sandbox" else settings.duration*60
	for p in players.values():
		if phase == "live" and settings.mode == "lts":
			pool[p.team] += settings.respawns
		p.erase("death_site")
		_spawn(p)

func _report_death(p: Dictionary):
	if not p.has("death"):
		# Impacts and contact cannot take the last HP. Never reuse an earlier hit.
		var cause := "Eliminated"
		if p.body.boundary_death or p.body.boundary_expired(): cause = "Out of bounds"
		elif p.body.boosted and p.body.boost_cost > 0: cause = "Boost cost"
		p.death = {"cause":cause,"overkill":maxi(0,roundi(-p.body.hp))}
	pilot_died.emit(p)

func _death(p: Dictionary):
	# Any elimination during this life rewards the pilot who completed the lock.
	if p.marked > 0:
		for owner in players.values():
			var mark: Dictionary = owner.marks.get(p.id,{})
			if mark and owner.team == p.mark_team and mark.spawn == p.spawn_id and mark.until > combat.combat_tick:
				owner.mark_cd = ceili(owner.mark_cd * .5)
				owner.marks.erase(p.id)
		p.marked = 0
	combat.Mirage.discard(p)
	combat.clear_coins(p)
	combat.clear_mines(p)
	p.body.hammer = false
	p.alive = false
	p.deaths += 1
	p.death_site = p.body.position
	_report_death(p)
	p.body.disabled = true
	if phase == "sandbox" or settings.mode == "ctf" or settings.mode in TIMED:
		p.respawn = 180
	elif phase == "live" and pool[p.team] > 0:
		pool[p.team] -= 1
		p.respawn = 180

# Deaths and disconnects return flags before contacts. Resolve all steals
# before scoring, so a same-tick steal always denies the capture.
func _flags():
	for team in 2:
		var carrier: Dictionary = players.get(carriers[team],{})
		if team in combat.loose_hammers or carrier.is_empty() or not carrier.alive or not carrier.body:
			carriers[team] = 0
	# Defenders win simultaneous touches on a dropped hammer.
	for p in players.values():
		if not p.alive or not p.body: continue
		var home: Dictionary = combat.loose_hammers.get(p.team,{})
		if home and home.landed and _touches_hammer(p,home):
			combat.loose_hammers.erase(p.team)
	var pickups := [0,0]
	for p in players.values():
		if not p.alive or not p.body: continue
		var enemy: int = 1-p.team
		if carriers[enemy]: continue
		var loose: Dictionary = combat.loose_hammers.get(enemy,{})
		if loose:
			if not loose.landed or not _touches_hammer(p,loose): continue
			if loose.owner == p.id and loose.ticks > combat.RETURN_TICKS-24: continue
		elif p.body.position.distance_to(BASES[enemy]) > 4:
			continue
		# Reconnecting changes peer IDs and iteration order, but not slots.
		if not pickups[enemy] or p.slot_id < players[pickups[enemy]].slot_id:
			pickups[enemy] = p.id
	for team in 2:
		if pickups[team]:
			combat.loose_hammers.erase(team)
			carriers[team] = pickups[team]
			combat.equip_hammer(players[pickups[team]])
	for team in 2:
		var enemy: int = 1-team
		if carriers[team] or team in combat.loose_hammers: continue
		var scorer: Dictionary
		if carriers[enemy]:
			scorer = players[carriers[enemy]]
			var at: Vector3 = scorer.body.position
			if not touches_capture_zone(team,at,at): continue
			scorer.body.hammer = false
			carriers[enemy] = 0
		elif enemy in combat.loose_hammers:
			var hammer: Dictionary = combat.loose_hammers[enemy]
			var at: Vector3 = hammer.position
			var previous: Vector3 = at if hammer.landed else hammer.get("previous",at)
			if not touches_capture_zone(team,previous,at): continue
			scorer = players.get(hammer.owner,{})
			combat.loose_hammers.erase(enemy)
		else:
			continue
		wins[team] += 1
		if scorer: scorer.captures += 1

# Clip the path to the deck's vertical band before checking the floor circle.
# A fast throw can cross the rim between two physics samples.
static func touches_capture_zone(team: int, start: Vector3, end: Vector3) -> bool:
	var ceiling := DECK_Y + CAPTURE_HEIGHT
	if maxf(start.y,end.y) < DECK_Y or minf(start.y,end.y) > ceiling: return false
	var motion := end-start
	if not is_zero_approx(motion.y):
		var low := (DECK_Y-start.y)/motion.y
		var high := (ceiling-start.y)/motion.y
		end = start + motion*clampf(maxf(low,high),0.,1.)
		start += motion*clampf(minf(low,high),0.,1.)
	var base: Vector3 = BASES[team]
	var a := Vector2(start.x-base.x,start.z-base.z)
	var b := Vector2(end.x-base.x,end.z-base.z)
	var nearest := a if a == b else Geometry2D.get_closest_point_to_segment(Vector2.ZERO,a,b)
	return nearest.length_squared() <= CAPTURE_RADIUS*CAPTURE_RADIUS

static func capture_locked(state: Dictionary, team: int) -> bool:
	return state.carriers[team] != 0 or team in state.get("hammers",{})

func _touches_hammer(p: Dictionary, hammer: Dictionary) -> bool:
	return p.body.position.distance_to(hammer.position) <= 3. and not p.body.ray(p.body.position,hammer.position)

func _hill():
	var present := [false,false]
	for p in players.values():
		if not p.alive or not p.body: continue
		var at: Vector3 = p.body.position
		if at.y >= 0 and at.y <= 8 and Vector2(at.x,at.z).length() <= HILL_RADIUS:
			present[p.team] = true
	hill_owner = -2 if present[0] and present[1] else present.find(true)
	if hill_owner >= 0:
		hill_ticks[hill_owner] += 1
		wins[hill_owner] = floori(hill_ticks[hill_owner]/60.)

func _resolve():
	var counts := _counts()
	var score: Array = counts.effective
	if settings.mode in TIMED:
		if settings.mode == "hill": _hill()
		score = wins
		if timer and counts.size.min() > 0: return
	elif settings.mode == "ctf":
		_flags()
		score = wins
		if timer and score.max() < 3 and counts.size.min() > 0: return
	elif score.min() > 0:
		if timer > 0 or phase == "sudden":
			return
		if settings.mode == "lts" and score[0] == score[1]:
			pool = [0,0]
			phase = "sudden"
			return
	if counts.size.min() == 0: end_reason = "Team left"
	elif settings.mode == "ctf" and score.max() >= 3: end_reason = "Capture limit"
	elif phase == "sudden": end_reason = "Sudden death"
	elif not timer: end_reason = "Time expired"
	else: end_reason = "Elimination"
	phase = "result"
	timer = 0
	var winner := int(score[1]>score[0])
	var tie: bool = score[0] == score[1]
	winning_team = -1 if tie else winner
	result = "Draw" if tie else TEAM_NAMES[winner]+" wins"
	if settings.mode == "elimination" and counts.size.min() > 0:
		if not tie:
			wins[winner] += 1
		if wins.max() < 5:
			phase = "break"
			timer = 300
			result = "Replay tied round" if tie else TEAM_NAMES[winner]+" wins round"
	if phase == "result":
		final_mode = settings.mode
		final_score = (counts.effective if final_mode == "lts" else wins).duplicate()
	for p in players.values():
		if p.body:
			p.body.disabled = true
		elif phase == "result":
			players.erase(p.id)

func before_tick():
	if not armed or phase == "result":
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

# A team shares last known positions. Only direct observers get a rim.
func update_sightings():
	sight_tick += 1
	if sight_tick % 3: return
	var roster := players.values()
	# The Free World lineup can have forty pilots on one team. Build each
	# opposing list once, keeping the original order within the team.
	var rivals := [[],[]]
	for p in roster:
		if p.body and p.alive: rivals[1-p.team].append(p)
	for viewer in roster:
		if not viewer.body or not viewer.alive:
			sightings.erase(viewer.id)
			continue
		var seen: Dictionary = sightings.get(viewer.id,{})
		sightings[viewer.id] = seen
		var eye: Vector3 = viewer.body.position + viewer.body.eye_offset
		for id in seen.keys():
			var other: Dictionary = players.get(id,{})
			if not other or other.team==viewer.team or not other.body or not other.alive:
				seen.erase(id)
		for target in rivals[viewer.team]:
			var at: Vector3 = target.body.position
			if not viewer.blind and target.id not in viewer.obscured and viewer.look.dot(eye.direction_to(at)) >= 0.6 and viewer.body.ray(eye,at).is_empty():
				seen[target.id] = {"at":at,"tick":sight_tick}
			elif seen.has(target.id) and sight_tick-seen[target.id].tick >= MEMORY_TICKS:
				seen.erase(target.id)

func share_sightings(state: Dictionary, id: int, shared := {}):
	state.sightings = {}
	state.outlines = {}
	if not players.has(id): return
	var side: int = players[id].team
	if shared:
		if side in shared.sightings:
			state.sightings = shared.sightings[side]
			state.outlines = shared.outlines.get(id,{})
			return
		shared.sightings[side] = state.sightings
	for observer in sightings:
		if not players.has(observer) or players[observer].team != side: continue
		var outline := {}
		if shared: shared.outlines[observer] = outline
		if observer == id: state.outlines = outline
		for target in sightings[observer]:
			if not players.has(target) or players[target].team == side: continue
			var contact: Dictionary = sightings[observer][target]
			var alpha := clampf(1.0-(sight_tick-contact.tick)/float(MEMORY_TICKS),0,1)
			if shared or observer == id: outline[target] = alpha
			if alpha > state.sightings.get(target,{}).get("alpha",0):
				state.sightings[target] = {"position":contact.at,"alpha":alpha}

func after_tick():
	if not armed or phase in ["result","break"]:
		return
	combat.after()
	if phase in ["pursuit","explore","trial"]:
		for p in players.values():
			if not p.body: continue
			# The movement step already resets falls and impact deaths.
			if p.body.hp <= 0:
				p.body.deaths += 1
				p.body.reset()
				p.body.step_event = "death"
			if p.body.step_event == "death": _report_death(p)
			if p.body.step_event in ["reset","death"]: ready_kit(p)
		return
	# Allocate the last return by stable slot, independent of reconnect order.
	var fallen := []
	for id in players:
		var p: Dictionary = players[id]
		if p.alive and p.body and (p.body.hp <= 0 or p.body.boundary_expired()):
			fallen.append(p)
	if fallen.size() > 1: fallen.sort_custom(func(a,b): return a.slot_id < b.slot_id)
	for p in fallen: _death(p)
	update_sightings()
	if phase != "sandbox":
		timer = maxi(0,timer-1)
		_resolve()

func public_roster() -> Dictionary:
	var rows := {}
	for p: Dictionary in players.values():
		rows[p.id] = {
			"team":p.team,"slot_id":p.slot_id,"role":p.role,"next":p.next,
			"online":p.body != null,"alive":p.alive,"grace":p.grace/60.0,
			"respawn":p.respawn/60.0,"kills":p.kills,"deaths":p.deaths,
		}
		if phase == "result" and final_mode == "ctf":
			rows[p.id].captures = p.captures
		combat.describe_combat(p,rows[p.id])
	return rows

func _header() -> Dictionary:
	var state := _counts()
	if combat.loose_hammers:
		state.hammers = {}
		for team in combat.loose_hammers:
			var hammer: Dictionary = combat.loose_hammers[team]
			state.hammers[team] = {"position":hammer.position,"landed":hammer.landed,"ticks":hammer.ticks}
	if settings.mode == "hill": state.hill_owner = hill_owner
	if phase == "result":
		state.final_mode = final_mode
		state.final_score = final_score.duplicate()
	return state

func _round_state() -> Dictionary:
	return {"active":active,"armed":armed,"phase":phase,"settings":settings.duplicate(),
		"carriers":carriers.duplicate(),"timer":timer/60.0,"pool":pool.duplicate(),"wins":wins.duplicate(),
		"result":result,"end_reason":end_reason,"winning_team":winning_team}

func broadcast_views() -> Dictionary:
	var shared := {"header":_header(),"round":_round_state(),"orbs":[],"owned":{},"mines":{},
		"scans":combat.scan_contacts(),"barriers":combat.Autocannon.snapshot(combat.barriers),
		"sightings":{},"outlines":{}}
	for orb: Dictionary in combat.orbs:
		if orb.kind == "Mine": shared.mines[orb.owner] = shared.mines.get(orb.owner,0)+1
		if orb.kind == "Disc" or (orb.kind == "Mine" and orb.landed):
			shared.owned.get_or_add(orb.owner,[]).append(shared.orbs.size())
		shared.orbs.append(_orb_state(orb,false,-1))
	return shared

func state_for(id: int, rows: Dictionary = {}, motion_tick := -1, shared := {}) -> Dictionary:
	var state: Dictionary = shared.header.duplicate() if shared else _header()
	share_sightings(state,id,shared)
	state.merge(combat.scan_state(players.get(id,{}),shared))
	for target in state.contacts: state.outlines[target] = 1.0
	state.merge(shared.round if shared else _round_state())
	# Literal keys preserve the String tags and field order on the wire.
	state.merge({"players":rows if rows else public_roster(),"me":{},"clouds":[],"orbs":[]})
	if players.has(id):
		var p: Dictionary = players[id]
		state.me = combat.private_state(p,shared.mines.get(id,0) if shared else -1)
		if not p.alive and p.has("death"): state.me.death = p.death.duplicate()
		state.me.spawn_id = p.get("spawn_id",0)
		if p.has("kit_revision"): state.me.kit_revision = p.kit_revision
		if p.has("next_loadout"): state.me.loadout_pending = true
	# Following a teammate uses their line of sight, never the dead
	# pilot's last location. Only send visibility for eligible cameras.
	var viewer: Dictionary = players.get(id,{})
	if viewer and not viewer.alive:
		state.me.vision = {}
		for ally in players.values():
			if ally.team == viewer.team and ally.alive and ally.body:
				state.me.vision[ally.slot_id] = {"blind":ally.smoke_blind/60.,"flash":ally.flash/60.,
					"smoked":ally.smoked.duplicate(),"obscured":ally.obscured.duplicate()}
	for cloud in combat.clouds:
		state.clouds.append({"own":cloud.get("owner",0)==id,"position":cloud.position,"team":cloud.team,
			"time":cloud.time/60.0,"radius":cloud.radius})
		if state.me.has("vision"):
			var owner: Dictionary = players.get(cloud.get("owner",0),{})
			if owner and owner.team == viewer.team: state.clouds.back().owner_slot = owner.slot_id
		if cloud.has("decoy"):
			var decoy: Dictionary = cloud.decoy.duplicate()
			decoy.owner = cloud.owner
			state.clouds.back().decoy = decoy

	if shared:
		state.orbs = shared.orbs
		if id in shared.owned:
			state.orbs = state.orbs.duplicate()
			for index in shared.owned[id]:
				state.orbs[index] = _orb_state(combat.orbs[index],true,motion_tick)
	else:
		for orb: Dictionary in combat.orbs: state.orbs.append(_orb_state(orb,orb.get("owner",0) == id,motion_tick))
	return state

func _orb_state(orb: Dictionary, own: bool, motion_tick: int) -> Dictionary:
	if orb.kind=="Mine" and orb.landed:
		return {"kind":"Mine","position":orb.position,"team":orb.team,"own":own,
			"landed":true,"normal":orb.normal,"armed":not orb.arm,"hp":orb.hp}
	var row := {"position":orb.position,"team":orb.team,"kind":orb.kind,"velocity":orb.velocity,"trail":orb.trail.duplicate()}
	if orb.kind=="Wave": row.axis = orb.axis
	if orb.kind in ["Grenade","Mine"]:
		row.landed = orb.landed
		row.spin = orb.spin
	if orb.kind=="Disc":
		row.hp = orb.hp
		row.own = own
		row.yaw = orb.yaw
		row.age = orb.get("age",0)/60.
		row.ready = combat.disc_ready(orb)
		if orb.has("rest_normal"): row.rest_normal = orb.rest_normal
		elif own:
			row.previous = orb.get("previous",orb.position)
			if motion_tick>=0: row.motion_tick = motion_tick
	return row
