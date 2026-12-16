extends RefCounted

const PULSE_SPEED := 120.0
const PULSE_TICKS := 180
const RADIUS := 8.0
const HOOK_SPEED := 540.0
const HOOK_TICKS := 28

static func step(p, flags: int, look: Vector3):
	p.tool_equipped = p.utility_only or bool(flags & p.UTILITY)
	p.tool_is_hook = p.using_grapple(bool(flags & p.HOOK))
	# Holstering keeps the line. Equipping a different utility replaces it.
	if p.tool_equipped and not p.tool_is_hook:
		p.hook_flying = false
		p.tethered = false
	var origin: Vector3 = p.position + Vector3.UP * (0.15 if p.slide else 0.6)
	if p.tool_reload > 0:
		p.tool_reload = maxf(0, p.tool_reload - p.DT)
		if p.tool_reload <= 0.00001:
			p.tool_ammo = p.TOOL_CAPACITY
			p.tool_reload = 0.0
	if p.tool_equipped:
		if p.tool_is_hook:
			if flags & p.USE_TOOL:
				if p.tethered or p.hook_flying:
					p.tethered = false
					p.hook_flying = false
				else:
					p.hook_flying = true
					p.hook_position = origin
					p.hook_velocity = look * HOOK_SPEED
					p.hook_ticks = HOOK_TICKS
			if flags & p.RELEASE_TOOL:
				p.tethered = false
				p.hook_flying = false
		elif p.tool_reload == 0:
			if flags & p.REFILL and p.tool_ammo < p.TOOL_CAPACITY:
				p.tool_reload = 1.5
			elif flags & p.USE_TOOL and p.tool_ammo > 0 and p.rockets.size() < p.TOOL_CAPACITY:
				p.rockets.append([origin, look * PULSE_SPEED])
				p.rocket_ticks.append(PULSE_TICKS)
				p.tool_ammo -= 1
	if p.hook_flying:
		advance_hook(p)
	advance_pulses(p, bool(flags & p.SLIDE))
	if not p.tethered:
		p.anchor_id = 0
		p.reel_speed = 0.0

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
		var hit := capsule_contact(origin, end, target.position)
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
		p.rope_length = p.position.distance_to(p.anchor)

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

static func capsule_contact(start: Vector3, end: Vector3, center: Vector3) -> Vector3:
	var half_axis := Vector3.UP * 0.52
	var pair := Geometry3D.get_closest_points_between_segments(start, end,
		center - half_axis, center + half_axis)
	return pair[0] if pair[0].distance_to(pair[1]) <= 0.38 else Vector3.INF

static func advance_pulses(p, crouched: bool):
	for i in range(p.rockets.size() - 1, -1, -1):
		var pulse: Array = p.rockets[i]
		var start: Vector3 = pulse[0]
		var end: Vector3 = start + pulse[1] * p.DT
		var surface: Dictionary = p.ray(start, end)
		var collided := not surface.is_empty()
		if collided:
			end = surface.position
		# Only authority supplies other pilots. Clip to terrain before checking capsules.
		for target in p.tool_targets:
			if target == p or target.disabled:
				continue
			var contact := capsule_contact(start, end, target.position)
			if contact.is_finite():
				end = contact
				collided = true
		p.rocket_ticks[i] -= 1
		if collided:
			p.tool_blasts.append(end)
			p.apply_tool_blast(end, crouched)
		if collided or p.rocket_ticks[i] <= 0:
			p.rockets.remove_at(i)
			p.rocket_ticks.remove_at(i)
		else:
			pulse[0] = end

static func impulse(offset: Vector3, crouched: bool) -> Vector3:
	var scale := clampf((RADIUS - offset.length()) / (RADIUS - 1.0), 0, 1)
	var direction := offset.normalized() if not offset.is_zero_approx() else Vector3.UP
	return direction * scale * (27.1 if crouched else 22.2)

const REEL_SPEED := 38.0
const REEL_ACCEL := 380.0
const MIN_LENGTH := 1.0

static func mobility(body, radial: Vector3) -> float:
	if body.frozen:
		return 0.0
	if not body.deployed:
		return 1.0
	var alignment: float = body.axis.dot(radial)
	return lerpf(0.25, 1.0, alignment * alignment)

static func swing(p, reel: bool):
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
	var previous: float = p.reel_speed
	p.reel_speed = 0.0
	if reel and remaining > 0:
		var ramp: float = REEL_ACCEL * p.DT
		# Reserve enough distance to brake over subsequent fixed steps.
		var steps := ceilf(sqrt(2.0 * remaining / (ramp * p.DT) + 0.25) - 0.5)
		var safe_speed: float = remaining / (steps * p.DT) + ramp * (steps - 1) * 0.5
		p.reel_speed = minf(minf(REEL_SPEED, previous + ramp), safe_speed)
		if remaining <= ramp * p.DT:
			p.reel_speed = remaining / p.DT
			p.rope_length = MIN_LENGTH
		else:
			p.rope_length -= p.reel_speed * p.DT

	var relative: Vector3 = p.velocity - p.anchor_velocity
	var next: Vector3 = offset + relative * p.DT
	var excess: float = next.length() - p.rope_length
	var correction := Vector3.ZERO
	if excess > 0:
		# Leave only a small fraction of one step of stretch. Cap recovery
		# from a blocked line so clearing a wall cannot launch either pilot.
		var outward := maxf(0, relative.dot(radial))
		var pull := minf(0.94 * excess / p.DT, outward + p.reel_speed + 10.0)
		# Recover stretch gradually without injecting extra reel speed.
		var normal := next.normalized()
		var extended: float = offset.length() - p.rope_length - p.reel_speed * p.DT
		if extended < 0.01:
			pull = minf(pull, maxf(0, relative.dot(normal) + p.reel_speed))
		# Pull along the current radius through the arc instead of
		# shaving off a little tangential speed on every physics tick.
		var projection := radial.dot(normal)
		if projection > 0.9:
			correction = -radial * (pull / projection)
		else:
			correction = -normal * pull
	elif reel and previous > p.reel_speed and offset.length() >= p.rope_length - 0.01:
		# Brake only the reel's own closing speed at the end of the stroke.
		correction = radial * minf(maxf(0, -relative.dot(radial) - p.reel_speed), previous - p.reel_speed)
	var own := mobility(p, radial)
	var share: float = own / (own + p.anchor_mobility)
	p.velocity += correction * share
	p.anchor_velocity -= correction * (1.0 - share)
	if target:
		if not target.frozen:
			target.velocity = p.anchor_velocity
	elif p.anchor_id:
		p.anchor += p.anchor_velocity * p.DT
