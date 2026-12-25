extends RefCounted
# Per-pilot guidance. Output is ordinary Pilot input, including during recovery.
const Pilot = preload("res://pilot.gd")
const WINGS := Pilot.WING | Pilot.JUMP
const PULSE := Pilot.REAR | Pilot.BOOST
const HILL := Vector3(0,1,0)
const CLEARANCE := 4.5

var recovering := false
var guiding := false
var phase := ""
var _landing := Vector3.ZERO
var _exit := Vector3.INF
var _yaw := INF
var _pitch := 0.
var _turn := 0.
var _pulse_wait := 0
var _escape_ticks := 0
var _duct_route: Array[Vector3] = []
var _duct_best := INF
var _duct_ticks := 0

func reset(yaw := INF, pitch := 0.):
	recovering = false
	guiding = false
	phase = ""
	_yaw = yaw
	_pitch = pitch
	_exit = Vector3.INF
	_escape_ticks = 0
	_pulse_wait = 0
	_duct_route.clear()
	_duct_best = INF

func steer(p: Dictionary, yaw: float, pitch: float, move: Vector2, flags: int, waypoint: Vector3, destination: Vector3, intent: Dictionary, turn: float, combat: bool) -> Array:
	var body: Pilot = p.body
	guiding = false
	phase = ""
	_turn = turn
	if _yaw == INF:
		_yaw = yaw
		_pitch = pitch
	_pulse_wait = maxi(0,_pulse_wait-1)
	if body.boost_lethal: flags &= ~(PULSE | Pilot.FORWARD)
	if body.arena_id == Pilot.Arena.Catalog.OVERCHARGE and not body.frozen and not p.get("freeze",0):
		var route := _duct_exit(body,destination,waypoint,combat)
		if route: return route
	if body.hammer:
		reset(yaw,pitch)
		flags &= Pilot.SPRINT | Pilot.JUMP | Pilot.PRESS | Pilot.CROUCH
	elif not body.frozen and not p.get("freeze",0):
		var hill: bool = intent.get("mode","") == "hill"
		var end := HILL if hill else destination
		if recovering and body.ground and body.position.y >= _landing.y-3.:
			recovering = false
			_exit = Vector3.INF
		if not recovering and _unsafe(body,minf(waypoint.y,end.y)):
			recovering = true
			_landing = HILL if hill else _landing_near(body,end)
		if recovering:
			return _recover(body)
		if body.deployed and body.velocity.length_squared() > 22.*22. and not body.tethered:
			var hit := body.move_and_collide(body.velocity*.4,true)
			if hit and body.velocity.dot(hit.get_normal()) < -15.:
				# Use the wing brake first. Pull over the obstacle only if
				# there is headroom, otherwise bleed speed along its face.
				var room := not body.test_move(body.global_transform,Vector3.UP*6.)
				return _guide("Brake",body.velocity.slide(hit.get_normal()),.55 if room else 0.,Vector2.ZERO,Pilot.BRAKE | Pilot.WING)
		if intent.get("ground",false) or intent.get("hold",false):
			if flags & Pilot.WING: flags &= ~(WINGS | Pilot.BRAKE)
		elif not p.get("blind",false) and not body.wall_running and not body.tethered and not flags & (Pilot.UTILITY | Pilot.BOOST):
			if intent.get("brake",false) and body.deployed:
				flags |= WINGS | Pilot.BRAKE
				phase = "Brake"
			elif intent.get("air",false) or intent.get("backwards",false):
				if combat:
					_yaw = yaw
					_pitch = pitch
				var flight := _cross(body,destination,combat,intent.get("backwards",false))
				if flight: return flight
	_yaw = yaw
	_pitch = pitch
	return [yaw,pitch,move,flags]

# Overcharge's wind tunnels share the lower barrier's height. From the
# crossover the hub is directly overhead, with no shaft to climb through.
# Use the maintenance incline, which also works for a hammer carrier.
func _duct_exit(body: Pilot, destination: Vector3, waypoint: Vector3, combat: bool) -> Array:
	var at := body.position
	if minf(destination.y,waypoint.y) < -2. or at.y > 5. or (combat and at.y>=.5):
		if _duct_route:
			_duct_route.clear()
			recovering = false
		return []
	if _duct_route.is_empty():
		if not body.ground or at.y >= 0. or absf(at.z) >= 42. or absf(at.x) > 248.: return []
		# Leave the open mouths available for a direct climb.
		if (at.x>108. or at.x< -152.) and not body.hammer and not body.boost_lethal:
			if not body.test_move(body.global_transform,Vector3.UP*(6.-at.y)): return []
		var lane := -1. if at.z < 0. else 1.
		var on_ramp := at.x < -44. and at.x > -105. and absf(at.z) < 6. and at.y > -29.
		if not on_ramp:
			# Along each outer wall there is a narrow walk behind the
			# blocks spaced every 24 m. Turn in through a gap first.
			if absf(at.x)<=152. and absf(at.z)>34.:
				var gap := at.x
				if absf(at.z)>39.:
					gap = clampf(snappedf(at.x-12.,24.)+12.,-150.,150.)
					_duct_route.append(Vector3(gap,-29.,40.25*lane))
				_duct_route.append(Vector3(gap,-29.,29.*lane))
			# Pass the dividers and the underside of the incline in the
			# same duct before turning across to the foot of the ramp.
			if absf(at.x) > 152.: _duct_route.append(Vector3(144.*signf(at.x),-29.,21.*lane))
			elif at.x < -44. and absf(at.z) < 9.: _duct_route.append(Vector3(at.x,-29.,14.*lane))
			if at.x < -44. or at.x > 48.: _duct_route.append(Vector3(-34.,-29.,14.*lane))
			_duct_route.append(Vector3(-36.,-29.,0.))
		_duct_route.append(Vector3(-110.,1.,0.))
		# Turn clear of the open cut before heading back towards the hub.
		var flank := -18. if destination.z < 0. else 18.
		_duct_route.append(Vector3(-110.,1.,flank))
		_duct_route.append(Vector3(-39.,1.,flank))
		_exit = Vector3.INF
		_duct_best = INF
		recovering = true
	while _duct_route and at.distance_to(_duct_route.front()) < 2.:
		_duct_route.pop_front()
		_duct_best = INF
	if not _duct_route:
		recovering = false
		return []
	# A knockback can put the pilot on the wrong side of a divider.
	var distance := at.distance_to(_duct_route[0])
	if distance<_duct_best-.5:
		_duct_best = distance
		_duct_ticks = 0
	_duct_ticks += 1
	if _duct_ticks>120:
		_duct_route.clear()
		recovering = false
		return []
	var release := Pilot.UTILITY | Pilot.RELEASE_TOOL if not body.hammer and (body.tethered or body.hook_flying) else 0
	return _walk("Maintenance incline",_duct_route[0]-at,release)

func _landing_near(body: Pilot, end: Vector3) -> Vector3:
	# Land on a nearer section of the route when available. The team can
	# assign a new job while the pilot is climbing towards a distant base.
	var start := Vector3(body.position.x,end.y,body.position.z)
	var direction := start.direction_to(end)
	for reach: float in [40.,65.,INF]:
		var point := start.move_toward(end,reach)
		var top := point+Vector3.UP*3.
		var hit := body.ray(top,point-Vector3.UP*60.)
		if hit and hit.normal.y>.65:
			var deck: Vector3 = hit.position+Vector3.UP*.91
			var approach := deck-direction*5.
			# Require room to touch down early and avoid landing on a rail.
			if body.ray(approach+Vector3.UP,approach-Vector3.UP*3.) and not body.test_move(Transform3D(Basis.IDENTITY,deck),Vector3.UP*3.):
				return deck
		if point==end: break
	# A pursuit can point into open space. The shared central objective
	# is a more useful fallback than following a falling enemy.
	return HILL

func _unsafe(body: Pilot, intended_y: float) -> bool:
	# The lower barrier reports ground but cannot be hit by a terrain ray.
	# A tunnel or a deliberate descent below the deck is a valid route.
	var at := body.position
	var floor_y := minf(intended_y,1.)
	if at.y < body.lower_limit+2. and at.y < -8. and not body.ray(at,at+Vector3.DOWN*2.):
		return true
	if body.ground:
		# A pilot on the waterline can be only one jump below a sheer
		# deck. Leave deliberately low routes alone.
		var bottom := at.y < body.lower_limit+2.
		if bottom and at.y < floor_y-14.: return true
		return at.y < floor_y-(4. if bottom else 8.) and body.ray(at,at+Vector3.UP*9.).is_empty()
	if body.velocity.y >= -2. or body.wall_running: return false
	var horizon := .65
	var projected := at + body.velocity*horizon
	if not body.deployed: projected.y -= .5*body.gravity*horizon*horizon
	if projected.y > floor_y+1.: return false
	var support := body.ray(at,at+Vector3.DOWN*maxf(10.,at.y-floor_y+4.))
	if support and support.normal.y>.65: return false
	# Keep a planned below-deck route unless the pilot is dropping past it.
	if intended_y < -2. and at.y > intended_y+1.: return false
	return true

func _guide(state: String, direction: Vector3, pitch: float, move: Vector2, flags: int) -> Array:
	guiding = true
	phase = state
	if direction.length_squared() > .001:
		_yaw = rotate_toward(_yaw,atan2(-direction.x,-direction.z),_turn)
	_pitch = move_toward(_pitch,pitch,_turn)
	return [_yaw,_pitch,move,flags]

func _recover(body: Pilot) -> Array:
	var at := body.position
	var above := _landing.y+CLEARANCE-at.y
	var flat := (_landing-at).slide(Vector3.UP)
	var direction := flat.normalized()
	var rising := body.velocity.y
	var speed := body.velocity.dot(direction)
	var distance := flat.length()
	var release := Pilot.UTILITY | Pilot.RELEASE_TOOL if body.tethered or body.hook_flying else 0
	if distance < maxf(7.,speed*.6) and rising < 5.:
		var deck := body.ray(at,at+Vector3.DOWN*maxf(2.,at.y-_landing.y+4.))
		if deck and deck.normal.y>.65 and deck.position.y>=_landing.y-4.:
			return _guide("Land",direction,-.35,Vector2.ZERO,release | Pilot.BRAKE)
	# Check a capsule all the way through the climb. A lip in the way
	# requires a lateral move first, even with a full bar of health.
	if above > 0. and body.test_move(body.global_transform,Vector3.UP*(above+1.)):
		return _escape(body,above+1.,direction,release)
	_exit = Vector3.INF
	var deficit := sqrt(maxf(0.,2.*body.gravity*above))-rising
	var pulse: float = Pilot.TUNING[body.tuning].rear_blast
	if body.ground: deficit -= Pilot.JUMP_SPEED
	if above>0. and deficit>1. and (speed<9. or above>3. or rising < -4.):
		if body.launch<=0:
			var soon := at+body.velocity*.16+Vector3.DOWN*body.gravity*.013
			for pad: Vector3 in body.channels:
				if Pilot.Arena.in_channel(at,pad) or Pilot.Arena.in_channel(soon,pad):
					return _guide("Launch",direction,1.,Vector2.ZERO,release)
		var pulses := ceili(deficit/pulse)
		if body.boost_cost*pulses >= body.hp:
			return _low_health(body,direction,release)
		# Preserve the ascent corridor on long climbs. A shallow fall
		# benefits from enough forward momentum to open the wings early.
		var facing := -Basis(Vector3.UP,_yaw).z.dot(direction)
		var climb := lerpf(.95,1.54,clampf((above-3.)/15.,0.,1.)) if facing>.6 else 1.54
		var cmd := _guide("Climb",direction,climb,Vector2.ZERO,release)
		if not _pulse_wait and absf(_pitch-climb)<.05 and not body.boost_lethal:
			cmd[3] |= PULSE
			if body.ground: cmd[3] |= Pilot.JUMP | Pilot.PRESS
			_pulse_wait = 4
		return cmd
	# Let momentum carry the pilot through the open shaft. Deploying
	# early can redirect the climb into the underside of the deck.
	# After sliding sideways out from under a ledge, preserve positive
	# alignment so the wings don't guide the pilot away from the landing.
	var entry := clampf(atan2(-speed,rising)+.22,.08,1.54) if rising>5. else .08
	if above>1. and rising>8.:
		var angle := clampf((above/rising)*_turn/Pilot.DT,maxf(.25,entry),1.54)
		return _guide("Rise",direction,angle,Vector2.ZERO,release)
	var slope := clampf(atan2(above,maxf(distance,1.)),-.75,.34)
	if rising > maxf(5.,speed): slope = entry
	var controls := release | WINGS
	if speed > maxf(19.,distance*1.2): controls |= Pilot.BRAKE
	return _guide("Approach",direction,slope,Vector2.UP,controls)

func _escape(body: Pilot, height: float, direction: Vector3, release: int) -> Array:
	var at := body.position
	# Reuse the selected edge, so crossing the centre of the obstruction
	# cannot reverse the escape. Probe alternatives only after a timeout.
	if not _exit.is_finite() or _escape_ticks<=0 or at.distance_to(_exit)<1.:
		var onward := body.velocity.slide(Vector3.UP).normalized() if _exit.is_finite() else Vector3.ZERO
		_escape_ticks = 180
		if direction.is_zero_approx(): direction = Vector3.RIGHT
		_exit = Vector3.INF
		for radius: float in [7.,16.,30.,46.,70.]:
			for eighth: int in [0,1,-1,2,-2,3,-3,4]:
				var point := at+direction.rotated(Vector3.UP,eighth*PI/4.)*radius
				var there := body.global_transform.translated(point-at)
				if body.test_move(there,Vector3.UP*height) or body.test_move(body.global_transform,point-at): continue
				_exit = point
				break
			if _exit.is_finite(): break
		if not _exit.is_finite():
			# A roof can extend past every probe. Keep exploring down the
			# passage even after crossing underneath the landing point.
			if onward.is_zero_approx(): onward = direction
			for eighth: int in [0,1,-1,2,-2,3,-3,4]:
				var step := onward.rotated(Vector3.UP,eighth*PI/4.)*16.
				if not body.test_move(body.global_transform,step):
					_exit = at+step
					break
			if not _exit.is_finite(): _exit = at+direction*3.
	_escape_ticks -= 1
	return _walk("Clear ceiling",_exit-at,release)

func _walk(state: String, delta: Vector3, release: int) -> Array:
	var cmd := _guide(state,delta,0.,Vector2.ZERO,Pilot.SPRINT | release)
	var local := delta.rotated(Vector3.UP,-_yaw)
	cmd[2] = Vector2(local.x,local.z).normalized()
	return cmd

func _low_health(body: Pilot, direction: Vector3, release: int) -> Array:
	if body.wall_running:
		return _guide("Wall kick",direction,.4,Vector2.UP,Pilot.JUMP | Pilot.PRESS | release)
	var side := body.velocity.cross(Vector3.UP)
	if side.length_squared()>=36. and not body.wall_exhausted:
		var lateral := side.normalized()*.9
		if body.ray(body.position,body.position+lateral) or body.ray(body.position,body.position-lateral):
			return _guide("Wall run",direction,.4,Vector2.UP,Pilot.JUMP | release)
	# The winch is useful even when a paid Boost would be fatal.
	if body.tethered and not body.anchor_id and body.anchor.y>body.position.y+6.:
		return _guide("Reel",direction,.75,Vector2.UP,Pilot.UTILITY | Pilot.REEL)
	if body.hook_flying:
		return _guide("Hook",direction,.75,Vector2.UP,Pilot.UTILITY)
	var eye := body.position+body.eye_offset
	var altitude := _landing.y-eye.y
	var angle := clampf(atan2(altitude,maxf(1.,(_landing-eye).slide(Vector3.UP).length())),.65,1.35)
	var cmd := _guide("No safe boost" if body.healing_blocked or body.armored else "Wait for lift",direction,angle,Vector2.ZERO,release)
	var look := -Basis.from_euler(Vector3(_pitch,_yaw,0)).z
	if not body.wings_enabled and not body.whip_drawn and not release and look.y>.5:
		var anchor := body.ray(eye,eye+look*Pilot.Utility.HOOK_SPEED*Pilot.Utility.HOOK_TICKS*Pilot.DT)
		if anchor and anchor.position.y>body.position.y+6.:
			cmd[3] = Pilot.UTILITY | Pilot.USE_TOOL
			phase = "Hook"
	return cmd

func _cross(body: Pilot, destination: Vector3, combat: bool, backwards: bool) -> Array:
	var flat := (destination-body.position).slide(Vector3.UP)
	var distance := flat.length()
	var direction := flat.normalized()
	var speed := body.velocity.dot(direction)
	var facing := -Basis(Vector3.UP,_yaw).z.dot(direction)
	# Keep the actual view on the pursuer while taking a clear exit.
	if combat and not body.ground and (backwards or facing<-.82):
		var retreat_speed := Basis(Vector3.UP,_yaw).z.dot(body.velocity)
		if retreat_speed>11. and absf(_pitch)<.6 and not body.test_move(body.global_transform,body.velocity*.5):
			phase = "Backwards glide"
			return [_yaw,_pitch,Vector2.DOWN,WINGS]
		return []
	if backwards or distance<maxf(8.,speed*.6): return []
	if combat and (facing<.8 or absf(_pitch)>.5): return []
	if body.ground:
		if distance<19. or facing<.75 or body.stamina<60: return []
		var takeoff := speed>=14.
		if not takeoff and not combat: return _guide("Run up",direction,0.,Vector2.UP,Pilot.SPRINT)
		var crest := body.global_transform.translated(Vector3.UP*5.)
		if body.test_move(body.global_transform,Vector3.UP*5.) or body.test_move(crest,direction*minf(distance,20.)): return []
		if combat:
			phase = "Takeoff" if takeoff else "Run up"
			return [_yaw,_pitch,Vector2.UP,Pilot.JUMP | Pilot.PRESS if takeoff else Pilot.SPRINT]
		return _guide("Takeoff",direction,0.,Vector2.UP,Pilot.JUMP | Pilot.PRESS)
	if speed < 8. or (not body.deployed and body.velocity.y > 10.): return []
	if body.test_move(body.global_transform,body.velocity*.35): return []
	var angle := clampf(atan2(destination.y-body.position.y+2.,distance),-.36,.36)
	var flags := WINGS
	if speed>maxf(20.,distance*1.3): flags |= Pilot.BRAKE
	if combat:
		phase = "Glide"
		return [_yaw,_pitch,Vector2.UP,flags]
	return _guide("Glide",direction,angle,Vector2.UP,flags)
