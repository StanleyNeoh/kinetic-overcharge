extends Node3D
# Camera-local millimetres keep the cuff between the near plane and arena walls.
const Finish = preload("res://surfaces/finish.gd")
const TEAL = Color("16bdb5")
const VIOLET = Color("9566dd")
var pump: Node3D
const Suit = preload("res://flight_suit.gd")
var beacon_lights: Node3D
var disc_lights: Node3D
var beacon_paint := StandardMaterial3D.new()
var disc_paint := StandardMaterial3D.new()
const BEACON_LIGHT := Color("ffbd32")
const DISC_LIGHT := Suit.DISC_LIGHT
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
var hammer_motion := 0.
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
	ceramic.albedo_color = Color("d6d6ce")
	Finish.coat(ceramic,.026)
	build_hazard_paint()
	beacon_paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	disc_paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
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
	plate(steel,Vector3(0,19,0),Vector3(45,2,22),VIOLET)
	for side in [-1,1]:
		plate(steel,Vector3(20*side,17,0),Vector3(6,7,24),ceramic)
		plate(steel,Vector3(20*side,17,12),Vector3(4,4,2),core).rotation.z = PI/4
	plate(steel,Vector3(0,24,0),Vector3(17,9,9),Suit.STEEL)
	# Continuous straight bevels and a single tapered point.
	plate(steel,Vector3(0,120,0),Vector3(12,184,4),Suit.IVORY)
	plate(steel,Vector3(3.5,120,0),Vector3(5,184,5),Suit.STEEL)
	plate(steel,Vector3(-5.5,120,0),Vector3(2,184,5),core)
	for i in 3:
		plate(steel,Vector3(-1,38+i*6,2.25),Vector3(5,2,1),VIOLET).rotation.z = .52
	var tip := plate(steel,Vector3(0,224,0),Vector3.ONE,Suit.IVORY)
	var taper := PrismMesh.new()
	taper.size = Vector3(12,24,4)
	taper.left_to_right = .78
	tip.mesh = taper

	for side in [-1,1]:
		build_glove(side,sword)

func build_glove(side: int, parent: Node3D):
	var hand := Node3D.new()
	parent.add_child(hand)
	hand.position.y = 0 if side == 1 or parent != sword else -30
	if parent == sword and side == -1: support = hand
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
		if parent == sword and side == -1: fingers.append(knuckle)
		plate(knuckle,Vector3(0,0,8),Vector3(8,5.2,17),Suit.INK)
		plate(knuckle,Vector3((4+reach)*side,0,16),Vector3(14-reach,5,8),Suit.STEEL).rotation.y = .24*side
		plate(knuckle,Vector3(-side,0,17),Vector3(5,4,5),Suit.IVORY).rotation.y = .46*side
	plate(hand,Vector3(9*side,2,10),Vector3(13,12,9),Suit.INK).rotation.z = -.45*side
	plate(hand,Vector3(3*side,6,13),Vector3(15,7,7),Suit.STEEL).rotation.z = -.31*side
	plate(hand,Vector3(-2*side,8,13),Vector3(7,7,7),RUBBER)
	var arm := Node3D.new()
	parent.add_child(arm)
	if parent == sword:
		sleeves.append(arm)
	else:
		arm.rotation = Vector3(.45,side*.92,0)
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
	shell.radial_segments = 32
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
	part.mesh = Finish.shell(size,1.4)
	if paint is Color:
		part.material_override = StandardMaterial3D.new()
		part.material_override.albedo_color = paint
		Finish.coat(part.material_override,.028,paint == RUBBER)
	else:
		part.material_override = paint
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(part)
	part.position = at
	return part

var spur: Node3D
var fan_hand: Node3D
var refund_round: Node3D
const REFUND_SLIDE_TIME := .09
var refund_pending := 0
var refund_phase := 0.
var fan_weight := 0.
var strike_age := 1.
var blued: StandardMaterial3D
var brass: StandardMaterial3D

func gunmetal(tint: Color, sheen: float) -> StandardMaterial3D:
	var paint := StandardMaterial3D.new()
	Finish.coat(paint,.017)
	paint.albedo_color = tint
	paint.metallic = sheen
	paint.roughness = .54
	# Fine directional grain on the steel, including the cylindrical parts.
	paint.uv1_triplanar = true
	paint.uv1_scale = Vector3(.032,.032,.006)
	paint.albedo_texture = Finish.METAL_ROUGH
	paint.normal_scale = .45
	return paint

func build_fanning_hand():
	fan_hand = Node3D.new()
	attachment.add_child(fan_hand)
	fan_hand.hide()
	# Palm faces down, with the fingers reaching across the hammer spur.
	plate(fan_hand,Vector3(-23,0,0),Vector3(39,14,34),RUBBER)
	plate(fan_hand,Vector3(-24,6,1),Vector3(29,6,29),Suit.STEEL)
	plate(fan_hand,Vector3(-24,9,1),Vector3(22,2,21),Suit.INK)
	plate(fan_hand,Vector3(-24,10,1),Vector3(5,2,15),core).rotation.y = .42
	for i in 4:
		var finger := Node3D.new()
		fan_hand.add_child(finger)
		finger.position = Vector3(-7,1,(i-1.5)*8.)
		finger.rotation.y = (.1-i*.07)
		var length: float = [28,32,30,24][i]
		plate(finger,Vector3(7,0,0),Vector3(17,11,7.8),RUBBER)
		plate(finger,Vector3(6,5,0),Vector3(13,4,7),Suit.STEEL)
		plate(finger,Vector3(16,-1,0),Vector3(8,9,7.6),Suit.INK).rotation.z = -.22
		plate(finger,Vector3((length+17)*.5,-3,0),Vector3(length-15,8,7),RUBBER).rotation.z = -.3
		plate(finger,Vector3(20,1,0),Vector3(6,3,7),ceramic).rotation.z = -.32
	plate(fan_hand,Vector3(-19,-6,-19),Vector3(24,11,10),Suit.INK).rotation.y = .5
	var wrist := Node3D.new()
	fan_hand.add_child(wrist)
	wrist.position = Vector3(-39,0,2)
	wrist.basis = Basis.looking_at(Vector3(1,.66,-.15),Vector3.UP)
	sleeve(wrist,65,132,15,Suit.INK)
	sleeve(wrist,20,22,17,Suit.STEEL)
	sleeve(wrist,11,4,18,core)
	sleeve(wrist,31,6,18,RUBBER)

func build_revolver():
	if not blued:
		blued = gunmetal(Color("8797b1"),.58)
		brass = gunmetal(Color("ffca6b"),.52)
	strike_age = 1.
	fan_weight = 0.
	refund_pending = 0
	refund_phase = 0.
	# The cylinder swings out on reload, with six brass case heads facing the player.
	drum = Node3D.new()
	attachment.add_child(drum)
	sleeve(drum,-18,52,24,blued)
	for z in [-43,7]:
		sleeve(drum,z,4,25,Suit.INK)
		sleeve(drum,z,1.3,25.3,brass)
	for i in 6:
		var chamber := Node3D.new()
		drum.add_child(chamber)
		chamber.position = Vector3.UP.rotated(Vector3.BACK,TAU*i/6)*15.
		sleeve(chamber,10,3,6,brass)
		sleeve(chamber,12,2,2.7,blued)
		sleeve(chamber,13,1,1,Suit.INK)
		plate(chamber,Vector3(0,9,-18),Vector3(9,3,33),Suit.INK)
		plate(chamber,Vector3(0,10.5,-18),Vector3(2,1,27),blued)
	var barrel := Node3D.new()
	attachment.add_child(barrel)
	barrel.position.y = 14
	sleeve(barrel,-99,110,12,blued)
	for z in [-53,-140,-152]: sleeve(barrel,z,5,13,Suit.INK)
	for z in [-148,-135,-60]: sleeve(barrel,z,2,13,brass)
	plate(attachment,Vector3(0,26,-67),Vector3(16,6,160),blued)
	plate(attachment,Vector3(0,29,-68),Vector3(4,1,146),Suit.INK)
	for side in [-1,1]:
		plate(attachment,Vector3(side*7,29,-65),Vector3(1,1,149),brass)
		for i in 6:
			plate(attachment,Vector3(side*8,25,-82-i*7),Vector3(2,5,3),RUBBER).rotation.x = .34
	plate(attachment,Vector3(0,32,-140),Vector3(3,7,10),core)
	plate(attachment,Vector3(0,-4,-89),Vector3(17,12,88),Suit.INK)
	plate(attachment,Vector3(0,-8,22),Vector3(25,54,21),blued)
	plate(attachment,Vector3(0,-47,36),Vector3(24,70,30),RUBBER).rotation.x = -.32
	plate(attachment,Vector3(0,4,33),Vector3(20,24,3),brass)
	plate(attachment,Vector3(0,4,35),Vector3(17,21,2),Suit.INK)
	for side in [-1,1]:
		plate(attachment,Vector3(side*3,4,37),Vector3(2,11,2),brass).rotation.z = side*.48
	spur = Node3D.new()
	attachment.add_child(spur)
	spur.position = Vector3(0,14,32)
	plate(spur,Vector3(0,9,0),Vector3(8,21,8),blued)
	plate(spur,Vector3(0,19,5),Vector3(11,6,16),brass).rotation.x = -.25
	for i in 4:
		plate(spur,Vector3(0,21+i*.72,1+i*3),Vector3(11,2,1.3),Suit.INK)
	var grip := Node3D.new()
	attachment.add_child(grip)
	grip.position = Vector3(0,-40,32)
	grip.rotation.x = -.32
	grip.scale = Vector3.ONE*1.5
	build_glove(1,grip)
	build_fanning_hand()
	refund_round = Node3D.new()
	attachment.add_child(refund_round)
	sleeve(refund_round,0,23,5.6,brass)
	sleeve(refund_round,-14,6,4.8,blued)
	sleeve(refund_round,11,2,6,brass)
	sleeve(refund_round,12,2,2.7,blued)
	refund_round.hide()
	disc_lights = Node3D.new()
	attachment.add_child(disc_lights)
	for side in [-1,1]:
		plate(attachment,Vector3(side*6,31,10),Vector3(6,7,9),Suit.INK)
		plate(disc_lights,Vector3(side*6,31,15),Vector3(3,4,1),disc_paint)

func pose_coin_reload(dt: float):
	# Slide each cartridge in from the left, leaving the cylinder seated.
	var slide := smoothstep(.28,.61,refund_phase)
	var start := Vector3(-72,1,19)
	var side := Vector3(-28,9,5)
	refund_round.position = start.lerp(side,smoothstep(0.,.28,refund_phase)).lerp(Vector3(-15,9,-9),slide)
	refund_round.rotation.y = -.34*(1.-slide)
	refund_round.visible = refund_phase < .61
	fan_hand.visible = true
	var grip := Vector3(-22,3,8)
	var withdraw := smoothstep(.61,1.,refund_phase)
	fan_hand.position = refund_round.position.lerp(start,withdraw) + grip
	var reach := smoothstep(0.,.58,refund_phase) * (1.-withdraw)
	fan_hand.rotation = Vector3(.12,-.18,-.25*reach)
	refund_phase += dt / REFUND_SLIDE_TIME
	var finished := mini(refund_pending,floori(refund_phase))
	refund_pending -= finished
	refund_phase = refund_phase - finished if refund_pending else 0.

func build_receiver(kind: String):
	var accent := GOLD if kind == "Minigun" else TEAL
	var width := 34. if kind == "Minigun" else 26.
	plate(attachment,Vector3(0,-3,-7),Vector3(width,33,106),RUBBER)
	plate(attachment,Vector3(0,6,-18),Vector3(width+2,18,88),ceramic)
	plate(attachment,Vector3(0,6,31),Vector3(width+1,17,8),accent)
	plate(attachment,Vector3(0,0,43),Vector3(width,31,9),Suit.INK)
	plate(attachment,Vector3(0,9,48),Vector3(width-9,3,1),accent)
	for side in [-1,1]:
		var x: float = (width*.5+1)*side
		plate(attachment,Vector3(x,-4,-11),Vector3(3,6,70),accent)
		for i in 3:
			plate(attachment,Vector3(x,8,-7+i*6),Vector3(2,10,3),RUBBER).rotation.x = .44
		plate(attachment,Vector3(x,2,-42),Vector3(3,15,19),Suit.STEEL)
		plate(attachment,Vector3(x+side*2,4,-42),Vector3(2,4,13),core)
	if kind == "Shotgun":
		for j in 8: plate(attachment,Vector3(0,16,-50+j*6),Vector3(16,3,4),Suit.INK)
	elif kind == "Minigun":
		for j in 5: plate(attachment,Vector3(0,16,-52+j*10),Vector3(26,5,5),Suit.STEEL)

var drum: Node3D

func fit_weapon(kind: String):
	if kind == weapon: return
	weapon = kind
	for panel in casing:
		panel.material_override = hazard if kind == "Rocket launcher" else ceramic
	for part in get_children():
		part.visible = (part == sword) == (kind == "Katana")
	var compact := kind in ["Grapple","Shotgun","Sniper","Minigun"]
	if compact:
		for part in get_children():
			part.visible = part == attachment or part == cell
	cell.scale = Vector3(.74,.74,.88) if compact else Vector3.ONE
	for part in attachment.get_children():
		part.hide()
		part.queue_free()
	if kind == "Revolver":
		for part in get_children(): part.visible = part == attachment
		build_revolver()
		return
	if kind == "Power hammer":
		for part in get_children(): part.visible = part == attachment
		plate(attachment,Vector3(0,16,0),Vector3(7,102,7),Suit.STEEL)
		plate(attachment,Vector3(0,56,0),Vector3(28,28,56),Suit.INK)
		for side in [-1,1]:
			plate(attachment,Vector3(0,56,side*25),Vector3(32,32,6),Color("ffb434"))
			plate(attachment,Vector3(0,56,side*32),Vector3(34,34,8),Suit.STEEL)
		plate(attachment,Vector3(-14,56,0),Vector3(3,12,24),Color("ffb434"))
	if compact: build_receiver(kind)
	match kind:
		"Shotgun":
			for y in [-10,9]:
				var tube := Node3D.new()
				attachment.add_child(tube)
				tube.position.y = y
				sleeve(tube,-105,98,8.7,Suit.STEEL)
				sleeve(tube,-153,5,9.3,Suit.INK)
			plate(attachment,Vector3(0,19,-144),Vector3(4,5,8),TEAL)
			pump = Node3D.new()
			attachment.add_child(pump)
			pump.position.y = -7
			sleeve(pump,-97,58,15,TEAL)
			for i in 10: sleeve(pump,-72-5.6*i,2.6,16.4,TEAL)
			for side in [-1,1]:
				plate(pump,Vector3(14*side,6,-97),Vector3(4,12,53),TEAL)
				for i in 8:
					plate(pump,Vector3(16*side,6,-76-6*i),Vector3(2,14,2),Suit.INK)
		"Sniper":
			sleeve(attachment,-126,134,3.4,core)
			for side in [-1,1]:
				plate(attachment,Vector3(0,side*10,-124),Vector3(12,6,136),ceramic)
				plate(attachment,Vector3(0,side*7,-124),Vector3(13,2,133),Suit.STEEL)
				plate(attachment,Vector3(0,side*10,-184),Vector3(15,8,17),Suit.INK)
				plate(attachment,Vector3(0,side*10,-180),Vector3(16,9,3),TEAL)
			var optic := Node3D.new()
			attachment.add_child(optic)
			optic.position.y = 33
			sleeve(optic,-38,86,9,Suit.INK)
			for z in [-62,-19]:
				plate(attachment,Vector3(0,23,z),Vector3(14,12,10),RUBBER)
				sleeve(optic,z,8,11,Suit.STEEL)
			sleeve(optic,-80,25,14,ceramic)
			sleeve(optic,-3,19,13,ceramic)
			for i in 5: sleeve(optic,-3+2*i,1.4,13.6,RUBBER)
			sleeve(optic,7,3,12,Suit.INK)
			sleeve(optic,9,1,9,Color("085373"))
			sleeve(optic,9.6,1,4,core)
			# A lit collar and three locator tabs surround the eyepiece.
			beacon_lights = Node3D.new()
			optic.add_child(beacon_lights)
			beacon_lights.hide()
			sleeve(beacon_lights,8,3,13,beacon_paint)
			sleeve(beacon_lights,10,1,10,Suit.INK)
			sleeve(beacon_lights,11,1,4,beacon_paint)
			sleeve(beacon_lights,12,1,2,Color.WHITE)
			for angle in [0.,PI*.5,-PI*.5]:
				var tab := plate(beacon_lights,Vector3.UP.rotated(Vector3.BACK,angle)*14+Vector3.BACK*8,Vector3(4,6,5),beacon_paint)
				tab.rotation.z = angle
		"Rocket launcher":
			sleeve(attachment,-85,68,24,ceramic)
			for z in [-61,-105]:
				sleeve(attachment,z,10,25,GOLD)
				sleeve(attachment,z-6,3,25.5,Suit.INK)
			sleeve(attachment,-128,20,29,Suit.STEEL)
			sleeve(attachment,-137,7,31,GOLD)
			for z in [-80,-18]:
				plate(attachment,Vector3(0,26,z),Vector3(12,17,10),Suit.INK)
			plate(attachment,Vector3(0,35,-49),Vector3(14,6,72),GOLD)
			plate(attachment,Vector3(0,35,-49),Vector3(15,7,46),Suit.INK)
		"Minigun":
			drum = Node3D.new()
			attachment.add_child(drum)
			for i in 6:
				var barrel := Node3D.new()
				drum.add_child(barrel)
				barrel.position = Vector3.UP.rotated(Vector3.BACK,TAU*i/6)*14.
				sleeve(barrel,-104,94,6,Suit.STEEL)
				sleeve(barrel,-152,3,5,Suit.INK)
			for z in [-66,-126]:
				sleeve(drum,z,12,22,Suit.INK)
				sleeve(drum,z,4,23,GOLD)
		"Grapple":
			var reel := Node3D.new()
			attachment.add_child(reel)
			reel.position = Vector3(0,5,-53)
			reel.rotation.y = PI/2
			for i in 11: sleeve(reel,-15+3*i,3,15,TEAL if i%2 else Color("098682"))
			for side in [-1,1]:
				sleeve(reel,17*side,4,16,ceramic)
				sleeve(reel,20*side,4,10,Suit.STEEL)
				sleeve(reel,23*side,3,6,TEAL)
			sleeve(attachment,-91,61,4,TEAL)
			sleeve(attachment,-127,21,9,Suit.STEEL)
			for i in 3:
				var claw := Node3D.new()
				attachment.add_child(claw)
				claw.rotation.z = .6+TAU*i/3
				plate(claw,Vector3(0,20,-135),Vector3(9,43,9),ceramic).rotation.x = -.56
				plate(claw,Vector3(0,37,-136),Vector3(7,8,24),Suit.STEEL).rotation.x = -.24
				plate(claw,Vector3(0,34,-126),Vector3(6,8,8),TEAL)

var previous := {}

func present(dt: float, info: Dictionary, options: Dictionary,
		fov: float, tint: Color, hp: float, velocity: Vector3, slot: int, boost_lethal: bool):
	var next_weapon: String = info.get("weapon","")
	var solo := info.is_empty()
	if solo: info = {"slot":slot-1,"reload":0,"ammo":hp,"capacity":100}
	conduit.albedo_color = Color("ff6249") if boost_lethal else tint
	if next_weapon == "Minigun": conduit.albedo_color = Color("ffb62b")
	if options.dim: conduit.albedo_color = conduit.albedo_color.darkened(0.35)
	if not previous.is_empty():
		if previous.slot != info.slot or previous.get("weapon","") != next_weapon:
			swap = 1
			kick = 0
			fold = 0
		elif next_weapon == "Power hammer" and previous.cooldown < info.cooldown: hammer_motion = 1.
		elif next_weapon == "Revolver" and info.get("refund_seq",0) > previous.get("refund_seq",0):
			kick = 1.
			strike_age = 0.
			# A received snapshot can confirm several hits at once.
			refund_pending += info.refund_seq - previous.get("refund_seq",0)
		elif not solo and previous.ammo > info.ammo:
			kick = 1
			if next_weapon == "Revolver": strike_age = 0.
	previous = info
	var loading: bool = info.reload > 0
	var progress: float = 1.-info.reload/info.reload_duration if loading else 0.
	var open_cell := smoothstep(.14,.4,progress)*(1-smoothstep(.58,.78,progress))
	var seat := sin(PI*clampf((progress-.74)/.16,0,1))
	var accent: Color = [Color("6dfbff"),Color("ffb459"),Color("baff59"),Color("da9eff")][info.slot]
	if next_weapon in ["Shotgun","Sniper","Grapple"]: accent = Color("48fff2")
	if next_weapon == "Revolver": accent = Color("d78bff")
	if next_weapon == "Rocket launcher": accent = Color("ffcb48")
	if next_weapon == "Katana": accent = Color("d78bff")
	if next_weapon in ["Grapple","Sniper","Shotgun","Rocket launcher"]: conduit.albedo_color = accent
	elif info.slot >= 2: conduit.albedo_color = accent.darkened(0.35) if options.dim else accent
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
	if weapon == "Minigun" and not options.reduced: drum.rotation.z += dt*info.get("charge",0.)*18.
	if weapon == "Sniper":
		beacon_lights.visible = next_weapon == weapon and info.get("beacon_loaded",false)
		beacon_paint.albedo_color = BEACON_LIGHT.darkened(.3 if options.dim else 0.)
		if beacon_lights.visible: core.albedo_color = beacon_paint.albedo_color
	if weapon == "Shotgun": pump.position.z = 14.*sin(kick*PI)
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
	if weapon == "Power hammer":
		hammer_motion = maxf(0.,hammer_motion-dt/.38)
		var swing := sin(PI*hammer_motion) * (.25 if options.reduced else 1.)
		position.x -= swing*.055*extent
		rotation = Vector3(-.38-1.45*swing,-.2,.12+.72*swing)
	if weapon in ["Grapple","Shotgun","Sniper","Minigun"]:
		position.x += .016*extent
		rotation.y += .09
		if weapon == "Grapple": rotation.z -= .3
	if weapon == "Revolver":
		position += Vector3(.012*extent,-.017*extent,-.065)
		var fanning: bool = info.get("fanning",false)
		var ready: bool = next_weapon == weapon and not loading and (fanning or info.get("fan",0) > 0)
		fan_weight = move_toward(fan_weight,float(ready),dt*8.)
		var weight := smoothstep(0.,1.,fan_weight)
		var cycle := strike_age/(.08333 if fanning else .24)
		# The sear releases on each shot. The palm drags the spur
		# back and lifts clear while the cylinder indexes the next chamber.
		var cock := smoothstep(.19,.74,cycle)
		var sweep := sin(PI*clampf((cycle-.08)/.89,0.,1.))
		spur.rotation.x = .04+.62*cock
		drum.position.x = -46.*open_cell
		drum.rotation.z = TAU*((info.ammo+1.-cock)/6.+progress) if not options.reduced else 0.
		rotation.z -= .24*weight
		fan_hand.visible = weight > .01
		var slap := sweep if fanning and not options.reduced else 0.
		fan_hand.position = Vector3(-103,-65,37).lerp(Vector3(-7,47,43),weight)+Vector3(8,-15,12)*slap
		fan_hand.rotation = Vector3(.1+.27*slap,.15-.25*slap,.27-.46*slap)
		refund_round.hide()
		if loading or options.reduced or next_weapon != weapon:
			refund_pending = 0
			refund_phase = 0.
		elif refund_pending and not fanning:
			pose_coin_reload(dt)
		strike_age += dt
		disc_lights.visible = next_weapon == weapon and info.get("disc_active",false)
		disc_paint.albedo_color = DISC_LIGHT.darkened(.3 if options.dim else 0.)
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
