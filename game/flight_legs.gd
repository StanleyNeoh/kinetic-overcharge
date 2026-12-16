extends Node3D
# First-person view model. Keep proportions but fit the whole stride within
# the pilot's collision radius so nearby walls cannot cut through the boots.
const Armor = preload("res://armor_mesh.gd")
const LENGTH = 0.516
const PALETTE = preload("res://hero_pose.gd").PALETTE
var role := ""
var phase := 0.0
var stride := Vector3.ZERO
var airborne := 0.0
var tuck := 0.0
var slide := 0.0
var crouch := 0.0

func _init():
	hide()
	scale = Vector3.ONE*0.21
	paint("Hacker")

func paint(selected: String):
	if selected == role: return
	role = selected
	for child in get_children(): child.free()
	var colors: Array = PALETTE[role]
	var thigh := Armor.new(colors[0],colors[1])
	thigh.thigh(Vector3.ZERO,Vector3.DOWN*LENGTH)
	var shin := Armor.new(colors[0],colors[1])
	shin.shin(Vector3.ZERO,Vector3.DOWN*LENGTH)
	var foot := Armor.new(colors[0],colors[1])
	foot.boot(Vector3.ZERO)
	for part in [thigh,shin,foot]:
		var model: MeshInstance3D = part.bake()
		model.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(model)
		add_child(model.duplicate())

func present(dt: float, pilot, eye: Vector3, yaw: float):
	position = eye
	rotation.y = yaw+PI
	var local: Vector3 = Basis(Vector3.UP,rotation.y).inverse()*pilot.velocity
	local.y = 0
	var blend := 1-exp(-18*dt)
	var running: bool = (pilot.ground or pilot.wall!=Vector3.ZERO) and not pilot.slide
	stride = stride.lerp((local/9).limit_length() if running else Vector3.ZERO,blend)
	airborne = lerpf(airborne,float(not running and not pilot.slide),blend)
	tuck = lerpf(tuck,float(pilot.deployed),blend)
	slide = lerpf(slide,float(pilot.slide),blend)
	var low: bool = running and bool(pilot.motion_flags & pilot.SLIDE)
	crouch = lerpf(crouch,float(low),blend)
	if not pilot.frozen:
		phase += dt*minf(18,local.length()*1.9)
	for i in 2:
		var side := i*2-1
		var hip := Vector3(side*0.185,-0.442-0.104*slide-0.06*crouch,-0.411-0.11*slide)
		var step := sin(phase)*side*stride
		step.x *= 0.058
		step.z *= 0.31
		var lift := maxf(0,cos(phase)*side)*stride.length()*0.178
		var ankle := Vector3(side*0.214,-1.391+lift+0.13*crouch,0.035)+step
		ankle = ankle.lerp(Vector3(side*0.239,-1.31+side*0.09,-0.01+side*0.075-tuck*0.129),airborne)
		ankle = ankle.lerp(Vector3(side*0.234,-1.023,0.352+side*0.083),slide)
		# Two equal links with a forward, slightly outward knee pole.
		var axis := hip.direction_to(ankle)
		var pole := Vector3(side*0.28,0,1).slide(axis).normalized()
		var bend := sqrt(maxf(0,LENGTH*LENGTH-hip.distance_squared_to(ankle)*0.25))
		var knee := hip.lerp(ankle,0.5)+pole*bend
		segment(get_child(i),hip,knee)
		segment(get_child(i+2),knee,ankle)
		var boot := get_child(i+4) as Node3D
		boot.position = ankle
		boot.rotation = Vector3(0.46*airborne-0.67*slide+lift,side*0.13,0)

func segment(part: Node3D, a: Vector3, b: Vector3):
	part.position = a
	part.quaternion = Quaternion(Vector3.DOWN,a.direction_to(b))
	part.scale.y = a.distance_to(b)/LENGTH
