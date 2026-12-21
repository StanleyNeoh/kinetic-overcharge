extends "res://district/site.gd"

# Last chair. The pistes meet the frozen lake at the level of the
# station's rescue bay and both passages into the glacier.
const SNOW := "eef6ff@snow_02"
const BLUE := "c1d9fa@snow_02"
const GNEISS := "8d96ab@rock_face_03"
const ICE := "70c8ef@marble_01"
const VEIN := "2784bd@marble_01"
const DEEP := "225882@marble_01"
const WHITE := "edf4f9"
const STEEL := "536278@metal_plate"
const DARK := "223249"
const RUST := "d95121"
const FLARE := "ff8627"
const LIGHT := "ffdc80!"
const GLINT := "9efaff!"
const WOOD := "a06343"
const STONE := "9eafc0@concrete_panels"
const GOLD := "ffbc2e"
const RED := "c82532"
const TEAL := "21737b"
const SKI := [RED, TEAL, GOLD, "3473b3"]
const SIDES := [-1, 1]
const LATERAL := Vector3(PI/2,0,0)
var dice := RandomNumberGenerator.new()

func build():
	dice.seed = 11628
	floor_limit = -45
	_pistes()
	_glacier()
	_station()
	_shed()
	_lift()
	_range_and_forest()
	_flight_line()
	_wayfinding()

func _pistes():
	box(Vector3(0,-7,0),Vector3(470,14,512),SNOW)
	cyl(Vector3(0,.009,0),26,.014,"adcfea@marble_01",false,Vector3.ZERO,40)
	for i in 14:
		var phi := i * 2.4
		var v := Vector3(cos(phi),0,sin(phi))
		var tip := v * dice.randf_range(13,22) + Vector3.UP*.024
		var edge := v*26 + Vector3.UP*.024
		var mid := edge.lerp(tip,.52)+v.cross(Vector3.UP)*1.7
		beam(edge,mid,.025,"70abc9")
		beam(mid,tip,.04,WHITE)
	for s: int in SIDES:
		box(Vector3(0,5,127*s),Vector3(108,14,86),SNOW)
		plank(Vector3(0,0,28*s),Vector3(0,12,84*s),108,13,SNOW)
		plank(Vector3(0,12,170*s),Vector3(0,0,204*s),108,13,SNOW)
		for d: int in SIDES:
			var x := 13.5*d
			walk_line([Vector3(0,12,96*s),Vector3(x,12,96*s),Vector3(x,12,84*s),
				Vector3(x,0,28*s),Vector3(0,0,0)])
		_launch_site(Vector3(29*s,0,16*s))
		stop_at("Ski school" if s>0 else "North patrol",Vector3(0,12,96*s))
		_furnish_piste(s)
	stop_at("Frozen tarn",Vector3.ZERO)

func _snowrock(p: Vector3, w: Vector3, tilt := .0):
	rock(p,w,GNEISS,true,Vector3(0,tilt,0))
	rock(p+Vector3(0,w.y*.23,0),w*Vector3(.98,.67,1),SNOW,w.x<96,Vector3(0,tilt,0))

func _launch_site(p: Vector3):
	channel(p)
	hoop(p,6,.18,TEAL,LATERAL)
	hoop(p+Vector3.UP*.09,5.7,.095,GLINT,LATERAL)
	for s: int in SIDES:
		var toe := p+Vector3(6.8*s,0,0)
		box(toe+Vector3.UP*2.2,Vector3(1.3,4.4,3.8),RUST)
		for z: int in SIDES:
			var end := toe + Vector3(0,0,z*1.6)
			beam(end,end+Vector3.UP*7,.23,STEEL)
			cyl(end+Vector3.UP*7,.23,1,GLINT)
		for i in 3:
			for d: int in SIDES:
				var mid := toe+Vector3(-s*.69,1.3+i*1.2,0)
				beam(mid,mid+Vector3(0,-.69,d*1.12),.14,GLINT)

func _flight_line():
	box(Vector3(-100,43,180),Vector3(12,2,12),STEEL)
	for s: int in SIDES:
		for z in [175,185]:
			beam(Vector3(-100+s*5,0,z),Vector3(-100+s*5,43,z),.65,RUST,true)
		beam(Vector3(-100+s*5,2,175),Vector3(-100+s*5,42,185),.32,STEEL)
		box(Vector3(-100+s*4.8,44.05,180),Vector3(.45,.1,12),LIGHT,false)
	flight([Vector3(-100,44.903,174.3),Vector3(-100,21,132),
		Vector3(-100,15,72),Vector3(-99,14,0),Vector3(-101,14,-92),
		Vector3(-95,28,-139),Vector3(-65,51,-166),Vector3(-21,61,-168),
		Vector3(2,42,-125),Vector3(4,25,-45),Vector3(27,20,0),
		Vector3(24,32,70),Vector3(10,28,137)])

func _glacier():
	stop_at("Blue gallery",Vector3(-100,0,6))
	stop_at("Old camp",Vector3(-138,0,0))
	# Main vault and a side cavern with two entrances behind a single fin.
	box(Vector3(-111,37,0),Vector3(93,12,238),VEIN)
	box(Vector3(-154,16,0),Vector3(16,34,238),DEEP)
	box(Vector3(-122,6,0),Vector3(12,21,10),DEEP)
	box(Vector3(-136,21,0),Vector3(31,27,27),VEIN)
	for s: int in SIDES:
		box(Vector3(-133,16,s*66),Vector3(32,34,106),DEEP)
		box(Vector3(-73,16,s*65),Vector3(20,34,108),VEIN)
		for i in 6:
			var t := 27+16*i
			for d: int in SIDES:
				var xx := -100+21*d
				var tone: String = ICE if (i+d)%3==0 else VEIN
				rock(Vector3(xx,12,t*s), Vector3(14,44,30),tone,true,Vector3(.15*s,0,.11*d))
				rock(Vector3(xx-d*4,28,t*s),Vector3(20,17,28),ICE,true,Vector3(0,0,d*.6))
				for j in 4:
					var q := Vector3(-100+d*dice.randf_range(13,16),0,(t+j*4-7)*s)
					cyl(q,1.3,dice.randf_range(8,26),ICE,false,Vector3(.14,0,.11*d),5,.05)
					for k in 3:
						var t0 := q+Vector3(d*1.7,31,k-1)
						cyl(t0,0,dice.randf_range(8,34),GLINT if k==0 else ICE,false,Vector3(.05,0,-.15*d),5,.82)
			_snowrock(Vector3(-105,42,s*t),Vector3(88,dice.randf_range(20,44),48),.08*s)
			rock(Vector3(-67,24,t*s),Vector3(21,49,28),BLUE,true,Vector3(0,0,.2))
		for i in 74:
			var x := dice.randf_range(-115,-85)
			var z := dice.randf_range(-118,118)
			var h := dice.randf_range(3,11)
			cyl(Vector3(x,31-h*.45,z),0,h,ICE if i%5 else GLINT,false,Vector3(.12,0,.16*s),5,h*.16)
	# A trail of fractures lets riders gauge speed even deep in shade.
	box(Vector3(-100,.018,0),Vector3(42,.03,242),ICE,false)
	for i in 90:
		var foot := Vector3(dice.randf_range(-116,-84),.04,dice.randf_range(-118,118))
		var bend := foot+Vector3(dice.randf_range(-4,4),0,2)
		beam(foot,bend,.038,"bbf8ff!")
		beam(bend,bend+Vector3(-1,0,3),.023,DEEP)
	for s: int in SIDES:
		rock(Vector3(-72,17,s*14),Vector3(19,44,15),ICE)
		for i in 12:
			cyl(Vector3(-62,24,s*i*.8),0,dice.randf_range(6,20),ICE,false,Vector3.ZERO,5,1.)
	_whale()
	_camp()


func _station():
	stop_at("Rescue bay",Vector3(65,0,-5))
	stop_at("Bunk room",Vector3(65,0,9))
	stop_at("Listening room",Vector3(76,0,8))
	stop_at("Upper watch",Vector3(65,8,0))
	box(Vector3(69,.01,0),Vector3(22,.018,28),STEEL,false)
	box(Vector3(69,7.38,0),Vector3(25,1.24,30),STONE)
	# Each gap between wall sections is an open door.
	for z in [-14,4,14]:
		box(Vector3(60,3.4,z),Vector3(4,6.8,.42),STONE)
		box(Vector3(73,3.4,z),Vector3(14,6.8,.42),STONE)
		box(Vector3(64,5.68,z),Vector3(4,2.15,.42),RUST)
		for d: int in SIDES:
			box(Vector3(64,4.77,z+.24*d),Vector3(4,.12,.08),LIGHT,false)
		for x in [58.2,61.7,66.3,73.2,79.7]:
			box(Vector3(x,3.4,z),Vector3(.53,6.9,.76),RUST,false)
	for x in [58,80]:
		box(Vector3(x,3.4,-11.5),Vector3(.48,6.8,5),STONE)
		box(Vector3(x,3.4,1),Vector3(.48,6.8,6),STONE)
		box(Vector3(x,6,-5.5),Vector3(.48,1.5,7),RUST)
		box(Vector3(x,5.5,-5.5),Vector3(.59,.16,6.8),LIGHT,false)
		for z in [-9.45,-1.55]:
			box(Vector3(x,2.7,z),Vector3(.68,5.4,.8),RUST,false)
			for j in 6:
				box(Vector3(x,.34+.45*j,z),Vector3(.71,.23,.8),GOLD,false,Vector3(.28,0,0))
	box(Vector3(58,3.4,9),Vector3(.5,6.8,10),STONE)
	box(Vector3(73,3.4,6.75),Vector3(.4,6.8,5.5),STONE)
	box(Vector3(73,3.4,13.25),Vector3(.4,6.8,1.5),STONE)
	box(Vector3(80,3.4,10.5),Vector3(.5,6.8,7),STONE)
	box(Vector3(80,4.8,5.5),Vector3(.5,4,3),STEEL)
	for x in [64,71,76]:
		for z in [-10,-3,9]:
			beam(Vector3(x,6.8,z),Vector3(x,5.75,z),.04,DARK)
			lamp(Vector3(x,5.7,z))
	# Weather access follows the ridge to a circular watch over the bay.
	plank(Vector3(32,0,0),Vector3(56.5,8,0),5,.55,STEEL)
	for s: int in SIDES:
		var z := 2.33*s
		beam(Vector3(32,.04,z),Vector3(57,8.2,z),.1,FLARE)
		for i in range(1,6):
			beam(Vector3(32+i*4.9,0,z),Vector3(32+i*4.9,1.6*i,z),.21,DARK)
		beam(Vector3(32,1,z),Vector3(56.5,9,z),.07,STEEL)
		for i in 11:
			var start := Vector3(32+i*2.45,i*.8,z)
			beam(start,start+Vector3.UP*1.0,.048,STEEL)
		var face := Vector3(73,5.55,14.45*s)
		box(face,Vector3(10,1.5,.19),DARK,false)
		sign_text(face+Vector3(0,0,.13*s),"ALPINE   /   07",.68,WHITE,PI if s<0 else 0)
	_watch()
	_furnish_bay()
	_quarters()
	_radio()

func _watch():
	var deck := Vector3(69,8,0)
	cyl(deck+Vector3.UP*.015,12,.03,RUST,false,Vector3.ZERO,16)
	cyl(deck+Vector3.UP*6.5,12.5,1.3,RUST,true,Vector3.ZERO,16,11.8)
	cyl(deck+Vector3.UP*7.22,11.5,.5,SNOW,false,Vector3.ZERO,16,10.4)
	for i in 16:
		var a := i*TAU/16.
		var out := Vector3(sin(a),0,cos(a))
		var side := Vector3(cos(a),0,-sin(a))
		var foot := deck+out*10
		var rot := Vector3(0,a,0)
		var post := foot+side*1.98
		beam(post,post+out*1.5+Vector3.UP*6,.19,DARK,true)
		beam(post+out*.2,post+out*1.7+Vector3.UP*6,.09,FLARE)
		if i!=12:
			box(foot+Vector3.UP*.53,Vector3(4,1.06,.28),RUST,true,rot)
			box(foot+Vector3.UP*1.08,Vector3(4.07,.09,.55),DARK,false,rot)
			if i%4:
				box(foot+out*.83+Vector3.UP*3.2,Vector3(4.22,4.6,.063),"3679a965",false,Vector3(.245,a,0))
		box(foot+out*1.34+Vector3.UP*5.53,Vector3(4.54,.7,.33),DARK,false,rot)
		box(foot+out*1.54+Vector3.UP*5.56,Vector3(3.7,.09,.09),LIGHT,false,rot)
		if i%2==0:
			lamp(deck+out*5+Vector3.UP*5.64)
			if i!=12:
				console_panel(deck+out*8.65,a+PI)
				chair(deck+out*7.4,a+PI,RUST)
	# Framed weather map table and measuring gear.
	cyl(deck+Vector3.UP*.5,1.4,1,DARK,true)
	cyl(deck+Vector3.UP*1.1,2,.2,TEAL)
	hoop(deck+Vector3.UP*1.23,1.85,.04,LIGHT,LATERAL)
	for i in 9:
		rock(deck+Vector3(dice.randf_range(-1,1),1.2,dice.randf_range(-1,1)),Vector3(.69,.88,.85),WHITE,false)
	var chart := deck+Vector3(4,0,-3)
	desk(chart)
	chair(chart+Vector3(0,0,1.1),-.3,TEAL)
	for i in 5:
		box(chart+Vector3(-.78+i*.105,1,-.21),Vector3(.095,.38,.3),SKI[i%4],false)
		box(chart+Vector3(-.78+i*.105,1,-.055),Vector3(.075,.06,.02),WHITE,false)
	_snowman(chart+Vector3(.43,.81,.1),.22)
	orb(chart+Vector3(.43,1.07,.1),Vector3.ONE*.57,"a6eeff45")
	_mast(deck+Vector3(2,7.45,-3))
	_dish(deck+Vector3(5,7.45,6))

func _mast(p: Vector3):
	cyl(p+Vector3.UP*9,.33,18,STEEL,true)
	for i in 12:
		cyl(p+Vector3.UP*(.75+i*1.5),.35,1.42,RED if i%2 else WHITE)
	for s: int in SIDES:
		for d: int in SIDES:
			beam(p+Vector3(s*4,0,d*4),p+Vector3.UP*11,.066,DARK)
		beam(p+Vector3.UP*11,p+Vector3(s*2,11,0),.13,DARK)
		beam(p+Vector3(s*2,9,0),p+Vector3(s*2,14,0),.15,WHITE)
	var hub := p+Vector3.UP*17
	rotate_detail(hub,Vector3(0,2.6,0))
	for i in 3:
		var tip := hub+Vector3(2.2,0,0).rotated(Vector3.UP,i*TAU/3.)
		beam(hub,tip,.11,STEEL)
		orb(tip,Vector3(.8,.8,.8),GOLD)
	fixed_detail()
	orb(p+Vector3.UP*18.35,Vector3.ONE*.72,"ff503b!")

func _dish(p: Vector3):
	cyl(p+Vector3.UP*2,.68,4,STEEL,true)
	var hub := p+Vector3.UP*4.5
	var normal := Vector3(-.6,.67,.43).normalized()
	var tip := hub+normal*4
	orb(tip,Vector3.ONE*.67,FLARE)
	var axes := Basis.looking_at(-normal)
	for i in 16:
		var delta := axes*Vector3(cos(i*TAU/16),sin(i*TAU/16),0)
		var rim := hub+delta*3+normal*.96
		beam(hub,rim,.083,DARK)
		if i%4==0: beam(rim,tip,.045,DARK)
	for i in 12:
		var r := .28+i*.25
		hoop(hub+normal*(r*r*.1),r,.16,WHITE,axes.get_euler(),false,16)


func _furnish_bay():
	_snowcat(Vector3(71,0,-8),false)
	_skis(Vector3(69,0,3.32))
	_skis(Vector3(60,0,-13))
	for i in 4:
		locker(Vector3(79,0,-13+i),-PI/2,RUST if i%2 else TEAL)
		crate(Vector3(77,0,.6+i*.83),.79,WOOD)
	# Pendant hoist, twin drums, safety hook.
	box(Vector3(71,6.31,-6),Vector3(1,1,16),DARK)
	for s: int in SIDES:
		beam(Vector3(70,5.47,-2+s*.5),Vector3(72,5.47,-2+s*.5),.44,FLARE)
		beam(Vector3(71,5.4,-2+s*.5),Vector3(71,2.4,-2),.039,DARK)
	hoop(Vector3(71,2,-2),.38,.078,GOLD)
	box(Vector3(71,2.56,-2),Vector3(.67,.43,.5),RUST,false)
	for i in 3:
		var p := Vector3(69+1.82*i,0,-13)
		desk(p)
		for j in 3:
			box(p+Vector3(-.43+j*.4,.91,-.1),Vector3(.28,.21,.24),SKI[(i+j)%4],false)
		box(p+Vector3(0,1.83,-.55),Vector3(1.77,1,.08),DARK,false)
		for k in 6:
			var tool := p+Vector3(-.66+k*.26,2,-.45)
			beam(tool,tool-Vector3.UP*.41,.033,WHITE)
			cyl(tool-Vector3.UP*.29,.071,.23,FLARE)

func _quarters():
	box(Vector3(65,.03,9),Vector3(12,.033,8.6),WOOD,false)
	for i in 16:
		box(Vector3(65,.049,5+i*.51),Vector3(12,.006,.023),"713d34",false)
	for x in [59.6,61.3]:
		for z in [6.46,11.87]:
			var p := Vector3(x,.05,z)
			for dx: int in SIDES:
				for dz: int in SIDES:
					box(p+Vector3(dx*.66,1.3,dz*1.25),Vector3(.094,2.6,.094),WOOD,false)
			for h: float in [.4,1.73]:
				var base := p+Vector3.UP*h
				box(base,Vector3(1.35,.19,2.49),WOOD,true)
				box(base+Vector3.UP*.16,Vector3(1.31,.21,2.4),WHITE,false)
				orb(base+Vector3(0,.3,-.86),Vector3(1.1,.27,.52),WHITE)
				box(base+Vector3(0,.32,.33),Vector3(1.36,.18,1.76),TEAL if x<60 else RED,false)
				for j in 3:
					box(base+Vector3(0,.416,.91+.1*j),Vector3(1.37,.01,.052),WHITE,false)
	beam(Vector3(58,3.23,9),Vector3(63,3.12,9),.026,DARK)
	beam(Vector3(63,3.12,9),Vector3(63,6.8,9),.016,DARK)
	for i in 2:
		var p := Vector3(61.1+.51*i,3.15,9)
		box(p-Vector3.UP*.22,Vector3(.205,.47,.12),SKI[i],false)
		orb(p+Vector3(.085,-.44,0),Vector3(.39,.16,.15),SKI[i])
		if i:
			for n in 3: box(p-Vector3.UP*(.06+n*.1),Vector3(.21,.045,.13),WHITE,false)
	for i in 2:
		var x := 68.+i*1.8
		desk(Vector3(x,.05,8.9),0,WOOD)
		for s: int in SIDES:
			chair(Vector3(x,.05,8.9+s*1.04),PI if s<0 else .2,TEAL)
			cyl(Vector3(x,.885,8.9+s*.22),.19,.031,WHITE)
			orb(Vector3(x,.922,8.9+s*.22),Vector3(.3,.08,.14),GOLD)
			_mug(Vector3(x+.39*s,.865,8.9+.19*s),SKI[i])
	for i in 3: locker(Vector3(72.28,0,5.16+i),-PI/2,TEAL)
	locker(Vector3(72.28,0,13.14),-PI/2,RUST)
	_stove(Vector3(68,0,12.76))
	for i in 7:
		beam(Vector3(69.6,.2+i*.18,12),Vector3(69.6,.2+i*.18,13.4),.13,WOOD)
	for i in 5:
		var p := Vector3(67.4+i*.83,1.72,4.47)
		beam(p,p+Vector3(0,.1,.24),.037,DARK)
		var tint: String = SKI[i%4]
		orb(p+Vector3(0,0,.19),Vector3(.41,.39,.35),WHITE)
		for j in 5:
			orb(p+Vector3(0,-.17-.139*j,.19),Vector3(.57,.25,.34),tint)
		for s: int in SIDES:
			beam(p+Vector3(.18*s,-.16,.15),p+Vector3(.34*s,-.66,.24),.1,tint)

func _mug(p: Vector3,tint: String):
	cyl(p+Vector3.UP*.094,.09,.188,tint)
	cyl(p+Vector3.UP*.188,.076,.005,"512d2a")
	hoop(p+Vector3(.102,.093,0),.054,.013,tint,Vector3.ZERO,false,8)

func _stove(p: Vector3):
	box(p+Vector3.UP*.69,Vector3(1.52,1.31,1.17),DARK)
	box(p+Vector3(0,.64,-.57),Vector3(1,.54,.1),"ff7a23!",false)
	for i in 7:
		box(p+Vector3(-.48+i*.16,.64,-.63),Vector3(.04,.56,.06),DARK,false)
	cyl(p+Vector3(-.4,4,.29),.22,6,DARK)
	cyl(p+Vector3(.2,1.5,0),.23,.32,STEEL)
	hoop(p+Vector3(.2,1.69,0),.167,.02,DARK)

func _radio():
	# One desk for splicing, another for replay.
	box(Vector3(76.45,3.42,9),Vector3(6.5,.35,9.78),WOOD)
	for x in [74.4,76.3,78.2]:
		desk(Vector3(x,0,13),PI)
		var plate := Vector3(x,1.53,13.14)
		box(plate,Vector3(1.66,1.48,.43),DARK,false)
		for s: int in SIDES:
			var reel := plate+Vector3(s*.39,.25,-.265)
			beam(reel,reel+Vector3.FORWARD*.08,.35,STEEL)
			beam(reel+Vector3.FORWARD*.09,reel+Vector3.FORWARD*.11,.29,WHITE)
			for j in 3:
				var end := Vector3.UP.rotated(Vector3.BACK,j*TAU/3.)*.21
				beam(reel+Vector3.FORWARD*.12,reel+Vector3.FORWARD*.12+end,.046,DARK)
			for k in 4: box(plate+Vector3(.17*k*s+.15*s,-.44,-.24),Vector3(.1,.09,.07),LIGHT if k==1 else TEAL,false)
		chair(Vector3(x,0,11.88),PI+.12,RUST)
	desk(Vector3(75.05,0,4.88))
	var cake := Vector3(75,.81,4.8)
	cyl(cake+Vector3.UP*.11,.31,.22,WOOD)
	cyl(cake+Vector3.UP*.24,.32,.069,WHITE)
	cyl(cake+Vector3.UP*.4,.021,.25,RED)
	orb(cake+Vector3.UP*.57,Vector3(.067,.12,.067),LIGHT)
	for i in 8:
		orb(cake+Vector3(.23,.28,0).rotated(Vector3.UP,i*TAU/8),Vector3.ONE*.09,RED)
	lamp(Vector3(76,3.11,9))
	console_panel(Vector3(79,0,9),-PI/2)
	chair(Vector3(78,0,9),-PI/2,TEAL)


func _boot(p: Vector3):
	box(p+Vector3.UP*.045,Vector3(.2,.09,.42),DARK,false)
	box(p+Vector3.UP*.135,Vector3(.191,.14,.41),RED,false)
	box(p+Vector3(0,.26,-.085),Vector3(.19,.32,.21),RED,false)
	for i in 3:
		box(p+Vector3(0,.16+.083*i,.045-.05*i),Vector3(.21,.034,.154),WHITE,false)

func _skis(p: Vector3):
	for z in [-.21,.21]:
		for y in [.42,1.32]:
			box(p+Vector3(0,y,z),Vector3(4.7,.08,.07),WOOD,false)
	for s: int in SIDES:
		box(p+Vector3(s*2.2,.74,0),Vector3(.18,1.48,.54),DARK,true)
	for i in 7:
		var tint: String = SKI[i%4]
		for s: int in SIDES:
			var foot := p+Vector3(-1.76+i*.57+s*.115,0,0)
			var h := 1.97+.21*sin(i)
			box(foot+Vector3.UP*h*.5,Vector3(.17,h,.058),tint,false)
			box(foot+Vector3.UP*(h-.31),Vector3(.18,.165,.061),WHITE,false)
			beam(foot+Vector3.UP*h,foot+Vector3(0,h+.18,.11),.078,tint)
			for y in [.77,1.1]:
				box(foot+Vector3(0,y,.058),Vector3(.12,.14,.11),DARK,false)
				box(foot+Vector3(0,y,.11),Vector3(.114,.04,.07),WHITE,false)

func _snowcat(p: Vector3,marmot: bool):
	box(p+Vector3.UP*1.05,Vector3(3.55,1.09,5.3),RUST)
	box(p+Vector3(0,2.1,.88),Vector3(3.1,1.09,2.88),FLARE)
	box(p+Vector3(0,3.78,.88),Vector3(3.46,.24,3.18),DARK)
	box(p+Vector3(0,3.94,.88),Vector3(3.48,.13,3.2),WHITE,false)
	box(p+Vector3(0,3.14,-.57),Vector3(3.12,1.07,.05),"4894bc42",false)
	for s: int in SIDES:
		box(p+Vector3(s*1.84,.55,0),Vector3(.79,1.08,5.28),DARK)
		for i in 7:
			var axle := p+Vector3(s*2.2,.55,-2.24+i*.74)
			beam(axle,axle+Vector3(s*.084,0,0),.33,STEEL)
			beam(axle,axle+Vector3(s*.116,0,0),.115,RUST)
		for i in 17:
			box(p+Vector3(s*1.84,.55,-2.6+i*.32),Vector3(.88,1.14,.081),STEEL,false)
		for z in [-.55,2.28]:
			box(p+Vector3(s*1.5,3.16,z),Vector3(.2,1.2,.21),RUST,false)
		box(p+Vector3(s*1.54,3.16,.87),Vector3(.04,1.05,2.8),"4894bc42",false)
		beam(p+Vector3(s,1.61,-1.67),p+Vector3(s,.61,-3.35),.1,DARK)
		box(p+Vector3(s*1.17,1.48,-2.67),Vector3(.63,.28,.17),LIGHT,false)
		box(p+Vector3(s*.72,2.91,1.6),Vector3(.88,1.24,.32),DARK,false)
		box(p+Vector3(s*.89,4.11,.1),Vector3(.54,.17,.32),LIGHT,false)
	for i in 6:
		box(p+Vector3(0,1.61,-1-i*.211),Vector3(1.21,.05,.114),DARK,false)
	box(p+Vector3(0,.67,-3.5),Vector3(5.34,1.25,.28),GOLD,true,Vector3(-.25,0,0))
	box(p+Vector3(0,.13,-3.37),Vector3(5.41,.21,.3),STEEL,false)
	hoop(p+Vector3(.72,2.8,.1),.31,.035,DARK,Vector3(-.4,0,0))
	if marmot:
		var head := p+Vector3(.72,3.17,.71)
		orb(head,Vector3(.8,.77,.71),WOOD)
		orb(head+Vector3(0,-.12,-.29),Vector3(.54,.28,.21),"ffcd92")
		orb(head+Vector3(0,-.03,-.41),Vector3(.12,.11,.1),DARK)
		for d: int in SIDES:
			orb(head+Vector3(.31*d,.21,0),Vector3.ONE*.25,WOOD)
			orb(head+Vector3(.17*d,.06,-.31),Vector3.ONE*.089,DARK)
			orb(head+Vector3(.29*d,-.29,-.58),Vector3.ONE*.2,WOOD)
		cyl(head+Vector3.UP*.31,.37,.18,FLARE)
		orb(head+Vector3.UP*.48,Vector3.ONE*.21,WHITE)

func _snowman(p: Vector3,r := 1.):
	for i in 3:
		orb(p+Vector3.UP*r*(.5+.62*i),Vector3.ONE*(1.08-.23*i)*r,WHITE)
	for s: int in SIDES:
		beam(p+Vector3(0,1.08,0)*r,p+Vector3(s*.93,1.54,.22)*r,.049*r,WOOD)
		orb(p+Vector3(.12*s,1.84,.25)*r,Vector3.ONE*.077*r,DARK)
	cyl(p+Vector3.UP*1.47*r,.342*r,.14*r,RED)
	cyl(p+Vector3(0,1.72,.38)*r,.085*r,.29*r,FLARE,false,LATERAL,8,0)

func _whale():
	var p := Vector3(-109,20,3)
	orb(p,Vector3(4.8,5,10),DEEP)
	orb(p+Vector3(0,-1.07,.5),Vector3(4.37,3.5,8.87),WHITE)
	orb(p+Vector3(0,.78,-4),Vector3(3.1,2.8,8),DEEP,false,Vector3(.38,0,0))
	for s: int in SIDES:
		orb(p+Vector3(s*1.7,.08,3.22),Vector3.ONE*.48,DARK)
		orb(p+Vector3(s*1.76,2,-7),Vector3(5,.58,2.36),DEEP,false,Vector3(0,s*.37,0))
		orb(p+Vector3(s*2.46,-1.14,-.1),Vector3(4,.66,1.69),DEEP,false,Vector3(0,s*.46,-s*.61))
		beam(p+Vector3(0,1,s*3),p+Vector3(0,12,s*3),.036,GLINT)

func _camp():
	var p := Vector3(-141,0,-4)
	for s: int in SIDES:
		plank(p+Vector3(s*3,.1,0),p+Vector3(0,4,0),6,.14,FLARE)
		for z in [-3,3]:
			beam(p+Vector3(s*3,.1,z),p+Vector3(0,4,z),.079,DARK)
			beam(p+Vector3(s*1.5,2,z),p+Vector3(4*s,0,4*signi(z)),.036,WHITE)
		var mat := p+Vector3(s,.16,0)
		orb(mat,Vector3(1.27,.41,3.6),TEAL)
		orb(mat+Vector3(0,.11,-1.41),Vector3(.93,.31,.6),WHITE)
	_boot(p+Vector3(1.14,0,1.94))
	desk(Vector3(-142,0,3))
	for s: int in SIDES:
		chair(Vector3(-142,0,3+s),0 if s>0 else PI,RUST)
		_mug(Vector3(-142+s*.6,.81,3),TEAL)
	for i in 8:
		for j in 8:
			var square := Vector3(-142+(i-3.5)*.09,.825,3+(j-3.5)*.09)
			box(square,Vector3(.09,.03,.09),WOOD if (i+j)%2 else WHITE,false)
			if (i*3+j*7)%9<2: cyl(square+Vector3.UP*.034,.038,.043,RED if j>3 else DARK)
	for i in 4:
		crate(Vector3(-130.1,0,-2.6+1.28*i),1.2,WOOD)
		hoop(Vector3(-130.1,1.26,-2.6+1.28*i),.43,.066,GOLD,LATERAL,false,12)
	for z in [-8,1,8]:
		beam(Vector3(-137,7.7,z),Vector3(-137,4,z),.04,STEEL)
		lamp(Vector3(-137,4,z))


func _furnish_piste(s: int):
	_skis(Vector3(-17*s,12,90*s))
	_snowcat(Vector3(19*s,12,91*s),s>0)
	for d: int in SIDES:
		# Short flags spring out of the banks on both sides of the start.
		for i in 4:
			var p := Vector3(d*(15.4+i*.88),12,(93+i*3)*s)
			beam(p,p+Vector3.UP*4.2,.08,DARK)
			box(p+Vector3(.47*d,3.35,0),Vector3(.9,1.7,.07),FLARE if s>0 else TEAL,false)
			box(p+Vector3(.47*d,3.35,0),Vector3(.92,.26,.09),WHITE,false)
		_snowrock(Vector3(30*d,11,91*s),Vector3(15,12,21),.73*s)
		for i in 3: _fir(Vector3((27+i*3)*d,12,(80-i*3)*s),10.+i*3,true)
		for i in 8:
			var z := 30+i*7.
			var p := Vector3((10.4+.86*sin(i))*d,(z-28)*12./56.,s*z)
			cyl(p+Vector3.UP*.96,.061,2.33,FLARE)
			cyl(p+Vector3.UP*1.76,.066,.33,WHITE)
			cyl(p+Vector3.UP*2.12,.074,.09,LIGHT)
	# The tracks curve past the rock island on their way down to the tarn.
	for lane in 3:
		var prev := Vector3.ZERO
		for i in 29:
			var z := 84.-2*i
			var pt := Vector3(s*(7*sin(i*.178)+lane*1.6-1),12.-i*(12./28.)+.022,z*s)
			if i>0:
				for d: int in SIDES:
					plank(prev+Vector3.RIGHT*d*.3,pt+Vector3.RIGHT*d*.3,.104,.05,"b4cae3",false)
			prev = pt
	_snowrock(Vector3(-4*s,7,64*s),Vector3(11,7,11),.61*s)
	_snowrock(Vector3(6*s,1.8,39*s),Vector3(7,5,11),-.21*s)
	_snowrock(Vector3(19*s,2,41*s),Vector3(8,11,17),-.17*s)
	_snowrock(Vector3(-18*s,-.26,14*s),Vector3(7,4,7),.3*s)
	_snowrock(Vector3(18*s,-.41,8*s),Vector3(5,5,8),-.38*s)
	for i in 5:
		_fir(Vector3((25+i*3)*s,3,(51-i*4)*s),dice.randf_range(8,14),true)
	if s<0:
		for i in 28:
			box(Vector3(6+.22*(i%2)+sin(i*.22),12.015,-102-.54*i),Vector3(.145,.022,.32),"819cbc",false)
		_snowman(Vector3(6,12,-118))

func _shed():
	stop_at("Snow shed",Vector3(-43,0,12))
	box(Vector3(-44,9,0),Vector3(16,1.38,54),STONE)
	box(Vector3(-44,10,0),Vector3(16.7,.85,54.6),SNOW)
	for j in 9:
		var z := -25.6+j*6.4
		for d: int in SIDES:
			if j==4: continue
			var x := -44.+d*6.7
			box(Vector3(x,2.67,z),Vector3(1.31,5.52,1.22),STONE)
			box(Vector3(x-d*.99,6.8,z),Vector3(1.35,4.7,1.22),STONE,true,Vector3(0,0,d*.54))
			box(Vector3(x,1.46,z),Vector3(1.35,1.88,1.25),GOLD,false)
			for i in 3:
				box(Vector3(x-d*.69,.85+i*.54,z),Vector3(.047,.19,1.31),DARK,false,Vector3(.37,0,0))
			for i in 9:
				var h := dice.randf_range(.52,3.1)
				cyl(Vector3(-44+d*8.24,9.7-h*.4,z-.33*i),0,h,"b9edff",false,Vector3.ZERO,5,.12)
		box(Vector3(-44,8.1,z),Vector3(14,.64,1),STONE,false)
		box(Vector3(-44,7.71,z),Vector3(4,.17,.47),LIGHT,false)
	var bird := Vector3(-36.3,10.65,26.54)
	orb(bird,Vector3(.57,.51,.74),WHITE)
	orb(bird+Vector3(0,.31,.16),Vector3.ONE*.44,WHITE)
	cyl(bird+Vector3(0,.29,.42),.082,.24,GOLD,false,LATERAL,6,0)
	for d: int in SIDES:
		orb(bird+Vector3(.13*d,.34,.32),Vector3.ONE*.068,DARK)
		orb(bird+Vector3(.24*d,0,-.11),Vector3(.16,.29,.51),DARK)
		beam(bird+Vector3(d*.13,0,0),bird+Vector3(d*.13,-.28,0),.03,GOLD)

func _lift():
	for i in range(-2,3):
		var z := i*70
		var base_h := 10.45 if i==0 else (12. if absi(i)==2 else 9.)
		var top := Vector3(-45,29+absi(i)*17,z)
		var base := Vector3(-45,base_h,z)
		beam(base,top,.79,STEEL,true)
		cyl(base+Vector3.UP*1.32,1.26,2.84,RUST,true)
		box(top,Vector3(14,.6,2.21),STEEL,true)
		for d: int in SIDES:
			beam(top+Vector3(d*5.6,0,0),top-Vector3.UP*4,.18,STEEL)
			var guide := top+Vector3(d*5,.89,0)
			box(guide,Vector3(.72,.39,6.4),DARK,false)
			for j in 5:
				var axle := guide+Vector3(0,-.34,j*1.16-2.32)
				beam(axle-Vector3.RIGHT*.55,axle+Vector3.RIGHT*.55,.51,STEEL)
				beam(axle-Vector3.RIGHT*.61,axle+Vector3.RIGHT*.61,.21,FLARE)
			if i==2: continue
			var end := Vector3(guide.x,29.89+absi(i+1)*17,z+70)
			beam(guide,end,.084,DARK)
			for j in 3:
				var pivot := guide.lerp(end,.16+.33*j)
				var seat := pivot-Vector3.UP*5.4
				beam(pivot,pivot-Vector3.UP*3,.11,STEEL)
				for side: int in SIDES:
					var edge := seat+Vector3(1.82*side,0,0)
					beam(pivot-Vector3.UP*3,edge+Vector3.UP*1.8,.081,STEEL)
					beam(edge,edge+Vector3.UP*1.8,.081,DARK)
				box(seat,Vector3(3.66,.23,1.07),DARK,true)
				box(seat+Vector3(0,.64,-.51*d),Vector3(3.62,1,.21),TEAL if d<0 else RUST,true)
				for k in 4:
					box(seat+Vector3(-1.35+.9*k,.16,0),Vector3(.84,.13,.87),STEEL,false)
				if i==0 and j==0 and d==1: _boot(seat+Vector3.UP*.23)
	for s: int in SIDES:
		hoop(Vector3(-45,63.9,140*s),5,.24,STEEL,LATERAL)
		for i in 6:
			beam(Vector3(-45,63.9,140*s),Vector3(-45,63.9,140*s)+Vector3.RIGHT.rotated(Vector3.UP,i*TAU/6)*5,.14,STEEL)

func _fir(p: Vector3,h: float,close: bool):
	var down := Vector3(0,-h*.08,0)
	cyl(p+Vector3.UP*h*.32,h*.018,h*.94,"614943",close,Vector3.ZERO,8,h*.007)
	var levels := 5 if close else 3
	for n in levels:
		var t := float(n)/levels
		var root := p+Vector3.UP*(.17+t*.67)*h
		var r := h*(.21-.125*t)
		var a := Vector3(0,n*1.3,0)
		cyl(root+Vector3.UP*h*.16,r,h*.41,TEAL if n==4 else "134545",false,a,8,.0)
		cyl(root+Vector3.UP*h*.199,r*.9,h*.382,BLUE if n%2==0 else SNOW,false,a,8,.0)
		if close:
			for j in 4:
				var v := Vector3.RIGHT.rotated(Vector3.UP,n*1.3+j*PI*.5)
				var tip := root+v*r+down*.37
				beam(root+Vector3.UP*.14*h,tip,h*.021,"174548",false,5)
				orb(tip+Vector3.UP*.38,Vector3(h*.092,h*.048,h*.092),WHITE)

func _range_and_forest():
	# Three depths of silhouettes, with blunt rock fans covering the feet.
	for i in 42:
		var a := TAU*i/42.
		var v := Vector3(cos(a),0,sin(a))
		var p := v*Vector3(307,0,338)
		var h := dice.randf_range(102,138)+45*cos(3*a+.84)+23*sin(8*a)
		var r := dice.randf_range(89,130)
		var tilt := Vector3(dice.randf_range(-.32,.32),a,.24*sin(i))
		var tint: String = ["859fbc@rock_face_03","b3c8e3@rock_face_03","b5cde4@snow_02"][i%3]
		var up := Basis.from_euler(tilt).y
		var shoulder := p+up*h*.38
		rock(shoulder,Vector3(r*1.85,h*1.33,r*1.64),tint,true,tilt)
		rock(shoulder+up*h*.25,Vector3(r*1.71,h*.93,r*1.53),BLUE,false,tilt)
		var radius := r*(.13+.1*sin(i*3.77))
		if i%4!=2:
			var centre := p+up*h*.82
			cyl(centre,r*.68,h,_rim_colour(i),true,tilt,5,radius)
			cyl(centre+up*h*.33,r*.327+radius*.54,h*.4,SNOW,false,tilt,5,radius*.84)
			rock(centre+up*h*.48,Vector3(radius*2.26,h*.19,radius*2.38),SNOW,false,tilt)
		for j in 3:
			var q := p-v*dice.randf_range(25,48)+v.cross(Vector3.UP)*dice.randf_range(-37,37)
			var height := h*dice.randf_range(.4,.88)
			var span := Vector3(r*.93,height*1.34,r*1.21)
			rock(q+up*height*.39,span,tint,false,tilt)
			rock(q+up*height*.64,span*Vector3(.94,.68,.92),SNOW if i%2 else BLUE,false,tilt)
		_snowrock(v*Vector3(213,0,239),Vector3(108,dice.randf_range(84,148),111),a)
	for s: int in SIDES:
		for i in 13:
			var z := s*dice.randf_range(34,168)
			var x := dice.randf_range(85,155)
			_snowrock(Vector3(x,-3,z),Vector3(36,dice.randf_range(26,86),37),i*.86)
		for i in 102:
			var p := Vector3(dice.randf_range(63,176),0,dice.randf_range(26,191)*s)
			_fir(p,dice.randf_range(9,28),i<12)
		for i in 43:
			var p := Vector3(dice.randf_range(-50,49),12,dice.randf_range(111,165)*s)
			if absf(p.x)<16 or (s>0 and p.x<20) or absf(p.x+45)<6: continue
			_fir(p,dice.randf_range(7,19),i<9)
		for i in 19:
			_fir(Vector3(-148+dice.randf_range(-18,11),0,s*dice.randf_range(120,182)),dice.randf_range(9,26),false)
		for i in 9:
			var x := dice.randf_range(42,57)
			var z := dice.randf_range(37,143)
			_snowrock(Vector3(x,clampf((z-28)*12./56.,0,12)-3,z*s),Vector3(21,22,29),.23)

func _rim_colour(index: int) -> String:
	return ["7791be@rock_face_03","a3c7eb@rock_face_03","97b6ce@snow_02"][index%3]


func _wayfinding():
	# Directions agree when approached from either end of the pass.
	for s: int in SIDES:
		var p := Vector3(-18*s,12,84*s)
		var yaw := PI if s<0 else 0.
		var front := Vector3(0,0,s)
		for d: int in SIDES:
			beam(p+Vector3.RIGHT*1.45*d,p+Vector3.RIGHT*1.45*d+Vector3.UP*3.8,.096,DARK)
		for j in 3:
			var plate := p+Vector3.UP*(3.46-j*.69)
			box(plate,Vector3(4.7,.62,.16),[RUST,TEAL,DARK][j],false)
			var caption: String = ["07    /    RESCUE","BLUE GALLERY","TARN     84 m"][j]
			sign_text(plate+front*.12,caption,.34,WHITE,yaw)
			if j==2: continue
			var arrow := plate+Vector3(1.87*(1 if j==0 else -1),0,s*.101)
			for d: int in SIDES:
				beam(arrow,arrow+Vector3(.21*(-1 if j==0 else 1),d*.15,0),.04,WHITE)
		_windsock(p+Vector3(-4*s,0,0))
		# Close the edge of the snow shelf behind the ski lift.
		for i in 8:
			var z := 38.+i*18
			var y := clampf((z-28)*12./56.,0,12)
			var toe := Vector3(-56,y*.36,z*s)
			_snowrock(toe,Vector3(19,11+y,27),.1*s)
		for j in 2:
			_rescue_sled(Vector3(16.8*s+3*s*j,12,101*s))
		for d: int in SIDES:
			# Snow fences on the outside of the slalom.
			for i in 6:
				var z := 59+i*3.
				var foot := Vector3(d*20,(z-28)*12./56.,z*s)
				var rise := Vector3(0,3*12./56.,3*s)
				beam(foot,foot+Vector3.UP*1.43,.066,RUST)
				for j in 6:
					var anchor := foot+Vector3.UP*(.22+.19*j)
					beam(anchor,anchor+rise,.02,FLARE)
				for j in 5:
					beam(foot+rise*j*.2+Vector3.UP*.22,foot+rise*j*.2+Vector3.UP*1.17,.02,FLARE)
	# Reinforced start gate with judge's rails and a gantry over the ledge.
	_snowrock(Vector3(-104,2,196),Vector3(52,61,48),.23)
	for d: int in SIDES:
		var p := Vector3(-100+5*d,44,174.4)
		box(p+Vector3.UP*3.12,Vector3(.63,6.25,.7),RUST,true)
		for i in 7:
			box(p+Vector3.UP*(.93+i*.75),Vector3(.7,.18,.77),LIGHT,false)
		beam(p+Vector3.UP,p+Vector3(0,1,11),.094,DARK)
		for i in 5:
			beam(p+Vector3(0,0,2.2*i),p+Vector3(0,1,2.2*i),.053,DARK)
		for i in 4:
			var foot := Vector3(-100+5*d,i*10,175)
			beam(foot,foot+Vector3(-10*d,10,0),.19,DARK)
			beam(foot,foot+Vector3(0,10,10),.19,STEEL)
	box(Vector3(-100,50.4,174.4),Vector3(11,1.4,.7),DARK)
	sign_text(Vector3(-100,50.4,174.8),"GLACIER    /    12",.73,WHITE)
	_windsock(Vector3(-105,44,184))
	# Beacon on the roof opposite the anemometer.
	_windsock(Vector3(59,8,-12))
	for i in 7:
		_rescue_sled(Vector3(82+i*1.7,0,-11.7))
	for s: int in SIDES:
		for i in 5:
			_fir(Vector3(81+9*i,0,s*(19+i*.59)),11.+i*.61,false)

func _windsock(p: Vector3):
	cyl(p+Vector3.UP*4.75,.096,9.5,STEEL,true)
	cyl(p+Vector3.UP*1.38,.24,2.76,RUST)
	var base := p+Vector3.UP*8.64
	beam(base,base+Vector3(.67,.42,0),.054,DARK)
	beam(base,base+Vector3(.67,-.43,0),.054,DARK)
	for i in 6:
		var here := base+Vector3(1+i*.67,-.021*i*i,0)
		cyl(here,.55-i*.061,.71,WHITE if i%2 else FLARE,false,
			Vector3(0,0,-PI*.5-.065*i),12,.49-i*.061)
	orb(p+Vector3.UP*9.52,Vector3.ONE*.33,LIGHT)

func _rescue_sled(p: Vector3):
	box(p+Vector3.UP*.32,Vector3(1.16,.17,2.94),FLARE,true)
	box(p+Vector3.UP*.45,Vector3(.91,.19,2.66),TEAL,false)
	for s: int in SIDES:
		var toe := p+Vector3(s*.5,.11,-1.55)
		beam(toe,toe+Vector3(0,0,3.15),.097,DARK)
		beam(toe,toe+Vector3(0,.41,-.29),.088,DARK)
		box(p+Vector3(s*.53,.45,0),Vector3(.11,.42,2.91),RUST,false)
		beam(toe+Vector3(0,.42,-.26),p+Vector3(0,.21,-2.61),.041,GOLD)
	for i in 3:
		box(p+Vector3(0,.59,i*.95-.95),Vector3(1.14,.09,.15),DARK,false)
		box(p+Vector3(0,.64,i*.95-.95),Vector3(.23,.035,.16),WHITE,false)
