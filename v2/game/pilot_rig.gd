extends Node3D

const Assets = preload("res://assets.gd")
var rig: Skeleton3D
var animator: AnimationPlayer
var step := -1
var bones := {}

# First-person rigs share the class meshes, skin weights and materials. Only
# instantiate the skeleton and the panels visible from this camera.
static func limbs(role: String, panels: Array) -> Skeleton3D:
	var source := Assets.model(Assets.rig_path(role,2))
	var skeleton: Skeleton3D = source.find_children("*","Skeleton3D",true,false)[0]
	skeleton.get_parent().remove_child(skeleton)
	source.free()
	for part in skeleton.get_children():
		if part.name not in panels:
			part.free()
			continue
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		part.extra_cull_margin = 2.
	skeleton.reset_bone_poses()
	return skeleton

static func fit_segment(rig: Skeleton3D, joint: int, child: int, start: Vector3, end: Vector3):
	var rest := rig.get_bone_global_rest(joint)
	var axis := rig.get_bone_global_rest(child).origin-rest.origin
	var turn := Quaternion(axis.normalized(),start.direction_to(end))
	var stretch := start.distance_to(end)/axis.length()
	rig.set_bone_global_pose(joint,Transform3D(Basis(turn)*rest.basis*stretch,start))

func _init(role: String, team: int):
	var model := Assets.model(Assets.rig_path(role,team))
	add_child(model)
	rig = model.find_children("*","Skeleton3D",true,false)[0]
	animator = model.find_children("*","AnimationPlayer",true,false)[0]
	for i in rig.get_bone_count(): bones[rig.get_bone_name(i)] = i
	deploy(0.)

func sample(action: String, time: float):
	animator.play(action)
	animator.seek(time,true)
	animator.pause()

func deploy(weight: float):
	var frame := roundi(weight*12.)
	if frame == step: return
	step = frame
	sample("Deploy wings",frame/12.)

func preview(action: String):
	rig.reset_bone_poses()
	step = -1
	if action == "Portrait": sample("Portrait",1.)
	else: deploy(1. if action == "Wings" else 0.)

# Pose the actual skeleton in rig space. World travel and collision stay on Pilot.
func bend(joint: StringName, radians: float):
	var i: int = bones[joint]
	var rest := rig.get_bone_rest(i).basis
	rig.set_bone_pose_rotation(i,(Basis(Vector3.RIGHT,radians)*rest).get_rotation_quaternion())

func point_joint(i: int, child: int, target: Vector3):
	var pose := rig.get_bone_global_pose(i)
	var axis := pose.origin.direction_to(rig.get_bone_global_pose(child).origin)
	var turn := Quaternion(axis,pose.origin.direction_to(target))
	pose.basis = Basis(turn)*pose.basis
	rig.set_bone_global_pose(i,pose)

func reach(side: String, goal: Vector3):
	var arm: int = bones["upperarm."+side]
	var forearm: int = bones["forearm."+side]
	var hand: int = bones["wrist."+side]
	var shoulder := rig.get_bone_global_pose(arm).origin
	var a := rig.get_bone_rest(forearm).origin.length()
	var b := rig.get_bone_rest(hand).origin.length()
	var length := clampf(shoulder.distance_to(goal),absf(a-b)+.001,a+b-.001)
	var axis := shoulder.direction_to(goal)
	var pole := Vector3(.46 if side=="L" else -.46,-1.,-.25).slide(axis).normalized()
	var along := (length*length+a*a-b*b)/(2.*length)
	var elbow := shoulder+axis*along+pole*sqrt(maxf(0.,a*a-along*along))
	point_joint(arm,forearm,elbow)
	point_joint(forearm,hand,goal)
