extends MeshInstance3D

const Combat = preload("res://team_combat.gd")
const STEPS := 20
const STEP := 1. / 120.
const LENGTH := 1.05
const PINK := Color("ff48cb")
const CYAN := Color("33ecff")

var last := PackedVector3Array()
var chain := PackedVector3Array()
var accumulated := 0.
var mount: Node3D
var ribbon := ImmediateMesh.new()
var paint := StandardMaterial3D.new()
var core := GradientTexture1D.new()
var color := Color.TRANSPARENT
var points := PackedVector3Array()
var edges := PackedVector3Array()

func _init():
	mesh = ribbon
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	core.gradient = Gradient.new()
	core.gradient.offsets = PackedFloat32Array([0., .26, .36, .45, .55, .64, .74, 1.])
	paint.albedo_texture = core
	paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	points.resize(STEPS + 1)
	edges.resize(STEPS + 1)

func attach(handle: Node3D):
	handle.find_child("Lash",true,false).hide()
	mount = handle.find_child("Tip",true,false)
	top_level = true
	handle.add_child(self)

# Verlet integration in world space. Only the first link is pinned to the grip.
# The first-person model is quarter scale, including its gravity and link length.
func dangle(dt: float, origin: Vector3, size: float, velocity: Vector3):
	var length := size * LENGTH / STEPS
	if chain.is_empty() or chain[0].distance_to(origin) > size * 2. + velocity.length() * dt:
		chain.resize(STEPS + 1)
		for i in STEPS + 1: chain[i] = origin + Vector3.DOWN * i * length
		last = chain.duplicate()
		accumulated = 0.
		return
	accumulated += minf(dt, .05)
	var ticks := floori(accumulated / STEP)
	accumulated -= ticks * STEP
	var start := chain[0]
	for frame in ticks:
		var pin := start.lerp(origin, (frame + 1.) / ticks)
		# Follow the pilot through high-speed traversal, preserving hand inertia.
		var drift := velocity * STEP * .96
		chain[0] = pin
		for i in range(1, STEPS + 1):
			var at := chain[i]
			chain[i] += drift + (at - last[i]) * .971 + Vector3.DOWN * size * 9.81 * STEP * STEP
			last[i] = at + drift
		for pass_id in 5:
			for i in range(1, STEPS + 1):
				var delta := chain[i] - chain[i-1]
				var correction := delta - delta.normalized() * length
				if i > 1:
					correction *= .5
					chain[i-1] += correction
				chain[i] -= correction
		# Enforce a hard length limit on rapid turns.
		for i in range(1, STEPS + 1):
			var corrected := chain[i-1] + (chain[i]-chain[i-1]).limit_length(length)
			# A constraint projection must not add velocity to the next step.
			last[i] += corrected - chain[i]
			chain[i] = corrected

func present(dt: float, camera: Camera3D, velocity: Vector3, swing: float, direction: Vector3, body = null, fx = null):
	var origin := mount.global_position
	var out: bool = body and (body.tethered or body.hook_flying)
	var reel: bool = out and body.motion_flags & body.REEL
	var size := .25 if body else 1.
	var phase := 1. - swing
	var extend := smoothstep(0., .13, phase) * (1. - smoothstep(.41, .8, phase))
	var eye := camera.global_position
	var tint := CYAN if out else PINK
	if color != tint:
		color = tint
		var fade := Color(tint, 0.)
		var glow := Color(tint, .26)
		core.gradient.colors = PackedColorArray([fade, glow, tint, Color.WHITE, Color.WHITE, tint, glow, fade])
	var time: float = Time.get_ticks_msec() * .001
	var end: Vector3 = (body.anchor if body.tethered else body.hook_position) if out else origin
	if out:
		# On release the shortened links carry the last direction, then fall.
		chain.resize(STEPS + 1)
		for i in STEPS + 1:
			chain[i] = origin + origin.direction_to(end) * size * LENGTH * i / STEPS
		last = chain.duplicate()
	else:
		dangle(dt, origin, size, velocity)
	var right := direction.cross(Vector3.UP).normalized()
	var up := right.cross(direction)
	# A travelling bend follows the hand, then the tip snaps across the reticle.
	var angle := lerpf(1.1, -1.1, smoothstep(.045, .37, phase))
	var tip := (eye if body else origin) + (direction * cos(angle) + right * sin(angle)) * Combat.WHIP.reach
	if body and extend > 0.:
		var wall: Dictionary = body.ray(eye, tip)
		if wall: tip = wall.position
	for i in STEPS + 1:
		var t := i / float(STEPS)
		if out:
			points[i] = origin.lerp(end, t)
		else:
			var bend := sin(PI * t) * minf(1., eye.distance_to(tip) / Combat.WHIP.reach)
			var strike := origin.lerp(tip, t) + bend * (right * (t - 1.) * 1.45 + up * (.65 - .8 * t))
			points[i] = (origin if i == 0 else chain[i]).lerp(strike, extend)
	for i in STEPS + 1:
		var travel := points[mini(i + 1, STEPS)] - points[maxi(i - 1, 0)]
		var depth := eye.distance_to(points[i])
		var width := clampf(depth * .03, .001, .16 if body else .035)
		if not out: width *= 1. - .94 * pow(i / float(STEPS), 3.)
		edges[i] = travel.cross(eye - points[i]).normalized() * width
	ribbon.clear_surfaces()
	ribbon.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP, paint)
	for i in STEPS + 1:
		ribbon.surface_set_uv(Vector2.ZERO)
		ribbon.surface_add_vertex(points[i] + edges[i])
		ribbon.surface_set_uv(Vector2.RIGHT)
		ribbon.surface_add_vertex(points[i] - edges[i])
	ribbon.surface_end()
	if fx and fx.active:
		fx.glow(origin, .008, tint, .8)
		if out:
			fx.glow(end, .27, tint, .88)
			for i in 5:
				var f := fposmod(time * (-.9 if reel else .33) + i * .2, 1.)
				fx.glow(origin.lerp(end, f), .11, Color.WHITE, .85)
