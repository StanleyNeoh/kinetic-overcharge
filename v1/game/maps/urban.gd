extends RefCounted


const STEEL = Color("33455b")
const GOLD = Color("ffb523")
const RUST = Color("e74b23")
const MINT = Color("64ffde")
const PINK = Color("ff297b")
const NIGHT = Color("17172e")
const GLASS = Color("577ca1")
const Catalog = preload("res://arena_catalog.gd")

# Routes start on the rooftops or runways and face down the negative Z axis.
static func trial(id:int) -> Dictionary:
	match id:
		1:
			return _route("Skyline Drop", "Expert", "Dive through the sky lobby.", Vector3(0,480.903,612), 15, [
				Vector3(0,451,478), Vector3(-45,376,316), Vector3(-98,280,140), Vector3(-98,213,0),
				Vector3(-98,202,-214), Vector3(0,146,-310), Vector3(0,76,-400), Vector3(0,28,-620)
			], [Vector3(-90,0,200), Vector3(90,0,-200), Vector3(-365,0,0), Vector3(365,0,0), Vector3(0,0,-702)])
		3:
			return _route("Freight Line", "Easy", "Carry speed through the loading bays.", Vector3(0,12.903,96), 5, [
				Vector3(0,4,52), Vector3(19,3,-18), Vector3(30,3,-118), Vector3(28,3,-198),
				Vector3(20,3,-288), Vector3(0,3,-365), Vector3(-80,3,-390)
			], [Vector3(-164,0,0), Vector3(164,0,0), Vector3(-340,0,-240), Vector3(340,0,240)])
		6:
			return _route("High Tide", "Hard", "Skim the sea and land on the pier.", Vector3(0,167.903,530), 10, [
				Vector3(0,151,410), Vector3(68,115,240), Vector3(110,94,106), Vector3(110,73,-12),
				Vector3(44,52,-192), Vector3(-64,34,-318), Vector3(-160,18,-475)
			], [Vector3(216,24,0), Vector3(-216,24,0), Vector3(0,20,-498), Vector3(0,20,480)])
		8:
			return _route("Slingshot", "Medium", "Thread the orbital transfer rings.", Vector3(0,290.903,672), 16, [
				Vector3(0,275,510), Vector3(0,246,335), Vector3(64,205,188), Vector3(156,170,0),
				Vector3(140,140,-148), Vector3(0,100,-336), Vector3(0,72,-490), Vector3(0,46,-660)
			], [Vector3(-300,0,0), Vector3(300,0,0), Vector3(0,0,270), Vector3(0,0,-270)])
	return _route("Night Shift", "Hard", "Cut through the neon canyons.", Vector3(0,188.903,500), 9, [
		Vector3(0,171,372), Vector3(0,137,212), Vector3(62,131,128), Vector3(98,96,70),
		Vector3(98,60,-86), Vector3(98,40,-204), Vector3(0,26,-302), Vector3(0,10,-482)
	], [Vector3(-98,0,0), Vector3(98,0,0), Vector3(0,0,272), Vector3(0,0,-272)])


static func _route(title, difficulty, description, start, radius, points, channels):
	return {"name":title, "difficulty":difficulty, "description":description,
		"start":start, "radius":float(radius), "points":points, "channels":channels}


static func build(a,id:int):
	var limit:int = Catalog.LIMITS[id]
	var accent:Color = {1:GOLD,3:RUST,6:GOLD,8:MINT,9:PINK}[id]
	if id == 6:
		_rigs(a)
	elif id == 8:
		_station(a)
	else:
		_panel(a,Vector3(0,-2,0),Vector3(limit*2,4,limit*2), NIGHT if id == 9 else STEEL,accent,int(id==9))
		if id == 3:
			_yard(a)
		else:
			_city(a,id==9)
	for s in [-1,1]:
		for axis in [Vector3.RIGHT,Vector3.BACK]:
			_light(a,axis*s*limit,Vector3.ONE*2+abs(axis.cross(Vector3.UP))*limit*2,accent)
		_terrace(a,s,accent,id)
	var race = trial(id)
	for pad in race.channels:
		a.launch_pad(pad)
	if id != 3:
		var top:Vector3 = race.start - Vector3.UP*.903
		a.box(top-Vector3.UP*2,Vector3(52,4,44),a.WHITE)
		for s in [-1,1]:
			_light(a,top+Vector3(12*s,0,0),Vector3(.8,.09,44),accent)


static func _panel(a,p,size,tint,lamp,kind=0):
	var key = [tint,lamp,kind]
	if not a.slabs.has(key):
		var mat = ShaderMaterial.new()
		mat.shader = preload("res://maps/cladding.gdshader")
		mat.set_shader_parameter("tint",tint)
		mat.set_shader_parameter("light",lamp)
		mat.set_shader_parameter("surface",kind)
		mat.set_shader_parameter("brushing",preload("res://surfaces/Metal009_1K-JPG_NormalGL.jpg"))
		a.slabs[key] = mat
	var mesh = a.box(p,size,tint,kind!=3)
	mesh.material_override = a.slabs[key]
	return mesh


static func _light(a,p,size,tint,angle=Vector3.ZERO):
	var mesh = a.box(p,size,tint,false,angle)
	var key = ["lamp",tint]
	if not a.materials.has(key):
		var mat = StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = tint
		mat.emission_enabled = true
		mat.emission = tint
		mat.emission_energy_multiplier = .5
		a.materials[key] = mat
	mesh.material_override = a.materials[key]


static func _terrace(a,s,accent,id):
	var color = {1:a.WHITE,3:STEEL,6:STEEL,8:a.SHADE,9:NIGHT}[id]
	var angle = Vector3(-s*atan(12./30.),0,0)
	var length = sqrt(1044.)
	a.box(Vector3(0,6,100*s),Vector3(40,12,36),color)
	a.box(Vector3(0,6,67*s)-Vector3.UP.rotated(Vector3.RIGHT,angle.x),Vector3(40,2,length),color,true,angle)
	for side in [-1,1]:
		_light(a,Vector3(side*18,12,100*s),Vector3(1,.06,36),accent)
		_light(a,Vector3(side*18,6,67*s),Vector3(1,.06,length),accent,angle)
		for i in (2 if id == 1 else 3):
			_light(a,Vector3(side*(1.6 if id == 1 else 5.),12.025,(83+i*2)*s),Vector3(3.7,.04,.46),accent,Vector3(0,-side*s*(.44 if id != 6 else .0),0))


static func _city(a,night):
	var pitch = 98 if night else 146
	var width = 66 if night else 88
	var depth = 60 if night else 96
	var count = 6 if night else 5
	var lamps = [PINK,a.ICE,Color("bb65ff"),GOLD] if night else [Color("fff3cd"),a.ICE,GOLD,a.WHITE]
	var colors = [NIGHT,Color("2d2751"),Color("29324a")] if night else [STEEL,GLASS,Color("8ba7bf")]
	for i in range(-count,count+1):
		for j in range(-count,count+1):
			if i == 0 or (abs(i)==1 and abs(j)<=1):
				continue
			if night and (j in [2,-2,-3]) and i==1:
				continue
			if not night and abs(i)==1 and j in [-3,-2,2]:
				continue
			var k = absi(47*i+73*j+19*i*j)
			var h = 80+k*31%440 if night else 100+k*67%1000
			var foot = Vector3(i*pitch,0,j*pitch)
			var lamp:Color = lamps[k%4]
			var tint:Color = colors[k%3]
			_panel(a,foot+Vector3.UP*h*.5,Vector3(width,h,depth),tint,lamp,int(night))
			_light(a,foot+Vector3.UP*(h-4),Vector3(width+.4,2,depth+.4),lamp)
			if k%2:
				a.box(foot+Vector3.UP*(h+9),Vector3(width*.6,18,depth*.6),tint)
			if k%3==0:
				_light(a,foot+Vector3(width*.46,h*.5,0),Vector3(2,h,depth+.4),lamp)
			if night and abs(i)<3:
				_sign(a,foot+Vector3(0,46+k%56,depth*.5),k,lamp)
	for s in [-1,1]:
		if night:
			_strip(a,s)
			_plume(a,Vector3(28*s,0,-40*s),PINK if s==1 else a.ICE,7)
		else:
			_skylobby(a,s)
			_crane(a,Vector3(s*185,0,s*230),s,294,GOLD)
			var angle = Vector3(0,0,s*.108)
			var twin = Vector3(105*s,596,-412)
			_panel(a,twin,Vector3(54,1200,84),GLASS,a.ICE).rotation = angle
			for side in [-1,1]:
				a.box(twin+Vector3(side*24,0,0).rotated(Vector3.BACK,angle.z),Vector3(5,1200,92),a.WHITE,true,angle)
			for y in range(120,1150,170):
				a.box(Vector3(0,y,-412),Vector3(340-y*.21,6,40),a.WHITE)
				_light(a,Vector3(0,y,-412),Vector3(340-y*.21,2,41),GOLD)
	if night:
		_rain(a)
	else:
		_panel(a,Vector3(0,238,612),Vector3(46,476,42),STEEL,GOLD)


static func _skylobby(a,s):
	_light(a,Vector3(15*s,.03,0),Vector3(.68,.05,1050),a.WHITE)
	for y in [14,28]:
		a.box(Vector3(42*s,y,-70),Vector3(6,2,122),STEEL)
		_light(a,Vector3(42*s,y,-70),Vector3(6.5,.48,123),GOLD)
	# A double-height open atrium cuts through both towers.
	for base in [Vector3(98*s,0,0),Vector3(94*s,0,154*s)]:
		_panel(a,base+Vector3.UP*84,Vector3(88,168,78),GLASS,GOLD)
		_panel(a,base+Vector3.UP*360,Vector3(88,206,78),STEEL,a.ICE)
		for side in [-1,1]:
			a.box(base+Vector3(side*39,210,0),Vector3(10,120,80),a.WHITE)
		for y in [166,257,461]:
			a.box(base+Vector3.UP*y,Vector3(96,6,86),a.WHITE)
			_light(a,base+Vector3.UP*y,Vector3(97,2,87),GOLD)
		for y in [36,78,120]:
			a.box(base+Vector3(-42*s,y,0),Vector3(32,3,64),a.WHITE)
			_light(a,base+Vector3(-42*s,y,0),Vector3(33,1,65),GOLD)
	for y in [72,145,321]:
		a.box(Vector3(0,y,s*31),Vector3(168,4,14),a.WHITE)
		_light(a,Vector3(0,y,s*31),Vector3(168,1,15),a.ICE)
		for x in [-55,55]:
			a.box(Vector3(x,y-9,s*31),Vector3(50,4,10),STEEL,true,Vector3(0,0,x*.009))


static func _sign(a,p,k,lamp):
	var word = ["NOVA","RUSH","ION","PULSE","ECHO","VOLT","FLUX"][k%7]
	a.box(p+Vector3.BACK,Vector3(28,12,2),NIGHT)
	_light(a,p+Vector3(0,-5,2),Vector3(26,.38,.2),lamp)
	a.label(p+Vector3.BACK*2.2,word,lamp,.057)


static func _strip(a,s):
	for j in range(-2,3):
		var base = Vector3(48*s,0,70*j)
		var h = 94 + absi(31*j+12*s)%53
		_panel(a,base+Vector3.UP*h*.5,Vector3(34,h,50),NIGHT,PINK,1)
		var lamp = a.ICE if j*s<0 else PINK
		_sign(a,base+Vector3(0,32,25),j+3+s,lamp)
		for y in [12,55,84]:
			a.box(base+Vector3(-15*s,y,0),Vector3(16,2,54),STEEL)
			_light(a,base+Vector3(-15*s,y,0),Vector3(17,.52,55),lamp)
		_light(a,base+Vector3(-17*s,27,-16),Vector3(.5,54,2),lamp)
		var sign_at = base+Vector3(-19*s,33,8)
		a.box(sign_at,Vector3(4,31,9),NIGHT)
		a.label(sign_at+Vector3(-2.2*s,0,0),"N\n"+str(j+3)+"\nX",lamp,.056,-PI*.5*s)
		if j%2==0:
			var glow = OmniLight3D.new()
			glow.position = base+Vector3(-26*s,9,8)
			glow.light_color = lamp
			glow.light_energy = 4
			glow.omni_range = 30
			a.add_child(glow)
		a.label(Vector3(0,30,s*24+5.6),"N E O N    /    0 9",a.ICE,.027)
	for y in [30,70]:
		a.box(Vector3(0,y,s*24),Vector3(68,3,10),NIGHT)
		_light(a,Vector3(0,y-1.3,s*24),Vector3(68,.36,11),PINK if y==30 else a.ICE)
	_light(a,Vector3(s*21,.02,0),Vector3(.36,.04,1100),PINK if s==1 else a.ICE)


static func _crane(a,foot,s,h,tint):
	for x in [-6,6]:
		a.box(foot+Vector3(x,h*.5,0),Vector3(4,h,13),tint)
	for y in range(10,h,20):
		a.box(foot+Vector3.UP*y,Vector3(20,2,14),STEEL)
	a.box(foot+Vector3(-32*s,h,0),Vector3(152,6,14),tint)
	a.box(foot+Vector3(32*s,h-8,0),Vector3(21,12,18),STEEL)
	a.box(foot+Vector3(-14*s,h-7,0),Vector3(10,10,18),GLASS)
	for z in [-5,5]:
		a.box(foot+Vector3(-46*s,h+12,z),Vector3(100,1,1),STEEL,true,Vector3(0,0,s*.21))
		a.box(foot+Vector3(-84*s,h-16,z),Vector3(1,32,1),STEEL)
	a.box(foot+Vector3(-84*s,h-31,0),Vector3(22,3,12),tint)


static func _yard(a):
	for s in [-1,1]:
		_crane(a,Vector3(112*s,0,-48*s),s,86,GOLD)
		_crane(a,Vector3(264*s,0,-252*s),s,112,RUST)
		for x in [54,204,340]:
			for z in range(-330,360,44):
				if x==340 and abs(z-240*s)<44:
					continue
				for deck in range(1+absi(x+z)%4):
					var tint = [RUST,STEEL,Color("338787"),GOLD][absi(deck+z+x)%4]
					var mid = Vector3(x*s,4+deck*8,z)
					_panel(a,mid,Vector3(22,8,36),tint,GOLD,2)
					a.label(mid+Vector3.BACK*18.1,"KT  //  "+str(x),a.WHITE,.023)
		# Surf banks flank the clear runways.
		for z in [-260,-80,100,280]:
			for side in [-1,1]:
				a.box(Vector3((127+side*21)*s,5,z),Vector3(24,2,94),a.WHITE,true,Vector3(0,0,s*side*.54))
				_light(a,Vector3((127+side*30)*s,11,z),Vector3(1,.4,94),GOLD)
		_panel(a,Vector3(78*s,.12,0),Vector3(12,.24,660),STEEL,GOLD,4)
		for x in [74,82]:
			for z in range(-300,320,80):
				a.box(Vector3(s*x,10,z),Vector3(2,20,2),STEEL)
			_pipe(a,Vector3(s*x,20,0),4,650,RUST,Vector3(PI*.5,0,0))
		for z in [-186,154]:
			_shed(a,Vector3(s*265,0,z),s)
		for i in 3:
			var stack = Vector3(396*s,0,(i*46-48)*s)
			var h = 110+i*25
			_pipe(a,stack+Vector3.UP*h*.5,12,h,STEEL)
			for j in 3:
				_pipe(a,stack+Vector3.UP*(h-8-j*16),12.2,8,RUST)
			_plume(a,stack+Vector3.UP*h,Color("ded7c8"),20)
		for z in range(-364,400,16):
			_light(a,Vector3(s*14,.02,z),Vector3(.48,.04,8),GOLD)
	_shed(a,Vector3(8,0,-242),1)
	_shed(a,Vector3(-5,0,254),-1)


static func _shed(a,p,s):
	for z in [-48,0,48]: a.fixture(p+Vector3(0,22,z),a.ICE,39.,.9)
	for side in [-1,1]:
		_panel(a,p+Vector3(side*36,14,0),Vector3(2,28,144),STEEL,GOLD,2)
		for z in range(-72,73,24):
			a.box(p+Vector3(33*side,14,z),Vector3(4,28,3),GOLD)
			a.box(p+Vector3(18*side,31,z),Vector3(38,2,3),RUST,true,Vector3(0,0,-side*.21))
		a.box(p+Vector3(side*18,33,0),Vector3(38,2,148),a.WHITE,true,Vector3(0,0,-side*.21))
		_light(a,p+Vector3(24*side,24,0),Vector3(.8,.8,144),a.ICE)
	a.box(p+Vector3(0,25,s*72),Vector3(72,8,3),STEEL)
	a.label(p+Vector3(0,25,s*74),"TRANSIT     //     04",GOLD,.047,0. if s==1 else PI)


static func _pipe(a,p,r,h,tint,angle=Vector3.ZERO):
	var tube = CylinderMesh.new()
	tube.top_radius = r
	tube.bottom_radius = r
	tube.height = h
	tube.radial_segments = 16
	var mesh = a.box(p,Vector3(r*2,h,r*2),tint,true,angle)
	mesh.mesh = tube
	var shape = CylinderShape3D.new()
	shape.radius = r
	shape.height = h
	mesh.get_child(0).get_child(0).shape = shape


static func _rigs(a):
	var sea = PlaneMesh.new()
	sea.size = Vector2(3600,3600)
	sea.subdivide_width = 216
	sea.subdivide_depth = 216
	_panel(a,Vector3(0,-16,0),Vector3.ONE,Color("18506a"),MINT,3).mesh = sea
	a.box(Vector3(0,-4,0),Vector3(48,8,242),STEEL)
	for s in [-1,1]:
		_platform(a,Vector3(216*s,24,0),142)
		_platform(a,Vector3(0,20,s*498),118)
		_platform(a,Vector3(460*s,54,-420*s),128)
		_platform(a,Vector3(420*s,34,360*s),96)
		_crane(a,Vector3(265*s,24,42*s),s,76,GOLD)
		_crane(a,Vector3(460*s,54,-420*s),s,124,RUST)
		_bridge(a,Vector3(20*s,0,0),Vector3(152*s,24,0))
		_bridge(a,Vector3(0,12,118*s),Vector3(0,20,440*s))
		_bridge(a,Vector3(216*s,24,50*s),Vector3(420*s,34,360*s))
		_bridge(a,Vector3(216*s,24,-50*s),Vector3(460*s,54,-420*s))
		_bridge(a,Vector3(460*s,54,-420*s),Vector3(0,20,-498*s))
		for z in [-70,70]:
			var p = Vector3(232*s,24,z)
			_pipe(a,p+Vector3.UP*60,6,120,RUST)
			for y in [86,102,118]:
				_pipe(a,p+Vector3.UP*y,6.2,5,a.WHITE)
			_plume(a,p+Vector3.UP*120,Color("c8d7df"),24)
		for j in 5:
			_platform(a,Vector3((69+j*16)*s,6+j*3,70*s),12)
	_platform(a,Vector3(-160,10,-475),25)
	_pipe(a,Vector3(0,92,530),12,142,GOLD)
	_rain(a)


static func _platform(a,p,w):
	a.box(p-Vector3.UP*3,Vector3(w,6,w),STEEL)
	_light(a,p-Vector3.UP,Vector3(w+.25,.85,w+.25),GOLD)
	for x in [-1,1]:
		for z in [-1,1]:
			var leg = p+Vector3(x*w*.38,0,z*w*.38)
			_pipe(a,leg-Vector3.UP*(p.y+30)*.5,minf(w*.12,7),p.y+30,RUST)
			_light(a,leg,Vector3(w*.18,.05,.62),a.WHITE)


static func _bridge(a,start,end):
	var d:Vector3 = end-start
	var rot = Vector3(-asin(d.normalized().y),atan2(d.x,d.z),0)
	var cross = d.cross(Vector3.UP).normalized()
	a.box((start+end)*.5-Vector3.UP,Vector3(10,2,d.length()+2),STEEL,true,rot)
	for s in [-1,1]:
		_light(a,(start+end)*.5+cross*s*4,Vector3(.36,.09,d.length()),GOLD,rot)
		for t in [.24,.76]:
			a.box(start+d*t+cross*s*6,Vector3(2,62,3),GOLD)
		for i in 8:
			var t = (i+.5)/8.
			var lift = 28. - absf(absf(t-.5)-.25)*82.
			a.box(start+d*t+cross*s*6+Vector3.UP*lift*.5,Vector3(.6,lift,.6),STEEL)
			var slope = signf(sin(t*TAU*2))*82.
			var cable = d+Vector3.UP*slope
			var tilt = Vector3(-asin(cable.normalized().y),rot.y,0)
			a.box(start+d*t+cross*s*6+Vector3.UP*lift,Vector3(.8,.8,cable.length()/8.+.3),STEEL,true,tilt)


static func _station(a):
	_stars(a)
	_pipe(a,Vector3(0,-5,0),168,10,STEEL)
	for i in 8:
		var angle = TAU*i/8
		var radial = Vector3(sin(angle),0,cos(angle))
		var rotation = Vector3(0,angle,0)
		a.box(radial*406-Vector3.UP*2,Vector3(42,4,516),STEEL,true,rotation)
		for side in [-1,1]:
			_light(a,radial*406+radial.cross(Vector3.UP)*side*14,Vector3(.7,.08,516),MINT,rotation)
		_pipe(a,radial*656-Vector3.UP*5,70,10,a.WHITE)
		if i%2:
			_pipe(a,radial*656+Vector3.UP*132,30,264,a.WHITE)
			for y in [32,124,252]:
				_pipe(a,radial*656+Vector3.UP*y,42,14,STEEL)
			for side in [-1,1]:
				var wing = radial*656+radial.cross(Vector3.UP)*side*116
				_panel(a,wing+Vector3.UP*124,Vector3(160,64,6),Color("263a85"),GLASS).rotation = rotation
	for r in [300,590]:
		for i in 32:
			var angle = TAU*i/32
			var mid = Vector3(sin(angle),0,cos(angle))*r
			var rotation = Vector3(0,angle,0)
			a.box(mid-Vector3.UP*4,Vector3(r*.21,8,48),a.WHITE,true,rotation)
			_light(a,mid,Vector3(r*.19,.08,3),MINT,rotation)
	for s in [-1,1]:
		for j in 4:
			_hoop(a,Vector3(0,55,s*(150+j*24)),46,0,14)
		for j in 3:
			_hoop(a,Vector3(s*(365+j*45),60,0),58,PI*.5,40)
		_pipe(a,Vector3(s*54,43,0),16,86,a.WHITE)
		_pipe(a,Vector3(s*54,80,0),22,12,STEEL)
	_hoop(a,Vector3(0,55,0),46,0,22)
	_hoop(a,Vector3(0,246,335),84,0,22)
	_hoop(a,Vector3(156,170,0),66,0,24)
	_hoop(a,Vector3(0,100,-336),88,0,23)
	_pipe(a,Vector3(0,143,672),18,286,STEEL)


static func _hoop(a,p,r,yaw,depth):
	for i in 16:
		var angle = TAU*i/16
		var center = p+Vector3(cos(angle),sin(angle),0).rotated(Vector3.UP,yaw)*r
		var rotation = Vector3(0,yaw,angle)
		a.box(center,Vector3(7,r*.41,depth),a.WHITE if i%4 else STEEL,true,rotation)
		_light(a,center,Vector3(7.2,r*.25,depth+.4),MINT if i%4 else GOLD,rotation)


static func _stars(a):
	var sky = MultiMeshInstance3D.new()
	var stars = MultiMesh.new()
	stars.transform_format = MultiMesh.TRANSFORM_3D
	stars.mesh = BoxMesh.new()
	stars.instance_count = 4900
	var rng = RandomNumberGenerator.new()
	rng.seed = 8131
	for i in stars.instance_count:
		var p = Vector3(rng.randfn(),rng.randfn(),rng.randfn()).normalized()*1950
		var size = rng.randf_range(.6,3.8)
		stars.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*size),p))
	var mat = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sky.material_override = mat
	sky.multimesh = stars
	a.add_child(sky)


static func _plume(a,p,tint,r):
	var cloud = CPUParticles3D.new()
	cloud.position = p
	cloud.amount = 28
	cloud.lifetime = 6
	cloud.preprocess = 6
	cloud.direction = Vector3.UP
	cloud.spread = 18
	cloud.initial_velocity_min = r*.42
	cloud.initial_velocity_max = r*.75
	cloud.gravity = Vector3(1.2,.38,0)
	cloud.scale_amount_min = r*.65
	cloud.scale_amount_max = r*1.65
	cloud.mesh = QuadMesh.new()
	var mat = StandardMaterial3D.new()
	var tex = GradientTexture2D.new()
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(.5,.5)
	tex.fill_to = Vector2(1,.5)
	tex.gradient = Gradient.new()
	tex.gradient.colors = PackedColorArray([Color(tint,.24),Color(tint,0.)])
	mat.albedo_texture = tex
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.vertex_color_use_as_albedo = true
	cloud.color_ramp = Gradient.new()
	cloud.color_ramp.colors = PackedColorArray([Color.WHITE,Color(1,1,1,0)])
	cloud.mesh.material = mat
	a.add_child(cloud)


static func _rain(a):
	var rain = CPUParticles3D.new()
	rain.amount = 3800
	rain.lifetime = 2.5
	rain.preprocess = 2.5
	rain.position = Vector3(-12,75,0)
	rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	rain.emission_box_extents = Vector3(118,18,180)
	rain.gravity = Vector3(3,-12,0)
	rain.direction = Vector3.DOWN
	rain.spread = 2.
	rain.initial_velocity_min = 26.
	rain.initial_velocity_max = 30.
	var streak = BoxMesh.new()
	streak.size = Vector3(.019,1.25,.019)
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(.62,.84,1.,.36)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	streak.material = mat
	rain.mesh = streak
	a.add_child(rain)
