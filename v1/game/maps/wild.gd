extends RefCounted

const MOSS = Color("528e59")
const IVORY = Color("d7bc94")
const GOLD = Color("e99c3c")
const BASALT = Color("46415b")
const BRICK = Color("bc5237")
const SAND = Color("edaa6d")
const STEEL = Color("3f5369")
const CHARCOAL = Color("1b2132")
const SNOW = Color("b9d4f1")
const RED = Color("e53d26")

static func trial(id: int) -> Dictionary:
	match id:
		2:
			return {
				"name":"Freefall", "difficulty":"Hard", "description":"Dive through the hanging citadel.",
				"start":Vector3(0,610.903,654), "radius":21.0,
				"points":[Vector3(0,612,592), Vector3(-49,560,472), Vector3(-81,512,354),
					Vector3(-54,452,221), Vector3(0,378,93), Vector3(0,293,0),
					Vector3(0,214,-105), Vector3(68,147,-238), Vector3(156,94,-382), Vector3(186,54,-526)],
				"channels":[Vector3(70,0,0), Vector3(-70,0,0), Vector3(0,12,-159),
					Vector3(0,12,159), Vector3(182,51,94), Vector3(-182,51,-94),
					Vector3(-300,106,-128), Vector3(313,106,141), Vector3(450,159,81),
					Vector3(-410,159,-228), Vector3(185,320,0), Vector3(-185,320,0),
					Vector3(288,502,-426), Vector3(-489,788,356), Vector3(410,1100,428)]
			}
		4:
			return {
				"name":"Rift", "difficulty":"Medium", "description":"Bank under the broken crossing.",
				"start":Vector3(0,208.903,680), "radius":15.0,
				"points":[Vector3(0,210,623), Vector3(60,178,487), Vector3(129,146,350),
					Vector3(93,120,219), Vector3(0,87,80), Vector3(-62,52,-78),
					Vector3(-91,47,-226), Vector3(-12,31,-365), Vector3(90,24,-514), Vector3(103,19,-642)],
				"channels":[Vector3(0,0,216), Vector3(-107,0,-191), Vector3(195,0,370),
					Vector3(-177,0,-378), Vector3(-453,0,32), Vector3(450,0,-128),
					Vector3(141,0,-485), Vector3(-102,0,560)]
			}
		5:
			return {
				"name":"Reactor", "difficulty":"Hard", "description":"Spiral down the containment shaft.",
				"start":Vector3(204,456.903,68), "radius":17.0,
				"points":[Vector3(204,458,9), Vector3(166,411,-117), Vector3(66,361,-194),
					Vector3(-67,306,-194), Vector3(-167,252,-119), Vector3(-204,193,0),
					Vector3(-164,144,119), Vector3(-62,95,193), Vector3(68,57,193), Vector3(169,23,118)],
				"channels":[Vector3(0,0,184), Vector3(0,0,-184), Vector3(-177,0,0), Vector3(177,0,0),
					Vector3(118,51,-46),Vector3(229,102,-46),Vector3(118,153,-46),
					Vector3(229,204,-46),Vector3(118,255,-46),Vector3(229,306,-46),Vector3(118,357,-46)]
			}
		7:
			return {
				"name":"Avalanche", "difficulty":"Easy", "description":"Follow the flags to the valley floor.",
				"start":Vector3(0,330.903,702), "radius":17.0,
				"points":[Vector3(0,331,647), Vector3(0,278,558), Vector3(-18,218,451),
					Vector3(-20,158,341), Vector3(0,94,232), Vector3(0,48,141),
					Vector3(0,25,32), Vector3(0,19,-95), Vector3(0,18,-247)],
				"channels":[Vector3(-151,0,0), Vector3(151,0,0), Vector3(0,0,-361),
					Vector3(-166,0,-344), Vector3(206,0,-295), Vector3(0,0,-569)]
			}
	return {}

static func build(a, id: int):
	# World projection keeps the grain continuous across cliff layers and ramps.
	if id != 5:
		for tint in [MOSS,BASALT,BRICK,SAND,SNOW,Color("913d39"),Color("e68653"),Color("ce6843"),Color("876675")]:
			var mat := StandardMaterial3D.new()
			mat.uv1_triplanar = true
			mat.uv1_world_triplanar = true
			mat.uv1_scale = Vector3.ONE*(.095 if tint == MOSS else .046)
			mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
			mat.albedo_color = tint
			if tint == MOSS:
				mat.albedo_texture = preload("res://surfaces/Ground037_1K-JPG_Color.jpg")
				mat.albedo_color = Color("99eb92")
			elif tint != SNOW:
				mat.albedo_texture = preload("res://surfaces/Rock030_1K-JPG_Color.jpg")
				mat.albedo_color = tint.lightened(.16)
			preload("res://graphics.gd").terrain(mat)
			mat.normal_texture = preload("res://surfaces/Ground037_1K-JPG_NormalGL.jpg") if tint == MOSS else preload("res://surfaces/Rock030_1K-JPG_NormalGL.jpg")
			mat.normal_scale = .17 if tint == SNOW else .76
			mat.roughness = .9
			a.materials[tint] = mat
	var course := trial(id)
	match id:
		2: _freefall(a, course)
		4: _rift(a)
		5: _reactor(a,course)
		7: _avalanche(a)
	for pad in course.channels:
		a.launch_pad(pad)
	var deck: Vector3 = course.start - Vector3.UP*0.86
	for s in [-1,1]:
		a.box(deck+Vector3(9*s,0,6),Vector3(0.36,0.04,21),a.ORANGE,false)
		for i in 5:
			a.box(deck+Vector3(1.8*s,0,-3+3*i),Vector3(4,0.045,0.58),a.ORANGE,false,Vector3(0,-s*0.44,0))
	_batch_static(a)

# Slope endpoints specify the finished surface, so even the steep runs join flush.
static func _slope(a, start: Vector3, end: Vector3, width: float, tint: Color, depth := 2.0):
	var pitch := -atan2(end.y-start.y, end.z-start.z)
	var up := Vector3.UP.rotated(Vector3.RIGHT,pitch)
	a.box((start+end)*0.5-up*depth*0.5, Vector3(width,depth,start.distance_to(end)),tint,true,Vector3(pitch,0,0))

static func _terraces(a, tint: Color, trim: Color):
	for s in [-1,1]:
		a.box(Vector3(0,6,s*109),Vector3(40,12,46),tint)
		var low := Vector3(0,0,51*s)
		var high := Vector3(0,12,86*s)
		_slope(a,low if s>0 else high,high if s>0 else low,40,tint)
		for edge in [-1,1]:
			a.box(Vector3(edge*15,12.025,s*109),Vector3(0.42,0.04,46),trim,false)
			for i in 7:
				a.box(Vector3(edge*2,12.035,s*(87+3*i)),Vector3(4.5,0.05,0.5),trim,false,Vector3(0,-edge*s*0.48,0))

# Faceted cones, spires and strata share the same convex hull as the visible rock.
static func _rock(a, at: Vector3, bottom: float, top: float, height: float, tint: Color,
		sides := 8, solid := true, yaw := 0.0) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.radial_segments = sides
	mesh.rings = 0
	mesh.bottom_radius = bottom
	mesh.top_radius = top
	mesh.height = height
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = at
	node.rotation.y = yaw
	if not a.materials.has(tint):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = tint
		mat.roughness = 0.93
		a.materials[tint] = mat
	node.material_override = a.materials[tint]
	a.add_child(node)
	if solid:
		node.create_convex_collision()
	return node

static func _beam(a, start: Vector3, end: Vector3, width: float, tint: Color, solid := false):
	var node: Node3D = a.box((start+end)*0.5,Vector3(width,width,start.distance_to(end)),tint,solid)
	node.look_at(end)

static func _island(a, at: Vector3, r: float):
	_rock(a,at-Vector3.UP*r*0.05,r*0.97,r,r*0.1,MOSS,9)
	_rock(a,at-Vector3.UP*r*0.27,r*0.76,r*0.975,r*0.34,Color("876675"),9)
	_rock(a,at-Vector3.UP*r*0.67,r*0.22,r*0.76,r*0.46,BASALT,9)
	for i in 6:
		var p: Vector3 = at+Vector3.RIGHT.rotated(Vector3.UP,i*TAU/6)*r*0.58
		_rock(a,p-Vector3.UP*r*0.46,0.01,r*0.34,r*(0.52+0.17*(i%3)),BASALT,5)

static func _ruins(a, at: Vector3, scale: float):
	for i in 4:
		var p: Vector3 = at+Vector3(i*13-19.5,0,0)*scale
		var h := (8.0 if i==3 else 31.0)*scale
		_rock(a,p+Vector3.UP*h*0.5,3*scale,2.2*scale,h,IVORY)
		for y in [1.6*scale,h-1.6*scale]:
			a.box(p+Vector3.UP*y,Vector3(7,3.2,7)*scale,IVORY)
		a.box(p+Vector3.UP*(h-3.5*scale),Vector3(6,0.9,6)*scale,GOLD)
	a.box(at+Vector3(-6.5,33,0)*scale,Vector3(34,4,8)*scale,IVORY)
	a.box(at+Vector3(-6.5,35,0)*scale,Vector3(36,1.2,9)*scale,GOLD)

static func _chain(a, start: Vector3, end: Vector3):
	var mesh := TorusMesh.new()
	mesh.inner_radius = 4
	mesh.outer_radius = 7
	mesh.rings = 12
	mesh.ring_segments = 6
	var count := ceili(start.distance_to(end)/12)
	for i in count:
		var link := MeshInstance3D.new()
		link.mesh = mesh
		link.material_override = a.materials[BASALT]
		link.position = start.lerp(end,float(i)/count)
		a.add_child(link)
		link.look_at(end)
		link.rotate_object_local(Vector3.FORWARD,(i%2)*PI/2)
		link.scale.z = 1.4

static func _fall(a, lip: Vector3, width: float):
	var length := lip.y+130.0
	var water := _rock(a,lip-Vector3.UP*length*0.5,width*0.7,width,length,Color("44cdd6"),12,false)
	var mat := ShaderMaterial.new()
	mat.shader = preload("water.gdshader")
	var plain := StandardMaterial3D.new()
	plain.albedo_color = Color("44cdd6")
	var profile = preload("res://graphics.gd").profile
	profile.refract.connect(water.set.bind("material_override",mat))
	profile.opaque.connect(water.set.bind("material_override",plain))
	water.material_override = mat if profile.values.water else plain
	for i in 4:
		_rock(a,lip+Vector3(i*width*0.45-width*0.7,0,0),width*0.4,width*0.28,width*0.4,Color("9ae6ea"),6,false)

static func _freefall(a, course: Dictionary):
	_island(a,Vector3.ZERO,143)
	_terraces(a,IVORY,GOLD)
	for s in [-1,1]:
		a.box(Vector3(0,8,158*s),Vector3(46,8,52),IVORY)
		_ruins(a,Vector3(69*s,0,53*s),1.3)
		_fall(a,Vector3(111*s,0,-64*s),14)
		_chain(a,Vector3(105*s,-5,60*s),Vector3(182*s,36,94*s))
		_chain(a,Vector3(182*s,36,94*s),Vector3(185*s,297,0))
		_chain(a,Vector3(185*s,280,0),Vector3(300*s,85,132*s))
	# The broken crown surrounds an open vertical chute. Offset its two lips
	# so a diagonal dive has room to clear the underside.
	for i in 16:
		if i in [0,8]: continue
		var yaw := TAU*i/16
		var p: Vector3 = Vector3.BACK.rotated(Vector3.UP,yaw)*184+Vector3.UP*320
		a.box(p-Vector3.UP*21,Vector3(82,42,125),BASALT,true,Vector3(0,yaw,0))
		a.box(p-Vector3.UP*3,Vector3(91,6,130),MOSS,true,Vector3(0,yaw,0))
		_rock(a,p-Vector3.UP*55,9,59,82,BASALT,6)
		if i%2: _ruins(a,p,1.6)
		if i in [2,6,10,14]: _fall(a,p-Vector3.BACK.rotated(Vector3.UP,yaw)*60,16)
	for s in [-1,1]:
		a.box(Vector3(0,314,s*191),Vector3(121,12,38),IVORY)
		a.box(Vector3(0,310,s*191),Vector3(122,4,41),GOLD)
	for p in course.channels:
		if p.y in [0.0,12.0,320.0]: continue
		_island(a,p,65)
		_ruins(a,p+Vector3(0,0,38),1.1)
		_fall(a,p+Vector3(47,0,-29),11)
	_island(a,Vector3(0,610,730),87)
	_ruins(a,Vector3(0,610,738),2.3)
	for p in [Vector3(-180,94,-368),Vector3(358,137,-338),Vector3(-389,292,286),
			Vector3(0,176,-614),Vector3(-620,478,-508),Vector3(600,335,375),
			Vector3(440,950,-524),Vector3(-398,1160,-160),Vector3(26,1280,545)]:
		_island(a,p,115)
		_ruins(a,p,3.0)
		_fall(a,p+Vector3(0,0,111),20)
	for i in 45:
		var p: Vector3 = Vector3(sin(i*5.7)*1030,-184-39*cos(i),cos(i*3.8)*1000)
		_rock(a,p,347,197,122,Color("b7d8ef"),9,false)
	a.box(Vector3(0,-234,0),Vector3(4400,1,4400),Color("7eaec8"),false)

static func _mesa(a, base: Vector3, r: float, h: float):
	var levels := [0.0,0.24,0.49,0.54,0.81,0.94,1.0]
	var radii := [1.17,0.92,0.85,0.89,0.78,0.74,0.8]
	var colors := [Color("913d39"),BRICK,Color("e68653"),BRICK,Color("ce6843"),SAND]
	var yaw := sin(base.z+base.x)
	for j in colors.size():
		var at: Vector3 = base+Vector3.UP*h*(levels[j]+levels[j+1])*0.5
		_rock(a,at,r*radii[j],r*radii[j+1],h*(levels[j+1]-levels[j]),colors[j],9,true,yaw)

static func _sand_arch(a, origin: Vector3, radius: float):
	for i in 11:
		var theta := (i+0.5)*PI/11
		var radial := Vector3(cos(theta),sin(theta),0)
		var pos := origin+radial*radius
		a.box(pos,Vector3(0.38,0.346,0.53+sin(i)*0.09)*radius,BRICK,true,Vector3(0,0,theta))
		a.box(pos+radial*radius*0.19,Vector3(0.07,0.36,0.58)*radius,SAND,true,Vector3(0,0,theta))
	for s in [-1,1]:
		_mesa(a,origin+Vector3(radius*s,0,0),radius*0.5,radius*0.55)

static func _rift(a):
	a.box(Vector3(0,-5,0),Vector3(1600,10,1600),Color("e29966"))
	_terraces(a,STEEL,SAND)
	# Braided lanes. Lower side galleries cut through the terraced banks.
	for s in [-1,1]:
		for i in 15:
			var z := float(105*i-735)
			var x: float = 127.0*sin(z/132)+s*(211+29*sin(i*2.13))
			if absf(z)<160: x = s*189.0
			var foot := Vector3(x,0,z)
			var h := 145+93*cos(i*1.31+s)+60*absf(z)/735
			if i in [2,3,4,10,11,12]:
				_mesa(a,foot+Vector3.UP*62,88,h)
				_mesa(a,foot+Vector3(s*66,0,0),52,77)
				_mesa(a,foot-Vector3(s*66,0,0),38,72)
			else:
				_mesa(a,foot,88,h)
			_mesa(a,Vector3(s*(610+53*sin(i*1.6)),0,z),151,320+164*sin(i*2.4+s))
			var ridge := 430+212*cos(i*2.1+s)
			_rock(a,Vector3(s*786,ridge*0.5,z),149,92,ridge,Color("ae513c"),7)
		for i in 10:
			var z := float(52*i-234)
			var edge := Vector3(s*(63+21*sin(i*1.32)),0,z)
			if absf(z)<120:
				_mesa(a,edge,15,23+18*cos(i*2.5))
			for j in 3:
				_rock(a,edge+Vector3(s*(28+j*5),1,9*sin(j)),5+j,2,6+j,BRICK,6)
		# Exposed girders and loose trusses frame the gap between broken spans.
		a.box(Vector3(s*125,94,-43),Vector3(164,7,32),STEEL)
		a.box(Vector3(s*125,98,-43),Vector3(164,1.2,34),GOLD)
		for z in [-57,-29]:
			a.box(Vector3(s*125,77,z),Vector3(164,3,3),CHARCOAL)
			for i in 10:
				_beam(a,Vector3(s*(43+i*16),77+14*(i%2),z),Vector3(s*(59+i*16),91-14*(i%2),z),2.4,STEEL,true)
			_beam(a,Vector3(43*s,92,z),Vector3(28*s,58,z-3),3,CHARCOAL,true)
			a.box(Vector3(s*106,39,z),Vector3(11,78,8),STEEL)
			for i in 4:
				a.box(Vector3(s*106,6+18*i,z),Vector3(12,3,9),GOLD)
		_slope(a,Vector3(s*33,0,-163),Vector3(s*33,17,-108),20,STEEL)
		for i in 21:
			var z := float(i*70-700)
			var x: float = s*32+116*sin(z/132)
			if absf(z)>166:
				a.box(Vector3(x,3,z),Vector3(1.3,6,1.3),STEEL)
				a.box(Vector3(x,7,z),Vector3(1.6,3,1.6),a.ICE,false)
	_sand_arch(a,Vector3(-90,0,-246),87)
	_sand_arch(a,Vector3(103,0,-600),72)
	_sand_arch(a,Vector3(405,0,282),79)
	_mesa(a,Vector3(-356,0,148),40,218)
	_mesa(a,Vector3(351,0,-88),57,309)
	_mesa(a,Vector3(0,0,731),62,208)
	a.box(Vector3(0,205,707),Vector3(53,6,70),STEEL)

static func _band(a, radius: float, y: float, width: float, height: float, tint: Color,
		count := 24, solid := true):
	for i in count:
		var angle := i*TAU/count
		var offset := Vector3.BACK.rotated(Vector3.UP,angle)*radius
		var span := 2*(radius+width*0.5)*tan(PI/count)
		a.box(offset+Vector3.UP*y,Vector3(span,height,width),tint,solid,Vector3(0,angle,0))

static func _vent(a, p: Vector3):
	a.box(p-Vector3.UP*2,Vector3(40,4,40),STEEL)
	for i in 6:
		a.box(p+Vector3(-15+i*6,0.1,0),Vector3(3,0.2,31),CHARCOAL,false)
	var vapor := CPUParticles3D.new()
	vapor.amount = 21
	vapor.lifetime = 3.0
	vapor.preprocess = 3
	vapor.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	vapor.emission_box_extents = Vector3(11,0,11)
	vapor.direction = Vector3.UP
	vapor.spread = 18
	vapor.gravity = Vector3(0,3,0)
	vapor.initial_velocity_min = 9
	vapor.initial_velocity_max = 15
	vapor.scale_amount_min = 5
	vapor.scale_amount_max = 14
	vapor.position = p
	var card := QuadMesh.new()
	var haze := ShaderMaterial.new()
	haze.shader = preload("steam.gdshader")
	card.material = haze
	vapor.mesh = card
	a.add_child(vapor)

static func _reactor(a, course: Dictionary):
	a.box(Vector3(0,-5,0),Vector3(800,10,800),STEEL)
	_terraces(a,CHARCOAL,a.ORANGE)
	_band(a,368,800,14,1600,CHARCOAL,32)
	_rock(a,Vector3(0,1603,0),377,377,6,CHARCOAL,32)
	# A narrow contact point keeps the floor open at the base of the column.
	a.box(Vector3(0,811,0),Vector3(7,1578,7),a.ICE)
	for i in 16:
		var yaw := i*TAU/16
		var offset := Vector3.BACK.rotated(Vector3.UP,yaw)
		a.box(offset*351+Vector3.UP*800,Vector3(27,1600,23),STEEL,true,Vector3(0,yaw,0))
		a.box(offset*339+Vector3.UP*800,Vector3(3,1600,1.5),a.ICE,false,Vector3(0,yaw,0))
		a.box(offset*114-Vector3.UP*0.44,Vector3(2,1,219),CHARCOAL,false,Vector3(0,yaw,0))
		if i%2:
			_vent(a,offset*289)
			_rock(a,offset*30+Vector3.UP*807,4,4,1550,STEEL)
	a.fixture(Vector3(0,14,0),a.ICE,52.,1.3)
	# Four service bays between the cardinal exits open into the outer vent lane.
	for i in 4:
		var yaw := (i*2+1)*PI/4
		var radial := Vector3.BACK.rotated(Vector3.UP,yaw)
		var tangent := Vector3.RIGHT.rotated(Vector3.UP,yaw)
		for s in [-1,1]:
			var foot: Vector3 = radial*103+tangent*(s*28)
			a.box(foot+Vector3.UP*15,Vector3(8,30,60),CHARCOAL,true,Vector3(0,yaw,0))
			a.box(foot+Vector3.UP*24,Vector3(9,6,61),a.ORANGE,true,Vector3(0,yaw,0))
			a.box(foot+Vector3.UP*9,Vector3(2,15,61),a.ICE,false,Vector3(0,yaw,0))
		a.box(radial*103+Vector3.UP*32,Vector3(70,4,64),STEEL,true,Vector3(0,yaw,0))
		a.box(radial*103+Vector3.UP*31,Vector3(36,1,65),a.ICE,false,Vector3(0,yaw,0))
		a.fixture(radial*103+Vector3.UP*23,a.ICE,32.,1.1)
		a.label(radial*70+Vector3.UP*24,"0%d" % (i+1),a.ICE,0.092,yaw+PI)
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.albedo_color = a.ICE
	for tier in 8:
		var y := 65.0+tier*195
		_band(a,57,y,45,7,CHARCOAL,16)
		_band(a,80,y,2,2,a.ICE,16,false)
		_band(a,298,y+36,58,8,STEEL)
		_band(a,268,y+36,2,3,a.ORANGE,24,false)
		_band(a,320,y+132,78,9,CHARCOAL)
		_rock(a,Vector3(0,y+93,0),19,19,163,a.ICE,16).material_override = glow
		for side in [-1,1]:
			_rock(a,Vector3(0,y+side*10,0),39,39,12,STEEL,16)
			_rock(a,Vector3(0,y+side*16,0),40,40,3,a.ICE,16,false).material_override = glow
		if tier>=3:
			for s in [-1,1]:
				a.box(Vector3(s*173,y,0),Vector3(201,7,19),STEEL)
		# Rotors run behind the stationary service cage.
		var rotor := Node3D.new()
		a.add_child(rotor)
		rotor.position.y = y+58
		for i in 8:
			var yaw := i*TAU/8
			var offset := Vector3.BACK.rotated(Vector3.UP,yaw)*25
			var fin: Node3D = a.box(offset+rotor.position,Vector3(8,37,6),a.ICE,false,Vector3(0,yaw,0.32))
			fin.reparent(rotor)
		rotor.create_tween().set_loops().tween_property(rotor,"rotation:y",TAU,8.0).from(0.0)
	for pad in course.channels.slice(4):
		_vent(a,pad)
	a.box(Vector3(204,451,95),Vector3(53,10,73),STEEL)
	a.box(Vector3(264,451,104),Vector3(68,10,22),STEEL)

static func _peak(a, p: Vector3, radius: float, height: float, angle: float):
	var split := 0.47+0.15*sin(angle*17.0)
	_rock(a,p+Vector3.UP*(height*split*0.5),radius,radius*(1-split),height*split,STEEL,6,true,angle)
	_rock(a,p+Vector3.UP*(height*(1+split)*0.5),radius*(1-split),0.05,height*(1-split),SNOW,6,true,angle)
	for i in 3:
		var offset := Vector3.RIGHT.rotated(Vector3.UP,i*TAU/3+angle)*radius*0.44
		_rock(a,p+offset+Vector3.UP*height*0.19,radius*0.51,0.08,height*0.38,Color("bed5ef"),5)

static func _station(a, p: Vector3):
	a.box(p+Vector3.UP*6,Vector3(67,12,34),CHARCOAL)
	a.box(p+Vector3.UP*15,Vector3(78,7,45),RED)
	a.box(p+Vector3.UP*21,Vector3(76,5,42),Color("184c68"))
	a.box(p+Vector3.UP*26,Vector3(78,6,45),RED)
	a.box(p+Vector3.UP*30,Vector3(81,2,47),SNOW)
	for x in range(-36,37,6):
		a.box(p+Vector3(x,21,0),Vector3(0.6,6,43),STEEL)
	a.box(p+Vector3(-19,51,0),Vector3(2,41,2),STEEL)
	for y in range(35,73,8):
		a.box(p+Vector3(-19,y,0),Vector3(2.3,4,2.3),RED)
	_rock(a,p+Vector3(19,35,0),4,14,8,SNOW,12).rotation.z = 0.71
	a.label(p+Vector3(0,15,22.6),"A L P I N E   /   0 7",SNOW,0.044)

static func _ski_lift(a, begin: Vector3, end: Vector3):
	for i in 5:
		var base := begin.lerp(end,i/4.0)
		a.box(base+Vector3.UP*22,Vector3(3,44,3),STEEL)
		a.box(base+Vector3.UP*43,Vector3(26,3,3),RED)
		a.box(base+Vector3.UP*45,Vector3(27,1,4),SNOW)
	for side in [-1,1]:
		var shift := Vector3(side*11,45,0)
		_beam(a,begin+shift,end+shift,0.75,CHARCOAL)
		for i in 8:
			var p: Vector3 = begin.lerp(end,(float(i)+0.5)/8)+shift
			a.box(p-Vector3.UP*4,Vector3(0.7,8,0.7),CHARCOAL)
			a.box(p-Vector3.UP*11,Vector3(9,8,11),RED)
			a.box(p-Vector3.UP*10,Vector3(9.2,4,11.2),CHARCOAL)
			a.box(p-Vector3.UP*6.4,Vector3(10,1.2,12),SNOW)

static func _avalanche(a):
	a.box(Vector3(0,-5,0),Vector3(1600,10,1600),SNOW)
	_terraces(a,SNOW,RED)
	var foot := Vector3(0,12,132)
	var top := Vector3(0,330,674)
	a.box(Vector3(0,165,737),Vector3(304,330,126),SNOW)
	_slope(a,foot,top,273,SNOW,17)
	_station(a,Vector3(-58,330,751))
	_station(a,Vector3(91,0,-178))
	_station(a,Vector3(-82,0,-428))
	_ski_lift(a,foot+Vector3.RIGHT*87,top+Vector3.RIGHT*87)
	_ski_lift(a,Vector3(-75,0,64),Vector3(-75,176,-601))
	for s in [-1,1]:
		for i in 9:
			var z := float(i*181-724)
			var x: float = s*(402+59*sin(i*1.55+s))
			_peak(a,Vector3(x,0,z),235,429+212*sin(i*2.7+s),i+s*0.7)
			_peak(a,Vector3(s*695,0,z),259,770+398*cos(i*4.2+s),i*2.5)
		for i in 15:
			var p: Vector3 = foot.lerp(top,i/15.0)+Vector3.RIGHT*(s*47-14*sin(i*0.34))
			a.box(p+Vector3.UP*5,Vector3(0.66,14,0.66),STEEL)
			a.box(p+Vector3(4*s,10,0),Vector3(8,5,0.6),RED)
		for i in 29:
			var p: Vector3 = Vector3(s*(83+41*sin(i*1.2)),0,61-i*29)
			var h := 14+7*sin(i*1.89+s)
			_rock(a,p+Vector3.UP*2,1,1,4,CHARCOAL,5)
			_rock(a,p+Vector3.UP*h*0.55,h*0.33,0.1,h,Color("245258"),7)
			_rock(a,p+Vector3.UP*h*0.81,h*0.29,0.08,h*0.84,SNOW,7)
		_slope(a,Vector3(136*s,182,-678),Vector3(136*s,0,-388),92,SNOW,20)
		_peak(a,Vector3(s*109,0,-797),142,364,0.7*s)
	# One covered snow shed, with alternating light and shade under its ribs.
	for i in 7:
		var p: Vector3 = foot.lerp(top,0.46+0.021*i)
		for s in [-1,1]:
			a.box(p+Vector3(s*67,27,0),Vector3(8,73,6),STEEL)
			a.box(p+Vector3(s*67,19,0),Vector3(9,15,7),RED)
		a.box(p+Vector3.UP*61,Vector3(147,7,9),STEEL)
		a.box(p+Vector3.UP*56,Vector3(102,2,2),a.ICE,false)
		if i in [1,5]: a.fixture(p+Vector3.UP*48,a.ICE,58.,.84)
	_slope(a,foot.lerp(top,0.45)+Vector3.UP*71,foot.lerp(top,0.599)+Vector3.UP*71,171,SNOW,8)
	_peak(a,Vector3(0,0,-882),272,679,0.61)
	var snow := CPUParticles3D.new()
	snow.amount = 1950
	snow.position = Vector3(0,71,-59)
	snow.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	snow.emission_box_extents = Vector3(162,17,300)
	snow.lifetime = 10
	snow.preprocess = 10
	snow.gravity = Vector3(-0.65,-1.7,0)
	var flake := BoxMesh.new()
	flake.size = Vector3(0.21,0.22,0.22)
	flake.material = a.materials[SNOW]
	snow.mesh = flake
	a.add_child(snow)

# Only direct children are static. Rotors, particles and the course stay independent.
# Keep colliders in world space when folding identical box/link draws together.
static func _batch_static(a):
	var batches := {}
	var unit_box := BoxMesh.new()
	for node in a.get_children():
		if not node is MeshInstance3D: continue
		if not (node.mesh is BoxMesh or node.mesh is TorusMesh or node.mesh is ArrayMesh): continue
		var mesh: Mesh = unit_box if node.mesh is BoxMesh else node.mesh
		if not batches.has(mesh): batches[mesh] = {}
		var material: Material = node.material_override
		if not batches[mesh].has(material): batches[mesh][material] = []
		batches[mesh][material].append(node)
	for mesh in batches:
		for material in batches[mesh]:
			var parts: Array = batches[mesh][material]
			if parts.size()<6: continue
			var batch := MultiMesh.new()
			batch.transform_format = MultiMesh.TRANSFORM_3D
			batch.mesh = mesh
			batch.instance_count = parts.size()
			for i in parts.size():
				var part: MeshInstance3D = parts[i]
				var placement := part.transform
				if mesh == unit_box:
					placement.basis = placement.basis.scaled_local(part.mesh.size)
				batch.set_instance_transform(i,placement)
				for body in part.get_children():
					body.reparent(a)
				part.free()
			var holder := MultiMeshInstance3D.new()
			holder.multimesh = batch
			holder.material_override = material
			a.add_child(holder)
