extends RefCounted

const ROCKET_RADIUS := .4
const DISC_RADIUS := .12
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

static func release_hook(p):
	p.tethered = false
	p.hook_flying = false
	p.anchor_id = 0
	p.grab_target = 0
	p.reel_speed = 0.

static func transfer(p, look: Vector3, target := 0):
	p.grab_target = target
	p.hook_position = p.position + p.eye_offset
	p.hook_velocity = look * HOOK_SPEED
	p.hook_ticks = HOOK_TICKS
	p.hook_flying = true

static func step(p, flags: int, look: Vector3):
	var tool := bool(flags & p.UTILITY)
	if p.fang_selected and tool != p.tool_equipped: release_hook(p)
	p.tool_equipped = tool
	if tool or p.fang_drawn:
		if flags & p.USE_TOOL:
			if p.tethered or p.hook_flying: release_hook(p)
			else:
				transfer(p,look)
				p.tool_cue = "Grapple" if tool else "Fang hook"
		if flags & p.RELEASE_TOOL: release_hook(p)
	if p.hook_flying:
		advance_hook(p)
	advance_pulses(p)
	if not p.tethered:
		if not p.hook_flying: p.grab_target = 0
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
	# The host tracks the chosen body during flight. Keep normal hook speed and collision.
	if p.grab_target and p.tool_id:
		var found := false
		for target in p.tool_targets:
			if target.tool_id != p.grab_target or target.disabled or target.hp <= 0: continue
			p.hook_velocity = origin.direction_to(target.position) * HOOK_SPEED
			found = true
			break
		if not found:
			release_hook(p)
			return
	var end: Vector3 = origin + p.hook_velocity * p.DT
	var surface: Dictionary = p.ray(origin, end)
	if surface:
		end = surface.position
	var caught = null
	for target in p.tool_targets:
		if target == p or target.disabled or not target.tool_id or target.hp <= 0:
			continue
		if p.grab_target and target.tool_id != p.grab_target: continue
		var hit := body_contact(origin,end,target.position,target)
		if hit.is_finite() and not p.ray(origin, target.position):
			end = hit
			caught = target
	p.hook_position = end
	p.hook_ticks -= 1
	if p.hook_ticks <= 0:
		p.hook_flying = false
	if p.grab_target and not caught and (surface or not p.hook_flying):
		release_hook(p)
		return
	if surface or caught:
		p.anchor_id = caught.tool_id if caught else 0
		p.reel_speed = 0.
		p.hook_flying = false
		p.anchor = caught.position if caught else end
		if caught:
			p.anchor_deaths = caught.deaths
			# Stop only the nearest unobstructed pilot, once on attachment.
			if p.fang_drawn: caught.stop_momentum()
		p.anchor_velocity = Vector3.ZERO
		p.anchor_mobility = 0.0
		p.tethered = true
		p.rope_length = maxf(min_length(p), p.position.distance_to(p.anchor))

static func follow_target(p):
	for target in p.tool_targets:
		if target == p or target.tool_id != p.anchor_id:
			continue
		if target.disabled or target.hp <= 0 or target.deaths != p.anchor_deaths:
			break
		if p.ray(p.position, target.position):
			break
		p.anchor = target.position
		return target
	release_hook(p)
	return null

# Model-space measurements in metres, taken from the model’s jaw, temples,
# face and crown. The GLBs face +Z, but the suit turns them towards -Z.
# Keep these independent of the common 1.8 m movement capsule.
const HEAD = {
	"Hacker":[{"centre":Vector3(0,1.56,-.04),"radii":Vector3(.105,.139,.14)}],
	# The Operator's swept crown is much wider than his jaw. A single
	# volume wide enough for the temples also catches shots beside the neck.
	"Operator":[
		{"centre":Vector3(0,1.88,-.064),"radii":Vector3(.11,.124,.14)},
		{"centre":Vector3(0,1.952,-.025),"radii":Vector3(.154,.107,.16)}
	],
	"Rogue":[{"centre":Vector3(0,1.723,-.03),"radii":Vector3(.14,.148,.162)}]
}
const FOOT_OFFSET := .903
const TORSO_RADIUS := .38
const JAW_OVERLAP := .04

# Shared with the rendered suit. The host can reconstruct its pose without
# loading skeletons or depending on interpolation between network frames.
static func spine_basis(axis: Vector3, facing: Basis, spread: float, stride: float, wall: Vector3) -> Basis:
	var tilt := asin(clampf(axis.y,-1,1))*signf(-axis.dot(facing.z))
	var lean := Basis(Vector3.RIGHT,(-.95+tilt)*spread-.12*stride)
	if wall.is_zero_approx(): return lean
	var local_wall := wall*facing
	return Basis(Quaternion(Vector3.UP,(Vector3.UP+local_wall*.65).normalized()))*lean

static func suit_frame(center: Vector3, target) -> Transform3D:
	var right: Vector3 = target.wing_right
	var facing := Basis(right,Vector3.UP,right.cross(Vector3.UP))
	var wall: Vector3 = target.wall_normal if target.wall_running and not target.deployed else Vector3.ZERO
	var moving: bool = (target.ground or not wall.is_zero_approx()) and not target.frozen
	var stride := minf(1.,target.velocity.length()/8.) if moving else 0.
	var spine := spine_basis(target.axis,facing,float(target.deployed),stride,wall)
	return Transform3D(facing*spine,center-Vector3.UP*target.stance_drop)

static func head_center(center: Vector3, target) -> Vector3:
	return suit_frame(center,target)*(HEAD[target.combat_role][0].centre-Vector3.UP*FOOT_OFFSET)

# Extra airborne or projectile clearance must never award a headshot.
static func head_hit(point: Vector3, center: Vector3, target) -> bool:
	var local := point*suit_frame(center,target)+Vector3.UP*FOOT_OFFSET
	for shape in HEAD[target.combat_role]:
		if ((local-shape.centre)/shape.radii).length_squared() <= 1.00001: return true
	return false

static func body_contact(start: Vector3, end: Vector3, center: Vector3, target, margin := 0.) -> Vector3:
	var pose := suit_frame(center,target)
	var shapes: Array = HEAD[target.combat_role]
	# The first volume defines the jaw line and the upper limit of the torso.
	var jaw: float = shapes[0].centre.y-shapes[0].radii.y-FOOT_OFFSET
	var shoulder := pose*(Vector3.UP*(jaw+JAW_OVERLAP-TORSO_RADIUS))
	var feet: Vector3 = pose*(Vector3.DOWN*(.52-target.stance_drop))
	var pair := Geometry3D.get_closest_points_between_segments(start,end,feet,shoulder)
	var torso := pair[0] if pair[0].distance_to(pair[1]) <= TORSO_RADIUS+margin else Vector3.INF
	# Sweep the segment in unit-sphere space, keeping the closest point
	# on the actual shot line for hit feedback and damage classification.
	var a := start*pose+Vector3.UP*FOOT_OFFSET
	var b := end*pose+Vector3.UP*FOOT_OFFSET
	var hit := torso
	for shape in shapes:
		var scale: Vector3 = shape.radii+Vector3.ONE*margin
		var nearest := Geometry3D.get_closest_point_to_segment(Vector3.ZERO,
			(a-shape.centre)/scale,(b-shape.centre)/scale)
		if nearest.length_squared()>1.: continue
		var local: Vector3 = shape.centre+nearest*scale
		var point := pose*(local-Vector3.UP*FOOT_OFFSET)
		if hit.is_finite() and start.distance_squared_to(hit)<start.distance_squared_to(point):
			if (hit*pose).y<jaw or ((local-shape.centre)/shape.radii).length_squared()>1.: continue
		hit = point
	return hit

# A pilot may be peeking over cover. Check the actual head for a headshot,
# while keeping the centre test for splash margins and wings behind a wall.
static func clear_shot(shooter, origin: Vector3, point: Vector3, center: Vector3, target) -> bool:
	var aim := point if head_hit(point,center,target) else center
	return shooter.ray(origin,aim).is_empty()

# Combat only. The movement capsule and grapple attachment stay unchanged.
static func air_margin(target) -> float:
	if target.ground: return 0.
	return .16 if target.deployed else .08

static func pilot_contact(start: Vector3, end: Vector3, center: Vector3, target, radius := 0.) -> Vector3:
	var hit := body_contact(start,end,center,target,radius+air_margin(target))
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

static func rocket_tail(at: Vector3, velocity: Vector3, ticks_left: int) -> Vector3:
	return at-velocity*(mini(20,PULSE_TICKS-ticks_left)/60.)

static func explode(p, rocket: Array, ticks: int, at: Vector3, target = null, critical := false) -> Dictionary:
	var push: float = ROCKET_PUSH[rocket[2]]
	var direction: Vector3 = rocket[1].normalized()
	p.apply_tool_blast(at,push)
	return {"at":at,"tail":rocket_tail(rocket[0],rocket[1],ticks),"target":target,
		"critical":critical,"direction":direction,"push":push}

static func core_contact(start: Vector3, end: Vector3, core: Dictionary, projectile_radius := 0.) -> Vector3:
	if core.get("kind") == "Barrier":
		return preload("res://autocannon.gd").contact(start,end,core,projectile_radius)
	var center: Vector3 = core.position
	var radius := projectile_radius + (DISC_RADIUS if core.get("kind") == "Disc" else 1.5)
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
			if contact.is_finite() and clear_shot(p,start,contact,target.position,target):
				end = contact
				direct = target
				collided = true
		var beacon := {}
		for b in p.rocket_beacons:
			var contact := core_contact(start,end,b,ROCKET_RADIUS)
			if contact.is_finite() and (b.get("kind") == "Barrier" or not p.ray(start,b.position)):
				end = contact
				direct = null
				beacon = b
				collided = true
		p.rocket_ticks[i] -= 1
		if collided:
			var critical: bool = direct != null and head_hit(end,direct.position,direct)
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

static func min_length(p) -> float:
	return 0. if p.fang_drawn else MIN_LENGTH

static func mobility(body, radial: Vector3) -> float:
	if body.frozen or body.motion_rate <= 0. or body.controlling_rocket():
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
	solve_line(p,reel,mobility(p,radial),radial,target != null)
	if target:
		if not target.frozen: target.velocity = p.anchor_velocity
	elif p.anchor_id:
		p.anchor += p.anchor_velocity * p.motion_dt

# The airborne forecast uses this same constraint on a copy of the state.
static func solve_line(p, reel: bool, own: float, radial: Vector3, live_target := false):
	if own <= 0. or p.motion_dt <= 0.: return
	var offset: Vector3 = p.position - p.anchor
	var minimum := min_length(p)
	var remaining: float = maxf(0.0, p.rope_length - minimum)
	# Ease the winch under lateral load. Late reeling on a tight arc
	# gives less leverage than building momentum on a wider approach.
	# At contact there is no radial direction. Treat all relative motion as lateral.
	var relative: Vector3 = p.velocity - p.anchor_velocity
	var transverse := (relative - radial * relative.dot(radial)).length()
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
			p.rope_length = minimum
		else:
			p.rope_length -= p.reel_speed * p.motion_dt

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
	if p.fang_drawn and p.anchor_id:
		# Prevent the pilots crossing and reversing tension on successive ticks.
		# At zero length, match velocities and recover any blocked travel slowly.
		var limit: float = offset.length() / p.motion_dt
		if p.rope_length == 0.:
			# Only the host can resolve capsule contact. Replay and forecasts
			# keep the final spacing instead of pulling through the other pilot.
			var closing: float = p.reel_speed + (10. if live_target else 0.)
			correction = p.anchor_velocity - p.velocity - radial * minf(limit, closing)
		else:
			var motion: Vector3 = p.velocity - p.anchor_velocity + correction
			correction += radial * maxf(0., -motion.dot(radial) - limit)
			var settle := 1. - smoothstep(0., MIN_LENGTH, p.rope_length)
			correction -= (motion - radial * motion.dot(radial)) * settle
	var share: float = own / (own + p.anchor_mobility)
	p.velocity += correction * share
	p.anchor_velocity -= correction * (1.0 - share)
