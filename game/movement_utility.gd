extends RefCounted

const PULSE_SPEED := 120.0
const PULSE_TICKS := 180
const RADIUS := 8.0
const HOOK_SPEED := 540.0
const HOOK_TICKS := 28

static func step(p, flags: int, look: Vector3):
	p.tool_equipped = bool(flags & p.UTILITY)
	p.tool_is_hook = bool(flags & p.HOOK)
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
	var previous_anchor: Vector3 = p.anchor
	if p.tethered and p.anchor_id and p.tool_id:
		follow_target(p)
	if not p.tethered:
		p.anchor_id = 0
	else:
		swing(p, previous_anchor, p.tool_equipped and p.tool_is_hook and bool(flags & p.REEL))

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
		return
	p.tethered = false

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
	return direction * scale * (135.0 if crouched else 90.0)

static func swing(p, previous_anchor: Vector3, reel: bool):
	var offset: Vector3 = p.position - p.anchor
	if reel and p.rope_length > 1.0:
		p.rope_length = maxf(1.0, p.rope_length - 38.0 * p.DT)
	# Constrain the next displacement, letting collision resolution sweep the capsule.
	var predicted: Vector3 = offset + p.velocity * p.DT
	if predicted.length() <= p.rope_length:
		return
	var corrected: Vector3 = (predicted.limit_length(p.rope_length) - offset) / p.DT
	# Keep tangential momentum through the arc without accelerating through obstructions.
	var anchor_speed: float = previous_anchor.distance_to(p.anchor) / p.DT
	var limit: float = p.velocity.length() + anchor_speed + (38.0 if reel else 0.0)
	p.velocity = corrected.limit_length(limit)
