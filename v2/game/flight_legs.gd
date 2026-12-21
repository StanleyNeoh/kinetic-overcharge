extends Node3D
# First-person view model. Keep proportions but fit the whole stride within
# the pilot's collision radius so nearby walls cannot cut through the boots.
const InkPilot = preload("res://ink_pilot.gd")
const LENGTH = 0.516
const HIP_CENTER := Vector3(0,-0.442,-0.411)
var rig: Skeleton3D
var role := ""
var phase := 0.0
var stride := Vector3.ZERO
var airborne := 0.0
var tuck := 0.0

func _init():
	hide()
	scale = Vector3.ONE*0.21

func paint(selected: String):
	if selected == role: return
	role = selected
	if rig: rig.free()
	rig = InkPilot.limbs(role,["Legs"])
	add_child(rig)
	# The waist shares vertices with both thighs. Move their parent into
	# eye-relative space too, preserving each class's pelvis-to-hip offset.
	var pelvis := rig.find_bone("pelvis")
	var left := rig.get_bone_global_rest(rig.find_bone("thigh.L")).origin
	var right := rig.get_bone_global_rest(rig.find_bone("thigh.R")).origin
	var pose := rig.get_bone_global_rest(pelvis)
	pose.origin += HIP_CENTER - (left+right)*.5
	rig.set_bone_global_pose(pelvis,pose)

func present(dt: float, pilot, eye: Vector3, yaw: float):
	position = eye
	rotation.y = yaw+PI
	var local: Vector3 = Basis(Vector3.UP,rotation.y).inverse()*pilot.velocity
	local.y = 0
	var blend := 1-exp(-18*dt)
	var running: bool = pilot.ground
	stride = stride.lerp((local/9).limit_length() if running else Vector3.ZERO,blend)
	airborne = lerpf(airborne,float(not running),blend)
	tuck = lerpf(tuck,float(pilot.deployed),blend)
	if not pilot.frozen:
		phase += dt*pilot.motion_rate*minf(18,local.length()*1.9)
	for i in 2:
		var side := i*2-1
		var hip := HIP_CENTER + Vector3.RIGHT*side*0.185
		var step := sin(phase)*side*stride
		step.x *= 0.058
		step.z *= 0.31
		var lift := maxf(0,cos(phase)*side)*stride.length()*0.178
		var ankle := Vector3(side*0.214,-1.391+lift+pilot.stance_drop,0.035)+step
		ankle = ankle.lerp(Vector3(side*0.239,-1.31+side*0.09,-0.01+side*0.075-tuck*0.129),airborne)
		# Two equal links with a forward, slightly outward knee pole.
		var axis := hip.direction_to(ankle)
		var pole := Vector3(side*0.28,0,1).slide(axis).normalized()
		var bend := sqrt(maxf(0,LENGTH*LENGTH-hip.distance_squared_to(ankle)*0.25))
		var knee := hip.lerp(ankle,0.5)+pole*bend
		var suffix := ".L" if side>0 else ".R"
		var thigh := rig.find_bone("thigh"+suffix)
		var shin := rig.find_bone("shin"+suffix)
		var foot := rig.find_bone("foot"+suffix)
		InkPilot.fit_segment(rig,thigh,shin,hip,knee)
		InkPilot.fit_segment(rig,shin,foot,knee,ankle)
		var boot := Basis.from_euler(Vector3(.46*airborne+lift,side*.13,0))
		rig.set_bone_global_pose(foot,Transform3D(boot*rig.get_bone_global_rest(foot).basis,ankle))
