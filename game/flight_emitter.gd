extends Node3D
# Camera-local millimetres keep the cuff between the near plane and arena walls.
const Suit = preload("res://flight_suit.gd")
var core := StandardMaterial3D.new()
var fins: Array[Node3D] = []
var bars: Array[Node3D] = []
var kick := 0.0
var swap := 0.0
var fold := 0.0

var conduit := StandardMaterial3D.new()
var coils := Node3D.new()
var stride := 0.0
const Pilot = preload("res://pilot.gd")
const RUBBER := Color("0a1020")
const GOLD := Color("ff7234")

func _init():
	hide()
	core.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	conduit.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	add_child(coils)
	# Segmented ceramic shell and exposed induction rings.
	sleeve(self,-17,87,15,Suit.INK)
	sleeve(self,-58,11,18,RUBBER)
	sleeve(self,-58,3,18.4,conduit)
	sleeve(self,-48,8,19,Suit.IVORY)
	sleeve(self,-43,2,18,GOLD)
	sleeve(coils,-25,33,15.4,conduit)
	for i in 5: sleeve(coils,-40+7*i,4,16.7,Suit.STEEL)
	sleeve(self,-3,9,19,RUBBER)
	sleeve(self,1,3,19.5,GOLD)
	sleeve(self,17,25,20,Suit.IVORY)
	sleeve(self,32,7,19,Suit.STEEL)
	sleeve(self,39,8,18,Suit.INK)
	sleeve(self,44,3,14,RUBBER)
	sleeve(self,46,2,12,conduit)
	sleeve(self,48,3,10,Suit.STEEL)
	sleeve(self,50,2,7,RUBBER)
	for side in [-1,1]:
		var fin := Node3D.new()
		add_child(fin)
		fins.append(fin)
		fin.position.x = side*16
		plate(fin,Vector3(0,3,-28),Vector3(7,15,54),Suit.INK)
		plate(fin,Vector3(0,9,-30),Vector3(8,7,43),Suit.IVORY).rotation.z = -0.32*side
		plate(fin,Vector3(0,11,-44),Vector3(7,5,3),conduit)
		plate(fin,Vector3(4*side,3,-28),Vector3(1,3,36),conduit)
		plate(self,Vector3(16*side,10,17),Vector3(7,12,23),Suit.STEEL).rotation.z = -0.55*side
		for i in 3:
			plate(self,Vector3(16*side,13,10+i*6),Vector3(6,8,3),RUBBER).rotation.z = -0.55*side
	plate(self,Vector3(0,19,17),Vector3(22,6,29),Suit.INK)
	plate(self,Vector3(0,22,17),Vector3(18,1,26),RUBBER)
	for i in 5:
		bars.append(plate(self,Vector3(0,23,8+4.5*i),Vector3(13,1,2.5),core))

func sleeve(parent: Node3D, z: float, depth: float, radius: float, paint):
	var shell := CylinderMesh.new()
	shell.radial_segments = 12
	shell.rings = 0
	shell.top_radius = radius
	shell.bottom_radius = radius
	shell.height = depth
	var part := plate(parent,Vector3(0,0,z),Vector3.ONE,paint)
	part.mesh = shell
	part.rotation.x = PI/2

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

var previous := {}

func present(dt: float, info: Dictionary, options: Dictionary,
		fov: float, tint: Color, hp: float, velocity: Vector3, slot: int):
	var solo := info.is_empty()
	if solo: info = {"slot":slot-1,"reload":0,"ammo":hp,"capacity":100}
	conduit.albedo_color = Color("ff6249") if hp <= Pilot.BOOST_COST else tint
	if options.dim: conduit.albedo_color = conduit.albedo_color.darkened(0.35)
	if not previous.is_empty():
		if previous.slot != info.slot: swap = 1
		elif not solo and previous.ammo > info.ammo: kick = 1
	previous = info
	var loading: bool = info.reload > 0
	var accent: Color = [Color("6dfbff"),Color("ffb459"),Color("baff59"),Color("da9eff")][info.slot]
	if info.slot >= 2: conduit.albedo_color = accent.darkened(0.35) if options.dim else accent
	core.albedo_color = accent if info.ammo and not loading else Color("ff644a")
	if solo: core.albedo_color = conduit.albedo_color
	elif options.dim: core.albedo_color = core.albedo_color.darkened(0.3)
	for i in bars.size():
		bars[i].visible = info.ammo*bars.size() > i*info.capacity
	kick = maxf(0,kick-dt*4.5)
	stride += dt*minf(velocity.length(),10)
	swap = move_toward(swap,0,dt*4)
	fold = move_toward(fold,1 if loading else 0,dt*6)
	if options.reduced:
		kick = 0
		swap = 0
		fold = 0
	coils.position.z = kick*7
	for i in fins.size():
		fins[i].position.z = 12*info.slot + 9*kick
		fins[i].rotation.y = (1-2*i)*(0.28*fold + 0.095*info.slot)
	# Compensate for aim zoom without changing the world camera.
	var extent := tan(deg_to_rad(fov*0.5))
	scale = Vector3(extent,extent,1)*0.001
	var bob := 0.0 if options.reduced else minf(velocity.length()/9,1)
	position = Vector3((57+sin(stride)*bob)*extent,
		(-65+cos(stride*2)*bob+4*kick-13*swap-10*fold)*extent,-109+kick*5)*0.001
	rotation = Vector3(0.13*kick,0.1,0.16+0.33*fold-0.27*swap)
	# Drive the cuff toward the reticle, then ease back into the current tool pose.
	if info.has("strike_time") and not options.reduced:
		var t: float = info.strike_time
		var reach := smoothstep(0.0,0.07,t) - smoothstep(0.09,0.32,t)
		position = position.lerp(Vector3(28*extent,-46*extent,-145)*0.001,reach)
		rotation = rotation.lerp(Vector3(0.27,0.34,-0.48),reach)
