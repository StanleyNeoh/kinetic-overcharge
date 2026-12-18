extends Node3D
# Camera-local millimetres keep the cuff between the near plane and arena walls.
const Suit = preload("res://flight_suit.gd")
var bow := Node3D.new()
var strings: Array[MeshInstance3D] = []
var shaft: MeshInstance3D
var sword := Node3D.new()
var steel := Node3D.new()
var sleeves: Array[Node3D] = []
var support: Node3D
var fingers: Array[Node3D] = []
var draw_weight := 0.
var guard_weight := 0.
var core := StandardMaterial3D.new()
var fins: Array[Node3D] = []
var bars: Array[Node3D] = []
var kick := 0.0
var swap := 0.0
var fold := 0.0

var conduit := StandardMaterial3D.new()
var coils := Node3D.new()
var attachment := Node3D.new()
var cell := Node3D.new()
var weapon := ""
var stride := 0.0
const RUBBER := Color("0a1020")
const GOLD := Color("ff7234")
var casing: Array[MeshInstance3D] = []
var ceramic := StandardMaterial3D.new()
var hazard := StandardMaterial3D.new()

func build_hazard_paint():
	var stripes := GradientTexture2D.new()
	stripes.width = 512
	stripes.height = 128
	stripes.gradient = Gradient.new()
	stripes.gradient.offsets = PackedFloat32Array([0.,.05,.58,.62,1.])
	stripes.gradient.colors = PackedColorArray([Color("ffdb75"),Color("ff940f"),Color("d64b0a"),Color("151b29"),Color("151b29")])
	stripes.gradient.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	stripes.fill_to = Vector2(.1,.05)
	stripes.repeat = GradientTexture2D.REPEAT
	hazard.albedo_texture = stripes
	hazard.roughness = .56
	hazard.metallic = .18

func _init():
	hide()
	ceramic.albedo_color = Suit.IVORY
	build_hazard_paint()
	core.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	conduit.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	add_child(coils)
	add_child(attachment)
	add_child(cell)
	# Segmented ceramic shell and exposed induction rings.
	sleeve(self,-17,87,15,Suit.INK)
	sleeve(self,-58,11,18,RUBBER)
	sleeve(self,-58,3,18.4,conduit)
	casing.append(sleeve(self,-48,8,19,ceramic))
	sleeve(self,-43,2,18,GOLD)
	sleeve(coils,-25,33,15.4,conduit)
	for i in 5: sleeve(coils,-40+7*i,4,16.7,Suit.STEEL)
	sleeve(self,-3,9,19,RUBBER)
	sleeve(self,1,3,19.5,GOLD)
	casing.append(sleeve(self,17,25,20,ceramic))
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
		var panel := plate(fin,Vector3(0,9,-30),Vector3(8,7,43),ceramic)
		panel.rotation.z = -0.32*side
		casing.append(panel)
		plate(fin,Vector3(0,11,-44),Vector3(7,5,3),conduit)
		plate(fin,Vector3(4*side,3,-28),Vector3(1,3,36),conduit)
		plate(self,Vector3(16*side,10,17),Vector3(7,12,23),Suit.STEEL).rotation.z = -0.55*side
		for i in 3:
			plate(self,Vector3(16*side,13,10+i*6),Vector3(6,8,3),RUBBER).rotation.z = -0.55*side
	plate(cell,Vector3(0,19,17),Vector3(22,6,29),Suit.INK)
	plate(cell,Vector3(0,22,17),Vector3(18,1,26),RUBBER)
	for i in 5:
		bars.append(plate(cell,Vector3(0,23,8+4.5*i),Vector3(13,1,2.5),core))

	add_child(sword)
	sword.hide()
	sword.add_child(steel)
	plate(steel,Vector3(0,-14,0),Vector3(12,62,11),RUBBER)
	for i in 8:
		plate(steel,Vector3(0,-40+i*7,0),Vector3(13,3,12),Suit.STEEL).rotation.z = .32
		plate(steel,Vector3(0,-37+i*7,6),Vector3(3,3,1),core).rotation.z = PI/4
	plate(steel,Vector3(0,16,0),Vector3(47,5,23),Suit.INK)
	plate(steel,Vector3(0,19,0),Vector3(45,2,22),GOLD)
	plate(steel,Vector3(0,24,0),Vector3(17,9,9),Suit.STEEL)
	# Continuous straight bevels and a single tapered point.
	plate(steel,Vector3(0,120,0),Vector3(12,184,4),Suit.IVORY)
	plate(steel,Vector3(3.5,120,0),Vector3(5,184,5),Suit.STEEL)
	plate(steel,Vector3(-5.5,120,0),Vector3(2,184,5),core)
	var tip := plate(steel,Vector3(0,224,0),Vector3.ONE,Suit.IVORY)
	var taper := PrismMesh.new()
	taper.size = Vector3(12,24,4)
	taper.left_to_right = .78
	tip.mesh = taper

	for side in [-1,1]:
		build_glove(side)

func build_glove(side: int):
	var hand := Node3D.new()
	sword.add_child(hand)
	hand.position.y = 0 if side == 1 else -30
	if side == -1: support = hand
	# The thumb crosses the index finger on the camera side of the grip.
	plate(hand,Vector3(10*side,0,0),Vector3(13,23,20),RUBBER)
	plate(hand,Vector3(15*side,0,1),Vector3(7,21,18),Suit.STEEL).rotation.z = -.12*side
	for i in 4:
		var y := 8.1-i*5.5
		var reach := 1.5 if i == 3 else 0.
		plate(hand,Vector3(0,y,-8),Vector3(22,5.2,9),RUBBER)
		var knuckle := Node3D.new()
		hand.add_child(knuckle)
		knuckle.position = Vector3(-9*side,y,-8)
		if side == -1: fingers.append(knuckle)
		plate(knuckle,Vector3(0,0,8),Vector3(8,5.2,17),Suit.INK)
		plate(knuckle,Vector3((4+reach)*side,0,16),Vector3(14-reach,5,8),Suit.STEEL).rotation.y = .24*side
		plate(knuckle,Vector3(-side,0,17),Vector3(5,4,5),Suit.IVORY).rotation.y = .46*side
	plate(hand,Vector3(9*side,2,10),Vector3(13,12,9),Suit.INK).rotation.z = -.45*side
	plate(hand,Vector3(3*side,6,13),Vector3(15,7,7),Suit.STEEL).rotation.z = -.31*side
	plate(hand,Vector3(-2*side,8,13),Vector3(7,7,7),RUBBER)
	var arm := Node3D.new()
	sword.add_child(arm)
	sleeves.append(arm)
	arm.position = hand.position+Vector3(14*side,-3,2)
	sleeve(arm,5,17,11,RUBBER)
	sleeve(arm,14,8,15,Suit.INK)
	sleeve(arm,18,2,15.2,core)
	sleeve(arm,22,6,16,Suit.STEEL)
	sleeve(arm,146,244,17,Suit.INK)
	sleeve(arm,35,17,17.5,Suit.IVORY)
	sleeve(arm,47,3,17.6,core)

func sleeve(parent: Node3D, z: float, depth: float, radius: float, paint) -> MeshInstance3D:
	var shell := CylinderMesh.new()
	shell.radial_segments = 12
	shell.rings = 0
	shell.top_radius = radius
	shell.bottom_radius = radius
	shell.height = depth
	var part := plate(parent,Vector3(0,0,z),Vector3.ONE,paint)
	part.mesh = shell
	part.rotation.x = PI/2
	return part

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

func segment(part: MeshInstance3D, a: Vector3, b: Vector3):
	part.position = (a+b)*.5
	part.scale.y = a.distance_to(b)
	part.rotation.x = atan2(b.z-a.z,b.y-a.y)

func build_bow():
	add_child(bow)
	plate(bow,Vector3.ZERO,Vector3(10,48,12),RUBBER)
	for side in [-1,1]:
		var start := Vector3(0,side*20,0)
		for end in [Vector3(0,side*43,-15),Vector3(0,side*90,8),Vector3(0,side*110,32)]:
			segment(plate(bow,Vector3.ZERO,Vector3(8,1,7),ceramic),start,end)
			segment(plate(bow,Vector3.ZERO,Vector3(3,1,2),core),start+Vector3.BACK*4,end+Vector3.BACK*4)
			start = end
		strings.append(plate(bow,Vector3.ZERO,Vector3(.75,1,.75),core))
	shaft = plate(bow,Vector3.ZERO,Vector3(3.5,3.5,145),Suit.STEEL)
	shaft.mesh.material = shaft.material_override
	plate(shaft,Vector3(0,0,-69),Vector3(8,8,17),core)

func fit_weapon(kind: String):
	if kind == weapon: return
	weapon = kind
	for panel in casing:
		panel.material_override = hazard if kind == "Rocket launcher" else ceramic
	if kind == "Bow" and not bow.get_parent(): build_bow()
	for part in get_children():
		part.visible = (part == sword) == (kind == "Katana") and (part == bow) == (kind == "Bow")
	for part in attachment.get_children(): part.queue_free()
	match kind:
		"Shotgun":
			sleeve(attachment,-70,24,21,Suit.STEEL)
			for i in 3: sleeve(attachment,-62-8*i,3,22,core)
			for i in 5:
				var tube := Node3D.new()
				attachment.add_child(tube)
				tube.position = Vector3.ZERO if i == 4 else Vector3.RIGHT.rotated(Vector3.BACK,i*TAU/4)*13
				sleeve(tube,-93,28,5,Suit.INK)
			sleeve(attachment,-99,5,19,Suit.IVORY)
		"Sniper":
			var length := 62
			sleeve(attachment,-60-length*.5,length,9,Suit.STEEL)
			sleeve(attachment,-60-length,12,12,Suit.INK)
			sleeve(attachment,-63-length,3,12.5,core)
			plate(attachment,Vector3(0,22,-26),Vector3(12,11,22),RUBBER)
			var optic := Node3D.new()
			attachment.add_child(optic)
			optic.position.y = 32
			sleeve(optic,-24,56,10,Suit.INK)
			sleeve(optic,4,6,12,Suit.STEEL)
			sleeve(optic,7,1,9,core)
		"Rocket launcher":
			var radius := 23
			sleeve(attachment,-79,42,radius,hazard)
			for i in 3: sleeve(attachment,-62-13*i,4,radius+1,core)
			sleeve(attachment,-104,13,radius+3,Suit.INK)
			sleeve(attachment,-110,4,radius+4,GOLD)
		"Flamethrower":
			sleeve(attachment,-79,42,15,Suit.INK)
			for i in 5: sleeve(attachment,-64-8*i,4,17,Suit.STEEL)
			sleeve(attachment,-105,12,21,core)
			sleeve(attachment,-113,7,23,Suit.INK)

var previous := {}

func present(dt: float, info: Dictionary, options: Dictionary,
		fov: float, tint: Color, hp: float, velocity: Vector3, slot: int, boost_lethal: bool):
	var next_weapon: String = info.get("weapon","")
	var solo := info.is_empty()
	if solo: info = {"slot":slot-1,"reload":0,"ammo":hp,"capacity":100}
	conduit.albedo_color = Color("ff6249") if boost_lethal else tint
	if next_weapon == "Flamethrower": conduit.albedo_color = Color("ffb62b")
	if options.dim: conduit.albedo_color = conduit.albedo_color.darkened(0.35)
	if not previous.is_empty():
		if previous.slot != info.slot or previous.get("weapon","") != next_weapon:
			swap = 1
			kick = 0
			fold = 0
		elif not solo and previous.ammo > info.ammo: kick = 1
	previous = info
	var loading: bool = info.reload > 0
	var progress: float = 1.-info.reload/info.reload_duration if loading else 0.
	var open_cell := smoothstep(.14,.4,progress)*(1-smoothstep(.58,.78,progress))
	var seat := sin(PI*clampf((progress-.74)/.16,0,1))
	var accent: Color = [Color("6dfbff"),Color("ffb459"),Color("baff59"),Color("da9eff")][info.slot]
	if next_weapon == "Bow": accent = Color("d78bff")
	if next_weapon == "Rocket launcher": accent = Color("ffcb48")
	if next_weapon == "Katana": accent = Color("d78bff")
	if info.slot >= 2: conduit.albedo_color = accent.darkened(0.35) if options.dim else accent
	core.albedo_color = accent if (info.ammo and not loading) or progress > .56 else Color("ff644a")
	if info.get("charge",0)>0: core.albedo_color = accent.lerp(Color("c5ff38"),info.charge)
	if solo: core.albedo_color = conduit.albedo_color
	elif options.dim: core.albedo_color = core.albedo_color.darkened(0.3)
	for i in bars.size():
		bars[i].visible = progress > .56 or info.ammo*bars.size() > i*info.capacity
	kick = maxf(0,kick-dt*4.5)
	stride += dt*minf(velocity.length(),10)
	swap = move_toward(swap,0,dt/.28)
	var dip := smoothstep(0,.34,1-swap)*smoothstep(0,.66,swap)
	fold = move_toward(fold,smoothstep(0,.22,progress)*(1-smoothstep(.78,1,progress)),dt*12)
	if options.reduced:
		kick = 0
		swap = 0
		dip = 0
		open_cell = 0
		seat = 0
		fold = 0
	if swap <= .66: fit_weapon(next_weapon)
	cell.position = Vector3(-6,29,10)*open_cell
	cell.rotation.x = -.38*open_cell
	coils.position.z = kick*10 - fold*12 + seat*5
	coils.rotation.z = TAU*smoothstep(.2,.8,progress) if not options.reduced else 0.
	for i in fins.size():
		fins[i].position.z = 12*info.slot + 9*kick
		fins[i].rotation.y = (1-2*i)*(0.28*fold + 0.095*info.slot)
	# Compensate for aim zoom without changing the world camera.
	var extent := tan(deg_to_rad(fov*0.5))
	scale = Vector3(extent*1.2,extent*1.2,1)*0.001
	var bob := 0.0 if options.reduced else minf(velocity.length()/9,1)
	position = Vector3((57+sin(stride)*bob-14*fold+12*dip)*extent,
		(-65+cos(stride*2)*bob+4*kick-86*dip+9*fold-5*seat)*extent,-109+kick*5)*0.001
	rotation = Vector3(0.2*kick-.34*dip+.1*seat,0.1+.22*fold,0.16+.76*fold-.52*dip)
	if weapon == "Bow":
		position.z -= .058
		rotation.z = -.29
		var nock := Vector3(-6,12,38+48*float(info.get("charge",0.)))
		shaft.material_override = core if info.get("blink_loaded",false) else null
		shaft.position = nock+Vector3.FORWARD*72
		for i in 2: segment(strings[i],nock,Vector3(0,(2*i-1)*110,32))
	if weapon == "Katana" and next_weapon == weapon:
		pose_blade(info.blade,info.charge,extent,options.reduced,dt)
	# Drive the cuff toward the reticle, then ease back into the current tool pose.
	if info.has("strike_time") and not options.reduced:
		var t: float = info.strike_time
		var reach := smoothstep(0.0,0.07,t) - smoothstep(0.09,0.32,t)
		position = position.lerp(Vector3(28*extent,-46*extent,-145)*0.001,reach)
		rotation = rotation.lerp(Vector3(0.27,0.34,-0.48),reach)

func pose_blade(blade: Dictionary, charge: float, extent: float, reduced: bool, dt: float):
	guard_weight = move_toward(guard_weight,float(blade.guard),dt*13.)
	draw_weight = move_toward(draw_weight,charge,dt*7.)
	var guard := smoothstep(0.,1.,guard_weight)
	var draw := smoothstep(0.,1.,draw_weight)
	rotation = Vector3(-1.39+.93*maxf(draw,guard),0,-.24*draw-1.06*guard)
	steel.rotation.y = Suit.READY_ROLL
	position += Vector3((-57.+89.*draw-64.*guard)*extent,(-9.+32.*draw+6.*guard)*extent,-20)*.001
	if blade.parry > 0:
		core.albedo_color = Color("77ffff")
		if not reduced: rotation.z -= .72*sin(PI*blade.parry)
	var release := 0.
	var counter := Vector3.ZERO
	if blade.follow > 0.:
		if blade.swing or blade.dash: core.albedo_color = Color("ffeaff")
		var motion := Suit.blade_motion(blade)
		if not reduced:
			var direction: Vector3 = (motion.across+Vector3(0,.36,-motion.forward)).normalized()
			release = motion.release
			counter = -motion.turn*motion.weight
			# Sweep the grip around the upper body, reaching furthest at contact.
			var pivot := Vector3(.018*extent,-.047*extent,-.03)
			var grip: Vector3 = pivot+motion.orbit*Vector3(.202*extent,.119*extent,.194)
			position = position.lerp(grip,motion.weight)
			position.y -= motion.drop*.045*extent
			steel.rotation.y = Suit.edge_roll(direction,motion)
			quaternion = quaternion.slerp(Quaternion(Vector3.UP,direction),motion.weight)
	# The left hand opens before the wind-up and rejoins after the follow-through.
	var free_hand := Vector3((-.125+.017*counter.x)*extent,(-.092+.018*counter.y)*extent,-.143+.018*counter.x)
	support.position = Vector3(0,-30,0).lerp(transform.affine_inverse()*free_hand,release)
	var palm := Quaternion.from_euler(Vector3(-.2+.14*counter.y,.15+.25*counter.x,.6+.15*counter.y))
	support.quaternion = Quaternion.IDENTITY.slerp(quaternion.inverse()*palm,release)
	for i in fingers.size():
		fingers[i].rotation.y = release*(1.48-.17*i)
	sleeves[0].position = support.transform*Vector3(-14,-3,2)
	for i in 2:
		var elbow := Vector3((-1 if i == 0 else 1)*.16*extent,-.16*extent,-.06)
		var axis: Vector3 = transform.affine_inverse()*elbow-sleeves[i].position
		sleeves[i].basis = Basis.looking_at(-axis,Vector3.UP)
