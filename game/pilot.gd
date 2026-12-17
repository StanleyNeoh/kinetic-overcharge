extends CharacterBody3D

const Arena = preload("res://arena.gd")
const TUNING := {
	"baseline": {"rear_blast": 18.0},
	"quick": {"rear_blast": 20.25},
}
var tuning := "baseline"

const DT := 1.0/60
const GRAVITY := 30.0
const WALK_SPEED := 8.0
const SPRINT_SPEED := 22.0
const JUMP_SPEED := 18.0
const STAMINA_MAX := 360
const AIR_STRAFE_ACCEL := 32.0
const JUMP := 1
const WING := 2
const LOCK := 4
const BRAKE := 8
const BOOST := 16
const BOOST_COST := 16
const BOOST_HEAL_DELAY := 0.55
const SOFT_LIMIT := 180.0
const MAX_SPEED := 400.0
const ARMOR_MIN_HP := 30.
const ARMOR_HP := 10.

const ARMOR_RESISTANCE := .80
const HEAL_DELAY := 3.0
const INVERT := 32
const CROUCH := 64
const CROUCH_DROP := .5
const CROUCH_SPEED := 4.
const RESET := 128
const PRESS := 256
const AUTO_FIRE := 512
const REAR := 1024
const FORWARD := 2048
const SPRINT := 4096
const Utility = preload("res://movement_utility.gd")
const UTILITY := 8192
const USE_TOOL := 32768
const REEL := 65536
const RELEASE_TOOL := 262144
const DETONATE := 16384
const HELD_MASK := AUTO_FIRE | DETONATE | UTILITY | REEL | SPRINT | JUMP | LOCK | BRAKE | CROUCH
const INPUT_MASK := 524287
const SERVER_STATE := ["position","velocity","axis","deployed","shift","hp","heal","ground","jump_buffer","launch","outside","deaths","stamina","rest_ticks","sprinting","forward_blast","wing_buffer","floor_axis","team_mode","disabled","frozen","motion_rate","armored","healing_blocked","continuous","safe","spawn",
	"tool_equipped", "tethered", "anchor", "scoped", "wall_normal", "wall_grace", "wall_exhausted",
	"hook_flying", "hook_position", "hook_velocity", "hook_ticks", "anchor_id", "anchor_deaths", "rope_length", "reel_speed", "anchor_velocity", "anchor_mobility", "rockets", "rocket_ticks", "crouched"]
var collider: CollisionShape3D
var crouched := false:
	set(value):
		if crouched == value: return
		crouched = value
		if collider:
			# Keep the foot position and the network origin fixed as the head drops.
			collider.shape.height = 1.8 - stance_drop
			collider.position.y = -.5 * stance_drop
var stance_drop: float:
	get: return CROUCH_DROP if crouched else 0.
var eye_offset: Vector3:
	get: return Vector3.UP * (.6 - stance_drop)
var axis := Vector3.FORWARD
var deployed := false
var shift := 0.0
var hp := 100.0
var heal := 0.0
var ground := false
var jump_buffer := 0.0
var launch := 0.0
var outside := 0.0
var deaths := 0
var stamina := STAMINA_MAX
var rest_ticks := 0
var wall_normal := Vector3.ZERO
var wall_grace := 0.0
var wall_exhausted := false
var wall_running: bool:
	get: return wall_normal != Vector3.ZERO and wall_grace <= 0.
var sprinting := false
var forward_blast := false
var wing_buffer := 0.0
var floor_axis := Vector3.UP
var arena_id := 0
enum Modifier { STANDARD, LOW_GRAVITY, UNLIMITED_BOOST, PERMANENT_WINGS, GRAPPLE_ONLY, FRIENDLY_FIRE }
var modifier_id: int = Modifier.STANDARD
var gravity: float:
	get: return GRAVITY * 0.5 if arena_id == Arena.Catalog.ORBIT or modifier_id == Modifier.LOW_GRAVITY else GRAVITY
var boost_cost: float:
	get: return 0.0 if modifier_id == Modifier.UNLIMITED_BOOST else damage_taken(BOOST_COST)
var boost_lethal: bool:
	get: return boost_cost > 0. and hp <= boost_cost
var utility_only: bool:
	get: return modifier_id == Modifier.GRAPPLE_ONLY
var channels: Array = Arena.CHANNELS
var spawn := Arena.START
var safe := false
var online := false
var step_event := ""
var pulse_origin := Vector3.ZERO
var boosted := false
var team_mode := false
var disabled := false
var frozen := false
# Preserve velocity in pilot time, including through a complete stop.
var motion_rate := 1.
var scoped := false
const SCOPE_MOVE_SCALE := 0.6
var motion_dt: float:
	get: return DT*motion_rate
var armored := false
var healing_blocked := false
var continuous := false
var tool_equipped := false
var hook_flying := false
var hook_position := Vector3.ZERO
var hook_velocity := Vector3.ZERO
var hook_ticks := 0
var tethered := false
var anchor := Vector3.ZERO
var anchor_id := 0
var anchor_deaths := 0
var rope_length := 0.0
var reel_speed := 0.0
var anchor_velocity := Vector3.ZERO
var anchor_mobility := 0.0
# Host prepares all movement before solving shared lines and sweeping capsules.
var defer_motion := false
var motion_pending := false
var motion_flags := 0
var rockets := []
# A rocket lives for at most 180 ticks. Keep full magazines within the snapshot budget.
var rocket_ticks := PackedByteArray()
var tool_id := 0
var tool_targets := []
var rocket_beacons := []
var tool_cue := ""
var tool_blasts := []
var is_operator := false

func apply_tool_blast(origin: Vector3, push := 1.0):
	if disabled or frozen:
		return
	var impulse := Utility.impulse(position - origin) * push
	velocity = (velocity + impulse).limit_length(MAX_SPEED)

func _ready():
	collision_layer = 2
	collision_mask = 1
	collider = CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.height = 1.8
	capsule.radius = 0.38
	collider.shape = capsule
	add_child(collider)
	reset()

func snapshot() -> Array:
	var values := []
	for key in SERVER_STATE:
		var value = get(key)
		if value is PackedByteArray: value = value.duplicate()
		values.append(value.duplicate(true) if value is Array else value)
	return values

func restore(values: Array):
	for i in SERVER_STATE.size():
		var value = values[i]
		if value is PackedByteArray: value = value.duplicate()
		set(SERVER_STATE[i],value.duplicate(true) if value is Array else value)

func reset():
	crouched = false
	wall_exhausted = false
	_clear_wall()
	hook_flying = false
	hook_position = Vector3.ZERO
	hook_velocity = Vector3.ZERO
	hook_ticks = 0
	rockets.clear()
	rocket_ticks.clear()
	tethered = false
	anchor = Vector3.ZERO
	anchor_id = 0
	anchor_deaths = 0
	rope_length = 0
	reel_speed = 0
	anchor_velocity = Vector3.ZERO
	anchor_mobility = 0
	tool_equipped = false
	scoped = false
	position = spawn
	velocity = Vector3.ZERO
	hp = 100
	heal = 0
	outside = 0
	deployed = false
	ground = false
	shift = 0
	launch = 0
	jump_buffer = 0
	wing_buffer = 0
	stamina = STAMINA_MAX
	rest_ticks = 0
	sprinting = false
	floor_axis = Vector3.UP

static func impact(speed: float) -> float:
	return minf(8.0, maxf(0, speed-10) * 0.1)

func alignment() -> float:
	return absf(axis.dot(velocity.normalized())) if deployed and velocity.length()>0.1 else 1.0

func ray(start: Vector3, end: Vector3) -> Dictionary:
	return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(start,end,1))

func fly(look: Vector3, wish: Vector3, flat_forward: Vector3, forward_input: float, locked: bool, brake: bool, opening: bool):
	var speed := velocity.length()
	var direction := velocity.normalized()
	if speed <= gravity * motion_dt:
		velocity.y -= gravity*motion_dt
		return
	var target := look if locked else direction
	if locked and absf(axis.dot(target)) <= 0.00001:
		# Match dominant component signs to keep ties symmetric.
		if axis[axis.abs().max_axis_index()] * target[target.abs().max_axis_index()] < 0:
			target = -target
	elif axis.dot(target)<0:
		target = -target
	var dot := clampf(axis.dot(target),0,1)
	if not opening and (locked or dot>0.00001):
		axis = axis.lerp(target, motion_dt*(10 if locked else 6*dot)).normalized()
	var guide := axis if axis.dot(direction)>=0 else -axis
	var aligned := alignment()
	if aligned <= 0.00001: guide = Vector3.ZERO
	# As the wing stalls, gravity takes over from both lift and steering.
	var authority := smoothstep(3,15,speed)
	var lift := Vector3.UP.slide(direction) * gravity * 0.97 * authority * aligned
	var steer_input := wish
	if locked:
		steer_input += (look - flat_forward) * forward_input
	var steer := guide.slide(direction) + steer_input.slide(direction)*0.31
	# Finite lateral force makes fast turns sweep wider. Braking trades speed for grip.
	var turn_force := lerpf(44 if brake else 72, 132 if brake else 104, smoothstep(40,80,speed))
	var acceleration := Vector3.DOWN * gravity + lift + steer.limit_length() * turn_force * authority
	# Only gravity along the actual path can add speed. Use this tick's travel
	# direction so pulling up spends energy even while the nose is still turning.
	var travel := (velocity + acceleration * motion_dt).normalized()
	velocity = travel * maxf(0, speed - gravity * travel.y * motion_dt)
	var drag := 0.028 + (1-aligned)*0.95 + (1.3 if brake else 0.0)
	velocity *= 1-drag*motion_dt

func near_terrain(origin: Vector3) -> bool:
	var pulse := SphereShape3D.new()
	pulse.radius = 1.0
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = pulse
	query.transform = Transform3D(Basis.IDENTITY, origin)
	query.collision_mask = 1
	return not get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty()

func boundary_expired() -> bool:
	return outside >= 3 or is_equal_approx(outside, 3.0)

func pace(flags: int) -> float:
	if crouched: return CROUCH_SPEED
	return SPRINT_SPEED if sprinting or (flags & SPRINT and stamina and not ground) else WALK_SPEED

func damage_taken(amount: float) -> float:
	return amount * (1.0 - ARMOR_RESISTANCE) if armored else amount

func took_damage(before: float) -> bool:
	return hp < before

func step(cmd: Array):
	motion_pending = false
	tool_cue = ""
	tool_blasts.clear()
	step_event = ""
	boosted = false
	if disabled:
		return
	var flags: int = cmd[3]
	if team_mode:
		flags &= ~RESET
	if flags & RESET:
		step_event = "reset"
		forward_blast = false
		reset()
		return
	var basis_view := Basis(Vector3.UP,cmd[0])
	var look := -(basis_view*Basis(Vector3.RIGHT,cmd[1])).z
	var move: Vector2 = cmd[2]
	if scoped: move *= SCOPE_MOVE_SCALE
	var wish := basis_view*Vector3(move.x,0,move.y)
	var brake := bool(flags & BRAKE)
	var jumping := bool(flags & JUMP)
	if not jumping or flags & PRESS or ground: wall_exhausted = false
	shift = maxf(0,shift-motion_dt)
	heal = maxf(0,heal-DT)
	if not armored and hp > 0 and not healing_blocked and (heal <= 0 or continuous) and (boost_cost == 0 or not flags & BOOST):

		hp = minf(100,hp+25*DT)
	if frozen:
		return
	if flags & PRESS:
		jump_buffer = 0.1
	if flags & WING:
		wing_buffer = 0.1
	if flags & INVERT:
		forward_blast = not forward_blast
	var takeoff := ground and (jumping or jump_buffer>0)
	if ground and flags & CROUCH and not takeoff:
		crouched = true
	elif crouched and not test_move(global_transform,Vector3.UP*CROUCH_DROP):
		crouched = false
	sprinting = ground and not takeoff and bool(flags & SPRINT) and not crouched and wish.length_squared() > .01 and stamina > 0 and (sprinting or stamina >= 60)
	if sprinting:
		stamina -= 1
		rest_ticks = 30 if stamina else 60
	elif rest_ticks:
		rest_ticks -= 1
	else:
		stamina = mini(STAMINA_MAX,stamina+2)
	if ground:
		if not takeoff:
			var tangent := wish.slide(floor_axis).normalized()*wish.length()
			var target := tangent*pace(flags)
			if sprinting and velocity.dot(tangent)>SPRINT_SPEED:
				target = tangent*maxf(SPRINT_SPEED,velocity.dot(tangent)-3*motion_dt)
			velocity = velocity.move_toward(target,(108 if sprinting else 76)*motion_dt)
		velocity.y -= gravity*motion_dt
		if takeoff:
			velocity.y = JUMP_SPEED
			ground = false
			jump_buffer = 0
			try_vault(wish)
	var toggle := wing_buffer>0 and shift<=0 and not ground
	if modifier_id == Modifier.PERMANENT_WINGS:
		toggle = not ground and not deployed
		wing_buffer = 0
	if toggle:
		deployed = not deployed
		axis = look
		wing_buffer = 0
		shift = 0.15
	if ground or deployed or tethered or flags & BOOST:
		_clear_wall()
	if not ground:
		if deployed:
			fly(look,wish,-basis_view.z,maxf(0,-move.y),bool(flags & LOCK),brake,toggle)
		elif takeoff or tethered or flags & BOOST or not _wall_step(wish,flags):
			# Only cap speed along the input. Turning opens more room to accelerate.
			var direction := wish.normalized()
			var room := pace(flags) * wish.length() - velocity.dot(direction)
			var accel := Vector2(move.x * AIR_STRAFE_ACCEL, move.y * 7.0).length()
			velocity += direction * clampf(room, 0.0, accel * motion_dt)
			velocity.y -= gravity * motion_dt
	if flags & BOOST:
		var blast_override := flags & (REAR | FORWARD)
		var forward := forward_blast if blast_override == 0 else blast_override == FORWARD
		var dir := -look if forward else look
		var strength := 18.0 if forward else float(TUNING[tuning].rear_blast)
		boosted = true
		pulse_origin = position - dir
		var surface := ray(position, pulse_origin)
		if not surface.is_empty():
			pulse_origin = surface.position + dir * 0.02
		if near_terrain(pulse_origin):
			strength *= 1.35
		velocity += dir*strength
		if boost_cost:
			hp -= boost_cost
			heal = maxf(heal,BOOST_HEAL_DELAY)
	Utility.step(self, flags, look)
	if launch<=0:
		for p in channels:
			if Arena.in_channel(position,p):
				velocity.y = maxf(velocity.y,60)
				launch = 1.8
	motion_pending = true
	motion_flags = flags
	if not defer_motion:
		solve_tether()
		finish_motion()

func _clear_wall():
	wall_normal = Vector3.ZERO
	wall_grace = 0.

func _wall_step(wish: Vector3, flags: int) -> bool:
	# A quick release and re-press can arrive in the same physics tick.
	if wall_normal != Vector3.ZERO and flags & PRESS:
		velocity = velocity.slide(wall_normal) + wall_normal * 10.
		velocity.y = maxf(velocity.y,11.)
		jump_buffer = 0.
		_clear_wall()
		return true
	if wall_grace > 0.:
		wall_grace = maxf(0.,wall_grace-motion_dt)
		if not wall_grace: _clear_wall()
		return false

	if wall_exhausted or not (flags & JUMP) or velocity.y < -9.:
		if wall_running: wall_grace = .16
		return false
	if not wall_running and wish.is_zero_approx(): return false
	var probe := -wall_normal if wall_running else wish.normalized()
	var hit := ray(position,position+probe*.9)
	if hit.is_empty() or absf(hit.normal.y) > .15:
		if wall_running: wall_grace = .16
		return false
	var normal := Vector3(hit.normal.x,0.,hit.normal.z).normalized()
	var along := Vector3.UP.cross(normal)
	var speed := velocity.dot(along)
	if wall_running:
		wall_exhausted = absf(speed) < 6.
		if normal.dot(wall_normal) < .95 or wish.dot(normal) > .2 or wall_exhausted:
			wall_grace = .16
			return false
	else:
		var approach := -velocity.dot(normal)
		if wish.dot(normal) > -.2 or absf(speed) < 8.: return false
		if approach < -1. or approach > 20.: return false
		if normal.dot(position-hit.position) > .56: return false

	# Both axes are horizontal. Friction limits the run without losing height.
	wall_normal = normal
	shift = 0.
	velocity = along*move_toward(speed,0.,5.*motion_dt) - normal*1.5
	return true

func solve_tether():
	if motion_pending and tethered:
		Utility.swing(self, tool_equipped and bool(motion_flags & REEL))

func finish_motion():
	defer_motion = false
	if not motion_pending:
		return
	motion_pending = false
	if velocity.length()>SOFT_LIMIT:
		velocity = velocity.limit_length(MAX_SPEED)
		velocity = velocity.move_toward(Vector3.ZERO,(velocity.length()-SOFT_LIMIT)*motion_dt*1.7)
	resolve_motion(motion_flags)
	for timer in ["jump_buffer","wing_buffer","launch"]:
		set(timer,maxf(0,get(timer)-motion_dt))
	if maxf(absf(position.x),absf(position.z))>Arena.Catalog.LIMITS[arena_id] or position.y>Arena.CEILING or (Arena.below_course(position) if arena_id == Arena.Catalog.OVERCHARGE else position.y < -1):
		outside += DT
	else:
		outside = 0
	if hp<=0 or ((online or not safe) and boundary_expired()):
		deaths += 1
		step_event = "death"
		if team_mode:
			hp = minf(hp,0)
		else:
			reset()

func resolve_motion(flags: int):
	var jumping := bool(flags & JUMP)
	var travel := velocity*motion_dt
	var was_ground := ground
	var was_flat := floor_axis.y > .9999
	ground = false
	var worst := 0.0
	for i in 4:
		var hit := move_and_collide(travel)
		if not hit:
			break
		var n := hit.get_normal()
		if wall_running and absf(n.y) <= .15:
			n = Vector3(n.x,0.,n.z).normalized()
		if n.y <= 0.65:
			worst = maxf(worst, -velocity.dot(n))
		if n.y>0.65:
			ground = true
			floor_axis = n
			deployed = false
		velocity = velocity.slide(n)
		travel = hit.get_remainder().slide(n)
		if travel.length_squared()<0.000001:
			break
	# Uphill motion is tangent to the floor despite having positive world Y.
	if was_ground and not ground and not jumping and minf(velocity.y,velocity.dot(floor_axis)) <= 0.001 and not deployed:
		# Follow the downhill ramp even when a boost carries us past the lip in one tick.
		var snap := 0.22 + (velocity.length()*motion_dt*0.25 if sprinting else 0.0)
		var probe := move_and_collide(Vector3.DOWN*snap,true)
		if probe and probe.get_normal().y>0.65:
			position += probe.get_travel()
			floor_axis = probe.get_normal()
			ground = true
			velocity = velocity.slide(floor_axis)
		else:
			# A capsule already overlapping a seam can miss the downward sweep.
			var support := ray(position, position + Vector3.DOWN * 0.94)
			if support and support.normal.y > 0.65:
				floor_axis = support.normal
				ground = true
				velocity = velocity.slide(floor_axis)
	# A downward sweep on very wide slabs can report travel into the slab.
	# Verify the capsule height on flat ground against the actual supporting face.
	if was_ground and was_flat and ground and floor_axis.y > .9999:
		var support := ray(position,position+Vector3.DOWN*1.0)
		if support and support.normal.y > .9999 and position.y-support.position.y < .92:
			position.y = support.position.y+.901
	if ground: _clear_wall()
	if ground and not was_ground and not jumping:
		velocity = velocity.limit_length(pace(flags))
	if worst>10 and not safe and hp > 1:
		hp = maxf(1, hp - damage_taken(impact(worst)))
		heal = HEAL_DELAY

func try_vault(wish: Vector3):
	if wish.length()<0.5 or velocity.dot(wish)<=0:
		return
	var reach := wish.normalized()*1.4
	var feet := position-Vector3.UP*0.9
	if not ray(feet+Vector3.UP*0.2,feet+Vector3.UP*0.2+reach):
		return
	var top := ray(feet+reach+Vector3.UP*1.4,feet+reach)
	if top.is_empty() or top.normal.y<0.65:
		return
	var rise: float = top.position.y-feet.y
	if rise<0.15 or rise>1.3:
		return
	# Sweep the whole capsule through both legs before committing to the lift.
	var lift := Vector3.UP*(rise+0.02)
	if not test_move(global_transform,lift) and not test_move(global_transform.translated(lift),reach):
		position += lift
