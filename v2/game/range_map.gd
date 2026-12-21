extends RefCounted

const CHANNEL := Vector3(84,0,28)
const LINE := Vector3(0,.903,42)

static func start(drill: String) -> Vector3:
	match drill:
		"vault": return Vector3(-48,.903,42)
		"wall","kick": return Vector3(-27.5,.903,42)
		"glide","look","brake","dive","fold": return Vector3(44,42.903,42)
		"launch": return Vector3(84,.903,42)
		"hook","reel","swing": return Vector3(24,.903,42)
		"run","crouch","hop","strafe","boost","stack","recover": return Vector3(-72,.903,42)
	return LINE

static func build(a):
	var extent: int = a.District.Site.HORIZON
	a.box(Vector3(0,-2,-40),Vector3(extent*2,4,extent*2),a.SHADE,true,Vector3.ZERO,Rect2(-120,-200,240,320))
	for x in range(-112,113,8):
		a.box(Vector3(x,.006,-40),Vector3(.055,.01,320),a.WHITE,false)
	for z in range(-192,119,8):
		a.box(Vector3(0,.008,z),Vector3(240,.01,.055),a.WHITE,false)
	for side in [-1,1]:
		a.box(Vector3(118*side,5,-40),Vector3(4,10,320),a.DARK)
		for i in 12:
			var h := 14.+float((i*37)%29)
			a.box(Vector3(130*side,h*.5,98-i*26),Vector3(17,h,17),a.WHITE)
			a.box(Vector3(130*side,h,98-i*26),Vector3(17,.7,17),a.BLUE)
	for lane in [[-72,"01   /   SPRINT"],[-48,"02   /   VAULT"],[-29,"03   /   WALL"],[0,"04   /   RANGE"],[24,"05   /   HOOK"],[44,"06   /   FLIGHT"],[84,"07   /   LIFT"]]:
		var x: int = lane[0]
		var tint: Color = a.ORANGE if x == 0 else a.BLUE
		a.box(Vector3(x,6,-99),Vector3(19,12,2),a.DARK)
		a.box(Vector3(x,12,-99),Vector3(19,.45,2),tint)
		a.label(Vector3(x,8,-97.9),lane[1],a.WHITE,.018)
		for side in [-1,1]:
			a.box(Vector3(x+side*7,.018,-26),Vector3(.22,.025,144),tint,false)
			for z in range(-88,44,10):
				a.box(Vector3(x+side*6.5,.025,z),Vector3(1,.02,.24),a.WHITE,false)
		a.box(Vector3(x,.018,42),Vector3(14,.025,.24),a.LIME,false)
	for z in [28,10,-8]:
		a.box(Vector3(-48,.48,z),Vector3(12,.96,1),a.DARK)
		a.box(Vector3(-48,.97,z),Vector3(12,.04,1),a.LIME,false)
	a.box(Vector3(-26,6,9),Vector3(2,12,70),a.WHITE)
	for y in [2,4,6]:
		a.box(Vector3(-27.02,y,9),Vector3(.025,.19,70),a.BLUE,false)
	for side in [-1,1]:
		for d in [10,25,50,75,100]:
			var x: float = side*8.5
			a.box(Vector3(x,1.5,42-d),Vector3(2,3,.6),a.DARK)
			a.box(Vector3(x,3,42-d),Vector3(2,.15,.6),a.ORANGE)
			a.label(Vector3(x,2,42.32-d),"%d m"%d,a.WHITE,.005)
		a.box(Vector3(side*5,1.6,37),Vector3(2.4,3.2,1.2),a.WHITE)
		a.box(Vector3(side*5,3.21,37),Vector3(2.4,.12,1.2),a.ORANGE,false)
		a.box(Vector3(24+side*8,10,9),Vector3(2,20,2),a.DARK)
	a.box(Vector3(24,19,9),Vector3(18,3,3),a.BLUE)
	a.box(Vector3(24,19,10.55),Vector3(5,2,.1),a.LIME,false)
	a.box(Vector3(44,21,50),Vector3(16,42,22),a.WHITE)
	a.box(Vector3(44,42.01,39.3),Vector3(16,.02,.6),a.LIME,false)
	for i in 4:
		a.ring(Vector3(44,38-i*7,15-i*37),8,.42,.6,a.ICE if i else a.LIME)
	a.box(CHANNEL+Vector3.UP*.025,Vector3(10,.05,12),a.ICE,false)
	for side in [-1,1]:
		a.box(CHANNEL+Vector3(6*side,7,0),Vector3(1,14,12),a.BLUE)
		for y in [2,6,10]:
			a.box(CHANNEL+Vector3(6*side,y,6.05),Vector3(1,1,.1),a.ICE,false)
