@tool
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
		box(at+Vector3.UP*height*.465*s+n*.124,Vector3(width*.97,.055*height,.07),ink,false,angle)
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
	flight_bounds(Catalog.NEON_DISTRICT,-2.5)
	landscape(-2.5,"263150@asphalt_02")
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
	_deliveries()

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
		_mass(59,19.75,23*i,30,23.5,18,WALL if i<0 else PANEL)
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
	for side in [-1,1]: _trim(-50.21,26.026,23+side*7.5,.39,.055,11,ROSE)
	_trim(-69.71,26.026,23,.39,.055,26,GOLD)
	for j in [-1,1]:
		for i in range(5):
			beam(Vector3(-59+i*1.5,26.05,23+j*2),Vector3(-57.5+i*1.5,26.05,23),.1,ROSE)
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
				_trim(x-signf(x)*w*.46,h*.44-.3,z-signf(z)*d*.46,w*.12,h*1.12,d*.12,glow)

# Last deliveries. Interchange on the ground, then five separate roof landings.
const PETAL := "ffa1c5"
const LEAF := "74ad5f"
const FIR := "276951"
const WATER_TINT := "287ec897"

func _deliveries():
	_mass(142,-2,0,64,4,182,TAR)
	_mass(0,-2,-145,174,4,56,TAR)
	_mass(0,-2,145,174,4,56,TAR)
	_mass(-118,-2,0,16,4,182,PANEL)
	_mass(-158,-2,0,32,4,182,PANEL)
	_mass(-134,-3,0,16,2,182,LAKE)
	_trim(-134,-.46,0,16.2,.035,181.8,WATER_TINT)
	for j in [-1,1]:
		_incline(Vector3(-134,-2,j*78),Vector3(-134,0,j*90),16,ICE)
	for z in [-65,0,65]:
		_mass(-134,-.23,z,16,.46,8,WOOD)
		for k in 24:
			_trim(-141.66+k*.666,.015,z,.6,.03,8.08,BRASS if k%6==0 else WOOD)
		for j in [-1,1]:
			_trim(-134,.83,z+j*3.95,17,.15,.18,VERMILION)
			for k in 7:
				_trim(-141.5+2.5*k,.55,z+j*3.95,.29,1.19,.29,VERMILION)
				_trim(-141.5+2.5*k,1.17,z+j*3.95,.34,.22,.34,GOLD)
	# Existing tram pier locations lie outside the central paths.
	stop_at("Petal Canal",Vector3(-134,0,0))
	stop_at("Lantern makers",Vector3(-159,0,-48))
	stop_at("Bonsai quay",Vector3(-159,0,46))
	stop_at("Coach exchange",Vector3(145,0,-36))
	stop_at("Capsule lodge",Vector3(162,0,43))
	stop_at("Drum Court",Vector3(-42,1.38,148))
	stop_at("Foot baths",Vector3(48,0,145))
	stop_at("Postal yard",Vector3(0,0,-155))
	walk_line([Vector3(-91,0,0),Vector3(-134,0,0),Vector3(-149,0,0),Vector3(-149,0,-48),Vector3(-159,0,-48)])
	walk_line([Vector3(69,0,-109),Vector3(69,0,-139),Vector3(-77,0,-139)])
	_sky_stairs()
	_canal()
	_bus_depot()
	_parade()
	_post()

func _air_court(x: float, h: float, z: float, word: String, d: Vector3):
	var p := Vector3(x,h,z)
	channel(p)
	cyl(p,6.86,.07,NIGHT,false,Vector3.ZERO,24)
	for r in [4.3,5.73,6.67]: hoop(p+Vector3.UP*.06,r,.095,GOLD,ON_EDGE,false,24)
	for k in 16:
		var a := TAU*k/16
		var n := Vector3(sin(a),0,cos(a))
		box(p+n*5.02+Vector3.UP*.067,Vector3(.92,.062,.62),LEMON if k%4==0 else BRASS,false,Vector3(0,a,0))
	for j in [-1,1]:
		var u: Vector3 = Vector3.UP.cross(d)*j
		for k in 3:
			beam(p+Vector3.UP*.12+u*1.92+d*(k*1.89-2.8),p+Vector3.UP*.12+d*(k*1.89-1.33),.134,GOLD)
		var post: Vector3 = p+u*7.55
		cyl(post+Vector3.UP*3,.2,6,BRASS)
		_lantern(post+Vector3.UP*6.5,LEMON,2.5)
		for k in 3:
			for side in [-1.,1.]:
				beam(post+Vector3.UP*(k+2.)+Vector3.RIGHT*side*.8,post+Vector3.UP*(k+2.77),.17,GOLD)
	for sx in [-1,1]: cyl(p-d*7.4+d.cross(Vector3.UP)*4.73*sx+Vector3.UP*1.62,.083,3.24,BRASS,false,Vector3.ZERO,8)
	for angle in [0.,PI]: _board(p-d*7.4+Vector3.UP*3.7,word,11,1.36,GOLD,angle)

func _eave(x: float,y: float,z: float,w: float,d: float,tint: String):
	_mass(x,y-1.06,z,w,2.12,d,STEEL)
	for j in [-1,1]:
		_trim(x,y-.43,z+j*d*.5,w,.51,.26,tint)
		_trim(x+j*w*.5,y-.43,z,.26,.51,d,tint)
		for k in range(int(w/3.)):
			_trim(x-w*.5+1.3+3*k,y-1.49,z+j*d*.5,1.76,.6,.38,NIGHT)
		for k in range(int(d/3.)):
			_trim(x+j*w*.5,y-1.49,z-d*.5+1.3+k*3,.38,.6,1.76,NIGHT)

func _sky_stairs():
	_eave(-35,36,-142,46,34,PEACH)
	_eave(19,36,-142,34,28,ICE)
	_mass(-5,35.31,-139,14,1.38,10,WOOD)
	_eave(70,74,-126,46,34,ROSE)
	_eave(82,112,-76,48,42,GOLD)
	_eave(25,150,-71,50,21,ICE)
	cyl(Vector3(-34,186.57,-72),19.5,2.86,STEEL,true,Vector3.ZERO,32)
	_air_court(-77,0,-139,"01   ORCHIDS",Vector3.RIGHT)
	_air_court(27,36,-139,"02   AIR MAIL",Vector3.RIGHT)
	_air_court(84,74,-118,"03   TEA",Vector3.BACK)
	_air_court(67,112,-65,"04   AIRSHIP",Vector3.LEFT)
	_air_court(8,150,-71,"05   MOON",Vector3.LEFT)
	stop_at("Orchid house",Vector3(-43,36,-139))
	stop_at("Seed exchange",Vector3(11,36,-139))
	stop_at("Mail hangar",Vector3(60,74,-126))
	stop_at("Bell pavilion",Vector3(84,112,-80))
	stop_at("Dawn airship",Vector3(32,150,-71))
	stop_at("Moon observatory",Vector3(-27,188,-72))
	walk_line([Vector3(-55,36,-139),Vector3(-43,36,-139),Vector3(11,36,-139),Vector3(27,36,-139)])
	_orchids()
	_hangar()
	_tea_house()
	_airship()
	_moon()
	_wayfinding()


func _blossom(p: Vector3, size_m: float, tint: String):
	for i in range(5):
		var a := TAU*i/5
		var n := Vector3(cos(a),.21,sin(a))
		box(p+n*size_m*.49,Vector3(.76,.22,.57)*size_m,tint,false,Vector3(0,-a,.31))
	cyl(p+Vector3.UP*size_m*.22,size_m*.29,size_m*.21,GOLD,false,Vector3.ZERO,6)

func _sakura(p: Vector3, h: float, tiny := false):
	var fork := p+Vector3.UP*h*.5
	beam(p,fork,h*.036,WOOD,not tiny,8)
	for i in 7:
		var a := 2.401*i
		var n := Vector3(cos(a),0,sin(a))
		var elbow := fork+h*(n*.2+Vector3.UP*(.06+i*.035))
		var top := elbow+h*(n*.12+Vector3.UP*.15)
		beam(fork,elbow,.022*h,WOOD,false,7)
		beam(elbow,top,.014*h,WOOD,false,6)
		rock(top,Vector3(.36,.23,.34)*h,[PLUM,PETAL,"e46995"][i%3] if not tiny else LEAF,false,Vector3(0,a,.26))
		for k in 3:
			var off := Vector3(cos(k*2.14),.43,sin(k*2.14))*h*.139
			rock(top+off,Vector3(.19,.18,.16)*h,PETAL if not tiny else FIR,false,Vector3(a,k,0))
		if not tiny:
			_blossom(top+n*.14*h,h*.047,IVORY)
			_blossom(top+Vector3.UP*h*.14,h*.052,ROSE)

func _awning(p: Vector3,w: float,d: float,h: float,tint: String):
	box(p+Vector3.UP*h,Vector3(w,.42,d),tint)
	for s in [-1,1]:
		for j in [-1,1]:
			var q := p+Vector3(s*(w*.5-.52),0,j*(d*.5-.52))
			cyl(q+Vector3.UP*h*.5,.19,h,WOOD,true,Vector3.ZERO,8)
			for y in [.27,.63,h-.55]:
				cyl(q+Vector3.UP*y,.25,.14,BRASS,false,Vector3.ZERO,8)
			for k in 2:
				beam(q+Vector3.UP*(h-1.8-k*.45),q+Vector3.UP*(h-.18)-Vector3.RIGHT*s*(2.2+k*.35),.105,VERMILION)
		for i in range(floori(w/1.45)):
			var q := p+Vector3((i+.7)*1.45-w*.5,h-.45,s*d*.5)
			box(q,Vector3(1.39,.66,.14),IVORY if i%2 else tint,false)
			box(q+Vector3.DOWN*.36,Vector3(1.39,.106,.16),GOLD,false)
	for k in range(floori(d)):
		box(p+Vector3(0,h+.14,-d*.5+k+.51),Vector3(w+.12,.18,.14),NIGHT,false)
	for k in range(floori(w/3.)):
		lamp(p+Vector3(-w*.5+k*3+1.7,h-.32,0),LEMON)

func _canal():
	for i in 10:
		var z := -82.+18*i
		_mass(-113,.39,z,3.7,.78,4.3,WOOD)
		_trim(-113,.8,z,3.89,.11,4.39,BRASS)
		_sakura(Vector3(-113,.86,z),7.4+sin(i)*1.8)
		for k in range(6):
			_blossom(Vector3(-114.4,.91,z-1.51+k*.6),.38,PETAL if k%2 else IVORY)
	for j in [-1,1]:
		for k in range(4):
			var z: float = j*(12+15*k)
			_skiff(z,k%2==1)
		for k in range(5):
			var z: float = j*(6+17*k)
			_mass(-124,2.27,z,.26,4.54,.26,NIGHT)
			_lantern(Vector3(-124,5.38,z),PEACH,2.)
			_mass(-144,2.27,z,.26,4.54,.26,NIGHT)
			_lantern(Vector3(-144,5.38,z),ROSE,2.)
		for k in range(32):
			var x: float = -134+j*6.6
			var z := k*5.4-83.
			cyl(Vector3(x,-.422,z),.47,.061,LEAF,false,Vector3.ZERO,7)
			if k%3==0: _blossom(Vector3(x,-.32,z),.53,PETAL)
			for i in range(3):
				_trim(x-j*(i+1.5),-.421,z+sin(k*i+.6),.61+sin(k)*.26,.025,.081,BLUE if i!=1 else ICE)
	for z in [-66,0,66]:
		_string(Vector3(-144,5.1,z+6),Vector3(-124,5.1,z+6),9,GOLD)
	# The blossom and its paper boat sit just clear of the first bridge.
	for s in [-1,1]:
		box(Vector3(-134,-.22,-6.5+s*.31),Vector3(2.08,.65,.04),IVORY,false,Vector3(-s*.51,0,0))
		box(Vector3(-134+s*.42,.025,-6.5),Vector3(1.17,.05,.76),IVORY,false,Vector3(0,0,-s*.72))
	_blossom(Vector3(-134.61,.19,-6.36),.34,ROSE)
	for j in [-1,1]:
		_awning(Vector3(-160,0,j*48),20,26,5.3,VERMILION if j<0 else FIR)
		_board(Vector3(-149.88,4,j*48),"PETAL  /  LAMPS" if j<0 else "BONSAI QUAY",14,1.77,GOLD,PI/2)
		for k in 4:
			for side in [-1,1]:
				var x := -166.+k*4.1
				var z: float = j*48+side*7
				_mass(x,.57,z,3.84,1.14,1.65,WOOD)
				_trim(x,1.14,z,3.96,.15,1.8,BRASS)
				if j<0:
					for n in range(4):
						var q := Vector3(x-1.38+n*.9,1.61,z)
						_lantern(q,[ROSE,GOLD,ICE,PEACH][(k+n)%4])
						_lantern(q+Vector3.UP*2.28,[PEACH,LEMON][n%2])
						beam(q+Vector3.UP*2.65,q+Vector3.UP*3.54,.03,NIGHT)
				else:
					cyl(Vector3(x,1.46,z),.62,.5,VERMILION,false,Vector3.ZERO,8,.85)
					cyl(Vector3(x,1.74,z),.85,.11,FIR,false,Vector3.ZERO,8)
					if k==2 and side==1:
						for m in 4:
							_trim(x,1.94+m*.43,z,.81-m*.14,.37,.8-m*.14,IVORY)
							cyl(Vector3(x,2.1+m*.43,z),1.-m*.17,.28,VERMILION,false,Vector3(0,PI/4,0),4,.35)
						cyl(Vector3(x,3.61,z),.063,.52,GOLD)
					else: _sakura(Vector3(x,1.79,z),2.18,true)
		for k in range(4): _stool(Vector3(-165+k*3,0,j*48-5.22))
	_lantern(Vector3(-156,3.35,-41),PEACH,2.5)
	for j in [-1,1]:
		orb(Vector3(-156+.32*j,3.54,-41.66),Vector3(.24,.32,.18),INK)
	_trim(-156,3.06,-41.7,.93,.44,.12,INK)
	for i in 5: cyl(Vector3(-156.4+i*.2,3.09,-41.78),.018,.26,IVORY,false,Vector3.ZERO,5,.107)
	for k in range(3):
		_cart(-160,0,-22+k*21,k)
		_slick(-157,0,-18+k*21,GOLD,false)
		if k!=1: _cart(-160,0,-79+k*79.,3)

func _skiff(z: float, left: bool):
	var x := -137.9 if left else -130.
	var tint := VERMILION if left else MINT
	_mass(x,-.35,z,3.6,.79,9.54,tint)
	for j in [-1,1]:
		_trim(x+j*1.75,.25,z,.13,.46,9.55,WOOD)
		_trim(x+j*1.75,.49,z,.16,.11,9.55,BRASS)
		box(Vector3(x,.12,z+j*5),Vector3(3.52,.55,1.34),tint,false,Vector3(-.42*j,0,0))
		_lantern(Vector3(x,.98,z+j*5),LEMON)
		beam(Vector3(x+j*1.4,.73,z-2.1),Vector3(x+j*2.69,-.39,z+1),.069,WOOD)
		for k in range(4): _trim(x+j*1.65,.45,z-3.6+2*k,.15,.79,.15,BRASS)
	for i in 4:
		_trim(x,.5,z-3.59+2.2*i,3.37,.17,.54,WOOD)
		_trim(x,.59,z-3.59+2.2*i,2.93,.06,.42,PLUM)
	if z==57:
		orb(Vector3(x,1.27,z+.8),Vector3(1.17,1.4,1.18),GRAPE)
		for i in range(8):
			var a := TAU*i/8
			beam(Vector3(x,.98,z+.8),Vector3(x+cos(a),.67,z+.8+sin(a)),.138,GRAPE)
		for j in [-1,1]: orb(Vector3(x+j*.2,1.42,z+.25),Vector3.ONE*.135,INK)


func _coach(x: float, z: float, tint: String, route: String):
	_mass(x,1.87,z,4.34,3.54,14.5,tint)
	_trim(x,3.73,z,4.28,.25,14.33,IVORY)
	_trim(x,2.45,z,4.39,1.82,14.56,NIGHT)
	_trim(x,2.35,z-7.37,3.88,1.54,.16,LAKE)
	_trim(x,2.3,z-7.52,.11,1.66,.12,SILVER)
	_mass(x,1.,z-7.71,4.2,.85,1.1,tint)
	_trim(x,.53,z-8.2,4.39,.21,.27,SILVER)
	_board(Vector3(x,3.37,z-7.36),route,3.94,.61,GOLD,PI)
	for j in [-1,1]:
		for k in range(7):
			_trim(x+j*2.21,2.45,z-5.94+k*1.96,.09,1.51,1.75,LEMON if k%3 else ICE)
			_trim(x+j*2.29,2.,z-5.94+k*1.96,.13,.57,1.44,PLUM)
			_trim(x+j*2.2,.87,z-5.94+k*1.96,.08,.16,1.77,BRASS)
		for k in [-5,3,5]:
			cyl(Vector3(x+j*2.21,.78,z+k),.78,.37,INK,false,CROSS)
			cyl(Vector3(x+j*2.43,.78,z+k),.47,.085,SILVER,false,CROSS)
			for m in range(6):
				cyl(Vector3(x+j*2.49,.78+.26*cos(m*PI/3),z+k+.26*sin(m*PI/3)),.049,.053,INK,false,CROSS,6)
		_trim(x+j*1.55,1,z-8.28,.8,.38,.17,LEMON)
		_trim(x+j*1.55,.78,z+7.29,.69,.21,.16,PEACH)
		beam(Vector3(x+j*2,3.1,z-7),Vector3(x+j*2.52,2.67,z-7.48),.061,INK)
		_trim(x+j*2.53,2.51,z-7.52,.33,.58,.17,SILVER)
		beam(Vector3(x+j*.24,1.68,z-7.57),Vector3(x+j*1.49,2.46,z-7.57),.041,INK)
	for k in 4: _trim(x,.7+k*.14,z-8.31,1.79,.07,.07,NIGHT)
	for k in range(2):
		_trim(x,3.96,z+2+k*2,2.7,.32,1.77,STEEL)
		for n in 7: _trim(x,4.141,z+1.36+k*2+n*.2,2,.068,.12,INK)
	if tint==VERMILION:
		orb(Vector3(x,1.45,z-7.77),Vector3(.58,.053,.39),IVORY)
		orb(Vector3(x+.05,1.49,z-7.77),Vector3(.21,.1,.21),GOLD)
		_trim(x-.42,1.47,z-7.76,.049,.03,.36,SILVER)
		for i in range(3): _trim(x-.45+i*.031,1.47,z-7.97,.02,.035,.14,SILVER)

func _cycle(p: Vector3, tint: String, toy := false):
	var r := .21 if toy else .43
	for j in [-1,1]:
		var at := p+Vector3(0,r,r*j*1.74)
		hoop(at,r,.053,INK,Vector3(0,PI/2,0),false,12)
		for k in 5:
			var v := Vector3(0,sin(k*.628),cos(k*.628))*r
			beam(at-v,at+v,.016,SILVER,false,5)
		beam(at,p+Vector3(0,r,0),.036,tint)
		beam(at,p+Vector3(0,r*2.41,j*r),.036,tint)
		beam(p+Vector3(0,r,0),p+Vector3(0,r*2.41,j*r),.044,tint)
	_trim(p.x,p.y+2.41*r,p.z,.07,.078,r*2.16,tint)
	_trim(p.x,p.y+2.57*r,p.z+r,r*.8,.14,r*.99,BRASS)
	_trim(p.x,p.y+2.83*r,p.z-r,r*1.68,.074,.09,SILVER)
	if toy:
		hoop(p+Vector3(.32,r,r*1.74),r,.042,PEACH,Vector3(0,PI/2,0),false,12)
		_trim(p.x+.16,r,p.z+r*1.74,.34,.07,.07,PEACH)

func _bus_depot():
	for i in 6:
		var x := 116.+i*8.2
		for z in [-34,6]:
			_trim(x,.032,z,.183,.047,23,IVORY)
			_trim(x+3,.036,z+11.4,5.88,.05,.21,BRASS)
		if i!=3: _coach(x+3.45,-33,[MINT,PLUM,VERMILION,LAKE,BRASS,WOOD][i],"0%d   CITY"%(i+2))
		_cycle(Vector3(117+i*2.2,0,37),[VERMILION,MINT][i%2])
		_cycle(Vector3(117+i*2.2,0,44),[WOOD,BRASS][i%2])
	_cycle(Vector3(130,0,37),PEACH,true)
	for z in [-66,19,71]:
		_awning(Vector3(140,0,z),37,10,4.78,LAKE)
		for i in 11:
			var x := 124.+3.25*i
			chair(Vector3(x,0,z+1),PI,MINT)
			chair(Vector3(x+.75,0,z+1),PI,LAKE)
			_mass(x+1.56,.43,z+.63,.65,.86,.54,PLUM if i%3 else BRASS)
			for j in [-1,1]:
				_trim(x+1.56+j*.19,.43,z+.63,.056,.881,.56,INK)
				cyl(Vector3(x+1.56+j*.18,.091,z+.63),.084,.65,INK,false,ON_EDGE,8)
			_trim(x+1.56,.943,z+.63,.29,.16,.09,STEEL)
			if i==4 and z==-66:
				for j in [-1,1]:
					box(Vector3(x+1.56+.061*j,.47,z+.33),Vector3(.17,.26,.048),ROSE,false,Vector3(0,0,-j*.64))
		_board(Vector3(140,3.53,z-4.8),"FIRST BUS    04.10",16,1.6,LEMON,PI)
		_slick(128,0,z-5.2,ICE,true)
		_slick(153,0,z+5.4,ROSE,false)
	for i in 3:
		_cart(163,0,-49+i*15,i)
		_cart(139,0,37+i*9,i+1)
	for j in [-1,1]:
		for k in 7:
			_trim(168,.034,j*(5+k*10),.33,.05,6,BRASS)
	_awning(Vector3(160,0,46),20,28,6.1,PLUM)
	_board(Vector3(149.94,4.96,46),"POD  /  12",16,1.72,ROSE,-PI/2)
	for row in range(3):
		for i in range(6):
			var x := 152.+3*i
			var z := 36.+10*row
			if row==1 and i in [2,3]: continue
			_mass(x,1.89,z,2.88,3.78,4.1,PLUM)
			for k in 2:
				var y := k*1.72+.23
				_trim(x,y+.81,z-2.1,2.69,1.61,.16,NIGHT)
				_trim(x,y+.22,z-2.43,2.45,.39,.78,IVORY)
				_trim(x,y+.43,z-2.5,2.47,.11,.69,MINT if i%2 else LAKE)
				_trim(x,y+1.54,z-2.28,2.4,.061,.28,ICE)
				orb(Vector3(x+.67,y+.59,z-2.39),Vector3(.81,.41,.52),PETAL)
				for j in 4: _trim(x-1.11+j*.13,y+1.03,z-2.25,.09,1.02,.18,VERMILION)
				if row==0 and i==3 and k==0:
					for j in range(5):
						var a := TAU*j/5
						beam(Vector3(x,y+.86,z-2.58),Vector3(x+.45*sin(a),y+.86+.45*cos(a),z-2.58),.129,GOLD,false,6)


func _parade_drum(p: Vector3,r: float):
	cyl(p+Vector3.UP*r,r,r*2,VERMILION,true,Vector3.ZERO,12)
	for j in [0.,1.]:
		cyl(p+Vector3.UP*r*(.06+1.86*j),r*1.05,r*.15,INK,false,Vector3.ZERO,12)
	cyl(p+Vector3.UP*r*2,r*.98,.06,IVORY,false,Vector3.ZERO,12)
	for i in 12:
		var a := i*TAU/12
		var u := Vector3(sin(a),0,cos(a))
		var v := Vector3(sin(a+.524),0,cos(a+.524))
		var t := p+r*(u*1.05+Vector3.UP*1.92)
		var b := p+r*(v*1.05+Vector3.UP*.14)
		beam(t,b,.026,BRASS,false,6)
		beam(b,t+Vector3.UP*r*.016+(v-u)*r,.026,WOOD,false,6)
		orb(t,Vector3.ONE*.092,GOLD)

func _mask(p: Vector3, tint: String, tear := false):
	orb(p,Vector3(.79,.9,.36),tint)
	for j in [-1,1]:
		cyl(p+Vector3(.25*j,.39,0),.14,.42,tint,false,Vector3(0,0,-j*.32),5,0.)
		orb(p+Vector3(.157*j,.084,-.159),Vector3(.19,.073,.033),INK,false,Vector3(0,0,.27*j))
		beam(p+Vector3(.044*j,-.1,-.17),p+Vector3(.21*j,-.21,-.15),.048,GOLD)
		for k in range(3):
			beam(p+Vector3(.28*j,-.26-k*.085,-.06),p+Vector3(.34*j,-.32-k*.085,-.06),.024,BRASS)
	if tear:
		orb(p+Vector3(.16,-.037,-.19),Vector3(.096,.18,.087),BLUE)
		orb(p+Vector3(.16,-.231,-.19),Vector3.ONE*.085,ICE)

func _parade():
	_mass(-42,.69,153,34,1.38,23,WOOD)
	_incline(Vector3(-42,0,135),Vector3(-42,1.38,141.5),10,GOLD)
	_awning(Vector3(-42,1.38,153),34,23,9.5,VERMILION)
	_board(Vector3(-42,8.67,141.33),"DRUM  COURT",19,2.68,LEMON,PI)
	for k in 13:
		_lantern(Vector3(-57+k*2.5,8.96,160),GOLD if k%2 else PEACH,2.55)
		_trim(-57+k*2.5,4.23,163,2.47,5.68,.28,PLUM if k%2 else VERMILION)
		_lantern(Vector3(-57+k*2.5,8.96,143),ROSE,1.91)
	for i in 3:
		for k in range(7):
			var x := -54.+k*4
			var z := 151.+i*3.7
			_parade_drum(Vector3(x,1.38,z),.64+.231*i)
			_stool(Vector3(x,1.38,z+1.33),PLUM)
	# Smallest member of the troupe.
	orb(Vector3(-42,3.03,151),Vector3(.74,.71,.52),LEAF)
	orb(Vector3(-42,3.34,151),Vector3(.79,.45,.54),LEAF)
	for j in [-1,1]:
		orb(Vector3(-42+j*.22,3.54,150.95),Vector3.ONE*.24,LEAF)
		orb(Vector3(-42+j*.22,3.56,150.83),Vector3.ONE*.13,INK)
		beam(Vector3(-42+j*.24,3.13,151),Vector3(-42+j*.46,3.04,150.66),.08,LEAF)
		beam(Vector3(-42+j*.42,3.01,150.72),Vector3(-42+j*.76,3.68,150.57),.034,BRASS)
	for i in range(3):
		var x := -75.+30*i
		_awning(Vector3(x,0,125),16,8,4.6,PLUM if i!=2 else LAKE)
		_mass(x,1.5,127,13,3,.7,WOOD)
		for n in range(8):
			for row in 2:
				_mask(Vector3(x-5.25+n*1.5,.79+1.36*row,126.49),[VERMILION,IVORY,MINT][(n+row)%3],i==0 and n==4 and row==1)
		_board(Vector3(x,3.41,121.51),"MASKS  /  08",7,1.03,GOLD,PI)
	for x in [-73,-13]:
		for i in 5:
			_mass(x,.46,144+i*5,12,.92,1.14,WOOD)
			_trim(x,.94,144+i*5,12.11,.085,1.19,BRASS)
			_lantern(Vector3(x-5.8,1.6,144+i*5),GOLD)
			_lantern(Vector3(x+5.8,1.6,144+i*5),PEACH)
	_baths()

func _baths():
	for i in range(3):
		var x := 12.+25*i
		_awning(Vector3(x,0,149),19.7,32,5.67,FIR)
		for k in 3:
			var z := 138.+k*11
			_mass(x,.27,z,11,.54,6.47,TILE)
			_trim(x,.59,z,10.32,.12,5.82,WATER_TINT)
			for j in [-1,1]:
				_trim(x+5.4*j,.61,z,.56,.46,6.62,TILE)
				_trim(x,.61,z+3.08*j,10.37,.46,.49,WOOD)
				for m in 5:
					var px := x-4+m*2
					_stool(Vector3(px,0,z+3.85*j),FIR)
					_trim(px,.91,z+3.05*j,.73,.14,.41,IVORY)
					_trim(px,.989,z+3.05*j,.71,.024,.33,LAKE)
					_trim(px,.68,z+j*2.16,.74,.024,.057,ICE)
			for n in range(4):
				cyl(Vector3(x+6.65,.69,z+n-1.5),.37,1.38,VERMILION,false,Vector3.ZERO,8)
				beam(Vector3(x+6.65,1.31,z+n-1.5),Vector3(x+5.02,1.17,z+n-1.5),.12,BRASS)
				beam(Vector3(x+5.02,1.17,z+n-1.5),Vector3(x+5.02,.64,z+n-1.5),.047,ICE)
		_board(Vector3(x,4.43,133),"FOOT   /   SPA",11,1.58,ICE,PI)
	for j in [-1,1]:
		_trim(12+j*.19,.163,133.3,.29,.095,.6,VERMILION)
		for k in [-1,1]:
			_trim(12+j*.19,.076,133.3+k*.18,.25,.16,.057,WOOD)
			beam(Vector3(12+j*.19+k*.13,.21,133.25),Vector3(12+j*.19,.34,133.37),.027,BRASS)
	for i in range(5):
		_cart(10+i*14.5,0,124,(i+1)%4)
		_slick(10+i*14.5,0,128,ICE,true)


func _parcel(p: Vector3, shade: String, h := .57):
	box(p+Vector3.UP*h*.5,Vector3(.76,h,.59),shade,false)
	for j in [-1,1]:
		box(p+Vector3(.23*j,h*.5,0),Vector3(.043,h+.014,.61),INK,false)
	box(p+Vector3(0,h+.014,0),Vector3(.25,.011,.18),IVORY,false)
	for k in range(5):
		box(p+Vector3(.036*k-.076,h+.027,0),Vector3(.016,.014,.131),NIGHT,false)

func _post():
	for i in range(4):
		var x := -48.+32*i
		_awning(Vector3(x,0,-159),24,17,6,LAKE if i%2 else PLUM)
		_board(Vector3(x,4.56,-150.43),["POSTMASTER","DOMESTIC","AIR  MAIL","OVERSIZE"][i],15,1.73,GOLD)
		for j in range(5):
			var dx := x-8.+4*j
			_mass(dx,1.62,-165,3.87,3.24,1.2,WOOD)
			for shelf in range(4):
				_trim(dx,.2+.77*shelf,-164.17,3.84,.09,.67,BRASS)
				for k in range(4):
					var px := dx-1.4+.89*k
					_trim(px,.57+.77*shelf,-164.29,.81,.63,.57,NIGHT)
					_trim(px,.54+.77*shelf,-163.98,.71,.46,.11,[VERMILION,MINT,WOOD,LAKE,IVORY][(k+shelf*j+i)%5])
					_trim(px,.55+.77*shelf,-163.91,.28,.11,.05,LEMON)
		for j in range(4):
			var dx := x-7.2+j*4.8
			desk(Vector3(dx,0,-158))
			chair(Vector3(dx,0,-156.88))
			if i==0 and j==1:
				_trim(dx,.831,-158,.65,.045,.59,IVORY)
				_trim(dx,.87,-158,.57,.039,.51,BLUE)
				cyl(Vector3(dx,.899,-158),.187,.043,GOLD)
				cyl(Vector3(dx+.07,.932,-157.96),.151,.045,BLUE)
				for m in range(7):
					for side in [-1,1]: cyl(Vector3(dx+.31*side,.87,-158.248+m*.081),.026,.035,INK,false,Vector3.ZERO,6)
			elif i==1 and j==2:
				cyl(Vector3(dx,.99,-158),.11,.39,IVORY,false,Vector3.ZERO,9,.36)
				orb(Vector3(dx,1.34,-158),Vector3(.51,.49,.5),GOLD)
				for n in range(9):
					var a := TAU*n/9
					cyl(Vector3(dx+.32*sin(a),1.21,-158+.32*cos(a)),.12,.16,IVORY,false,Vector3.ZERO,3,0.)
				for side in [-1,1]: orb(Vector3(dx+side*.115,1.38,-157.79),Vector3.ONE*.061,INK)
				orb(Vector3(dx,1.305,-157.74),Vector3(.143,.066,.1),VERMILION)
			else:
				for k in range(2): _parcel(Vector3(dx-.41+.82*k,.812,-158),MINT if k else BRASS)
		for j in 4:
			orb(Vector3(x+9.98,.75,-161.5+j*1.49),Vector3(1.15,1.49,1.12),IVORY)
			cyl(Vector3(x+9.98,1.36,-161.5+j*1.49),.28,.11,VERMILION)
	for i in 7:
		_trim(-59+i*20,.03,-143,13,.049,.33,BRASS)
		_slick(-61+i*20,0,-146,GOLD,false)
		_cart(-60+i*20,0,-123,(i+2)%4)
	# Abutments for the two gardens straddle the sorting lane.
	for x in [-54,-18,6,31]:
		for z in [-147,-130]:
			cyl(Vector3(x,17,z),1.39,34,WALL,true,Vector3.ZERO,10)
			for j in range(6):
				cyl(Vector3(x,3+j*5.4,z),1.51,.91,NIGHT,false,Vector3.ZERO,10)
				cyl(Vector3(x,3.21+j*5.4,z),1.52,.22,GOLD,false,Vector3.ZERO,10)
			for j in [-1,1]:
				beam(Vector3(x,26,z),Vector3(x+6*j,34,z),.47,STEEL)

func _orchid_bed(x: float, z: float, tint: String):
	_mass(x,36.6,z,9.1,1.2,3.68,FIR)
	_trim(x,37.25,z,9.26,.22,3.85,WOOD)
	_trim(x,37.4,z,8.78,.15,3.41,NIGHT)
	for i in range(16):
		var p := Vector3(x+i*.531-4,37.46,z+.83*(1 if i%2 else -1))
		var q := p+Vector3(.18*cos(i),.89+.46*sin(i),.15*sin(i*2))
		beam(p,q,.043,LEAF,false,6)
		for k in [-1,1]:
			box(p+Vector3(.17*k,.3,0),Vector3(.23,.78,.115),LEAF,false,Vector3(0,i,.72*k))
		_blossom(q,.38,tint if i%4 else IVORY)
	for j in [-1,1]:
		_trim(x,36.76,z+j*1.84,8.79,.21,.08,ICE)
		for k in range(5): _trim(x-4.+2*k,36.59,z+j*1.85,.14,1.21,.12,BRASS)

func _orchids():
	for i in range(3):
		_orchid_bed(-48.+13*i,-145,[PETAL,ROSE,PEACH][i])
		_orchid_bed(-48.+13*i,-131,[IVORY,PETAL,ROSE][i])
		_orchid_bed(-48.+13*i,-154,[GOLD,PEACH,IVORY][i])
	# Butterfly at eye level on a stalk.
	var insect := Vector3(-45,39,-144)
	beam(insect-Vector3.UP*1.55,insect,.046,LEAF)
	orb(insect,Vector3(.16,.16,.66),NIGHT)
	for j in [-1,1]:
		orb(insect+Vector3(.35*j,.2,0),Vector3(.88,.085,.54),ICE,false,Vector3(0,0,.5*j))
		orb(insect+Vector3(.28*j,.19,.31),Vector3(.55,.088,.43),MINT,false,Vector3(0,0,.62*j))
		orb(insect+Vector3(.52*j,.36,0),Vector3(.16,.08,.21),BLUE)
		beam(insect+Vector3(0,0,-.26),insect+Vector3(.16*j,.29,-.41),.019,INK)
	# Continuous arched trellis across the glasshouse leaves both ends open.
	for i in range(7):
		var x := -56.+6.91*i
		for j in [-1,1]:
			beam(Vector3(x,36,-142+j*16),Vector3(x,42,-142+j*16),.28,MINT)
			var prior := Vector3(x,42,-142+j*16)
			for k in range(1,8):
				var a := k*PI/14.
				var next := Vector3(x,42+11*sin(a),-142+j*16*cos(a))
				beam(prior,next,.18,SILVER)
				if k%2==1 and i<6:
					beam(next,next+Vector3.RIGHT*6.91,.11,LEMON)
				prior = next
			for k in range(5):
				_trim(x,36.6+k*1.06,-142+j*16,.68,.19,.68,BRASS)
	_board(Vector3(-35,43,-125.8),"ORCHID   /   36",28,3.2,PEACH)
	# Link bridge with hanging baskets.
	for j in [-1,1]:
		_trim(-5,37.13,-139+j*4.9,14,.14,.17,BRASS)
		for k in 6:
			var z: float = -139+j*4.9
			_trim(-11+k*2.4,36.61,z,.22,1.31,.22,WOOD)
			cyl(Vector3(-11+k*2.4,37.45,z),.36,.62,VERMILION,false,Vector3.ZERO,8,.58)
			_blossom(Vector3(-11+k*2.4,37.84,z),.51,IVORY if k%2 else PETAL)
	_awning(Vector3(11,36,-146),15,12,5.3,MINT)
	_board(Vector3(11,39.96,-139.91),"SEED BANK",12,1.47,LEMON)
	_mass(11,36.55,-145,12,1.1,1.95,WOOD)
	_trim(11,37.11,-145,12.11,.12,2.,TILE)
	for k in range(19):
		for j in 2:
			var x := 5.6+k*.59
			var z := -145.54+j*.77
			cyl(Vector3(x,37.48,z),.23,.62,[LAKE,MINT,PLUM][(k+j)%3],false,Vector3.ZERO,8)
			cyl(Vector3(x,37.8,z),.247,.09,BRASS,false,Vector3.ZERO,8)
			_trim(x,37.49,z+.226,.235,.21,.064,IVORY)
			_trim(x,37.48,z+.265,.14,.043,.02,INK)
	# Snail and cloche.
	orb(Vector3(10,37.35,-144.31),Vector3(.87,.19,.3),GOLD)
	orb(Vector3(10.34,37.54,-144.31),Vector3(.22,.48,.22),GOLD)
	orb(Vector3(9.92,37.69,-144.3),Vector3(.61,.57,.46),WOOD)
	for i in range(18):
		var a := i*.57
		var b := a+.57
		beam(Vector3(9.92+.014*i*cos(a),37.69+.014*i*sin(a),-144.06),Vector3(9.92+.014*(i+1)*cos(b),37.69+.014*(i+1)*sin(b),-144.06),.019,GOLD,false,5)
	for j in [-1,1]:
		beam(Vector3(10.37,37.72,-144.31),Vector3(10.44,37.91,-144.31+j*.09),.025,BRASS)
		orb(Vector3(10.44,37.91,-144.31+j*.09),Vector3.ONE*.064,INK)
	orb(Vector3(10,37.69,-144.41),Vector3(1.42,1.24,1.37),"76deff32")
	for i in range(5):
		locker(Vector3(6.+2.4*i,36,-151),0.,MINT)
		_stool(Vector3(6.+2.4*i,36,-147),PLUM)


func _mailer(p: Vector3, shade: String, lucky: bool):
	# Twin ducted fans either side of the courier's enclosed saddle.
	box(p+Vector3.UP*1.52,Vector3(2.22,1.59,4.03),shade)
	orb(p+Vector3(0,1.33,1.85),Vector3(2.21,1.5,1.86),shade)
	orb(p+Vector3(0,2.25,.77),Vector3(1.89,1.96,2.6),LAKE)
	box(p+Vector3(0,2.36,-1.44),Vector3(1.8,.18,1.1),STEEL,false)
	for side in [-1,1]:
		var hub := p+Vector3(3.25*side,1.56,0)
		box(p+Vector3(1.94*side,1.52,0),Vector3(2,.39,1.48),SILVER,false)
		box(p+Vector3(.95*side,.21,0),Vector3(.32,.41,4.12),INK,false)
		orb(p+Vector3(.55*side,1.44,2.64),Vector3(.36,.28,.26),LEMON)
		for j in [-1,1]:
			beam(p+Vector3(.71*side,1.17,j),p+Vector3(.95*side,.23,j*1.49),.094,STEEL)
			hoop(hub+Vector3.UP*.14*j,1.63,.12,shade if j==-1 else GOLD,ON_EDGE,false,16)
		cyl(hub,.41,.67,NIGHT,false,Vector3.ZERO,8)
		for k in range(7):
			var a := TAU*k/7
			box(hub+Vector3(.95*cos(a),0,.95*sin(a)),Vector3(1.21,.084,.31),STEEL,false,Vector3(.24,-a,0))
		for k in range(6):
			box(p+Vector3(1.13*side,1.92-k*.12,1.25),Vector3(.12,.067,.85),INK,false)
		_parcel(p+Vector3(.414*side,2.46,-1.44),BRASS)
	if lucky:
		for j in [-1,1]:
			for k in [-1,1]:
				orb(p+Vector3(.126*j,1.36+k*.132,2.81),Vector3(.249,.25,.13),LEAF)
		beam(p+Vector3(0,1.36,2.84),p+Vector3(.21,.91,2.84),.027,FIR)

func _hangar():
	for x in [63,88]:
		for z in [-132,-122]:
			# Twin sets of pilings straddle the sloping track on the north-east corner.
			cyl(Vector3(x,36,z),1.29,72,STEEL,true,Vector3.ZERO,10)
			for i in 9:
				cyl(Vector3(x,4+i*8,z),1.42,1.27,NIGHT,false,Vector3.ZERO,10)
				cyl(Vector3(x,4.3+i*8,z),1.45,.31,ROSE,false,Vector3.ZERO,10)
			beam(Vector3(x,62,z),Vector3(70,72,z),.72,STEEL)
	for x in [51,66,81]:
		for i in range(5):
			_trim(x+2.6*i,74.04,-133,1.46,.063,.24,GOLD)
	_trim(71,74.06,-125,43,.12,.19,IVORY)
	_awning(Vector3(70,74,-136),42,13,8.17,LAKE)
	_board(Vector3(70,80,-129.32),"03   /   PARCEL  FLIGHT",26,2.33,ROSE)
	for i in range(3):
		_mailer(Vector3(56+i*13,74,-135),[VERMILION,MINT,BRASS][i],i==1)
		hoop(Vector3(56+i*13,74.09,-135),5.43,.082,LEMON,ON_EDGE,false,24)
		for j in [-1,1]:
			locker(Vector3(56+i*13+j*2,74,-141),0.,STEEL)
	for i in 4:
		var x := 51.+6*i
		_mass(x,74.51,-114,5.2,1.02,1.59,LAKE)
		_trim(x,75.06,-114,5.31,.09,1.66,SILVER)
		_trim(x,76.54,-114.87,5.16,2.96,.14,NIGHT)
		for k in 8:
			_trim(x-2.16+.59*k,76.54,-114.78,.37,2.74,.07,RUBBER)
			for m in 3:
				var q := Vector3(x-2.16+.59*k,75.78+.78*m,-114.68)
				beam(q-Vector3.UP*.24,q+Vector3.UP*.19,.034,SILVER,false,6)
				cyl(q+Vector3.UP*.19,.086,.094,BRASS if (k+m)%2 else ICE,false,ON_EDGE,6)
		if i!=2:
			for k in range(3):
				cyl(Vector3(x+1.53*k-1.44,75.36,-113.93),.43,.54,INK,false,Vector3.ZERO,8)
				cyl(Vector3(x+1.53*k-1.44,75.65,-113.93),.26,.096,STEEL,false,Vector3.ZERO,8)
		_stool(Vector3(x,74,-112.55))
	orb(Vector3(63,75.52,-113.94),Vector3(1.11,.52,.73),VERMILION)
	for j in [-1,1]:
		for k in range(3):
			beam(Vector3(63+j*.35,75.47,-114+k*.2),Vector3(63+j*.72,75.17,-114.18+k*.27),.044,BRASS)
		orb(Vector3(63+j*.24,75.76,-113.78),Vector3.ONE*.18,ICE)
		beam(Vector3(63+j*.43,75.61,-113.86),Vector3(63+j*.78,75.72,-113.66),.061,VERMILION)
		orb(Vector3(63+j*.82,75.77,-113.66),Vector3(.32,.24,.29),PEACH)
	beam(Vector3(63.77,75.68,-113.64),Vector3(64.28,76.37,-113.64),.048,SILVER)
	hoop(Vector3(64.28,76.37,-113.64),.12,.038,IVORY,Vector3.ZERO,false,8)

func _tea_service(p: Vector3, storm: bool):
	cyl(p+Vector3.UP*.47,.41,.94,WOOD,true,Vector3.ZERO,8)
	cyl(p+Vector3.UP*.94,1.72,.18,WOOD,true)
	cyl(p+Vector3.UP*1.04,1.49,.032,BRASS)
	orb(p+Vector3.UP*1.38,Vector3(.78,.62,.78),MINT)
	cyl(p+Vector3.UP*1.69,.22,.07,IVORY)
	orb(p+Vector3.UP*1.79,Vector3.ONE*.14,BRASS)
	hoop(p+Vector3(.39,1.49,0),.24,.036,MINT,Vector3.ZERO,false,9)
	beam(p+Vector3(-.27,1.39,0),p+Vector3(-.61,1.61,0),.092,MINT)
	for i in 4:
		var n := Vector3(sin(i*PI*.5),0,cos(i*PI*.5))
		_stool(p+n*2.19,PLUM)
		var cup := p+n*1.17
		cyl(cup+Vector3.UP*1.1,.29,.04,IVORY)
		cyl(cup+Vector3.UP*1.23,.134,.23,MINT,false,Vector3.ZERO,10,.193)
		cyl(cup+Vector3.UP*1.351,.17,.023,WOOD)
		cyl(cup+Vector3.UP*1.28,.187,.034,GOLD)
		for k in 2: orb(cup+Vector3(.27+k*.11,1.14,.12),Vector3(.142,.09,.143),PETAL)
	if storm:
		for i in range(4):
			orb(p+Vector3(-.23+.15*i,2.14+.09*sin(i*3.7),1.17),Vector3(.41,.29,.44),LAKE)
		for k in range(3):
			beam(p+Vector3(.09*cos(PI*k),2.1-k*.196,1.18),p+Vector3(-.09*cos(PI*k),1.904-k*.196,1.18),.031,GOLD)

func _tea_house():
	# A splayed pagoda rooted in the photo shop roofline.
	for x in [79,94]:
		for z in [-77,-66]:
			cyl(Vector3(x,55,z),1.72,110,VERMILION,true,Vector3.ZERO,12)
			for k in range(12):
				cyl(Vector3(x,7+k*9,z),1.96,1.65,INK,false,Vector3.ZERO,12)
				cyl(Vector3(x,7.62+k*9,z),2.02,.32,GOLD,false,Vector3.ZERO,12)
			for k in range(6):
				beam(Vector3(x,11.+k*16,z),Vector3(173-x,26.+k*16,z),.44,WOOD)
	for i in 3:
		var y := 121.+5.26*i
		var r := 20.-4*i
		cyl(Vector3(89,y,-80),r,4.26,NIGHT,true,Vector3(0,PI/8,0),8,r-7.)
		for k in range(8):
			var a := PI*.125+k*TAU/8
			var axis := Vector3(sin(a),0,cos(a))
			var q := Vector3(89,y-2.13,-80)
			beam(q+axis*r,q+axis*(r-7.)+Vector3.UP*4.26,.23,BRASS)
			beam(q+axis*r,q+axis*(r+1.41)+Vector3.UP*.83,.19,GOLD)
			_lantern(q+axis*r-Vector3.UP*1.07,PEACH,2.42)
			cyl(q+axis*r-Vector3.UP*2.12,.29,.32,BRASS,false,Vector3.ZERO,8,.15)
			for j in range(4):
				var b := a+j*PI/16
				var n := Vector3(sin(b),0,cos(b))
				beam(q+n*r,q+n*(r-7.)+Vector3.UP*4.26,.055,STEEL)
		if i<2:
			cyl(Vector3(89,y+2.62,-80),r-7.33,1.31,VERMILION,true,Vector3(0,PI/8,0),8)
	cyl(Vector3(89,137,-80),.5,8,BRASS)
	for i in range(6): cyl(Vector3(89,134+i,-80),2.5-i*.39,.36,GOLD)
	for x in [78,99]:
		for z in [-89,-71]:
			cyl(Vector3(x,115.8,z),.58,7.6,VERMILION,true)
			for k in range(3): cyl(Vector3(x,112.3+k*.43,z),.74,.27,BRASS)
	for j in range(3):
		for k in range(3): _tea_service(Vector3(80+j*8,112,-87+k*7),k==1 and j==1)
	_board(Vector3(89,117,-67),"NINE  BELLS",17,2,LEMON)
	for j in range(4):
		_stool(Vector3(101,112,-90+j*6),VERMILION)
		tree(Vector3(103.1,112,-90+j*6),7., "bamboo")


func _airship():
	# The low slung salon hangs under two striped gas cells. Leave the western bow open.
	for j in [-1,1]:
		var z: float = -71.+4.83*j
		orb(Vector3(35.5,166,z),Vector3(41,16,12),IVORY,true)
		for k in range(-4,5):
			var x := 35.5+4.12*k
			var factor := sqrt(1.-pow((x-35.5)/20.5,2.))
			orb(Vector3(x,166,z),Vector3(1.54,16.31*factor,12.33*factor),VERMILION if k%2 else PLUM)
			beam(Vector3(x,166,z+j*6*factor),Vector3(x,150,-71+j*10.44),.071,BRASS)
			orb(Vector3(x,166,z+j*6*factor),Vector3.ONE*.74,GOLD)
		_board(Vector3(35.5,166,-71+11.09*j),"DAWN    /    06.00",22,3.1,PEACH,0. if j>0 else PI)
		_trim(33,151.1,-71+10.31*j,33,.17,.22,BRASS)
		for i in 13:
			_trim(17+i*2.63,150.64,-71+10.31*j,.14,1.33,.14,WOOD)
			_trim(17+i*2.63,151.35,-71+10.31*j,.36,.39,.34,LEMON)
		# Tail and paired electric impellers.
		box(Vector3(53,170.66,z),Vector3(6.33,10.4,.64),VERMILION,false,Vector3(0,0,-.48))
		_trim(52,165,z+4*j,7.5,.66,9,PLUM)
		var hub := Vector3(49.,157.5,z+5.6*j)
		cyl(hub,1.46,4.62,LAKE,false,CROSS)
		hoop(hub+Vector3.RIGHT*2.41,3.94,.32,BRASS,Vector3(0,PI/2,0))
		hoop(hub+Vector3.RIGHT*2.42,3.57,.083,ICE,Vector3(0,PI/2,0))
		for k in range(7):
			var a := TAU*k/7
			beam(hub+Vector3.RIGHT*2.2,hub+Vector3(2.41,3.41*cos(a),3.41*sin(a)),.21,INK)
		for k in 8:
			var x := 20.+k*3.58
			_trim(x,154.69,-71+j*6,.14,9.38,.14,BRASS)
			_lantern(Vector3(x,154,-71+j*6),LEMON)
	_trim(33,155.31,-71,32.5,.38,12.62,WOOD)
	_trim(33,155.68,-71,32.7,.4,12.84,PLUM)
	for k in 8:
		var x := 20.+k*3.55
		lamp(Vector3(x,155.03,-71))
		desk(Vector3(x,150,-74.63))
		for j in [-1,1]:
			chair(Vector3(x+j*.47,150,-73.7),0.,PLUM)
			chair(Vector3(x+j*.47,150,-75.47),PI,PLUM)
			cyl(Vector3(x+j*.47,150.86,-74.63),.23,.1,IVORY)
			orb(Vector3(x+j*.47,150.94,-74.63),Vector3(.34,.11,.25),BRASS)
		cyl(Vector3(x,151.04,-74.63),.11,.47,MINT)
		_blossom(Vector3(x,151.39,-74.63),.25,PETAL)
	# A warm sideboard under the engine service lamps.
	_mass(30,150.55,-67,16,1.1,1.67,WOOD)
	_trim(30,151.1,-67,16.26,.16,1.82,TILE)
	_board(Vector3(30,153.85,-66.4),"BREAKFAST   /   150",13,1.45,LEMON)
	for i in range(9):
		var x := 23.+1.72*i
		_trim(x,151.22,-67,1.56,.07,1.04,SILVER)
		for k in range(6):
			if i==4: continue
			var q := Vector3(x-.49+(k%3)*.49,151.36,-67.24+floori(k/3.)*.48)
			orb(q,Vector3(.44,.24,.37),BRASS)
			for a in range(3):
				box(q+Vector3(-.07+.07*a,.12,0),Vector3(.03,.02,.22),IVORY,false,Vector3(0,.4,0))
		_stool(Vector3(x,150,-68.43),MINT)
	cyl(Vector3(29.72,151.36,-67),.37,.22,GOLD,false,Vector3.ZERO,3)
	for i in 3:
		cyl(Vector3(29.72+.11*cos(i*2),151.47,-67+.11*sin(i*2)),.044,.027,BRASS)
	orb(Vector3(30.08,151.43,-67),Vector3(.49,.32,.28),SILVER)
	for s in [-1,1]:
		orb(Vector3(30.,151.6,-67+s*.12),Vector3(.14,.16,.081),PETAL)
		orb(Vector3(29.92,151.48,-67+s*.088),Vector3.ONE*.041,INK)
	beam(Vector3(30.28,151.39,-67),Vector3(30.51,151.31,-67.22),.021,PETAL)
	for j in range(3):
		console_panel(Vector3(44+1.96*j,150,-67),PI,LAKE)
		chair(Vector3(44+1.96*j,150,-68),PI,PLUM)

func _telescope(p: Vector3, angle: float):
	var n := Vector3(cos(angle),0,sin(angle))
	var hinge := p+Vector3.UP*1.46
	for i in range(3):
		var a := angle+TAU*i/3
		var foot := p+Vector3(.61*cos(a),0,.61*sin(a))
		beam(foot,hinge,.05,BRASS)
		cyl(foot,.101,.08,INK,false,Vector3.ZERO,8)
	var axis := (n+Vector3.UP*.55).normalized()
	beam(hinge-axis*.49,hinge+axis*1.33,.21,IVORY)
	beam(hinge+axis*1.33,hinge+axis*1.61,.31,INK)
	beam(hinge+axis*1.61,hinge+axis*1.64,.261,ICE)
	beam(hinge-axis*.49,hinge-axis*.83,.096,RUBBER)
	for k in range(4):
		beam(hinge+axis*(.12+k*.23),hinge+axis*(.19+k*.23),.23,BRASS)

func _moon():
	# The hotel steps back over the record shop. Sixteen bands of occupied rooms
	# turn into an open colonnade and a revolving star chart at the top.
	_mass(-37,97.5,-74,17,171,15,WALL)
	for i in range(16):
		var y := 18.+i*10.4
		var light := ROSE if i%2 else GRAPE
		for s in [-1,1]:
			_trim(-37,y,-74+7.64*s,16.9,7.6,.47,NIGHT)
			_trim(-37+s*8.59,y,-74,.47,7.6,15.1,NIGHT)
			if s==1: _trim(-37,y-4.57,-74,17.8,.38,15.74,light)
			for j in range(5):
				for k in range(2):
					var tint: String = [LAKE,LEMON,PLUM,BLUE,LAKE,IVORY][(i*3+j*k+j*s+7)%6]
					_trim(-43.4+3.21*j,y-1.74+k*3.49,-74+7.91*s,2.68,2.71,.31,tint)
					_trim(-37+8.91*s,y-1.74+k*3.49,-79.77+j*2.84,.28,2.72,2.28,tint)
		for j in range(3):
			_trim(-43+j*6,y-2.91,-65.61,5.45,.21,2.39,STEEL)
			_trim(-43+j*6,y-1.94,-64.42,5.45,.19,.18,BRASS)
			for side in [-1,1]:
				_trim(-43+j*6+side*2.63,y-2.33,-64.42,.12,1.02,.12,INK)
	for j in [-1,1]:
		_board(Vector3(-37,121,-74+j*9.94),"M O O N",16,6.57,LEMON,0. if j==1 else PI)
		_board(Vector3(-37,112,-74+j*9.94),"HOTEL",16,5.86,ROSE,0. if j==1 else PI)
		_trim(-37+j*9.09,96,-80,.44,159,.61,ICE)
	cyl(Vector3(-34,181.5,-72),10,9.57,NIGHT,true,Vector3.ZERO,24,17.7)
	for i in range(24):
		var a := TAU*i/24
		var n := Vector3(cos(a),0,sin(a))
		beam(Vector3(-34,177,-72)+n*10.,Vector3(-34,185.8,-72)+n*18.,.27,BRASS)
	hoop(Vector3(-34,186.96,-72),19.62,.25,ROSE,ON_EDGE,false,48)
	hoop(Vector3(-34,188.03,-72),18.77,.051,GOLD,ON_EDGE,false,48)
	for i in range(14):
		var a := TAU*i/14
		if i==0: continue
		var n := Vector3(cos(a),0,sin(a))
		var p := Vector3(-34,188,-72)+n*16.7
		_telescope(p,a)
		_stool(p-n*1.22,MINT)
		var q := p+n*1.8
		cyl(q+Vector3.UP*.76,.24,1.52,WOOD,false,Vector3.ZERO,8)
		_lantern(q+Vector3.UP*1.98,GOLD)
	# Walk below the ribs to the chart table via the open eastern bay.
	for i in range(9):
		var a := TAU*i/9
		var n := Vector3(cos(a),0,sin(a))
		var hub := Vector3(-34,188,-72)
		var prior := hub+12.*n
		if i==0: continue
		for k in range(1,11):
			var b := k*PI/20.
			var next := hub+n*12.*cos(b)+Vector3.UP*12.*sin(b)
			beam(prior,next,.17,BRASS)
			orb(next,Vector3.ONE*.35,LEMON)
			prior = next
	hoop(Vector3(-34,196.4,-72),8.62,.19,ICE,ON_EDGE)
	hoop(Vector3(-34,199.58,-72),3.04,.28,BRASS,ON_EDGE)
	for i in range(4):
		var x := -39.+i*3.33
		desk(Vector3(x,188,-78),0.,WOOD)
		chair(Vector3(x,188,-77),0.,LAKE)
		_trim(x,188.82,-78,1.37,.018,.61,INK)
		for k in range(18):
			_trim(x+.6*cos(k*5.5),188.84,-78+.26*sin(i+k),.037,.017,.04,LEMON)
		lamp(Vector3(x,191.46,-78))
		cyl(Vector3(x+.78,190.17,-78),.027,2.7,BRASS)
	cyl(Vector3(-34,188.52,-72),2.68,1.04,WOOD,true)
	cyl(Vector3(-34,189.07,-72),2.74,.09,NIGHT)
	for i in range(5):
		hoop(Vector3(-34,189.13,-72),.51+i*.5,.017,ICE,ON_EDGE,false,24)
		var a := i*2.4
		orb(Vector3(-34+(.51+i*.5)*cos(a),189.22,-72+(.51+i*.5)*sin(a)),Vector3.ONE*.26,ROSE)
	var planet := Vector3(-34,190.93,-72)
	beam(planet-Vector3.UP*1.86,planet,.11,BRASS)
	orb(planet,Vector3.ONE*1.89,BRASS)
	rotate_detail(planet,Vector3(0,.49,0))
	for i in range(3): hoop(planet,1.36+i*.21,.052,GOLD if i%2 else IVORY,Vector3(1.13,0,.42),false,24)
	orb(planet+Vector3(1.48,.52,.69),Vector3.ONE*.29,ICE)
	fixed_detail()


func _transfer_mark(p: Vector3, direction: Vector3, label: String):
	# A painted arrival threshold at each landing. Keep either side open for a late correction.
	var side := direction.cross(Vector3.UP)
	for i in range(7):
		var q := p+side*(i-3)*1.74+Vector3.UP*.036
		plank(q,q+direction*1.12,1.17,.045,LEMON if i%2 else BRASS,false)
	for j in [-1.,1.]:
		var tip: Vector3 = p+side*7.47*j
		cyl(tip+Vector3.UP*.65,.28,1.3,NIGHT,true,Vector3.ZERO,8)
		cyl(tip+Vector3.UP*1.87,.21,1.17,GOLD,false,Vector3.ZERO,8)
		for k in range(5):
			cyl(tip+Vector3.UP*(1.33+.27*k),.23,.067,BRASS,false,Vector3.ZERO,8)
		beam(tip-Vector3.UP*.39,tip-Vector3.UP*3.35,.19,NIGHT)
		for k in range(6):
			var q := p+Vector3.DOWN*(4.+k*.25)
			beam(q+side*j*(5.-k*.66),q+side*j*(4.7-k*.66)+Vector3.UP*.17,.11,GOLD)
	_board(p-direction*.24-Vector3.UP*2.09,label,14.,2.58,LEMON,atan2(-direction.x,-direction.z))

func _wayfinding():
	_transfer_mark(Vector3(-57.8,36,-139),Vector3.RIGHT,"01   ORCHIDS")
	_transfer_mark(Vector3(47.2,74,-134),Vector3.RIGHT,"02   AIR MAIL")
	_transfer_mark(Vector3(84,112,-96.8),Vector3.BACK,"03   TEA")
	_transfer_mark(Vector3(49.8,150,-71),Vector3.LEFT,"04   DAWN")
	_transfer_mark(Vector3(-16.4,188,-72),Vector3.LEFT,"05   MOON")
	# Destination boards at street level and on both team platforms.
	for j in [-1,1]:
		for k in [-1,1]:
			var x: int = j*104
			var z: int = k*48
			cyl(Vector3(x,3,z),.17,6,NIGHT,true,Vector3.ZERO,8)
			_lantern(Vector3(x,6.46,z),ICE if j>0 else ROSE,1.27)
			for yaw in [0.,PI]:
				_board(Vector3(x,4.6,z),"CANAL" if j<0 else "FIRST BUS",8.,1.49,ICE if j>0 else ROSE,yaw)
				_board(Vector3(x,3.08,z),"DRUM COURT" if k>0 else "SKY POST",8.,1.25,GOLD,yaw)
		_board(Vector3(-24,17,86*j),"01   SKY POST   NW",12,1.84,GOLD,PI if j<0 else 0.)
		_board(Vector3(24,17,86*j),"COACHES   E",11,1.84,ICE,PI if j<0 else 0.)
		for sx in [-1,1]:
			for dx in [-1,1]: _trim(24*sx+dx*3.59,18.78,86*j,.12,1.94,.12,BRASS)
	# Lantern route around the north-west rear of the station towards the postal lift.
	for j in range(5):
		var x := -28.-11*j
		for k in [-1,1]:
			beam(Vector3(x+2,.046,-114.57-k*.86),Vector3(x,.046,-114.57),.046,GOLD)
		cyl(Vector3(x,2.1,-116),.129,4.2,INK,true,Vector3.ZERO,8)
		_lantern(Vector3(x,4.68,-116),GOLD,1.69)
	for k in range(4):
		for side in [-1,1]:
			var q := Vector3(-77,0,-117.8-k*3.)
			beam(q+Vector3(1.06*side,.05,0),q+Vector3(0,.05,-1.13),.062,LEMON)
