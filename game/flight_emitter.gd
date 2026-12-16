extends Node3D
# Camera-local millimetres keep the cuff between the near plane and arena walls.
const Suit = preload("res://flight_suit.gd")
var core := StandardMaterial3D.new()
var fins: Array[Node3D] = []
var bars: Array[Node3D] = []
var kick := 0.0
var swap := 0.0
var fold := 0.0

func _init():
	hide()
	core.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	plate(self,Vector3(0,-4,14),Vector3(28,26,58),Suit.INK)
	plate(self,Vector3(0,-1,-16),Vector3(22,19,44),Suit.STEEL)
	plate(self,Vector3(0,7,-17),Vector3(11,7,41),Suit.INK)
	plate(self,Vector3(0,11,-20),Vector3(4,2,32),core)
	for side in [-1,1]:
		var fin := Node3D.new()
		add_child(fin)
		fins.append(fin)
		fin.position.x = side*12
		plate(fin,Vector3(0,3,-21),Vector3(7,15,43),Suit.INK)
		plate(fin,Vector3(0,9,-19),Vector3(7.5,8,32),Suit.IVORY.darkened(0.12)).rotation.z = -0.32*side
		plate(fin,Vector3(0,8,-38),Vector3(7,6,3),core)
		plate(self,Vector3(14*side,3,18),Vector3(10,23,35),Suit.STEEL).rotation.z = -0.38*side
	plate(self,Vector3(0,8,16),Vector3(28,13,31),Suit.IVORY.darkened(0.12))
	plate(self,Vector3(0,14,15),Vector3(18,3,25),Suit.INK)
	for i in 5:
		bars.append(plate(self,Vector3(0,16,7+4*i),Vector3(13,1,2),core))

func plate(parent, at: Vector3, size: Vector3, paint) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = BoxMesh.new()
	part.mesh.size = size
	if paint is Color:
		part.material_override = StandardMaterial3D.new()
		part.material_override.albedo_color = paint
	else:
		part.material_override = paint
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(part)
	part.position = at
	return part

func present(dt: float, info: Dictionary, previous: Dictionary, options: Dictionary, fov: float):
	if not previous.is_empty():
		if previous.slot != info.slot: swap = 1
		elif previous.ammo > info.ammo: kick = 1
	var loading: bool = info.reload > 0
	var accent := Color("6dfbff") if info.slot == 0 else Color("ffb459")
	core.albedo_color = accent if info.ammo and not loading else Color("ff644a")
	if options.dim: core.albedo_color = core.albedo_color.darkened(0.3)
	for i in bars.size():
		bars[i].visible = info.ammo*bars.size() > i*info.capacity
	kick = move_toward(kick,0,dt*7)
	swap = move_toward(swap,0,dt*4)
	fold = move_toward(fold,1 if loading else 0,dt*6)
	if options.reduced:
		kick = 0
		swap = 0
		fold = 0
	for i in fins.size():
		fins[i].position.z = 12*info.slot + 9*kick
		fins[i].rotation.y = (1-2*i)*(0.28*fold + 0.095*info.slot)
	# Compensate for aim zoom without changing the world camera.
	var extent := tan(deg_to_rad(fov*0.5))
	scale = Vector3(extent,extent,1)*0.001
	position = Vector3(52*extent,(-67+6*kick-13*swap-10*fold)*extent,-100)*0.001
	rotation.z = 0.18+0.33*fold-0.27*swap
