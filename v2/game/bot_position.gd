extends RefCounted

# Per-pilot observations and short, reversible changes of firing position.
# Only the observer supplies contacts. A route vote never creates a target.
const Pilot = preload("res://pilot.gd")
const Combat = preload("res://team_combat.gd")
const Teams = preload("res://team_match.gd")
const HALF_LIFE := 20 * 60
const APPROACH_GAP := 90
const HISTORY := 12
const UNKNOWN := {"pattern":"unknown","confidence":0.,"approach":Vector3.ZERO,"count":0}

var _entries: Array[Dictionary] = []
var _tracks := {}
var _time := 0
var _clouds := []
var _allies := []
var _shot := -1
var _hit := -1
var _incoming := -1
var _exposed := Vector3.INF
var _exposed_until := 0
var _pick := Vector3.INF
var _focus := Vector3.INF
var _next_pick := 0
var _next_watch := 0
var _watch := Vector3.INF
var _job := ""

func reset(retain_habits := false):
	if retain_habits:
		# Start the next round with the equivalent of one half-life of
		# extra uncertainty. Keep broad entrances, never current tracks.
		for sample in _entries:
			sample.tick -= _time + HALF_LIFE
	else:
		_entries.clear()
	_tracks.clear()
	_time = 0
	_clouds = []
	_allies = []
	_shot = -1
	_hit = -1
	_incoming = -1
	_exposed = Vector3.INF
	_exposed_until = 0
	_pick = Vector3.INF
	_focus = Vector3.INF
	_next_pick = 0
	_next_watch = 0
	_watch = Vector3.INF
	_job = ""

func set_clouds(clouds: Array):
	_clouds = clouds

func set_allies(positions: Array):
	_allies = positions

func observe(tick: int, enemy: int, position: Vector3, velocity: Vector3, origin: Vector3):
	_time = tick
	if not enemy: return
	var track: Dictionary = _tracks.get(enemy,{})
	if not track or tick-track.last >= APPROACH_GAP:
		# A brief peek or a switch to another target isn't a new attack.
		# Snap the entrance to a broad lane so the last precise contact
		# cannot survive a respawn or masquerade as an enemy position.
		var lane := (position-Vector3.UP).snapped(Vector3(8,4,8))+Vector3.UP
		var sample := {"enemy":enemy,"tick":tick,"lane":lane,"pattern":"lane"}
		_entries.append(sample)
		if _entries.size() > HISTORY: _entries.pop_front()
		track = {"sample":sample}
		_tracks[enemy] = track
		_next_watch = 0
	track.last = tick
	track.velocity = velocity
	# The first sample after acquisition often has no velocity estimate.
	var entry: Dictionary = track.sample
	var age: int = tick-entry.tick
	if age > 24: return
	var high := position.y > origin.y+5.
	var inbound := velocity.dot(position.direction_to(origin))
	if high and velocity.y < -6.: entry.pattern = "dive"
	elif inbound > 13.: entry.pattern = "rush"
	elif absf(velocity.dot(position.direction_to(origin).cross(Vector3.UP))) > 10.: entry.pattern = "flank"
	elif high and age >= 12 and velocity.length() < 2.: entry.pattern = "perch"

func read(tick: int, enemy := 0) -> Dictionary:
	# One prior vote for the most likely entrance and one for alternatives.
	# Recent evidence wins ties. Contradictory sightings reduce confidence.
	var lanes := {}
	var total := 0.
	var best := 0.
	var result := UNKNOWN
	for i in range(_entries.size()-1,-1,-1):
		var sample := _entries[i]
		if enemy and sample.enemy != enemy: continue
		var age: int = tick-sample.tick
		if age > HALF_LIFE*3: break
		var weight := pow(.5,float(age)/HALF_LIFE)
		var lane: Vector3 = sample.lane
		if lane not in lanes:
			lanes[lane] = {"approach":lane,"count":0,"weight":0.,"patterns":{}}
		var vote: Dictionary = lanes[lane]
		vote.patterns[sample.pattern] = vote.patterns.get(sample.pattern,0.)+weight
		vote.count += 1
		vote.weight += weight
		total += weight
		if vote.weight > best:
			best = vote.weight
			result = vote
	if not total: return UNKNOWN
	# Repeating the entrance alone doesn't count as repeating a dive.
	var pattern := "lane"
	for kind in result.patterns:
		if result.patterns[kind] >= best*.60:
			pattern = kind
			break
	return {"pattern":pattern,"approach":result.approach,"count":result.count,"confidence":(best+1.)/(total+2.)}

func _clear(p: Dictionary, eye: Vector3, crossing: Vector3) -> bool:
	if p.body.ray(eye,crossing): return false
	# Same owner exemption and solid-wall clipping as TeamCombat._smoke.
	for cloud in _clouds:
		if cloud.get("own",false) or cloud.get("owner",0) == p.id: continue
		var near := Geometry3D.get_closest_point_to_segment(cloud.position,eye,crossing)
		if near.distance_to(cloud.position) < cloud.radius and not p.body.ray(cloud.position,near):
			return false
	for ally: Vector3 in _allies:
		if ally.is_equal_approx(p.body.position): continue
		var near := Geometry3D.get_closest_point_to_segment(ally,eye,crossing)
		if absf(near.y-ally.y)<1. and Vector2(ally.x-near.x,ally.z-near.z).length()<.6:
			return false
	return true

func can_cover(p: Dictionary, crossing: Vector3) -> bool:
	if not p.alive or not p.body or not crossing.is_finite(): return false
	var body: Pilot = p.body
	if body.hp<=0 or body.hammer or body.tool_equipped or body.disabled or body.frozen or body.controlling_rocket(): return false
	if p.freeze or p.blind or p.reload or p.windup or p.casting or p.salvo or p.cooldown > 1: return false
	if p.blocking or p.dash or p.swing or p.beacon_loaded: return false
	var kit := Combat.weapon_kit(p)
	if not p.ammo[p.slot] or kit.name in ["Katana","Twin Fang"] or (p.mine_loaded and not p.slot): return false
	var eye := body.position+body.eye_offset
	var delta := crossing-eye
	var distance := delta.length()
	if distance < 1. or distance>=90. or p.look.dot(delta) < distance*.90: return false
	var reach: float = kit.reach
	if kit.name == "Minigun" and p.charging+1<Combat.SPIN_START: return false
	if kit.name == "Shotgun":
		if not p.charging: return false
		reach = lerpf(reach,kit.charged_reach,clampf(float(p.charging)/Combat.CHARGE_TICKS,0.,1.))
	if distance > reach: return false
	if kit.name in ["Rocket launcher","Demolisher","Autocannon"]:
		var radius := Pilot.Utility.DAMAGE_RADIUS
		if kit.name == "Demolisher": radius = Combat.Demolisher.SPLASH
		if kit.name == "Autocannon": radius = Combat.Autocannon.SPLASH
		if distance < radius: return false
		for ally: Vector3 in _allies:
			if ally.distance_to(crossing) < radius: return false
	return _clear(p,eye,crossing)

func _feedback(p: Dictionary, tick: int):
	# Only precision hitscan resolves immediately. Missing a projectile
	# receipt while a rocket or pellet is in flight says nothing about aim.
	var missed: bool = _shot >= 0 and _shot != p.shot_seq and _hit == p.hit_seq \
		and p.has("shot") and p.shot[Combat.Shot.KIND] in ["Sniper","Marksman rifle","Revolver"]
	# Pellets or a stream of hits at the same spot need only one new search.
	var struck: bool = _incoming >= 0 and _incoming != p.incoming_seq
	if missed or (struck and (tick>=_exposed_until or p.body.position.distance_to(_exposed)>2.)):
		_exposed = p.body.position
		_exposed_until = tick+90
		_next_pick = 0
	_shot = p.shot_seq
	_hit = p.hit_seq
	_incoming = p.incoming_seq

# Local shifts need a supported return path. Reject gaps, abrupt steps,
# launch channels and obstacles that a center ray could miss.
func _step(body: Pilot, offset: Vector3) -> Vector3:
	var end := body.position+offset
	if offset.is_zero_approx(): return end
	for k in [.5,1.]:
		var at: Vector3 = body.position+offset*k
		var floor_hit := body.ray(at,at-Vector3.UP*1.25)
		if not floor_hit or floor_hit.normal.y < .8: return Vector3.INF
		at.y = floor_hit.position.y+.904
		if body.out_of_bounds(at): return Vector3.INF
		for pad: Vector3 in body.channels:
			if Pilot.Arena.in_channel(at,pad,body.lower_limit == -1.): return Vector3.INF
		if k == 1.: end.y = at.y
	var from := body.global_transform.translated(Vector3.UP*.03)
	if body.test_move(from,end-body.position): return Vector3.INF
	return end

func _inside_hill(at: Vector3, margin := 0.) -> bool:
	return at.y >= 0. and at.y <= 8. and Vector2(at.x,at.z).length() <= Teams.HILL_RADIUS-margin

func _select(p: Dictionary, tick: int, focus: Vector3, intent: Dictionary, enemy: int, difficulty: int) -> Vector3:
	var body: Pilot = p.body
	var origin := body.position
	var axis := (focus-origin).slide(Vector3.UP).normalized()
	var side := axis.cross(Vector3.UP)*float(intent.get("lane",1.))
	var anchor: bool = intent.get("mode","") == "hill" and _inside_hill(origin)
	var best := -INF
	var chosen := Vector3.INF
	var desired := 12. if p.role == "Rogue" else (22. if p.role == "Operator" else 38.)
	if p.role == "Hacker" and p.slot: desired = 14.
	if p.role == "Operator" and Combat.weapon_kit(p).name == "Autocannon": desired = 28.
	if p.role == "Rogue" and p.body.fang_drawn and not p.grab_cd: desired = 6.
	desired *= [.75,.90,1.][difficulty]
	desired = intent.get("spacing",desired)
	var velocity: Vector3 = _tracks.get(enemy,{}).get("velocity",Vector3.ZERO)
	# Test the current shot and four short steps. A weaker shot at a fast
	# crossing favours a view along the lane, where less tracking is needed.
	for offset: Vector3 in [Vector3.ZERO,side*2.7,-side*2.7,axis*2.7,-axis*2.7]:
		var at := _step(body,offset)
		if not at.is_finite(): continue
		if anchor and not _inside_hill(at,.6): continue
		var eye := at+body.eye_offset
		var distance := eye.distance_to(focus)
		if distance < 2. or not _clear(p,eye,focus): continue
		var score := 1. - clampf(absf(distance-desired)/desired,0.,1.)
		var crossing := velocity.slide(eye.direction_to(focus)).length()
		score -= clampf(crossing/25.,0.,1.)*[1.,.75,.5][difficulty]
		if offset.is_zero_approx(): score += .23
		# Prefer an exposed head over an exposed torso. A solid edge near
		# either shoulder also gives the pilot somewhere to break contact.
		if body.ray(at-Vector3.UP*.2,focus): score += .65
		if body.ray(eye,eye+side*1.6) or body.ray(eye,eye-side*1.6): score += .34
		if tick < _exposed_until and at.distance_to(_exposed)<2.: score -= 1.4
		if score > best:
			best = score
			chosen = at
	return chosen

func choose(p: Dictionary, tick: int, intent: Dictionary, goal: Vector3, waypoint: Vector3, contact: Vector3, enemy: int, difficulty: int) -> Dictionary:
	_time = tick
	_feedback(p,tick)
	var body: Pilot = p.body
	var job: String = intent.get("job","")
	var angle: bool = intent.get("hold",false) or intent.get("angle",false) or job in ["watch","cover","anchor","defend","support"]
	var moving: bool = intent.get("air",false) or intent.get("press",false) or intent.get("evade",false)
	if not angle or moving or body.hammer or p.freeze or p.blind or not body.ground or body.tethered or intent.get("wait",false) or intent.get("assigned",false):
		_pick = Vector3.INF
		_next_pick = 0
		return {}
	var origin := body.position
	var assigned: Vector3 = intent.get("point",waypoint)
	if enemy and p.role == "Rogue" and not p.slot and origin.distance_to(contact)<11.: return {}
	# Seeing a target en route doesn't excuse stopping short of a score.
	if intent.get("mode","") == "hill" and not _inside_hill(origin) and _inside_hill(goal): return {}
	if origin.distance_to(assigned)>8. and (not enemy or intent.has("point") or waypoint != goal): return {}
	var focus: Vector3 = contact if enemy else intent.get("focus",Vector3.INF)
	if not enemy and tick >= _next_watch:
		_next_watch = tick+30
		var evidence := read(tick)
		_watch = evidence.approach if evidence.count >= 2 and evidence.confidence >= .60 else Vector3.INF
	if not enemy and _watch.is_finite() and job != "cover": focus = _watch
	if not focus.is_finite() or origin.distance_to(focus)<5.: return {}
	if tick >= _next_pick or _job != job:
		_pick = _select(p,tick,focus,intent,enemy,difficulty)
		_next_pick = tick+24
		_focus = focus
		_job = job
	if not _pick.is_finite() or _focus.distance_to(focus)>12. or origin.distance_to(_pick)>4.: return {}
	if origin.distance_to(_pick) > .8:
		return {"waypoint":_pick,"hold":false,"ground":true}
	var choice := {"hold":true,"ground":true}
	if not enemy: choice.watch = focus
	return choice
