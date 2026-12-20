extends RefCounted

const ROCKET_RADIUS := .4
const WING_SCALE := 1.5
const WING_RISE := .21
const MAX_PULSES := 9
const PULSE_SPEED := 120.0
const PULSE_TICKS := 180
const RADIUS := 13.0
const DAMAGE_RADIUS := 15.0
const ROCKET_DAMAGE := 45
const SELF_DAMAGE_SCALE := 0.25
# Per rocket, indexed by the original number of rounds loaded.
const ROCKET_PUSH := [0.,1.,.35,.2]
const ROCKET_DELAY := 30
const MAGAZINE := 6
const RELOAD_TICKS := 90
const HOOK_SPEED := 540.0
const HOOK_TICKS := 28

static func step(p, flags: int, look: Vector3):
	p.tool_equipped = p.utility_only or bool(flags & p.UTILITY)
	if p.tool_equipped:
		if flags & p.USE_TOOL:
			if p.tethered or p.hook_flying:
				p.tethered = false
				p.hook_flying = false
			else:
				p.tool_cue = "Grapple"
				p.hook_flying = true
				p.hook_position = p.position + p.eye_offset
				p.hook_velocity = look*HOOK_SPEED
				p.hook_ticks = HOOK_TICKS
		if flags & p.RELEASE_TOOL:
			p.tethered = false
			p.hook_flying = false
	if p.hook_flying:
		advance_hook(p)
	advance_pulses(p)
	if not p.tethered:
		p.anchor_id = 0
		p.reel_speed = 0.0

static func steer(rocket: Array, look: Vector3):
	var velocity: Vector3 = rocket[1]
	var angle := velocity.angle_to(look)
	if angle <= .00001: return
	var axis := velocity.cross(look)
	if axis.is_zero_approx(): axis = velocity.normalized().cross(Vector3.UP if absf(look.y) < .99 else Vector3.RIGHT)
	rocket[1] = velocity.rotated(axis.normalized(),minf(angle,PI/60.)).normalized()*PULSE_SPEED

static func remove_rocket(p, index: int):
	if p.remote_index == index: p.remote_index = -2
	elif p.remote_index > index: p.remote_index -= 1
	p.rockets.remove_at(index)
	p.rocket_ticks.remove_at(index)

# Only the Operator primary weapon can spawn a rocket.
static func launch(p, origin: Vector3, aim: Vector3, rounds := 1) -> bool:
	if not p.is_operator: return false
	if p.rockets.size() >= MAX_PULSES:
		remove_rocket(p,0)
	p.rockets.append([origin,aim*PULSE_SPEED,rounds])
	p.rocket_ticks.append(PULSE_TICKS)
	return true

static func damage(blast: Dictionary, target) -> float:
	if blast.target == target:
		return ROCKET_DAMAGE
	return splash_damage(blast.at.distance_to(target.position))

static func splash_damage(distance: float) -> float:
	return roundf(40.*maxf(0.,1.-distance/DAMAGE_RADIUS))

static func advance_hook(p):
	var origin: Vector3 = p.hook_position
	var end: Vector3 = origin + p.hook_velocity * p.DT
	var surface: Dictionary = p.ray(origin, end)
	if surface:
		end = surface.position
	p.anchor_id = 0
	for target in p.tool_targets:
		if target == p or target.disabled or not target.tool_id or target.hp <= 0:
			continue
		var hit := capsule_contact(origin, end, target.position,target.stance_drop)
		if hit.is_finite() and not p.ray(origin, target.position):
			end = hit
			p.anchor_id = target.tool_id
			p.anchor_deaths = target.deaths
			p.anchor = target.position
	p.hook_position = end
	p.hook_ticks -= 1
	if p.hook_ticks <= 0:
		p.hook_flying = false
	if surface or p.anchor_id:
		p.hook_flying = false
		if not p.anchor_id:
			p.anchor = end
		p.anchor_velocity = Vector3.ZERO
		p.anchor_mobility = 0.0
		p.tethered = true
		p.rope_length = maxf(MIN_LENGTH, p.position.distance_to(p.anchor))

static func follow_target(p):
	for target in p.tool_targets:
		if target.tool_id != p.anchor_id:
			continue
		if target.disabled or target.hp <= 0 or target.deaths != p.anchor_deaths:
			break
		if p.ray(p.position, target.position):
			break
		p.anchor = target.position
		return target
	p.tethered = false
	p.anchor_id = 0
	p.reel_speed = 0.0
	return null

static func capsule_contact(start: Vector3, end: Vector3, center: Vector3, drop := 0., projectile_radius := 0.) -> Vector3:
	var half_axis := Vector3.UP * 0.52
	var pair := Geometry3D.get_closest_points_between_segments(start, end,
		center - half_axis, center + half_axis - Vector3.UP*drop)
	return pair[0] if pair[0].distance_to(pair[1]) <= 0.38 + projectile_radius else Vector3.INF

# Combat only. The movement capsule and grapple attachment stay unchanged.
static func air_margin(target) -> float:
	if target.ground: return 0.
	return .16 if target.deployed else .08

static func pilot_contact(start: Vector3, end: Vector3, center: Vector3, target, radius := 0.) -> Vector3:
	var hit := capsule_contact(start,end,center,target.stance_drop,radius+air_margin(target))
	if hit.is_finite() or target.ground or not target.deployed: return hit
	# Test each wing along its span so side-on gliders stay narrow.
	var right: Vector3 = target.wing_right
	var back := right.cross(Vector3.UP)
	var root: Vector3 = center+Vector3.UP*(.44-target.stance_drop)
	for sign_x in [-1.,1.]:
		var tip: Vector3 = root+right*sign_x*(.16+1.4*WING_SCALE)+Vector3.UP*(1.4*WING_SCALE*sin(WING_RISE))+back*.32
		var pair := Geometry3D.get_closest_points_between_segments(start,end,root,tip)
		if pair[0].distance_to(pair[1]) <= .27+radius:
			hit = pair[0]
			end = hit
	return hit

# A high wing or the extra airborne margin can never award a headshot.
static func head_hit(point: Vector3, center: Vector3, drop: float) -> bool:
	return point.y > center.y+.64-drop and point.distance_to(center+Vector3.UP*(.52-drop)) <= .38

static func rocket_tail(at: Vector3, velocity: Vector3, ticks_left: int) -> Vector3:
	return at-velocity*(mini(20,PULSE_TICKS-ticks_left)/60.)

static func explode(p, rocket: Array, ticks: int, at: Vector3, target = null, critical := false) -> Dictionary:
	var push: float = ROCKET_PUSH[rocket[2]]
	var direction: Vector3 = rocket[1].normalized()
	p.apply_tool_blast(at,push)
	return {"at":at,"tail":rocket_tail(rocket[0],rocket[1],ticks),"target":target,
		"critical":critical,"direction":direction,"push":push}

static func beacon_contact(start: Vector3, end: Vector3, center: Vector3, projectile_radius := 0., core_radius := 1.5) -> Vector3:
	var radius := core_radius + projectile_radius
	if start.distance_squared_to(center) <= radius*radius: return start
	if start.is_equal_approx(end): return Vector3.INF
	var hit := Geometry3D.segment_intersects_sphere(start,end,center,radius)
	return Vector3.INF if hit.is_empty() else hit[0]

static func advance_pulses(p):
	for i in range(p.rockets.size() - 1, -1, -1):
		var pulse: Array = p.rockets[i]
		var start: Vector3 = pulse[0]
		var end: Vector3 = start + pulse[1] * p.DT
		var surface: Dictionary = p.ray(start, end)
		var collided := not surface.is_empty()
		if collided:
			end = surface.position+surface.normal*.04
		var direct = null
		# Only authority supplies other pilots. Clip to terrain before checking capsules.
		for target in p.tool_targets:
			if target == p or target.disabled:
				continue
			var contact := pilot_contact(start,end,target.position,target,ROCKET_RADIUS)
			if contact.is_finite() and not p.ray(start,target.position):
				end = contact
				direct = target
				collided = true
		var beacon := {}
		for b in p.rocket_beacons:
			var contact := beacon_contact(start,end,b.position,ROCKET_RADIUS)
			if contact.is_finite() and not p.ray(start,b.position):
				end = contact
				direct = null
				beacon = b
				collided = true
		p.rocket_ticks[i] -= 1
		if collided:
			var critical: bool = direct != null and head_hit(end,direct.position,direct.stance_drop)
			p.tool_blasts.append(explode(p,pulse,p.rocket_ticks[i]+1,end,direct,critical))
			if beacon: p.tool_blasts.back().beacon = beacon
		if collided or p.rocket_ticks[i] <= 0:
			remove_rocket(p,i)
		else:
			pulse[0] = end

static func impulse(offset: Vector3) -> Vector3:
	var scale := clampf((RADIUS - offset.length()) / (RADIUS - 1.0), 0, 1)
	var direction := offset.normalized() if not offset.is_zero_approx() else Vector3.UP
	return direction * scale * 32.0

const REEL_SPEED := 38.0
const REEL_ACCEL := 380.0
const MIN_LENGTH := 4.0
const REEL_EASE_DISTANCE := 16.0

static func mobility(body, radial: Vector3) -> float:
	if body.frozen or body.controlling_rocket():
		return 0.0
	if not body.deployed:
		return 1.0
	var alignment: float = body.axis.dot(radial)
	return lerpf(0.25, 1.0, alignment * alignment)

static func swing(p, reel: bool):
	if p.frozen: return
	# Only the host resolves a real second body. Replay extrapolates its last
	# known motion, including the reaction to our own predicted pull.
	var target = null
	if p.anchor_id and p.tool_id:
		target = follow_target(p)
		if not target:
			return
	var offset: Vector3 = p.position - p.anchor
	var radial := offset.normalized()
	if target:
		p.anchor_velocity = Vector3.ZERO if target.frozen else target.velocity
		p.anchor_mobility = mobility(target, radial)
	var remaining: float = maxf(0.0, p.rope_length - MIN_LENGTH)
	# Ease the winch under lateral load. Late reeling on a tight arc
	# gives less leverage than building momentum on a wider approach.
	var transverse: float = (p.velocity-p.anchor_velocity).slide(radial).length()
	var load_factor := smoothstep(0.4, 2.5, transverse / maxf(p.rope_length, MIN_LENGTH))
	var load_limit := lerpf(1.0, 0.25, load_factor * smoothstep(0.0, 1.0, 1.0 - remaining / 32.0))
	# Ease even straight pulls. Keep a slow crawl to finish the stroke.
	var reach := lerpf(0.1, 1.0, minf(remaining / REEL_EASE_DISTANCE, 1.0))
	var winch_speed := REEL_SPEED * minf(reach, load_limit)
	var previous: float = p.reel_speed
	p.reel_speed = 0.0
	if reel and remaining > 0:
		var ramp: float = REEL_ACCEL * p.motion_dt
		# Reserve enough distance to brake over subsequent fixed steps.
		var steps := ceilf(sqrt(2.0 * remaining / (ramp * p.motion_dt) + 0.25) - 0.5)
		var safe_speed: float = remaining / (steps * p.motion_dt) + ramp * (steps - 1) * 0.5
		p.reel_speed = minf(clampf(winch_speed, previous - ramp, previous + ramp * reach), safe_speed)
		if remaining <= p.reel_speed * p.motion_dt:
			p.reel_speed = remaining / p.motion_dt
			p.rope_length = MIN_LENGTH
		else:
			p.rope_length -= p.reel_speed * p.motion_dt

	var relative: Vector3 = p.velocity - p.anchor_velocity
	var correction := Vector3.ZERO
	# Brake the winch before solving tension, even if a little stretch remains.
	if reel and previous > p.reel_speed and offset.length() >= p.rope_length - 0.01:
		correction = radial * minf(maxf(0, -relative.dot(radial) - p.reel_speed), previous - p.reel_speed)
		relative += correction
	var next: Vector3 = offset + relative * p.motion_dt
	var excess: float = next.length() - p.rope_length
	if excess > 0:
		# Leave only a small fraction of one step of stretch. Cap recovery
		# from a blocked line so clearing a wall cannot launch either pilot.
		var outward := maxf(0, relative.dot(radial))
		var pull := minf(0.94 * excess / p.motion_dt, outward + p.reel_speed + 10.0)
		# Recover stretch gradually without injecting extra reel speed.
		var normal := next.normalized()
		var extended: float = offset.length() - p.rope_length - p.reel_speed * p.motion_dt
		if extended < 0.01:
			pull = minf(pull, maxf(0, relative.dot(normal) + p.reel_speed))
		# Pull along the current radius through the arc instead of
		# shaving off a little tangential speed on every physics tick.
		var projection := radial.dot(normal)
		if projection > 0.9:
			correction -= radial * (pull / projection)
		else:
			correction -= normal * pull
	var own := mobility(p, radial)
	var share: float = own / (own + p.anchor_mobility)
	p.velocity += correction * share
	p.anchor_velocity -= correction * (1.0 - share)
	if target:
		if not target.frozen:
			target.velocity = p.anchor_velocity
	elif p.anchor_id:
		p.anchor += p.anchor_velocity * p.motion_dt
