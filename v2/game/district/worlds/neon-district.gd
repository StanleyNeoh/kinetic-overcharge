extends "res://district/site.gd"

# Lantern Square. Shopfronts face the intersection, loading doors face the alleys.
const INK := "19162e"
const NIGHT := "282643"
const PANEL := "8886bd@concrete_panels"
const TILE := "dbcce6@marble_01"
const TAR := "77749e@asphalt_02"
const STEEL := "8091b3@metal_plate"
const WALL := "79648d@concrete_panels"
const BRASS := "e59b49"
const WOOD := "b96042"
const VERMILION := "ca344a"
const PLUM := "702455"
const MINT := "37a69f"
const GOLD := "ffbb40!"
const LEMON := "fff5b9!"
const ROSE := "ff38be!"
const PEACH := "ff6954!"
const ICE := "45faff!"
const BLUE := "527dff!"
const GRAPE := "b062ff!"
const IVORY := "ffedd4"
const SILVER := "a3bad5"
const RUBBER := "393652"
const LAKE := "28698e"
const ON_EDGE := Vector3(PI/2,0,0)
const CROSS := Vector3(0,0,PI/2)

func _trim(x: float, y: float, z: float, w: float, h: float, d: float, tint: String):
	box(Vector3(x,y,z),Vector3(w,h,d),tint,false)

func _mass(x: float, y: float, z: float, w: float, h: float, d: float, tint: String):
	box(Vector3(x,y,z),Vector3(w,h,d),tint)

func _board(at: Vector3, words: String, width: float, height: float, ink: String, yaw := 0.):
	var n := Vector3.BACK.rotated(Vector3.UP,yaw)
	var angle := Vector3(0,yaw,0)
	box(at,Vector3(width,height,.23),NIGHT,false,angle)
	for s in [-1.,1.]:
		box(at+Vector3.UP*height*.465*s+n*.124,Vector3(width,.055*height,.07),ink,false,angle)
	sign_text(at+n*.16,words,minf(height*.65,width/maxf(1.,words.length()*.83)),ink,yaw)

func _incline(a: Vector3, b: Vector3, width: float, light: String):
	plank(a,b,width,.68,STEEL)
	var side := a.direction_to(b).cross(Vector3.UP).normalized()
	for edge: float in [-1.,1.]:
		var offset := side*edge*(width*.5-.25)+Vector3.UP*.04
		plank(a+offset,b+offset,.42,.07,INK,false)
		plank(a+offset+Vector3.UP*.01,b+offset+Vector3.UP*.01,.16,.04,light,false)
		for j in 12:
			var point := a.lerp(b,(j+.5)/12.)+offset-side*edge*.55
			plank(point,point+a.direction_to(b)*.45,.64,.06,BRASS,false)

func build():
	floor_limit = -42.
	_mass(0,-2,0,220,4,234,TAR)
	for s in [-1,1]:
		_approach(s)
		_vent(s)
	_market_block()
	_picture_house()
	_neon_street()
	flight([Vector3(-50.3,26.903,23),Vector3(-18,21,14),Vector3(17,20,5),
		Vector3(55,20,0),Vector3(89,19,0),Vector3(119,16,-23),Vector3(115,15,-67),
		Vector3(84,17,-100),Vector3(48,23,-114),Vector3(0,28,-106),Vector3(-53,29,-99),
		Vector3(-89,19,-67),Vector3(-88,13,-10),Vector3(-86,12,38),Vector3(-64,15,73),
		Vector3(-21,23,72),Vector3(11,24,60)])
	stop_at("Lantern Square",Vector3.ZERO)
	stop_at("Last train",Vector3(0,12,-100))
	stop_at("Freight stop",Vector3(0,12,100))
	stop_at("Wholesale ice",Vector3(-38,0,-14))
	stop_at("Noodle lane",Vector3(-36,0,20))
	stop_at("Listening bar",Vector3(-55,0,21))
	stop_at("Roof market",Vector3(-40,8,8))
	stop_at("Broadcast lip",Vector3(-53,26,23))
	stop_at("Cinema arcade",Vector3(44,0,19))
	stop_at("Midnight screen",Vector3(49,0,-15))
	stop_at("Cutting room",Vector3(68,0,-20))
	stop_at("Marquee",Vector3(40,8,0))
	stop_at("Delivery tunnel",Vector3(0,0,95))

func _approach(s: int):
	var glow := ICE if s<0 else ROSE
	_mass(0,11.4,s*98,60,1.2,28,PANEL)
	_mass(0,5.4,111*s,60,10.8,2,WALL)
	for j in [-1,1]:
		_mass(j*22,5.4,s*86,2,10.8,4,PANEL)
		_mass(j*11,5.4,s*104,3,10.8,2,PANEL)
		_incline(Vector3(j*14,0,s*44),Vector3(j*14,12,s*84),12,glow)
		_mass(j*14,2,62*s,10,4,5,WALL)
		_mass(j*14,4,78*s,10,8,3,PANEL)
	_mass(0,5.4,s*85,14,10.8,2,WALL)
	_mass(0,2.5,74*s,15,5,20,WALL)
	_incline(Vector3(0,5,64*s),Vector3(0,12,84*s),15,glow)
	_incline(Vector3(0,0,51*s),Vector3(0,5,64*s),15,glow)
	walk_line([Vector3(0,12,96*s),Vector3(13.5*s,12,94*s),Vector3(13.5*s,12,84*s),
		Vector3(13.5*s,0,44*s),Vector3(13.5*s,0,25*s),Vector3(0,0,20*s),Vector3.ZERO])

func _vent(s: int):
	var at := Vector3(25*s,0,41*s)
	channel(at)
	cyl(at,5,.065,NIGHT,false,Vector3.ZERO,32)
	for i in 2: hoop(at+Vector3.UP*.065,4.35+i*.58,.095,ROSE if s<0 else ICE,ON_EDGE)

func _market_block():
	_mass(-45,7.6,0,30,.8,72,PANEL)
	_mass(-55,3.6,-36,10,7.2,.5,WALL)
	_mass(-38,3.6,-36,16,7.2,.5,WALL)
	_mass(-45,3.6,36,30,7.2,.5,WALL)
	for j in [-1,1]:
		for z in [-32,-18,-3,9,31]:
			_mass(-45+j*14.5,3.6,z,1,7.2,1.2,VERMILION)
	_mass(-60,3.6,-22,1,7.2,28,WALL)
	_mass(-60,3.6,9,1,7.2,20,WALL)
	_mass(-60,3.6,31,1,7.2,10,WALL)
	_mass(-49,3.6,0,22,7.2,.6,MINT)
	# Two offset cuts behind the pantry.
	_mass(-55,3.6,13,10,7.2,.5,WOOD)
	_mass(-55,3.6,28,10,7.2,.5,WOOD)
	_mass(-50,3.6,18.8,.5,7.2,12,WOOD)
	_mass(-58.5,3.6,23,.4,7.2,5.5,PLUM)
	_incline(Vector3(-38,0,-64),Vector3(-38,8,-36),10,ROSE)
	_mass(-60,16.7,23,20,17.4,26,WALL)
	_mass(-65,4,30,10,8,12,PANEL)
	_mass(-65,4,14,10,8,8,PANEL)
	_mass(-60,25.7,23,20,.6,26,STEEL)
	_incline(Vector3(-55,8,-34),Vector3(-55,26,10),9,ROSE)

func _picture_house():
	_mass(54,7.6,0,40,.8,64,PANEL)
	_mass(54,3.6,-32,40,7.2,.6,PLUM)
	_mass(54,3.6,32,40,7.2,.6,LAKE)
	for i in [-1,1]:
		for z in [-29,-8,6,28]:
			_mass(54+19.5*i,3.6,z,1,7.2,1,NIGHT)
		_mass(59,20,23*i,30,24,18,WALL if i<0 else PANEL)
	_mass(59,32,0,30,1,64,STEEL)
	_mass(38,3.6,-19,8,7.2,26,PLUM)
	_mass(71,3.6,-11,6,7.2,10,PLUM)
	_mass(49.5,3.6,-6,18,7.2,.6,PLUM)
	_mass(66,3.6,-6,6,7.2,.6,PLUM)
	_mass(69,3.6,-28,10,7.2,8,PLUM)
	_mass(62,3.6,-25,.6,7.2,14,PLUM)
	_mass(62,3.6,-14.8,.6,7.2,1.6,PLUM)
	_mass(68,3.6,-14,12,7.2,.6,PLUM)
	# Cutting room connects to the projection aisle and rear loading lane.
	_mass(64,3.6,-9,1,7.2,6,PLUM)
	_incline(Vector3(42,0,60),Vector3(42,8,32),10,ICE)

func _neon_street():
	for s: int in [-1,1]:
		_crossing(s)
		_forecourt(s)
	_station()
	_freight()
	_courtyard()
	_ice()
	_kitchen()
	_listening_bar()
	_marquee()
	_theatre()
	_arcade()
	_market_roof()
	_chiller()
	_surroundings()

# Chopped bands of reflected light in the wet paving.
func _slick(x: float, y: float, z: float, tint: String, alt: bool):
	var r := RandomNumberGenerator.new()
	r.seed = int((x+253)*148+z*19)
	for j in 3:
		orb(Vector3(x+j-.7,y+.014,z+sin(j*3.7)*.6),Vector3(r.randf_range(1.,3.),.012,2.1+j*.68),LAKE if alt else PLUM)
	for j in 16:
		_trim(x+r.randf_range(-1.05,1.5),y+.024,z+r.randf_range(-1.3,1.6),r.randf_range(.09,1.46),.009,r.randf_range(.026,.1),tint if j%4==0 else (BLUE if alt else GRAPE))

func _lantern(at: Vector3, tint: String, sc := 1.):
	orb(at,Vector3(.62,.78,.62)*sc,tint)
	for j in [-1.,1.]:
		cyl(at+Vector3.UP*.35*j*sc,.18*sc,.1*sc,NIGHT)
		cyl(at+Vector3.UP*.22*j*sc,.265*sc,.022*sc,VERMILION)
	cyl(at+Vector3.DOWN*.51*sc,.046*sc,.24*sc,BRASS)

func _string(a: Vector3, b: Vector3, count: int, light: String):
	var prior := a
	for i in range(1,count+1):
		var ratio := float(i)/count
		var next := a.lerp(b,ratio)+Vector3.DOWN*sin(PI*ratio)*1.3
		beam(prior,next,.055,INK)
		if i<count: _lantern(next+Vector3.DOWN*.47,light if i%3 else LEMON,1.12)
		prior = next

func _crossing(s: int):
	var glow := ICE if s<0 else ROSE
	var wood := MINT if s<0 else VERMILION
	# Lantern gate over the centre incline. Wide outer escape lanes pass either side.
	for j in [-1,1]:
		_mass(j*6.1,13.15,s*73,1.1,9.4,1.1,wood)
		_trim(j*6.1,13.15,s*73,1.24,.22,1.24,BRASS)
		_trim(j*6.1,10.5,s*73,1.24,2,1.24,NIGHT)
		_trim(j*6.1,17.15,s*73,3.9,.37,2.1,BRASS)
		_lantern(Vector3(j*8,15.6,s*73),GOLD,3.5)
		for i in 3:
			var a := Vector3(j*7,19.3-.3*i,s*73)
			plank(a,a+Vector3(j*3.5,1.22-.2*i,0),5+i*.3,.31,INK if i==0 else wood,false)
		_mass(j*17,13.1,s*85.7,2.5,2.2,1.1,wood)
		_trim(j*17,14.18,s*85.7,2.8,.18,1.4,glow)
		for i in 4:
			_trim(j*(16.2+i*.51),13.17,s*85.7,.2,1.52,1.15,BRASS)
		for k in 4:
			_trim(j*14,.035,s*(29+k*2.3),7,.04,1.,IVORY)
		_trim(j*19,.027,s*21,.21,.023,32,BRASS)
		_trim(j*9,.028,s*33,.16,.024,20,BRASS)
		_slick(j*10,0,41*s,glow,s<0)
	_mass(0,17.95,73*s,18,.6,4,NIGHT)
	for i in 5:
		_trim(0,18.32+.22*i,73*s,14.8,1.,5.-i*.96,wood)
	_trim(0,18.65,73*s,16,.12,5.3,glow)
	_board(Vector3(0,16.5,74.14*s),"LAST TRAIN" if s<0 else "NIGHT HAUL",10,2.65,glow,PI if s<0 else 0.)
	_board(Vector3(0,16.5,71.86*s),"PLATFORM 8" if s<0 else "BAY  03",10,2.65,glow,0. if s<0 else PI)
	for j in 5:
		_lantern(Vector3(-4+j*2,15.6,72*s),glow,1.85)
	for k in 8:
		_trim(0,12.02,84.8*s+k*.36*s,13.,.04,.118,glow if k%3==0 else SILVER)
	_slick(-5*s,12,s*89,glow,s<0)
	for x in [-7,0,7]:
		for i in 2:
			beam(Vector3(x-1+i*2,12.05,s*92),Vector3(x,12.05,s*91),.07,LEMON)
	# Exposed pipework on the underside of each elevated road.
	for z in [88,91,102,107]:
		beam(Vector3(-30,9,z*s),Vector3(30,9,z*s),.3,MINT if z<93 else VERMILION)
		for i in range(-28,29,7):
			_trim(i,9.7,z*s,.3,1.9,.86,STEEL)
			_trim(i,8.78,z*s,.35,.14,.56,glow)
	for i in range(-27,28,6):
		for j in [-1,1]: _trim(i,.02,(96+j*3.8)*s,4,.033,.24,BRASS)
		for j in range(3): _trim(i+j*1.2,5,109.92*s,.41,10,.25,NIGHT)
		_trim(i,4.9,109.74*s,6,.19,.18,glow)
		_trim(i,10.68,s*96,3.5,.27,.64,LEMON)
	_board(Vector3(0,5,86.25*s),"THROUGH   /   24 h",11,2,glow,0. if s>0 else PI)
	for x in [-23,23]:
		crate(Vector3(x,0,105*s),1.86,WOOD)
		crate(Vector3(x+1.8,0,105*s),1.45,MINT)
		crate(Vector3(x,1.86,105*s),1.33,BRASS)
	_slick(7,0,93*s,glow,s<0)

func _forecourt(s: int):
	var glow := ICE if s<0 else ROSE
	for j in [-1,1]:
		for z in [86,100,108]:
			_mass(j*26,16,s*z,1,8,1,NIGHT)
			_trim(j*26,16,s*z,1.2,4,.7,glow)
		_mass(j*23,20,s*97,14,.54,26,STEEL)
		for i in range(6):
			_trim(j*23,19.47,s*(85+i*4.72),14,.54,.3,NIGHT)
			_trim(j*23,19.12,s*(85+i*4.72),10,.18,.26,LEMON)
		for i in 4:
			_lantern(Vector3(j*16,18.94,s*(86+4*i)),glow,1.74)
		for z in [89,93]:
			_trim(j*21,12.025,s*z,9,.03,.18,BRASS)
		for i in range(3):
			_trim(j*21,12.024,s*(89.8+i*1.1),9,.018,.08,IVORY)
		_slick(j*21,12,97*s,glow,s<0)
	_incline(Vector3(30,12,96*s),Vector3(65,0,96*s),9,glow)
	_incline(Vector3(-30,12,96*s),Vector3(-65,0,96*s),9,glow)

func _station():
	for i in range(2):
		var x := -14.+28*i
		_mass(x,14.23,-107,27.44,4.46,4.6,IVORY)
		_trim(x,16.5,-107,27.45,.46,4.27,SILVER)
		_trim(x,13.39,-107,27.46,.32,4.8,MINT)
		_trim(x,14.9,-107,27.48,1.76,4.68,NIGHT)
		for j in range(-5,6):
			var dx := x+j*2.36
			if absi(j)==3:
				for k in [-.5,.5]:
					_trim(dx+k,14,-104.6,.95,3.55,.26,SILVER)
					_trim(dx+k,14.9,-104.44,.66,1.19,.05,LAKE)
				_trim(dx,15.92,-104.46,1.96,.11,.24,PEACH)
			else:
				_trim(dx,14.9,-107,2,1.31,4.74,LEMON if (j+i)%3 else ICE)
				_trim(dx,14.4,-104.6,1.46,.26,.09,LAKE)
				_trim(dx+.37,14.9,-104.57,.06,1.3,.12,INK)
		_board(Vector3(x,13.05,-104.4),"08   /   PEARL LINE",6,.75,ICE)
	for j in [-1,1]:
		_mass(j*19,12.51,-101,4.2,.21,.68,WOOD)
		for k in [-1,1]: _trim(j*19+k*1.6,12.24,-101,.18,.48,.59,NIGHT)
		_trim(j*19,12.93,-101.29,4.16,.54,.09,WOOD)
		for k in range(3):
			var dx: float = j*(18.4+1.43*k)
			_mass(dx,13.24,-87,1.34,2.48,1.22,LAKE)
			_trim(dx,13.6,-86.36,1.1,.94,.11,NIGHT)
			_trim(dx,13.6,-86.28,.92,.76,.08,ICE if k==1 else LEMON)
			_trim(dx,12.73,-86.33,.6,.15,.16,INK)
			for r in range(5): _trim(dx-.45+r*.218,13,-86.33,.12,.06,.18,GOLD)
		_board(Vector3(j*19.85,14.9,-86.7),"TICKETS",4.3,.93,ICE)
	cyl(Vector3(0,17.9,-104.7),1.4,.6,NIGHT,false,ON_EDGE,32)
	cyl(Vector3(0,17.9,-104.37),1.2,.04,LEMON,false,ON_EDGE,32)
	for j in 12:
		var a := TAU*j/12
		_trim(sin(a)*1.01,17.9+cos(a)*1.01,-104.31,.095,.095,.04,INK)
	for d in [Vector3(.08,.93,0),Vector3(-.56,.43,0)]:
		beam(Vector3(0,17.9,-104.29),Vector3(0,17.9,-104.29)+d,.055,INK)
	# Sleeping tabby.
	orb(Vector3(-19,12.8,-101),Vector3(.85,.44,.48),BRASS)
	orb(Vector3(-18.69,12.88,-100.82),Vector3(.4,.34,.32),BRASS)
	for s in [-1,1]:
		cyl(Vector3(-18.69+s*.12,13.06,-100.83),.09,.17,BRASS,false,Vector3.ZERO,4,0.)
		_trim(-18.69+s*.076,12.89,-100.666,.073,.016,.018,INK)
	for j in range(3): _trim(-19.3+.14*j,12.86,-101,.068,.22,.46,WOOD)

func _freight():
	for x in [-21,20]:
		_mass(x,14.1,102,5,4.2,9,IVORY)
		_mass(x,13.87,95.8,4.82,3.74,3.5,VERMILION)
		_trim(x,14.83,95.7,4.91,1.52,3.44,NIGHT)
		_trim(x,14.85,93.93,4.21,1.15,.18,LAKE)
		_trim(x,12.54,93.89,4.9,.36,.3,STEEL)
		_trim(x,13.15,93.86,2.6,.77,.4,INK)
		for s in [-1,1]:
			_trim(x+s*1.94,13.35,93.84,.62,.5,.48,LEMON)
			_trim(x+s*2.06,12.65,106.54,.42,.83,.22,PEACH)
			_trim(x+s*1.23,14.8,106.53,.09,2.12,.13,STEEL)
			for z in [96,101,104]:
				cyl(Vector3(x+s*2.51,12.85,z),.86,.48,INK,false,CROSS)
				cyl(Vector3(x+s*2.77,12.85,z),.4,.1,SILVER,false,CROSS)
			_board(Vector3(x+s*2.53,15,102),"ICE  /  03",7,1.3,BLUE,PI*.5*s)
		for k in range(8): _trim(x,14.1,98.5+k,5.01,4.24,.11,SILVER)
		for j in range(3):
			crate(Vector3(x+j*1.55-1.6,12,89),1.51,WOOD)
		crate(Vector3(x,13.51,89),1.31,MINT)
	orb(Vector3(20,14.86,89),Vector3(.6,.4,.48),IVORY)
	for j in [-1,1]:
		orb(Vector3(20+j*.14,15.17,89),Vector3(.19,.62,.19),IVORY,false,Vector3(0,0,-j*.17))
		orb(Vector3(20+j*.14,15.17,88.96),Vector3(.09,.46,.14),ROSE)
		orb(Vector3(20+j*.12,14.9,88.78),Vector3.ONE*.055,INK)


func _stool(at: Vector3, tint := VERMILION):
	cyl(at+Vector3.UP*.38,.065,.72,SILVER)
	cyl(at+Vector3.UP*.04,.3,.065,NIGHT)
	cyl(at+Vector3.UP*.61,.32,.09,BRASS)
	cyl(at+Vector3.UP*.71,.34,.13,tint)
	cyl(at+Vector3.UP*.23,.19,.04,SILVER)

func _bowl(at: Vector3, double_egg := false):
	cyl(at+Vector3.UP*.09,.097,.18,IVORY,false,Vector3.ZERO,16,.213)
	cyl(at+Vector3.UP*.162,.204,.022,LAKE)
	cyl(at+Vector3.UP*.187,.196,.012,WOOD)
	for i in 5:
		orb(at+Vector3(.045*i-.1,.206,.07*sin(i*4.4)),Vector3(.058,.016,.13),BRASS)
	for j in (2 if double_egg else 1):
		var egg := at+Vector3(.079,.216,.082-j*.129)
		orb(egg,Vector3(.11,.023,.13),IVORY)
		orb(egg+Vector3.UP*.016,Vector3(.064,.019,.069),GOLD)
	for i in 2:
		beam(at+Vector3(-.12,.16,-.06+.04*i),at+Vector3(-.36,.5,-.16+.09*i),.012,VERMILION)
	for i in 5:
		orb(at+Vector3(-.11+.055*i,.223,.086*cos(i+.4)),Vector3.ONE*.027,MINT)

func _cart(x: float, y: float, z: float, kind: int, badge := false):
	var ink: String = [PEACH,ICE,GOLD,ROSE][kind]
	var body: String = [VERMILION,MINT,WOOD,PLUM][kind]
	var title: String = ["SKEWERS","TEA","FRUIT","RICE"][kind]
	_mass(x,y+.54,z,4.9,1.08,1.48,body)
	_trim(x,y+1.08,z,5.12,.09,1.55,BRASS)
	_trim(x,y+.79,z,4.92,.11,1.52,ink)
	_trim(x,y+.15,z,4.99,.26,1.54,NIGHT)
	_mass(x,y+3.6,z,5.8,.22,3.5,body)
	for j in [-1,1]:
		for k in [-1,1]:
			_trim(x+j*2.31,y+2.2,z+k*.62,.09,2.52,.09,NIGHT)
		for i in 8:
			var px := x+i*.72-2.52
			var tint := body if i%2 else IVORY
			_trim(px,y+3.32,z+j*1.68,.71,.54,.14,tint)
			_trim(px,y+3.74,z,.71,.09,3.42,tint)
		_board(Vector3(x,y+2.87,z+j*1.1),title,2.8,.65,LEMON,0. if j==1 else PI)
		_lantern(Vector3(x+j*2.15,y+2.68,z+1.2),ink)
	for i in range(-2,3):
		var p := Vector3(x+i*.83,y+1.13,z)
		match kind:
			0:
				box(p+Vector3.UP*.065,Vector3(.8,.13,.72),RUBBER,false)
				for sk in 3:
					var q := p+Vector3(sk*.21-.21,.2,0)
					beam(q-Vector3.BACK*.38,q+Vector3.BACK*.5,.018,IVORY)
					for k in range(3): orb(q+Vector3.BACK*(k*.17-.19),Vector3.ONE*.178,BRASS if k!=1 else VERMILION)
			1:
				for k in range(2):
					var q := p+Vector3(k*.25-.11,0,.06*sin(i))
					cyl(q+Vector3.UP*.16,.078,.32,IVORY if i%2 else MINT,false,Vector3.ZERO,12,.12)
					cyl(q+Vector3.UP*.33,.136,.035,BRASS)
					cyl(q+Vector3.UP*.41,.013,.15,ROSE)
					cyl(q+Vector3.UP*.05,.088,.067,INK)
			2:
				box(p+Vector3.UP*.09,Vector3(.81,.18,.94),WOOD,false)
				for k in 9:
					orb(p+Vector3((k%3-1)*.25,.25,(floori(k/3.)-1)*.25),Vector3.ONE*.256,["ffd063","ed5044","9fcc69"][i+1 if i<=1 else 0])
			3:
				cyl(p+Vector3.UP*.045,.29,.09,INK)
				if i!=0 or not badge:
					for k in range(3):
						cyl(p+Vector3(.14*k-.14,.15,0),.063,.12,IVORY)
						cyl(p+Vector3(.14*k-.14,.21,0),.057,.012,VERMILION)
				else:
					cyl(p+Vector3.UP*.35,.36,.42,IVORY,false,ON_EDGE,3)
					box(p+Vector3.UP*.18,Vector3(.2,.19,.44),INK,false)
					for side in [-1,1]:
						for k in [-1,1]:
							orb(p+Vector3(k*.073,.41,side*.214),Vector3.ONE*.042,INK)
							beam(p+Vector3(k*.056,.35,side*.214),p+Vector3(0,.32,side*.214),.013,INK)
	if kind==1:
		for k in range(-1,2): _stool(Vector3(x+k*1.14,y,z+1.33),MINT)

func _courtyard():
	# Two incomplete festival circles stop outside the protected centre.
	for r in [17.6,18.,22.5]:
		for i in 48:
			var a: float = i*TAU/48
			var b: float = a+TAU/54
			if absf(cos(a))>.39:
				plank(Vector3(r*cos(a),.033,r*sin(a)),Vector3(r*cos(b),.033,r*sin(b)),.18,.04,BRASS if r!=18. else IVORY,false)
	for s: int in [-1,1]:
		var light := ICE if s>0 else ROSE
		for j in range(4):
			_cart(23*s,0,-23+j*15,j if s>0 else 3-j,j==3 and s>0)
			_slick(21*s,0,-19+j*15,light,s>0)
		for j in [-1,1]:
			var x := s*10
			var z: int = j*(11 if s*j>0 else 15)
			_mass(x,.58,z,4.2,1.16,2.3,MINT if s>0 else VERMILION)
			_trim(x,1.14,z,4.3,.14,2.41,BRASS)
			_trim(x,.75,z,4.24,.14,2.34,light)
			for i in range(6):
				_trim(x-1.8+i*.72,.55,z,.12,1,2.39,NIGHT)
				grass(Vector3(x-1.7+i*.68,1.2,z),.62)
			_mass(18*s,4,j*27,.39,8,.39,NIGHT)
			_string(Vector3(18*s,8,j*27),Vector3(18*s,8,j*9),8,PEACH if j*s<0 else GOLD)
			_mass(18*s,4,j*9,.39,8,.39,NIGHT)
			_slick(6.9*s,0,j*8,light,s>0)
			for i in range(4):
				_trim(27*s,.023,27*j+i,.78,.035,.86,INK)
				for k in range(4): _trim(27*s-.3+k*.2,.05,27*j+i,.065,.025,.83,SILVER)
		_string(Vector3(s*18,8,-9),Vector3(s*18,8,9),8,LEMON)
		_string(Vector3(-18,8,s*27),Vector3(18,8,s*27),16,PEACH)
		var pad := Vector3(25*s,0,41*s)
		for i in range(15):
			var a := TAU*i/15.
			var dir := Vector3(sin(a),0,cos(a))
			box(pad+dir*2.55+Vector3.UP*.074,Vector3(.42,.04,2.84),STEEL,false,Vector3(0,a+.29,0))
		for j in [-1,1]:
			_mass(s*25+j*6,2,41*s,.6,4,10,NIGHT)
			for i in range(4): _trim(s*25+j*6,1+i*.8,41*s,.75,.12,10.18,light)
			for k in [-1,1]: _lantern(Vector3(s*25+j*6,4.7,41*s+k*4),light,1.75)

func _fish(at: Vector3, sc: float, tint: String):
	orb(at,Vector3(1.18,.47,.39)*sc,tint)
	cyl(at-Vector3.RIGHT*.6*sc,.3*sc,.34*sc,tint,false,CROSS,5,.045*sc)
	for s in [-1.,1.]:
		orb(at+Vector3(.33,.06,.15*s)*sc,Vector3.ONE*.105*sc,INK)
		orb(at+Vector3(.356,.08,.184*s)*sc,Vector3.ONE*.037*sc,LEMON)
		orb(at+Vector3(-.11,-.02,.15*s)*sc,Vector3(.32,.14,.1)*sc,LAKE,false,Vector3(0,0,.44))
		for j in range(3):
			beam(at+Vector3(-.29+.13*j,.14,.123*s)*sc,at+Vector3(-.39+.14*j,.04,.158*s)*sc,.016*sc,INK)

func _ice():
	_fish(Vector3(-44,5,-9),3.4,ICE)
	for i in [-1,1]:
		beam(Vector3(-44+i,5.6,-9),Vector3(-44+i,7.3,-9),.038,BRASS)
	_board(Vector3(-29.83,5.56,-16),"05   /   FISH AUCTION",23,2.14,ICE,PI/2)
	for j in range(3):
		for k in 2:
			var x := -51.+k*10
			var z := -27.+j*8
			_mass(x,.56,z,6.2,1.12,2.14,LAKE)
			_trim(x,1.06,z,6.43,.23,2.3,SILVER)
			_trim(x,1.17,z,6.15,.1,2.09,IVORY)
			_trim(x,.84,z,6.26,.07,2.22,ICE)
			for i in range(16):
				box(Vector3(x-2.87+i*.378,1.24,z+.74*sin(i*4)),Vector3(.24,.21,.24),ICE if i%7==0 else TILE,false,Vector3(.5*i,i,.3))
			for i in 4:
				_fish(Vector3(x-2.3+i*1.57,1.43,z+.42*cos(i)),.92,GOLD if i==1 and j==2 and k==0 else SILVER)
			# Chain-suspended fluorescent auction lights.
			_trim(x,4.3,z,6.4,.3,.83,NIGHT)
			_trim(x,4.12,z,6.1,.13,.77,LEMON)
			for signum in [-1,1]: cyl(Vector3(x+signum*2.6,5.85,z),.029,2.9,STEEL)
	for j in range(5):
		crate(Vector3(-58,0,-12-j*4),1.85,MINT)
		if j%2==0: crate(Vector3(-58,1.85,-12-j*4),1.28,IVORY)
	for j in range(3):
		var x := -47.+3*j
		desk(Vector3(x,0,-33.8))
		chair(Vector3(x,0,-32.9),0.,MINT)
		_trim(x,.86,-33.8,.64,.1,.49,STEEL)
		_trim(x,1.17,-33.93,.25,.54,.21,NIGHT)
		_trim(x,1.44,-33.87,.65,.31,.16,LAKE)
		_trim(x,1.45,-33.78,.51,.17,.03,GOLD)
		_trim(x,.98,-33.8,.58,.13,.42,IVORY)
	_slick(-42,0,-4,ICE,true)
	_board(Vector3(-55,4.4,-35.45),"COLD  /  05",9,1.68,LEMON)


func _kitchen():
	_board(Vector3(-29.85,5.56,17),"LUCKY   /   NOODLES",23.,2.14,ROSE,PI/2)
	# Deep shop with a row of ranges behind the eating counter.
	_mass(-42,.54,16,1.26,1.08,17.2,VERMILION)
	_trim(-42,1.08,16,1.72,.11,17.6,WOOD)
	_trim(-42,.11,16,1.32,.22,17.2,NIGHT)
	_trim(-42,.82,16,1.33,.073,17.21,BRASS)
	for k in range(9):
		var z := 8.5+k*1.86
		_stool(Vector3(-40.48,0,z))
		_bowl(Vector3(-41.7,1.14,z),k==6)
		cyl(Vector3(-41.87,1.27,z+.51),.1,.25,VERMILION)
		cyl(Vector3(-41.87,1.42,z+.51),.07,.06,NIGHT)
		cyl(Vector3(-41.87,1.26,z+.51),.108,.08,IVORY)
		_trim(-42,3.2,z,.73,.86,1.79,VERMILION if k%2 else PLUM)
		_trim(-42,2.84,z,.76,.06,1.79,BRASS)
		_lantern(Vector3(-41.34,3.1,z),GOLD if k%2 else PEACH)
	_trim(-42,3.67,16,.94,.18,17.4,WOOD)
	for z in [8,16,24]:
		_trim(-42,5.44,z,.066,3.56,.06,INK)
	for i in range(5):
		var z := 8.+3.63*i
		_mass(-46.78,.47,z,1.8,.94,3.5,STEEL)
		_trim(-46.78,.96,z,1.86,.09,3.54,INK)
		_trim(-46.78,4.96,z,1.,4.41,2.62,SILVER)
		_trim(-46.78,2.98,z,2.24,.64,3.56,STEEL)
		_trim(-46.78,2.64,z,2.16,.08,3.46,NIGHT)
		for side in [-1,1]:
			var p := Vector3(-46.76,1.,z+side*.8)
			cyl(p+Vector3.UP*.051,.54,.1,PEACH)
			cyl(p+Vector3.UP*.303,.36,.45,RUBBER,false,Vector3.ZERO,16,.5)
			cyl(p+Vector3.UP*.5,.5,.09,SILVER)
			cyl(p+Vector3.UP*.552,.455,.018,WOOD)
			box(p+Vector3(0,.45,0),Vector3(1.33,.069,.11),SILVER,false)
			cyl(p+Vector3(.97,-.32,0),.09,.08,VERMILION,false,CROSS)
	for i in range(4):
		_board(Vector3(-46+3*i,3,1.),["MISO","LAKSA","UDON","CURRY"][i],2.4,1.3,GOLD)
		_lantern(Vector3(-46+3*i,5.,1.1),PEACH,1.5)
		_trim(-46+3*i,6.21,1.1,.035,2,.039,INK)
	for j in range(2):
		for i in range(3):
			var x := -45.+i*5
			var z := 28.+4*j
			desk(Vector3(x,0,z))
			_bowl(Vector3(x+.28,.812,z+.12))
			_bowl(Vector3(x-.38,.812,z-.12))
			for k in [-1,1]: chair(Vector3(x+.22*k,0,z+.91*k),0. if k==1 else PI,PLUM)
			lamp(Vector3(x,7.1,z),LEMON)
	_board(Vector3(-40,3.1,35.58),"LAST ORDERS  /  01.30",12,1.24,GOLD,PI)
	# The pantry ends just short of the return wall.
	_mass(-49,.93,20.1,1.02,1.86,9.4,WOOD)
	for i in 3:
		_trim(-49,1.89+i*.65,20.1,1.08,.09,9.36,BRASS)
		for j in 13:
			cyl(Vector3(-49,2.19+i*.65,16+j*.667),.24,.53,[LAKE,IVORY,VERMILION][(i+j)%3])
			cyl(Vector3(-49,2.46+i*.65,16+j*.667),.2,.06,NIGHT)

func _listening_bar():
	# Sleeve on the corner outside. A small rotating platter inside.
	_trim(-49.67,1.9,24.95,.86,1.02,.12,NIGHT)
	cyl(Vector3(-49.67,1.9,25.03),.38,.06,GOLD,false,ON_EDGE)
	cyl(Vector3(-49.67,1.9,25.07),.12,.051,INK,false,ON_EDGE)
	_trim(-55,.024,20.5,8.9,.046,14.3,PLUM)
	_trim(-55,4.18,20.5,9.5,.18,14.6,NIGHT)
	for j in [-1,1]:
		_trim(-55+j*4.13,4.,20.5,.16,.1,13.,ROSE)
		_mass(-55+j*3,1.26,14,1.41,2.52,.84,INK)
		for k in range(2):
			cyl(Vector3(-55+j*3,.67+k*1.2,14.45),.56,.09,RUBBER,false,ON_EDGE)
			cyl(Vector3(-55+j*3,.67+k*1.2,14.52),.29,.08,BRASS,false,ON_EDGE)
	_mass(-55,.55,16,6,1.1,1.4,WOOD)
	_trim(-55,1.09,16,6.21,.1,1.51,TILE)
	cyl(Vector3(-55,2.29,13.5),1.28,.18,GOLD,false,ON_EDGE,32)
	for r in [.46,.63,.92,1.1]:
		hoop(Vector3(-55,2.29,13.61),r,.013,WOOD,Vector3.ZERO,false,18)
	cyl(Vector3(-55,2.29,13.65),.38,.08,NIGHT,false,ON_EDGE)
	_trim(-55,1.21,16,1.46,.14,.96,NIGHT)
	rotate_detail(Vector3(-55.14,1.3,16),Vector3(0,3.48,0))
	cyl(Vector3(-55.14,1.3,16),.445,.034,INK)
	cyl(Vector3(-55.14,1.32,16),.173,.026,PEACH)
	_trim(-55.08,1.34,16,.074,.015,.058,IVORY)
	fixed_detail()
	beam(Vector3(-54.41,1.4,15.6),Vector3(-54.89,1.36,16.11),.023,SILVER)
	for j in range(5):
		_stool(Vector3(-57+j,.03,17.3),PLUM)
		cyl(Vector3(-57+j,1.27,16.56),.09,.24,MINT)
	_trim(-52,1.61,27.5,3.,3.22,.72,WOOD)
	for k in range(4):
		for j in range(16):
			_trim(-53.34+j*.179,.41+k*.8,27.1,.147,.64,.27,[MINT,PLUM,BRASS,IVORY][(k+j)%4])
	_board(Vector3(-55,2.49,27.55),"B  SIDE",3,1.,ROSE,PI)

func _marquee():
	# Hard light traces both tunnel mouths. All bracing stays outside the racing line.
	for x in range(44,75,5):
		for j in [-1,1]:
			_trim(x,20,j*13.93,.69,23.44,.44,NIGHT)
			_trim(x,20,j*13.67,.36,20,.21,ICE)
			beam(Vector3(x,26,j*13.52),Vector3(x,31.41,j*8.04),.51,STEEL)
			beam(Vector3(x-.21,26,j*13.25),Vector3(x-.21,31.22,j*7.85),.17,ICE)
			beam(Vector3(x,8.06,j*10),Vector3(x+1.51,8.06,j*8),.16,LEMON)
		_trim(x,31.46,0,.42,.18,20,ICE)
	for j in [-1,1]:
		_trim(54,8.04,j*12.9,40,.09,.24,ICE)
		_slick(40,8,7*j,ICE,true)
		_slick(62,8,4*j,ICE,true)
		_trim(43.68,20,j*23,.73,23.95,17.94,NIGHT)
		_trim(43.22,20,j*23,.21,22.47,16.79,LAKE if j==1 else PLUM)
		for k in [-1,1]:
			_trim(43.03,20,j*23+7.9*k,.22,21,.2,ICE)
			_trim(43.03,20+k*10.4,j*23,.21,.21,16,ICE)
		# A silver film reel over the cinema and a neon joystick over the coin hall.
		if j<0:
			_reel(Vector3(42.67,23,-23),5.24)
		else:
			_trim(42.6,19.5,23,.66,2.02,9,ROSE)
			beam(Vector3(42.58,20,24),Vector3(42.58,25,21),.47,SILVER)
			orb(Vector3(42.57,25,21),Vector3.ONE*3.6,GOLD)
			_trim(42.6,21.1,26,.65,.7,1.4,PEACH)
		_board(Vector3(42.83,13.,j*23),"MIDNIGHT" if j<0 else "1   UP",14.,3.5,LEMON,-PI/2)
		for i in range(6):
			_trim(59,10+i*4,j*32.08,28,2.16,.37,NIGHT)
			for k in range(8):
				_trim(46.5+k*3.45,10+i*4,j*32.36,2.6,1.47,.21,[PLUM,ICE,LAKE,BLUE,LEMON][(i*i+k*3)%5])
		_board(Vector3(59,21.4,j*32.69),"LUNA  •  24H",26,4.5,ROSE,0. if j>0 else PI)
	_board(Vector3(33.62,6.3,0),"L U N A    /    CINEMA",27,2.65,LEMON,-PI/2)
	for i in range(32):
		_trim(33.75,7.76,-31+i*2,.67,.35,1.82,ICE if i%3 else LEMON)
		_trim(33.92,5.24,-31+i*2,.37,.3,.41,GOLD)
	for j in [-1,1]:
		_trim(74.11,20,23*j,.41,22,17,NIGHT)
		for k in range(6):
			_trim(74.34,10.6+k*3.7,23*j,.26,.26,16,ICE if k%2 else BLUE)
		_reel(Vector3(74.47,20,23*j),5.68)
		_trim(54,7.13,j*24,36,.18,.25,LEMON)
		_trim(54,7.13,j*13,36,.18,.25,ROSE)

func _reel(at: Vector3, rad: float):
	cyl(at,rad,.1*rad,SILVER,false,CROSS,32)
	for i in range(6):
		var a := TAU*i/6
		cyl(at+Vector3(0,cos(a),sin(a))*rad*.61,rad*.246,.113*rad,NIGHT,false,CROSS)
	cyl(at,rad*.18,.13*rad,INK,false,CROSS)
	cyl(at,rad*.091,.14*rad,LEMON,false,CROSS)


func _theatre():
	# Box office and a separate confectioner's counter share the through lobby.
	_mass(41,.62,0,2,1.24,8.3,PLUM)
	_trim(41,1.22,0,2.2,.13,8.43,TILE)
	_trim(41,.9,0,2.12,.14,8.58,ROSE)
	for j in range(-1,2):
		var z := j*2.48
		_trim(41,1.41,z,.64,.36,.8,INK)
		_trim(40.67,1.42,z,.05,.24,.63,ICE)
		_trim(40.29,1.32,z,.26,.08,.18,IVORY)
		_trim(40.29,1.366,z,.15,.02,.08,PEACH)
		_stool(Vector3(42.79,0,z),PLUM)
		_trim(41,4.5,z,.16,5.4,.11,BRASS)
	_board(Vector3(40,3.41,0),"TICKETS   /   7",8.,1.23,GOLD,-PI/2)
	_mass(55,.52,3,9,1.04,1.45,VERMILION)
	_trim(55,1.05,3,9.13,.14,1.64,TILE)
	for k in range(7):
		var x := 51.58+k*1.1
		_trim(x,1.34,2.9,.38,.44,.38,IVORY)
		for i in 3:
			_trim(x-.155+i*.15,1.34,2.9,.072,.45,.39,VERMILION)
		for i in 9:
			orb(Vector3(x+.132*(i%3-1),1.55+.063*sin(i),2.9-.13+floori(i/3.)*.13),Vector3.ONE*.164,GOLD if k%2 else IVORY)
	_trim(55,5.48,3,9,.39,.85,WOOD)
	_board(Vector3(55,4.6,2.72),"POPCORN    2.50",9,1.5,ROSE,PI)
	for i in [-1,1]:
		_trim(55+i*3.83,6.41,3,.07,1.8,.07,BRASS)
		_mass(38,3.2,20*i,.4,5,18,PLUM if i<0 else INK)
	# Small cinema. Leave both a centre aisle and a path around the end seats.
	_trim(52,.02,-19,19.67,.038,25,PLUM)
	_trim(52,3.49,-31.51,19,6.91,.51,NIGHT)
	_trim(52,3.57,-31.22,16.87,5.72,.2,BLUE)
	cyl(Vector3(54.72,4.2,-31.1),1.69,.11,LEMON,false,ON_EDGE,32)
	for i in range(29):
		var h := 1.84+.8*cos(i*4.13)
		_trim(44.02+i*.57,.69+h*.5,-30.98,.58,h,.09,INK)
		for j in range(3): _trim(44.02+i*.57,.77+h*.26*j,-30.92,.13,.08,.05,GOLD if (i+j)%2 else ICE)
	sign_text(Vector3(49.,4.75,-30.72),"RAIN  /  03",.91,LEMON)
	for j in [-1,1]:
		_trim(52+9.39*j,3.5,-30.92,1.,6.92,1.,VERMILION)
		for i in range(7):
			_trim(52+9.64*j,3.6,-28+i*3,.14,6,.38,VERMILION)
			_trim(52+9.48*j,1.59,-28+i*3,.18,.67,.48,GOLD)
		for row in 5:
			var z := -23.+row*3
			var x: float = 52+4.8*j
			_mass(x,.48,z,5.2,.96,.89,NIGHT)
			for col in 5:
				var cx: float = x+1.035*(col-2)
				_trim(cx,.57,z-.1,.89,.24,.85,VERMILION)
				_trim(cx,1.,z+.31,.91,1.18,.24,VERMILION)
				_trim(cx,1.45,z+.31,.76,.22,.31,PLUM)
				_trim(cx+.48,.89,z-.1,.12,.14,.87,INK)
				cyl(Vector3(cx+.48,.98,z-.42),.088,.05,BRASS)
	_trim(52,4.8,-6.45,4,1,.6,NIGHT)
	cyl(Vector3(52,4.8,-6.82),.35,.31,LEMON,false,ON_EDGE)
	# A gap between velvet walls leads to the edit bench.
	_trim(68,4.15,-19,11.5,.22,9.4,RUBBER)
	_trim(68,.02,-19,11.5,.04,9.4,WOOD)
	_trim(68,4,-19,8,.19,.38,GOLD)
	_mass(67.42,.5,-22.84,7,1,1.49,INK)
	_trim(67.42,1.,-22.84,7.2,.12,1.51,TILE)
	for j in range(4):
		_reel(Vector3(64+j*.22,1.63,-22.84),.6)
	_trim(66,1.36,-22.98,1.43,.57,.74,NIGHT)
	cyl(Vector3(66.,1.42,-22.59),.27,.22,RUBBER,false,ON_EDGE)
	cyl(Vector3(66.,1.42,-22.45),.15,.083,LEMON,false,ON_EDGE)
	for j in [-1,1]:
		cyl(Vector3(66+.47*j,1.97,-22.98),.42,.18,SILVER,false,ON_EDGE)
		cyl(Vector3(66+.47*j,1.97,-22.98),.12,.24,INK,false,ON_EDGE)
	for i in 18:
		var x := 67.14+i*.193
		var z := -22.76+.23*sin(i*.47)
		_trim(x,1.08,z,.201,.03,.39,NIGHT)
		_trim(x,1.1,z,.16,.018,.26,LAKE if i%2 else MINT)
		for j in [-1,1]: _trim(x,1.1,z+j*.155,.04,.024,.04,IVORY)
	for j in [-1,1]:
		hoop(Vector3(69+j*.077,1.14,-22.25),.068,.018,PEACH,ON_EDGE,false,10)
		beam(Vector3(69+j*.065,1.14,-22.29),Vector3(69-j*.088,1.15,-22.78),.021,SILVER)
	chair(Vector3(67,0,-21.2),0.,PLUM)
	_board(Vector3(67.4,3,-23.83),"REEL  04   /   FINAL CUT",5,.73,LEMON)
	for j in 4: locker(Vector3(66+j*.9,0,-14.8),PI,LAKE)

func _cabinet(x: float, z: float, game: int):
	var light: String = [ROSE,ICE,GOLD][game]
	var tint: String = [PLUM,LAKE,VERMILION][game]
	_mass(x,1.06,z,1.35,2.12,1.07,tint)
	_trim(x,.13,z,1.39,.24,1.13,NIGHT)
	_trim(x,1.58,z+.56,1.24,.96,.08,NIGHT)
	_trim(x,1.59,z+.61,1.01,.79,.03,INK)
	_trim(x,1.03,z+.69,1.36,.16,.52,RUBBER)
	_trim(x,2.17,z+.2,1.4,.31,1.57,light)
	_trim(x,2.17,z+1.,1.21,.18,.04,NIGHT)
	_trim(x,.49,z+.56,.53,.53,.03,NIGHT)
	for j in [-1,1]:
		_trim(x+j*.63,1.37,z+.64,.058,1.48,.19,light)
		_trim(x+j*.13,.54,z+.59,.083,.24,.055,SILVER)
		_trim(x+j*.13,.59,z+.63,.027,.12,.015,GOLD)
		cyl(Vector3(x+j*.35,1.18,z+.79),.021,.17,SILVER)
		orb(Vector3(x+j*.35,1.29,z+.79),Vector3.ONE*.111,PEACH)
		for k in range(2): cyl(Vector3(x+j*(.11+k*.094),1.13,z+.84),.043,.044,light)
	for i in range(5):
		_trim(x-.35+i*.167,2.17,z+1.03,.055+.03*sin(i),.108,.04,light)
		match game:
			0:
				for j in range(3):
					_trim(x-.36+i*.18,1.89-j*.094,z+.66,.153,.08,.029,[ROSE,ICE,GOLD][j])
				_trim(x-.36+i*.18,1.52-.117*sin(i),z+.66,.044,.036,.03,IVORY)
			1:
				_trim(x-.32+i*.145,1.42+i*.098,z+.66,.13,.051,.03,light)
				_trim(x-.32+i*.145,1.48+i*.098,z+.66,.062,.054,.03,PEACH)
			2:
				for j in [-1,1]: _trim(x+j*(.11+i*.053),1.79-i*.11,z+.66,.1,.074,.03,light)
				_trim(x-.01,1.79-i*.11,z+.66,.022,.07,.03,IVORY)
	_trim(x-.116,1.31,z+.66,.23,.05,.05,LEMON)

func _arcade():
	_board(Vector3(51,4.7,31.46),"HALF MOON   /   ARCADE",26,2.3,ROSE,PI)
	for j in range(3):
		for i in range(4):
			_cabinet(43.5+i*1.68+j*8,9.,(i+j)%3)
			_cabinet(43.5+i*1.68+j*8,23.,(i+j+1)%3)
		for k in [-1,1]:
			_trim(46+j*8,3.61,16+k*7,7,.17,.73,NIGHT)
			_trim(46+j*8,3.49,16+k*7,6.9,.08,.55,[ICE,ROSE,GOLD][j])
			_trim(46+j*8,5.4,16+k*7,.12,3.6,.12,INK)
	_trim(55,.021,16,33,.04,7.5,NIGHT)
	for i in range(8):
		for j in range(4):
			_trim(48+i*1.75,.045,13.5+j*1.7,1.59,.02,1.56,[MINT,PLUM,LAKE,GRAPE][(i+j*j)%4])
	# Coin-op fan, poised to move the joystick.
	_mass(51.5,.52,10.53,.48,1.04,.47,LAKE)
	_trim(51.5,1.26,10.53,.63,.52,.54,BLUE)
	_trim(51.5,1.29,10.24,.55,.21,.08,INK)
	cyl(Vector3(51.5,1.63,10.53),.025,.26,SILVER)
	orb(Vector3(51.5,1.78,10.53),Vector3.ONE*.13,PEACH)
	for j in [-1,1]:
		_trim(51.5+j*.14,1.28,10.185,.089,.122,.038,ICE)
		beam(Vector3(51.5+j*.27,.86,10.53),Vector3(51.5+j*.35,1.21,9.8),.078,SILVER)
		orb(Vector3(51.5+j*.35,1.2,9.8),Vector3.ONE*.17,BLUE)
		_trim(51.5+j*.21,.11,10.47,.32,.22,.69,BLUE)


func _market_roof():
	for i in range(5):
		_cart(-45.,8,-29+i*8.75,(i+1)%4)
		_cart(-34.,8,-22+i*12.,i%4)
	for z in [-33,-15,4,28]:
		_mass(-31,11,z,.21,6,.21,NIGHT)
		_mass(-48,11,z,.21,6,.21,NIGHT)
		_string(Vector3(-31,14,z),Vector3(-48,14,z),8,ROSE if z<0 else PEACH)
	_slick(-39,8,21,ROSE,false)
	_slick(-40,8,-8,PEACH,false)
	# High deck is a broadcast van's transmission station above the cookshops.
	for i in range(6):
		_trim(-49.96,9.33+i*2.9,23,.23,1.92,25.9,NIGHT)
		for k in range(6):
			_trim(-49.75,9.33+i*2.9,12.49+k*4.2,.22,1.54,3.63,[PLUM,IVORY,ROSE,GRAPE][(i+k*5)%4])
		_trim(-70.07,9.33+i*2.9,23,.19,1.72,24,NIGHT)
		_trim(-70.19,9.33+i*2.9,23,.12,.19,24,ROSE)
		_trim(-60,9.33+i*2.9,36.1,18,1.72,.2,NIGHT)
		_trim(-60,9.33+i*2.9,36.25,18,.18,.13,GRAPE)
	_board(Vector3(-60,16.,36.53),"FM  87.3",16.,4.36,ROSE)
	_board(Vector3(-49.54,15.,24.),"LUCKY  RADIO",22,5.3,LEMON,PI/2)
	_trim(-49.84,25.69,23,.39,.53,26,ROSE)
	_trim(-50.21,26.026,23,.39,.055,26,ROSE)
	_trim(-69.71,26.026,23,.39,.055,26,GOLD)
	for j in [-1,1]:
		for i in range(5):
			beam(Vector3(-58+i*1.5,26.05,23+j*2),Vector3(-56.5+i*1.5,26.05,23),.1,ROSE)
		for z in [13,33]:
			if j>0 or z==33:
				_mass(-60+j*8,26.63,z,.65,1.26,.65,NIGHT)
				cyl(Vector3(-60+j*8,27.85,z),.31,1.31,GOLD)
				cyl(Vector3(-60+j*8,28.51,z),.32,.08,NIGHT)
	_slick(-56,26,18,ROSE,false)
	# Lattice mast and three aerial bands. A kite with a long knotted tail.
	for i in range(4):
		var a := TAU*i/4
		var u := Vector3(cos(a),0,sin(a))
		var v := Vector3(-sin(a),0,cos(a))
		var base := Vector3(-65,26,27)
		beam(base+u*3,base+u*.45+Vector3.UP*38,.31,VERMILION,true)
		for j in range(9):
			beam(base+u*(3-j*.27)+Vector3.UP*j*4,base+v*(2.73-j*.27)+Vector3.UP*(j+1)*4,.108,IVORY if j%2 else VERMILION)
	for i in range(3):
		cyl(Vector3(-65,48+i*4.5,27),2.95-i*.4,1.18,VERMILION)
		cyl(Vector3(-65,48.4+i*4.5,27),3.-i*.4,.22,LEMON)
	cyl(Vector3(-65,64,27),.25,7.34,SILVER)
	orb(Vector3(-65,67.58,27),Vector3.ONE*1.24,PEACH)
	box(Vector3(-62.6,31.,27.47),Vector3(1.38,1.41,.09),VERMILION,false,Vector3(0,0,.72))
	_trim(-62.6,31.,27.54,.058,1.95,.068,GOLD)
	_trim(-62.6,31.,27.54,1.95,.058,.068,GOLD)
	var prior := Vector3(-62.6,30.,27.45)
	for j in range(6):
		var next := Vector3(-62.7+sin(j)*.42,29.56-j*.59,27.61+j*.38)
		beam(prior,next,.022,IVORY)
		_trim(next.x,next.y,next.z,.41,.13,.12,PEACH)
		prior = next
	# Electrical stack below the aerial.
	for i in 3:
		_mass(-67,27.37,13+i*3.1,3.1,2.74,2.9,STEEL)
		for k in range(7): _trim(-65.39,26.6+k*.24,13+i*3.1,.16,.119,2.1,NIGHT)
		_trim(-65.33,28.36,13+i*3.1,.16,.16,2.13,ROSE)
		beam(Vector3(-67,28.68,13+i*3.1),Vector3(-67,29.2,13+i*3.1),.22,BRASS)
	beam(Vector3(-67,29.2,13),Vector3(-67,29.2,19.2),.22,BRASS)

func _chiller():
	# Condensers overlook the back lane. Fans can turn independently.
	_mass(67,7.5,68,32,15,21,PANEL)
	_mass(67,15.5,68,33,1,22,STEEL)
	_mass(67,7.99,57.26,31,13,.53,NIGHT)
	for j in [-1,1]:
		var at := Vector3(67+7.53*j,8,56.6)
		cyl(at,6.,.97,STEEL,false,ON_EDGE,32)
		cyl(at+Vector3.FORWARD*.53,5.41,.91,INK,false,ON_EDGE,32)
		hoop(at+Vector3.FORWARD*1.04,5.22,.105,ICE)
		rotate_detail(at,Vector3(0,0,.75*j))
		for k in range(9):
			var a := TAU*k/9
			box(at+Vector3(2.95*cos(a),2.95*sin(a),-1.26),Vector3(4,1,.17),SILVER,false,Vector3(.3,0,a+.26))
		fixed_detail()
		cyl(at+Vector3.FORWARD*1.42,1.05,.5,MINT,false,ON_EDGE)
		for k in range(-4,5):
			_trim(at.x+k,8,54.86,.07,2*sqrt(27.-k*k),.14,INK)
		for k in range(4):
			_trim(67+7*j,2.3+3*k,78.59,13,1.92,.36,NIGHT)
			_trim(67+7*j,2.3+3*k,78.87,12,.13,.32,ICE)
	_board(Vector3(67,12.36,79.14),"COLD STORE  /  03",24,3.,ICE)
	_board(Vector3(50.76,8,68),"ICE  /  03",17,3.33,ICE,-PI/2)
	for i in range(3):
		var x := 81.+i*2.2
		beam(Vector3(x,1.19,40),Vector3(x,1.19,79),.91,[MINT,IVORY,MINT][i],true)
		beam(Vector3(x,1.19,40),Vector3(x,6.14,40),.85,MINT,true)
		for k in range(6):
			cyl(Vector3(x,1.19,42+k*6),1.03,.38,BRASS,false,ON_EDGE)
			_trim(x,.24,42+k*6,2,.48,.94,NIGHT)
	beam(Vector3(81,1.19,40),Vector3(68,1.19,40),.93,MINT,true)
	beam(Vector3(68,1.19,40),Vector3(68,1.19,58),.94,MINT,true)
	orb(Vector3(68,2.4,46),Vector3(1.16,.76,.89),GOLD)
	orb(Vector3(67.66,2.89,46),Vector3.ONE*.65,GOLD)
	orb(Vector3(67.34,2.83,46),Vector3(.36,.14,.44),VERMILION)
	for j in [-1,1]: orb(Vector3(67.52,2.97,46+j*.27),Vector3.ONE*.089,INK)
	for i in range(4): crate(Vector3(55+i*3,0,46),1.8,IVORY)
	_slick(64,0,51,ICE,true)
	# Pipe gallery leads directly into the freight underpass.
	for i in range(5):
		_mass(32+i*4,3.55,83,1.,7.1,1.,STEEL)
		_trim(32+i*4,7.1,83,4.1,.55,2,BRASS)
	for k in range(2):
		beam(Vector3(30,8.,82.54+k),Vector3(67,8.,82.54+k),.39,MINT)
		beam(Vector3(67,8.,82.54+k),Vector3(67,8.,78),.41,MINT)
		beam(Vector3(30,8.,82.54+k),Vector3(30,8.,88),.39,MINT)


# The streets finish against staggered shophouses, a ring railway and the harbour skyline.
func _shop(x: float, z: float, width: float, depth: float, levels: int, words: String, s: int):
	var h := 5.+levels*3.7
	var front := z+depth*.5*s
	var light: String = [ICE,ROSE,GOLD,GRAPE,PEACH][levels%5]
	var tint := MINT if levels%2 else PLUM
	_mass(x,h*.5,z,width,h,depth,WALL if levels%2 else PANEL)
	_mass(x,h+.36,z,width+1.4,.72,depth+.84,NIGHT)
	_trim(x,h+.69,z,width+1.6,.09,depth+.94,light)
	_trim(x,2,front, width*.9,4.,.43,RUBBER)
	_trim(x,2,front+s*.23,width*.34,4.,.21,LAKE)
	for i in range(7):
		_trim(x,.3+i*.55,front+s*.32,width*.91,.095,.13,STEEL)
	_trim(x,4.79,front+s*.82,width+.6,.25,1.97,tint)
	_trim(x,4.69,front+s*1.81,width+.75,.14,.18,light)
	_board(Vector3(x,4.,front+s*1.63),words,width*.64,1.53,light,0. if s==1 else PI)
	for k in levels:
		var y := 6.94+k*3.7
		_trim(x,y,front,width*.9,2.46,.44,NIGHT)
		for j in range(4):
			_trim(x+width*(j-1.5)*.22,y,front+s*.26,width*.19,1.95,.11,[LAKE,LEMON,PLUM,BLUE][(k*3+j+levels)%4])
		_trim(x,y-1.31,front+s*.44,width,.35,1.24,tint)
		_trim(x,y-.64,front+s*.98,width,.093,.095,SILVER)
	for j in [-1,1]:
		var edge: float = x+j*(width*.5+.16)
		_trim(edge,h*.5,z,.34,h-.61,depth*.79,NIGHT)
		for k in levels:
			_trim(edge+j*.2,6.94+k*3.7,z,.12,1.43,depth*.71,LAKE if k%3 else light)
		_trim(x+j*width*.465,h*.5,front+s*.48,.16,h,.16,BRASS)
		_lantern(Vector3(x+j*width*.411,3.34,front+s*1.54),LEMON,1.76)
	if levels>=3:
		cyl(Vector3(x,h+2.52,z),2.3,3.64,STEEL,true)
		for k in 4: cyl(Vector3(x,h+.95+k,z),2.36,.19,NIGHT)
		cyl(Vector3(x,h+4.46,z),2.38,.42,tint,false,Vector3.ZERO,16,.5)
	_slick(x,0,front+s*3.,light,levels%2==0)

func _surroundings():
	_shop(-60,-55,22,20,5,"MOON  HOTEL",1)
	_shop(-42,-78,17,13,2,"VINYL  78",1)
	_shop(-62,-79,17,14,3,"REPAIRS",1)
	_shop(53,-56,31,24,6,"KARAOKE",-1)
	_shop(31,-67,12,17,3,"MILK  TEA",1)
	_shop(75,-75,18,14,2,"PHOTO",1)
	_shop(94,19,20,18,4,"LUNAR  INN",-1)
	_shop(-56,52,21,16,3,"MAHJONG",-1)
	_shop(-35,64,15,20,2,"PAWN",1)
	_shop(34,74,18,12,4,"PRINT",1)
	_shop(93,92,27,18,4,"BATHHOUSE",-1)
	_shop(-97,87,20,24,7,"WEST  WING",-1)
	for j in [-1,1]:
		for i in range(6):
			_trim(87*j,.012,-82+i*26,.2,.024,19,BRASS)
			_trim(77*j,.021,-82+i*26,.21,.04,14,IVORY)
			_trim(j*99,.021,-82+i*26,.23,.04,15,IVORY)
		for i in range(9):
			_trim(-99+i*24,.019,j*114,19,.038,.21,BRASS)
		_trim(109*j,-2,0,2.4,2.5,234,PLUM)
		_trim(109*j,-.21,0,2.16,.38,234,GRAPE)
		_trim(0,-2,116*j,219,2.5,2.1,LAKE)
		_trim(0,-.32,116*j,220,.33,2.18,ICE)
	for i in range(4):
		crate(Vector3(-66+i*2,0,-38),1.71,MINT)
		crate(Vector3(58+i*2,0,-38),1.69,WOOD)
		crate(Vector3(-61+i*2,0,40),1.89,VERMILION)
	_street_lights()
	_skyline()

func _street_lights():
	for pair in [Vector2(-74,54),Vector2(-72,-12),Vector2(-74,-68),Vector2(78,5),Vector2(72,-47),Vector2(95,-81),Vector2(74,88),Vector2(47,80),Vector2(-46,77),Vector2(96,47)]:
		var p := Vector3(pair.x,0,pair.y)
		var top := p+Vector3.UP*10
		cyl(p+Vector3.UP*5,.18,10,STEEL,true)
		cyl(p+Vector3.UP,.32,2,INK)
		for s in [-1,1]:
			var q := top+Vector3(s*3,1,0)
			beam(top-Vector3.UP,q,.14,NIGHT)
			beam(top,q,.08,BRASS)
			box(q,Vector3(1.6,.34,.85),NIGHT,false)
			box(q+Vector3.DOWN*.16,Vector3(1.49,.12,.75),LEMON,false)
			cyl(p+Vector3.UP*(4.+s*.55),.19,.73,GOLD)
	# A high orbital tram line behind the street facades.
	for arch in range(16):
		var a := arch*TAU/16
		var b := a+TAU/16
		var u := Vector3(164*cos(a),48.+17*sin(a*2),174*sin(a))
		var v := Vector3(164*cos(b),48.+17*sin(b*2),174*sin(b))
		plank(u,v,10,3.4,NIGHT)
		for side in [-1,1]:
			var move: Vector3 = Vector3(cos(a+.196),0,sin(a+.196))*5.08*side
			beam(u+move-Vector3.UP,v+move-Vector3.UP,.32,ICE if arch%4 else ROSE)
		cyl(Vector3(u.x,u.y*.5-30,u.z),2.1,u.y+60,WALL,true)

func _skyline():
	# Offset setbacks, signal strips, a crown and differently lit floors against the sky.
	var rng := RandomNumberGenerator.new()
	rng.seed = 437
	for i in range(29):
		var a := TAU*i/29+.046
		var w := rng.randf_range(21,40)
		var d := rng.randf_range(22,40)
		var h := rng.randf_range(42,144)
		var dist := rng.randf_range(207,252)
		var x := dist*cos(a)
		var z := dist*sin(a)
		var glow: String = [ROSE,GRAPE,BLUE,ICE,PEACH][i%5]
		var tint: String = [NIGHT,RUBBER,PLUM,LAKE][i%4]
		_mass(x,h*.5-30,z,w,h+60,d,tint)
		var tiers := 7+i%5
		for j in tiers:
			var y := h-(j+.6)*(h+24)/tiers
			_trim(x,y,z,w+.31,2.27,d+.31,NIGHT)
			var neon := glow if j%4==0 else (LEMON if (j+i)%5==1 else LAKE)
			if absf(z)>absf(x):
				_trim(x+sin(j)*w*.16,y,z-signf(z)*(d*.5+.28),w*.56,1.49,.26,neon)
			else:
				_trim(x-signf(x)*(w*.5+.28),y,z+sin(j)*d*.16,.26,1.49,d*.56,neon)
		_trim(x,h-.6,z,w+.54,1.22,d+.51,glow)
		match i%3:
			0:
				_mass(x,h+7,z,w*.6,14,d*.72,NIGHT)
				beam(Vector3(x,h+14,z),Vector3(x,h+40,z),.55,SILVER)
				orb(Vector3(x,h+40,z),Vector3.ONE*2.,PEACH)
			1:
				cyl(Vector3(x,h+6,z),w*.48,12,INK,true)
				for k in range(4): cyl(Vector3(x,h+2+k*3,z),w*.49,.91,glow)
			2:
				_trim(x-signf(x)*w*.46,h*.44,z-signf(z)*d*.46,w*.12,h*1.12,d*.12,glow)
