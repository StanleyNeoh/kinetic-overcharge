extends RefCounted

# All enemy positions below are observations. Only combat resolves the
# actual swept victims or which head a ricochet reaches.
const Pilot = preload("res://pilot.gd")
const Combat = preload("res://team_combat.gd")
const UP := Vector3.UP
const REPORT_LIFE := 90

var _report := 0
var _since := 0
var _last := -1000
var _at := Vector3.ZERO
var _second := Vector3.ZERO
var _first := Vector3.ZERO
var _redirect := -1
var _until := 0
var _throw := Vector3.ZERO
var _throw_until := 0
var _retry := 0
var _refund := -1
var _hit := -1
var _follow := 0
var _claims := []
var _marked := {}

enum State { READY, FLASH, EVADE, STRIKE, FAN }
var state := State.READY
var _victim := 0
var _deadline := 0

func _claimed(kind: String, target: int) -> bool:
	for claim in _claims:
		if claim.kind==kind and claim.target==target: return true
	return false

func _afterimage(teams, p: Dictionary, bot) -> Dictionary:
	var body: Pilot = p.body
	if p.evade_cd or not body.ground or bot.intent.get("assigned",false) or bot.intent.job in ["anchor","escort","cover","withdraw"]: return {}
	var right: Vector3 = p.look.cross(UP).normalized()
	var lane := 1 if bot.intent.get("lane",1.)>0 else -1
	for side in [lane,-lane]:
		var travel: Vector3 = right*side*Combat.AFTERIMAGE_DISTANCE
		var end := body.position+travel
		if body.test_move(body.global_transform,travel) or _ally_on_path(teams,p,body.position,end,1.5): continue
		if bot.intent.mode=="hill" and _inside(body.position) and not _inside(end): continue
		if body.out_of_bounds(end) or not body.ray(end,end-UP*2.): continue
		return {"action":"sidearm_alt","label":"afterimage","data":{"x":side*100,"y":0}}
	return {}

func _intercept(teams, p: Dictionary, bot, visible: bool) -> Dictionary:
	var body: Pilot = p.body
	var distance := body.position.distance_to(bot.contact)
	var mobile: bool = not bot.intent.get("wait",false) and bot.intent.job not in ["anchor","cover","withdraw","escort"] and not (bot.intent.job=="steal" and bot.intent.get("press",false))
	if body.vault_ticks or p.catch_window: return {"slot":0,"busy":true}
	if not visible or bot.target!=_victim or bot.tick>_deadline:
		state = State.READY
	if not visible: return {}
	if state==State.FLASH:
		state = State.READY
		if p.pulse_cd and p.slot:
			var dodge := _afterimage(teams,p,bot)
			if dodge:
				state = State.EVADE
				return dodge
	if state==State.EVADE and body.evade_ticks: return {"slot":1}
	if p.slot and p.loadout.get("revolver")!="Frontier" and not p.pulse_cd and bot.facing_us and distance<14.5 \
			and not _claimed("flash",bot.target) and not teams.combat.covered(p,body.position+body.eye_offset,bot.contact):
		state = State.FLASH
		_victim = bot.target
		_deadline = bot.tick+18
		return {"slot":1,"action":"ability2","direct":true,"label":"flash",
			"claim":{"kind":"flash","at":body.position,"focus":bot.contact,"target":bot.target}}
	if p.loadout.get("katana")!="Twin Fang" or p.reload or p.salvo: return {}
	if mobile and not p.vault_cd and not _claimed("vault",bot.target) and distance>=4.:
		var vault := _vault(teams,p,bot,distance)
		if vault: return vault
	if distance<=Combat.TWIN_FANG.reach:
		state = State.STRIKE
		return {"slot":0}
	if state==State.STRIKE: state = State.READY
	return {}

# Try both flanks using only the last visible sample and the actual capsule.
# Leave room to brake after crossing. Never vault off an objective or a ledge.
func _vault(teams, p: Dictionary, bot, distance: float) -> Dictionary:
	var body: Pilot = p.body
	var speed := maxf(Pilot.VAULT_SPEED,body.velocity.length())
	var reach := speed*Pilot.DT*Pilot.VAULT_TICKS
	if distance>reach-.5 or reach>24. or body.evade_ticks or body.tethered: return {}
	var to: Vector3 = bot.contact+bot.aim_error+bot.observed_velocity*(distance/speed)-body.position
	if absf(to.y)>2.5 or absf(to.y)>to.length()*.45 or to.length()>reach: return {}
	if body.ground: to.y = maxf(0.,to.y)
	var aim := to.normalized()
	var end := body.position+aim*reach
	var stop := end+aim*speed*speed/(2.*Pilot.GROUND_ACCEL)
	if body.out_of_bounds(stop) or (bot.intent.mode=="hill" and _inside(body.position) and not _inside(stop)): return {}
	var ground := body.ray(stop+UP*.5,stop-UP*(3. if body.ground else 16.))
	if not ground or ground.normal.y<.7: return {}
	var lane := 1 if bot.intent.get("lane",1.)>0 else -1
	for side in [lane,-lane]:
		var start := body.global_transform
		var clear := true
		for section in range(1,6):
			var point := stop
			if section<=4:
				var tick := roundi(Pilot.VAULT_TICKS*section/4.)
				point = body.position+aim*speed*Pilot.DT*tick+Pilot.cut_offset(aim,side,tick)
			if body.test_move(start,point-start.origin) or _ally_on_path(teams,p,start.origin,point,1.5):
				clear = false
				break
			start.origin = point
		if not clear: continue
		var plan := {"slot":0,"busy":true,"aim":aim,"aligned":.999,"claim":{"kind":"vault","target":bot.target,"at":body.position,"focus":end}}
		if bot.facing_us and not p.primed and not p.parry_cd and not p.swing:
			plan.merge({"action":"catch","label":"catch"})
		else:
			plan.merge({"action":"ability1","label":"vault_cut","data":{"x":side*100}})
		return plan
	return {}

# A marked pilot is a short opportunity for a three-round fan. Once
# released, combat owns the remaining rounds and the bot keeps tracking.
func _fan(teams, p: Dictionary, bot, visible: bool) -> Dictionary:
	if not p.slot or p.loadout.get("revolver")!="Frontier" or p.salvo: return {}
	var body: Pilot = p.body
	var distance := body.position.distance_to(bot.contact)
	var safe: bool = visible and bot.target in _marked and not p.reload and p.ammo[1]>=3 and distance>7. and distance<26. \
		and bot.intent.job not in ["withdraw","cover"] and not bot.intent.get("wait",false) \
		and not teams.combat.covered(p,body.position+body.eye_offset,bot.contact)
	if safe and teams.settings.friendly: safe = not _ally_on_path(teams,p,body.position,bot.contact,1.)
	if p.charging:
		if not safe or _victim!=bot.target or bot.tick>_deadline or teams.combat.fan_size(p)>3:
			state = State.READY
			return {"action":"cancel_charge","label":"cancel_fan"}
		if teams.combat.fan_size(p)>=3 and p.cooldown<=1:
			return {"action":"release_charge","label":"fan","direct":true}
		return {"busy":true}
	if not safe or bot.wounded_target: return {}
	# Loading continues through cooldown. Starting too early would queue
	# extra rounds before the trigger becomes available.
	if p.cooldown>2*Combat.FAN_LOAD_TICKS: return {"busy":true}
	_victim = bot.target
	_deadline = bot.tick+36
	state = State.FAN
	return {"action":"charge","label":"queue_fan"}

func plan(teams, p: Dictionary, bot, order: Dictionary) -> Dictionary:
	var body: Pilot = p.body
	if p.role!="Rogue" or not teams.settings.abilities or body.hammer or body.tool_equipped or p.freeze or p.blind or body.frozen or bot.flight.recovering:
		return {}
	var context: Dictionary = order.get("context",{})
	_claims = context.get("claims",[])
	_marked = context.get("marked",{})
	var visible: bool = bot.target and bot.seen>=bot.react_at
	var fan := _fan(teams,p,bot,visible)
	if fan: return fan
	if p.loadout.get("katana")=="Twin Fang" or p.loadout.get("revolver")!="Frontier":
		var intercept := _intercept(teams,p,bot,visible)
		if intercept: return intercept
	var known := _observe(teams,p,bot,context)
	if p.loadout.get("katana") != "Twin Fang" and p.charges and not p.salvo and not p.reload:
		var dash := _dash(teams,p,bot,known,visible)
		if dash:
			_throw = Vector3.ZERO
			dash.claim = {"kind":"dash","at":body.position,"focus":body.position+dash.aim*12.,"target":bot.target}
			return dash
	if not known or p.reload or p.salvo or not p.ammo[1] or p.dash or p.guard_held:
		return {}
	var distance := body.position.distance_to(_at)
	if p.loadout.get("revolver") != "Frontier": return {}
	if distance>32. or distance<(11. if visible else 4.) or bot.intent.get("evade",false):
		return {}
	if bot.intent.get("assigned",false) or (teams.phase=="live" and teams.timer<35): return {}
	if bot.intent.mode=="hill" and not _inside(body.position) and teams.hill_owner!=p.team: return {}
	if bot.intent.mode=="ctf" and (teams.carriers[p.team] or bot.intent.job in ["steal","intercept"]): return {}
	if not visible and not body.ray(body.position+body.eye_offset,_at+UP*.65): return {}
	if visible and bot.wounded_target and not p.cooldown: return {}
	for claim in _claims:
		if claim.owner!=p.id and claim.kind=="coin" and claim.target==_report and body.position.distance_to(claim.at)<9.:
			return {}
		if claim.kind=="smoke" and body.position.distance_to(claim.at)<15. and not body.ray(body.position,claim.at): return {}
	var coin := _coin(teams,p,bot,visible)
	if coin: coin.claim = {"kind":"coin","at":body.position,"focus":_at,"target":_report}
	return coin

func _observe(teams, p: Dictionary, bot, context: Dictionary) -> bool:
	var id: int = bot.target
	var age := 0
	var at: Vector3 = bot.contact
	if id:
		if bot.seen<bot.react_at: return false
		at += bot.aim_error
	else:
		var contacts: Dictionary = context.get("contacts",{})
		var best := INF
		for key in contacts:
			var hit: Dictionary = contacts[key]
			var ticks: int = teams.sight_tick-hit.tick
			if ticks<0 or ticks>REPORT_LIFE: continue
			var cost: float = p.body.position.distance_to(hit.at)+ticks*.2
			if context.get("scanned",{}).has(key): cost -= 6.
			if key==_report: cost -= 4.
			if cost>=best: continue
			best = cost
			age = ticks
			at = hit.at
			id = key
		if not id: return _report!=0 and bot.tick-_last<=REPORT_LIFE and bot.tick-_since>=bot.react_at
	if id!=_report or bot.tick-_last>REPORT_LIFE:
		_report = id
		_since = bot.tick
		_throw = Vector3.ZERO
		_follow = 0
	if bot.target: _since = bot.tick-bot.react_at
	_last = bot.tick-age
	_at = at
	return bot.tick-_since>=bot.react_at

func _inside(at: Vector3) -> bool:
	return at.y>=0 and at.y<=8. and Vector2(at.x,at.z).length()<=24.

func _ally_on_path(teams, p: Dictionary, start: Vector3, end: Vector3, radius: float) -> bool:
	for ally in teams.players.values():
		if ally.team!=p.team or ally.id==p.id or not ally.alive or not ally.body: continue
		var at: Vector3 = ally.body.position
		if at.distance_to(Geometry3D.get_closest_point_to_segment(at,start,end))<radius: return true
	return false

func _speed(body: Pilot) -> float:
	return clampf(body.velocity.length()+24.,48.,Pilot.MAX_SPEED)

func _exit(teams, p: Dictionary, bot, aim: Vector3, from: Vector3) -> Vector3:
	var body: Pilot = p.body
	var speed := _speed(body)
	if body.ground and p.redirect>1:
		speed = maxf(48.,speed-(p.redirect-1)*76.*Pilot.DT)
	# Reserve stopping distance after the attack window. On a level floor
	# releasing movement sheds 76 m/s^2. A flier needs room for a turn.
	var length := speed*speed/(2.*76.) if body.ground else speed*.48
	if length>31.: return Vector3.INF
	var start := body.global_transform.translated(from-body.position)
	var end := from+aim*length
	if body.test_move(start,end-from) or _ally_on_path(teams,p,from,end,1.9): return Vector3.INF
	for claim in _claims:
		if claim.owner==p.id or claim.kind!="dash": continue
		var nearest := Geometry3D.get_closest_points_between_segments(from,end,claim.at,claim.focus)
		if nearest[0].distance_to(nearest[1])<2.: return Vector3.INF
	if bot.intent.mode=="hill" and _inside(from) and not _inside(end): return Vector3.INF
	var floor_hit := body.ray(end+UP*.5,end-UP*(3. if body.ground else 20.))
	if not floor_hit or floor_hit.normal.y<.7: return Vector3.INF
	# A horizontal dash over a descending ramp loses ground friction.
	# Reject a landing that needs braking the pilot cannot actually use.
	if body.ground:
		if body.floor_axis.y<.99 or end.y-floor_hit.position.y>1.15: return Vector3.INF
		var mid := from.lerp(end,.55)
		if not body.ray(mid,mid-UP*1.15): return Vector3.INF
	return end

func _redirect_plan(aim: Vector3, ready: bool) -> Dictionary:
	var result := {"aim":aim,"hold":true,"busy":true,"slot":0,"aligned":.997}
	if ready: result.merge({"action":"ability1","label":"dash"})
	return result

func _dash(teams, p: Dictionary, bot, known: bool, visible: bool) -> Dictionary:
	var body: Pilot = p.body
	var at := body.position
	if bot.intent.get("assigned",false):
		_second = Vector3.ZERO
		return {}
	var danger: bool = p.warning=="Missile" or (known and (bot.intent.get("evade",false) or (body.hp<35. and not p.armor)))
	var urgent: bool = bot.intent.mode=="hill" and not _inside(at) and teams.hill_owner!=p.team and at.y<=8.
	var ready: bool = p.redirect<=1
	if _second!=Vector3.ZERO:
		# Turning away to dodge breaks visual tracking. Finish the escape
		# against the old line unless cover has already broken it.
		var recent: bool = body.hp<35. and bot.tick-_last<35 and not body.ray(at+body.eye_offset,_at)
		if not (danger or recent) or bot.tick>_until:
			_second = Vector3.ZERO
		else:
			var turning: bool = p.redirect_seq!=_redirect
			var heading := _second if turning else _first
			if _exit(teams,p,bot,heading,at).is_finite():
				if turning and p.redirect_seq>_redirect+1:
					_second = Vector3.ZERO
					return {}
				return _redirect_plan(heading,ready)
			_second = Vector3.ZERO
	if not ready: return {}
	if danger and (known or p.incoming!=Vector3.ZERO) and (p.charges>1 or p.warning=="Missile"):
		var threat: Vector3 = at.direction_to(_at).slide(UP).normalized() if known else p.incoming.slide(UP).normalized()
		var side: float = bot.lane
		var best := -INF
		var heading := Vector3.ZERO
		var next := Vector3.ZERO
		for turn: float in [1.25,-1.25,1.8,-1.8]:
			var aim := threat.rotated(UP,turn*side)
			var end := _exit(teams,p,bot,aim,at)
			if not end.is_finite(): continue
			var covered: bool = known and not body.ray(end+body.eye_offset,_at).is_empty()
			var redirect := aim.rotated(UP,signf(turn*side)*1.27)
			var score: float = (5. if covered else 0.)-p.look.angle_to(aim)
			var turns: bool = not covered and p.charges>=2 and _exit(teams,p,bot,redirect,at.lerp(end,.72)).is_finite()
			if turns: score += 2.
			if score<=best: continue
			heading = aim
			next = redirect if turns else Vector3.ZERO
			best = score
		if heading!=Vector3.ZERO:
			_first = heading
			_second = next
			_redirect = p.redirect_seq
			_until = bot.tick+65
			return _redirect_plan(heading,true)
	if visible and (p.charges>1 or bot.wounded_target or urgent):
		var distance := at.distance_to(_at)
		if distance>4.2 and distance<12.:
			var predicted: Vector3 = _at+bot.observed_velocity*minf(.22,distance/_speed(body))
			var heading := at.direction_to(predicted)
			if absf(heading.y)<.13: heading = heading.slide(UP).normalized()
			if heading.y>=0. and _exit(teams,p,bot,heading,at).is_finite():
				return _redirect_plan(heading,true)
	if not body.ground or visible: return {}
	var point := Vector3.INF
	if urgent and at.slide(UP).length()<38.: point = Vector3(0,at.y,0)
	if bot.intent.mode=="ctf" and not teams.carriers[1-p.team]:
		point = teams.BASES[1-p.team]
		for loose in teams.combat.loose_hammers.values():
			if loose.landed and at.distance_to(loose.position)<at.distance_to(point): point = loose.position
	if point.is_finite() and at.distance_to(point)>6. and at.distance_to(point)<(38. if urgent else 14.) and absf(at.y-point.y)<1.:
		var aim := at.direction_to(point).slide(UP).normalized()
		var end := _exit(teams,p,bot,aim,at)
		if end.is_finite() and (not urgent or _inside(end)): return _redirect_plan(aim,true)
	return {}

# An aligned low-health Rogue can substitute a free redirect for a paid
# climb. Flight owns the view, the approach and every other recovery input.
func recover(teams, p: Dictionary, bot, cmd: Array):
	var body: Pilot = p.body
	if body.fang_drawn or p.slot or not p.charges or p.redirect>1 or p.freeze or p.blind or p.reload or body.hammer or body.tool_equipped or body.boost_cost<=0. or body.hp>35.: return
	if bot.flight.phase!="Climb" or not cmd[3]&Pilot.BOOST or p.look.y<.8: return
	var travel: Vector3 = p.look*_speed(body)*.5
	if body.test_move(body.global_transform,travel): return
	var landing: Vector3 = bot.flight._landing
	if not body.ray(landing+UP*2.,landing-UP*4.): return
	if bot.request(teams,p,"ability1","dash"):
		cmd[3] &= ~(Pilot.BOOST | Pilot.REAR | Pilot.PRESS | Pilot.JUMP)


func _clear(teams, p: Dictionary, eye: Vector3, coin: Vector3, head: Vector3, tracking := false) -> bool:
	if coin.distance_to(head)>Combat.DISC_RANGE-.25: return false
	# Tracking a live coin already checked the first leg this tick.
	if not tracking and (p.body.ray(eye,coin) or teams.combat._smoke(p,eye,coin)): return false
	if p.body.ray(coin,head) or teams.combat._smoke(p,coin,head): return false
	for claim in _claims:
		if claim.owner==p.id or claim.kind!="smoke": continue
		for point in [eye,head]:
			var near := Geometry3D.get_closest_point_to_segment(claim.at,coin,point)
			if claim.at.distance_to(near)<15. and not p.body.ray(claim.at,near): return false
	return not _ally_on_path(teams,p,eye,coin,1.)

# Advance a private throw in six-tick segments with discrete gravity and
# the game's restitution. Never consult the server's historical shot buffer.
func _window(teams, p: Dictionary, eye: Vector3, head: Vector3, aim: Vector3, origin: Vector3) -> int:
	var motion: Vector3 = p.body.velocity
	var v := motion+Combat._disc_velocity(aim,aim.cross(UP).normalized())
	var last := 0
	var banked := false
	for tick in range(6,Combat.DISC_LIFE,6):
		var end := origin+Combat.disc_travel(v,6)
		v.y -= Combat.DISC_GRAVITY*6.*Pilot.DT
		var wall: Dictionary = p.body.ray(origin,end)
		if wall:
			var normal: Vector3 = wall.normal
			if normal.y>.65 or banked: return 0
			banked = true
			end = wall.position+normal*.04
			v -= normal*(1.+Combat.DISC_RESTITUTION)*v.dot(normal)
		origin = end
		if tick<maxi(18,p.cooldown): continue
		var predicted_eye := eye+motion*tick*Pilot.DT
		if Combat.disc_angle(predicted_eye.direction_to(origin),aim) and _clear(teams,p,predicted_eye,origin,head):
			if last==tick-6: return tick
			last = tick
	return 0

func _coin(teams, p: Dictionary, bot, visible: bool) -> Dictionary:
	var body: Pilot = p.body
	var eye := body.position+body.eye_offset
	var head := _at+UP*.65
	if _refund>=0 and _refund!=p.refund_seq:
		# A refunded miss kicks the coin too. Only damage justifies
		# waiting through the revolver's next recovery for another shot.
		var success: bool = _hit!=p.hit_seq and p.amount>0.
		bot.count("coin_damage" if success else "coin_no_target")
		_follow = bot.tick+60 if success else 0
		_throw_until = _follow
		if not success: _retry = bot.tick+60
	_refund = p.refund_seq
	_hit = p.hit_seq
	var active := false
	var tracking := Vector3.ZERO
	for orb in teams.combat.orbs:
		if orb.kind!="Disc" or orb.owner!=p.id or orb.has("rest_normal"): continue
		active = true
		_throw = Vector3.ZERO
		if orb.kick and bot.tick>_follow: continue
		var point: Vector3 = orb.position
		if body.ray(eye,point) or teams.combat._smoke(p,eye,point): continue
		# Shots use the current pilot and coin positions before either moves.
		var radius: float = (.05+eye.distance_to(point)*.008)*bot.ESTIMATE_ERROR[bot.difficulty]
		var wave: float = bot.aim_phase+bot.tick*.09+bot.seed_value
		var error := (eye.direction_to(point).cross(UP)*sin(wave)+UP*cos(wave*.73)*.7)*radius
		tracking = eye.direction_to(point+error)
		if orb.age>=14 and p.cooldown<=1 and Combat.disc_ready(orb,eye) and Combat.disc_angle(tracking,orb.line) and _clear(teams,p,eye,point,head,true):
			return {"aim":tracking,"aligned":.9998,"slot":1,"action":"fire","label":"coin","hold":not visible,"busy":true}
	if tracking!=Vector3.ZERO and bot.tick<_throw_until:
		return {"aim":tracking,"slot":1,"hold":not visible,"busy":true}
	if not p.coins or (bot.tick<_retry and _throw==Vector3.ZERO) or (active and visible): return {}
	if visible and (p.cooldown>24 or (p.slot and not p.cooldown and bot.observed_velocity.length()<5. and eye.distance_to(head)>22.)): return {}
	if _throw==Vector3.ZERO or bot.tick>_throw_until:
		_throw = Vector3.ZERO
		var forward := eye.direction_to(head).slide(UP).normalized()
		var origin := eye+Combat._disc_offset(body,eye)
		var best := INF
		for degrees: float in ([0.,25.,-25.] if visible else [60.,-60.,90.,-90.,0.,30.,-30.]):
			var aim := (forward.rotated(UP,deg_to_rad(degrees))+UP*(.45 if degrees==0. and not visible else .09)).normalized()
			var turn: float = p.look.angle_to(aim)/bot.TURN[bot.difficulty]
			if turn+18.>=best: continue
			var ticks := _window(teams,p,eye,head,aim,origin)
			if not ticks or ticks+turn>=best: continue
			if teams.phase=="live" and teams.timer<ticks+turn+4.: continue
			best = ticks+turn
			_throw = aim
		if _throw==Vector3.ZERO:
			_retry = bot.tick+24
			return {}
		_throw_until = bot.tick+ceili(best)+24
	elif p.look.dot(_throw)>.98 and not _window(teams,p,eye,head,_throw,eye+Combat._disc_offset(body,eye)):
		_throw = Vector3.ZERO
		_retry = bot.tick+12
		return {}
	var intent := {"aim":_throw,"aligned":.9993,"slot":1,"busy":true,"hold":not visible}
	if p.slot:
		intent.merge({"action":"ability2","label":"disc"})
		_retry = bot.tick+36
	return intent
