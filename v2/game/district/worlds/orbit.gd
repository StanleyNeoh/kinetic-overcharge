extends "res://district/site.gd"

# Moth points north (-Z). The starboard panels are in the sail shop.
const WHITE := "f5f3ee"
const PEARL := "e1e1fa"
const SHALE := "9fbeff@concrete_panels"
const DECK := "d4e3ff@snow_02"
const NAVY := "313656"
const BLACK := "191c38"
const STEEL := "5a6790"
const VIOLET := "7660bf"
const GOLD := "ffb320"
const ORANGE := "f46a34"
const LILAC := "d786ff!"
const ICE := "65f2ff!"
const LIGHT := "fff8db!"
const LEMON := "ffdc42!"
const CORAL := "fa525e"
const MINT := "52cab2"
const AZURE := "2f5ab6"
const AXIAL := Vector3(PI/2,0,0)
const FLAT := Vector3(0,0,PI/2)
const XSHIP := -65.
const HULL_R := 18.
const RACE := [
	Vector3(0,52.903,154.3), Vector3(0,37,96),
	Vector3(0,30,48), Vector3(0,25,-48),
	Vector3(0,24,-104), Vector3(0,21,-144),
	Vector3(-16,14,-193), Vector3(-60,-3,-214),
	Vector3(-94,-20,-183), Vector3(-88,-31,-127),
	Vector3(-65,-35,-48), Vector3(-65,-35,48),
	Vector3(-65,-30,127)
]

func build():
	floor_limit = -98.
	flight(RACE)
	_table()
	for s in [-1,1]:
		_berth(s)
		_transfer(Vector3(0,30,48) if s>0 else Vector3(0,25,-48),40. if s>0 else 34.,s)
		_keel_collar(s)
	_transfer(Vector3(0,21,-144),23.,0)
	_alignment()
	_pressure_shell()
	_solar_shop()
	_coupling_detail()
	_hull_fittings()
	_accommodation()
	_work_deck()
	_sail_detail()
	_extra_walks()
	_detail_skins()
	_ballast()


func _table():
	cyl(Vector3(0,-1,0),39,2,DECK,true,Vector3.ZERO,64)
	cyl(Vector3(0,-4,0),36,4,STEEL,true,Vector3.ZERO,48,38)
	cyl(Vector3(0,-8,0),27,4,NAVY,true,Vector3.ZERO,48,34)
	cyl(Vector3(0,-11,0),17,2,WHITE,true,Vector3.ZERO,32)
	for s in [-1,1]:
		box(Vector3(42*s,-1,0),Vector3(22,2,21),SHALE)
		box(Vector3(43*s,-2.7,0),Vector3(19,1.4,19),NAVY)
		channel(Vector3(35*s,0,0))
	stop_at("Coupling table",Vector3.ZERO)


func _berth(s: int):
	var base := Vector3(0,12,96*s)
	var mark := AZURE if s>0 else CORAL
	box(Vector3(0,11,93*s),Vector3(44,2,34),DECK)
	box(Vector3(0,8.8,93*s),Vector3(40,2.4,32),STEEL)
	box(Vector3(0,6,94*s),Vector3(36,3.2,28),NAVY)
	for d in [-1,1]:
		var foot := Vector3(13.5*d,0,32*s)
		var head := Vector3(13.5*d,12,76*s)
		plank(foot,head,13,1.4,SHALE)
		plank(foot-Vector3.UP*1.4,head-Vector3.UP*1.4,11,1.5,NAVY)
		for t in [-1,1]:
			var side: Vector3 = Vector3.RIGHT*(6.1*t)
			plank(foot+side,head+side,.8,-.35,WHITE)
		box(base+Vector3(d*20,1.2,-5*s),Vector3(4,2.4,14),mark)
		box(base+Vector3(d*21,2,9*s),Vector3(2,4,10),WHITE)
		box(base+Vector3(16*d,2.3,12*s),Vector3(10,4.6,3),WHITE)
		walk_line([base, Vector3(13.5*d,12,95*s),head,foot,Vector3(13.5*d,0,20*s),Vector3.ZERO])
	stop_at("Departure berth" if s>0 else "North customs",base)


func _transfer(p: Vector3, r: float, berth: int):
	var count := 32 if berth else 24
	var span := TAU/count
	var chord := 2*r*tan(.5*span)
	for n in count:
		var a := span*n
		var rad := Vector3(cos(a),sin(a),0)
		var turn := Vector3(0,0,a)
		var mid := p+r*rad
		# Radial YZ cassettes, deep guide trench and a pair of removable cap plates.
		box(mid,Vector3(4.6,chord,6.6),SHALE,true,turn)
		for f in [-1,1]:
			var lip := mid+Vector3(0,0,3.17*f)
			box(lip,Vector3(4.9,chord*.977,1.12),WHITE,false,turn)
			box(lip+rad*1.95,Vector3(.24,chord*.93,1.15),STEEL,false,turn)
			box(lip-rad*1.96,Vector3(.28,chord*.86,1.17),LILAC,false,turn)
			if n%4==0:
				box(lip+rad*.7,Vector3(3.8,1.4,1.5),GOLD,false,turn)
				box(lip+rad*.7,Vector3(2.1,.7,1.54),BLACK,false,turn)
		box(mid-rad*2.3,Vector3(.24,chord*.92,4.9),VIOLET,false,turn)
		box(mid-rad*2.45,Vector3(.14,chord*.78,2.55),LILAC,false,turn)
		box(mid+rad*2.41,Vector3(.45,chord*.9,4.7),PEARL,false,turn)


func _keel_collar(s: int):
	var p := Vector3(XSHIP,-35,48*s)
	hoop(p,18,1.5,STEEL,Vector3.ZERO,true,20)
	for f in [-1,1]:
		hoop(p+Vector3(0,0,1.36*f),18,.34,WHITE,Vector3.ZERO,false,24)
		hoop(p+Vector3(0,0,1.43*f),17.4,.24,ICE,Vector3.ZERO,false,24)
	for j in 10:
		var a := TAU*j/10
		box(p+Vector3(cos(a),sin(a),0)*18,Vector3(4,1.5,4),GOLD,false,Vector3(0,0,a))


func _alignment():
	box(Vector3(0,51,166),Vector3(24,2,24),DECK)
	box(Vector3(0,48.4,166),Vector3(20,3.2,19),NAVY)
	for d in [-1,1]:
		beam(Vector3(20*d,10,106),Vector3(10*d,48,171),1.5,WHITE,true)
		beam(Vector3(18*d,6,-104),Vector3(17*d,6,-144),1.1,WHITE,true)
		beam(Vector3(16*d,7,-104),Vector3(12*d,1,-144),.56,GOLD)
		box(Vector3(11*d,52.7,166),Vector3(2,1.4,24),WHITE)
	stop_at("Alignment cradle",Vector3(0,52,166))


func _pressure_shell():
	# The interrupted arc faces the docking axis. The lower half stays intact.
	var span := TAU/24.
	var chord := 2*HULL_R*tan(span*.5)
	for n in range(-12,12):
		var a := span*n
		var radial := Vector3(cos(a),sin(a),0)
		var rot := Vector3(0,0,a)
		var p := Vector3(XSHIP,2,0)+radial*HULL_R
		if n>=-1 and n<=3: continue
		box(p,Vector3(1.1,chord,118),WHITE,true,rot)
		for j in range(-4,5):
			var strip := p+Vector3(0,0,13*j)
			box(strip+radial*.57,Vector3(.08,chord*.96,12.7),PEARL if (n+j)%3 else DECK,false,rot)
			box(strip+radial*.62,Vector3(.11,chord*.61,.36),STEEL,false,rot)
		for z in [-59,-48,-36,-20,-8,8,20,36,48,59]:
			var rib := p+Vector3(0,0,z)
			box(rib,Vector3(2.5,chord*1.07,1.13),NAVY,false,rot)
			box(rib+radial*1.2,Vector3(.48,chord*1.05,.83),GOLD if abs(z)==48 else STEEL,false,rot)
	box(Vector3(XSHIP,-.6,0),Vector3(36,1.2,118),DECK)
	box(Vector3(-67.5,7.6,0),Vector3(28,1,118),SHALE)
	for z in [-48,-36,-20,-8,8,20,36,48]:
		# The two smaller doors into each service bay line up along the port side.
		box(Vector3(-71,3.55,z),Vector3(7,7.1,.56),WHITE)
		box(Vector3(-80.5,3.55,z),Vector3(3.5,7.1,.56),WHITE)
		box(Vector3(-55,3.55,z),Vector3(15,7.1,.56),WHITE)
		box(Vector3(XSHIP,5.75,z),Vector3(34,2.7,.6),NAVY)
	for s in [-1,1]:
		box(Vector3(-70,3.55,28*s),Vector3(.55,7.1,16),WHITE)
		box(Vector3(-49,3.55,28*s),Vector3(1,7.1,12),WHITE)
		stop_at("Dead letter office" if s>0 else "Dark planetarium",Vector3(-73,0,28*s))
		# A quarter of the hoop rests in the jaws of the repair frame.
		box(Vector3(-46,5.9,48*s),Vector3(5,15,4),GOLD)
		beam(Vector3(-46,12,48*s),Vector3(-32,17,48*s),1.45,STEEL,true)
		beam(Vector3(-46,1,48*s),Vector3(-24,5,48*s),1,WHITE,true)
	box(Vector3(-65,3.5,59),Vector3(35,7,.8),STEEL)
	# Retracted radome below the bow windows and avionics fairing above.
	cyl(Vector3(XSHIP,-8,-71),10,24,WHITE,true,-AXIAL,32,5)
	cyl(Vector3(XSHIP,12,-67),8,16,WHITE,true,-AXIAL,24,3)
	cyl(Vector3(XSHIP,2,68),17,18,NAVY,true,AXIAL,32,14)
	stop_at("Moth airlock",Vector3(-59,0,0))
	stop_at("Flight deck",Vector3(-65,0,-54))
	stop_at("Nursery",Vector3(-65,0,-42))
	stop_at("Mess",Vector3(-65,0,-27))
	stop_at("Sleep bay",Vector3(-65,0,-14))
	stop_at("Sickbay",Vector3(-65,0,14))
	stop_at("Probe shop",Vector3(-65,0,28))
	stop_at("Flywheel room",Vector3(-65,0,42))
	stop_at("Engine telegraph",Vector3(-65,0,54))


func _solar_shop():
	box(Vector3(66,-.8,0),Vector3(33,1.6,36),DECK)
	box(Vector3(70,7,0),Vector3(25,1.2,36),WHITE)
	for s in [-1,1]:
		box(Vector3(70,3.2,s*17),Vector3(25,6.4,1),SHALE)
		box(Vector3(58,3.2,s*12),Vector3(1,6.4,10),WHITE)
		box(Vector3(82,3.2,s*12),Vector3(1,6.4,10),WHITE)
		beam(Vector3(72,0,17*s),Vector3(72,0,104*s),1.5,WHITE,true)
		for j in 3:
			var c := Vector3(123,4,s*(35+j*29))
			var tilt := Vector3(0,0,.20+j*.11)
			beam(Vector3(72,0,c.z),Vector3(90,0,c.z),1.25,STEEL,true)
			box(c,Vector3(84,1,24),NAVY,true,tilt)
	stop_at("Sail workshop",Vector3(64,0,0))


func _coupling_detail():
	for radius in [7,22.7,24.2,28.6,38.4]:
		hoop(Vector3.ZERO,radius,.065 if radius<24 else .14,NAVY if radius!=24.2 else LEMON,AXIAL,false,64)
	for j in 48:
		var a := j*TAU/48
		var out := Vector3(cos(a),0,sin(a))
		var rot := Vector3(0,-a,0)
		box(out*26,Vector3(2.6,.065,.33),GOLD if j%3 else BLACK,false,rot)
		box(out*16,Vector3(11,.035,.05),STEEL,false,rot)
		if absf(out.z)>.26 and absf(out.x)>.56:
			box(out*38+Vector3.UP*.56,Vector3(2,1.12,4.7),WHITE,true,rot)
			box(out*38.87+Vector3.UP*.57,Vector3(.3,.65,3.4),NAVY,false,rot)
			box(out*38+Vector3.UP*1.14,Vector3(.73,.045,3),LILAC,false,rot)
		box(out*33-Vector3.UP*6.1,Vector3(6,3.8,2.1),STEEL,false,rot)
		box(out*36-Vector3.UP*5.4,Vector3(.3,1.4,1.7),GOLD,false,rot)
	for d: int in [-1,1]:
		var p := Vector3(d*35,.045,0)
		for k in 3:
			hoop(p,4.7-k*.43,.13,ICE if k!=1 else BLACK,AXIAL,false,32)
		for k in [-1,1]:
			beam(p+Vector3(-2,0,2*k),p+Vector3(2,0,0),.19,ICE)
		for s: int in [-1,1]:
			var drum := Vector3(25*d,0,s*17)
			cyl(drum+Vector3.UP*1.5,2.75,3,NAVY,true)
			for i in 13:
				cyl(drum+Vector3.UP*(.13+.23*i),2.92,.186,ORANGE if i%4 else GOLD)
			for h in [.12,3.09]:
				cyl(drum+Vector3.UP*h,3.23,.28,WHITE)
			cyl(drum+Vector3.UP*3.26,1.75,.25,BLACK)
			cyl(drum+Vector3.UP*3.5,.76,.48,GOLD)
			var bumper := Vector3(8*d,0,s*29)
			box(bumper+Vector3.UP*1.06,Vector3(5,2.12,2.6),WHITE)
			box(bumper+Vector3.UP*.91,Vector3(5.15,1.3,2.78),NAVY,false)
			box(bumper+Vector3.UP*1.32,Vector3(5.19,.14,2.86),LILAC,false)
			for j in 4:
				box(bumper+Vector3(.9*j-1.4,.79,0),Vector3(.48,.66,2.83),GOLD,false,Vector3(0,0,.32))
		_outfit_berth(d)


func _outfit_berth(s: int):
	var team := AZURE if s>0 else CORAL
	var base := Vector3(0,12,s*96)
	var facing := PI if s>0 else 0.
	for d: int in [-1,1]:
		# Luminous chevrons and restraints run down the two sloping arms.
		var foot := Vector3(13.5*d,0,32*s)
		var up := Vector3(0,12,44*s)
		for i in 9:
			var p := foot+up*((i+.5)/9.)
			for k: int in [-1,1]:
				plank(p+Vector3.RIGHT*(k*2)+Vector3.UP*.03,p-up*.026+Vector3.UP*.03,.36,.03,GOLD,false)
				var edge := p+Vector3.RIGHT*(k*6.1)
				box(edge+Vector3.UP*.52,Vector3(.63,.42,.83),NAVY,false)
				cyl(edge+Vector3.UP*.94,.14,.61,LEMON)
				cyl(edge+Vector3.UP*1.26,.18,.05,BLACK)
				plank(edge+Vector3.RIGHT*k*.32,edge+Vector3.RIGHT*k*.32+up*.086,.15,.08,GOLD,false)
			plank(p+Vector3.UP*.016,p+up*.002,11.5,.02,NAVY,false)
		for k: int in [-1,1]:
			plank(foot+Vector3(5*k,.03,0),foot+up+Vector3(5*k,.03,0),.16,.05,LIGHT,false)
		for j in 8:
			box(base+Vector3(5*d,0,-18*s+j*.48*s),Vector3(1.8,.05,.25),team,false)
		box(base+Vector3(12*d,.01,-4*s),Vector3(.18,.03,25),GOLD,false)
		box(base+Vector3(17*d,.02,-4*s),Vector3(.3,.05,25),PEARL,false)
		box(base+Vector3(16*d,3,10.47*s),Vector3(9,1.8,.21),NAVY,false)
		sign_text(base+Vector3(16*d,3,10.31*s),"BERTH  01" if s>0 else "CUSTOMS",.86,LIGHT,facing)
		# The overhead crane folds outboard of the race line.
		var joint := base+Vector3(20*d,8,3*s)
		cyl(joint-Vector3.UP*2,1.6,8,WHITE,true)
		beam(joint,joint+Vector3(6*d,6,-9*s),1.03,team,true)
		beam(joint+Vector3.UP*2,joint+Vector3(4*d,5,-8*s),.33,GOLD)
		for h in [0,1.65]:
			cyl(joint+Vector3.UP*h,1.68,.45,GOLD)
		var elbow := joint+Vector3(6*d,6,-9*s)
		beam(elbow,elbow+Vector3(-5*d,-3,-8*s),.91,WHITE,true)
		cyl(elbow,1.39,2.63,NAVY,false,FLAT)
		cyl(elbow,1,2.7,GOLD,false,FLAT)
		var grip := elbow+Vector3(-5*d,-3,-8*s)
		beam(grip,grip-Vector3.UP*4,.17,NAVY)
		box(grip-Vector3.UP*4.1,Vector3(2,.55,1.2),GOLD,false)
		for k: int in [-1,1]:
			box(grip+Vector3(k*.81,-4.69,0),Vector3(.33,1,.88),STEEL,false)
		# Three lower hardpoints along the rail.
		for k in 3:
			var rail := base+Vector3(19.9*d,2.4,-10*s+4*k*s)
			box(rail,Vector3(3.7,.53,3.5),WHITE,false)
			box(rail+Vector3.UP*.31,Vector3(3,.11,.59),ICE,false)
		# Coupling indicators at the alignment cradle.
		if s>0:
			for k in 6:
				box(Vector3(8*d,52,156+4*k),Vector3(.42,.04,2),LEMON,false)
				cyl(Vector3(11*d,53.8,156+4*k),.17,.93,LILAC)
			box(Vector3(11*d,53,166),Vector3(2.2,.44,24.2),GOLD,false)
	for j in range(-5,6):
		box(base+Vector3(j,0,-19*s),Vector3(.54,.06,1.47),GOLD,false,Vector3(0,.52,0))
	# Handled freight, with the open carrier facing the aisle.
	if s>0:
		_suit_cart(Vector3(-16,12,86))
		for j in 3:
			crate(Vector3(16,12,83+2.3*j),2.1,ORANGE if j else WHITE)
		crate(Vector3(16,14.1,83),1.66,GOLD)
		var pet := Vector3(15.8,14.1,86.8)
		box(pet+Vector3.UP*.04,Vector3(1.05,.08,.89),MINT,false)
		for k: int in [-1,1]:
			box(pet+Vector3(k*.5,.27,0),Vector3(.07,.52,.89),MINT,false)
			orb(pet+Vector3(.1*k,.75,0),Vector3(.15,.47,.14),PEARL)
			orb(pet+Vector3(.1*k,.76,.04),Vector3(.075,.37,.07),CORAL)
		orb(pet+Vector3.UP*.28,Vector3(.6,.43,.47),PEARL)
		orb(pet+Vector3(0,.53,.1),Vector3(.48,.4,.4),PEARL)
		for k: int in [-1,1]:
			orb(pet+Vector3(.1*k,.55,.28),Vector3.ONE*.066,BLACK)
		orb(pet+Vector3(0,.49,.3),Vector3.ONE*.058,CORAL)
	else:
		console_panel(Vector3(-16,12,-87),PI,AZURE)
		_dish(Vector3(-19.8,15,-87),2.4)
		_dish(Vector3(-16,13.055,-87.33),.113)
		for j in 3:
			_bottle(Vector3(16,12,-86+j*1.61),.71,team)
		crate(Vector3(16,12,-88),1.5,DECK)


func _dish(p: Vector3, s: float):
	cyl(p+Vector3.UP*s*.64,s*.31,s*1.28,STEEL)
	cyl(p+Vector3.UP*s*1.3,s*.4,s*.2,NAVY)
	cyl(p+Vector3.UP*s*1.66,s*.42,s*.64,WHITE,false,Vector3.ZERO,24,s*1.61)
	cyl(p+Vector3.UP*s*2,s*1.54,s*.045,PEARL,false,Vector3.ZERO,24)
	var tip := p+Vector3.UP*s*3.6
	for j in 3:
		var dir := Vector3(cos(TAU*j/3),0,sin(TAU*j/3))
		beam(p+(dir*1.36+Vector3.UP*2)*s,tip,.035*s,STEEL)
	orb(tip,Vector3.ONE*.33*s,GOLD)
	beam(tip,tip+Vector3.UP*s*.62,.046*s,WHITE)


func _bottle(p: Vector3, r: float, tint: String):
	cyl(p+Vector3.UP*1.9*r,r,3.8*r,tint,true)
	orb(p+Vector3.UP*3.8*r,Vector3(2,1.33,2)*r,tint)
	cyl(p+Vector3.UP*4.55*r,.36*r,.38*r,STEEL)
	cyl(p+Vector3.UP*4.87*r,.42*r,.28*r,GOLD)
	for y in [.12,.52,2.8,3.68]:
		cyl(p+Vector3.UP*y*r,r*1.04,r*.21,NAVY)
	box(p+Vector3(0,1.9,1)*r,Vector3(.95,1.3,.1)*r,PEARL,false)
	box(p+Vector3(0,2.18,1.07)*r,Vector3(.74,.27,.08)*r,ORANGE,false)


func _suit_cart(p: Vector3):
	box(p+Vector3.UP*.35,Vector3(3.15,.43,1.62),GOLD)
	for d: int in [-1,1]:
		for s: int in [-1,1]:
			cyl(p+Vector3(1.22*d,.24,.69*s),.24,.26,BLACK,false,AXIAL)
		_bottle(p+Vector3(1.12*d,.57,0),.34,WHITE)
		beam(p+Vector3(.56*d,.4,-.53),p+Vector3(.56*d,2.92,-.53),.067,STEEL)
		orb(p+Vector3(.42*d,1.66,0),Vector3(.22,.79,.26),WHITE,false,Vector3(0,0,d*.26))
		box(p+Vector3(.21*d,1.04,0),Vector3(.32,.96,.44),WHITE,false)
		box(p+Vector3(.21*d,.66,.01),Vector3(.34,.25,.51),NAVY,false)
	box(p+Vector3.UP*1.77,Vector3(.76,.69,.56),WHITE,false)
	box(p+Vector3(0,1.74,.28),Vector3(.43,.35,.12),ORANGE,false)
	orb(p+Vector3.UP*2.42,Vector3(.73,.77,.76),PEARL)
	orb(p+Vector3(0,2.43,.23),Vector3(.66,.52,.53),BLACK)
	orb(p+Vector3(-.14,2.51,.46),Vector3(.18,.062,.057),ICE)
	beam(p+Vector3(-.56,2.9,-.53),p+Vector3(.56,2.9,-.53),.072,GOLD)

func _hull_fittings():
	# A row of orange expansion joints is visible in section from the dock.
	for s: int in [-1,1]:
		var segment := Vector3(-49,0,33.5*s)
		box(segment-Vector3.UP*1.42,Vector3(4,1.33,51),NAVY)
		box(segment-Vector3.UP*1.38,Vector3(4.18,.34,50),GOLD,false)
		for y in [7.2,8.1]:
			beam(Vector3(-53.5,y,8*s),Vector3(-53.5,y,59*s),.35,ORANGE)
		for i in 18:
			var z := (9.4+i*2.8)*s
			beam(Vector3(-54,7.8,z),Vector3(-56,16,z+1.9*s),.23,STEEL)
			beam(Vector3(-49,-1,z),Vector3(-52,-8,z),.16,PEARL)
			box(Vector3(-46.89,-.66,z),Vector3(.2,.15,1.74),LIGHT,false)
		# Two independent drive clusters, with vernier engines below.
		_thruster(Vector3(XSHIP+7.4*s,6,76),6.3)
		_thruster(Vector3(XSHIP+5.6*s,-5,76),4.4)
		var fin := Vector3(XSHIP+14*s,10,67)
		box(fin,Vector3(1.58,15,23),WHITE,true,Vector3(-.41,0,-s*.25))
		box(fin+Vector3(.94*s,0,0),Vector3(.18,15,4),ORANGE,false,Vector3(-.41,0,-s*.25))
		beam(Vector3(-66+8*s,0,-59),Vector3(-66+11*s,8,-59),.65,WHITE,true)
		beam(Vector3(-65+4*s,0,-59),Vector3(-65+5*s,6,-59),.22,NAVY)
		box(Vector3(-65+s*12,1.86,-59),Vector3(8,4,.5),NAVY)
		cyl(Vector3(-65+5*s,-6,-82),1.74,7,STEEL,true,AXIAL)
		cyl(Vector3(-65+5*s,-6,-86),1.05,1.1,ICE,false,AXIAL)
		beam(Vector3(-65+5*s,-6,-86),Vector3(-65+5*s,-6,-94),.18,PEARL)
		box(Vector3(XSHIP+2.14*s,.021,0),Vector3(.16,.045,117),GOLD,false)
		box(Vector3(XSHIP+2.31*s,.021,0),Vector3(.08,.043,117),NAVY,false)
		for j in range(-11,12):
			var z := 4.9*j
			box(Vector3(-65+s*2.9,.01,z),Vector3(.8,.03,.35),NAVY,false)
			box(Vector3(-65+s*1.6,7,z),Vector3(.5,.23,4.2),NAVY,false)
			box(Vector3(-65+s*1.6,6.83,z),Vector3(.29,.13,3.9),LIGHT,false)
			box(Vector3(-65+s*11,6.97,z),Vector3(4,.24,.39),LIGHT,false)
	cyl(Vector3(XSHIP,2,60),17.65,2,WHITE,false,AXIAL,32)
	for z in [62,65,71,74]:
		cyl(Vector3(XSHIP,2,z),17.3-(z-59)*.161,.84,GOLD if z==62 else STEEL,false,AXIAL,32)
	orb(Vector3(XSHIP,-8,-83),Vector3(10,10,13),NAVY)
	box(Vector3(-65,.44,-59),Vector3(19,.9,.6),WHITE)
	box(Vector3(-65,.98,-59),Vector3(19,.16,.61),GOLD,false)
	_dish(Vector3(-65,20,-29),3.7)
	for j in 6:
		var p := Vector3(-65+1.88*(j-2),19,22)
		cyl(p+Vector3.UP*2,.53,5,NAVY)
		beam(p+Vector3.UP*4,p+Vector3.UP*(9+j*1.46),.112,WHITE)
		orb(p+Vector3.UP*(9+j*1.46),Vector3.ONE*.44,LEMON)
	box(Vector3(-51,11.1,0),Vector3(2,5,19),BLACK)
	box(Vector3(-51,8.52,0),Vector3(2.1,.25,19),GOLD,false)
	sign_text(Vector3(-49.96,11.24,0),"M O T H   /   07",1.68,LIGHT,PI/2)
	for s: int in [-1,1]:
		beam(Vector3(-52,11,s*8),Vector3(-57,16,s*8),.67,WHITE,true)
		beam(Vector3(-51,4,s*5),Vector3(-51,9,s*8),.44,STEEL)
		box(Vector3(-51,2,s*5),Vector3(1.4,4,1.4),WHITE)
		box(Vector3(-50.24,2,s*5),Vector3(.15,3.6,.41),ICE,false)
		for k in 3:
			_suit_cart(Vector3(-70 if k==0 else -64+k*4.8,0,6.5*s))
		for k in 3:
			locker(Vector3(-80,0,(1.47*k+.735)*s),PI/2,STEEL)
		_bottle(Vector3(-76.5,0,5.1*s),.84,ORANGE)
	var labels := ["BRIDGE","NURSERY","MESS","BUNKS","LOCK","SICKBAY","PROBES","POWER","DRIVE"]
	var cut := [-48,-36,-20,-8,8,20,36,48]
	for j in 8:
		var z: int = cut[j]
		var tint: String = [ICE,MINT,GOLD,LILAC,ICE,CORAL,GOLD,ORANGE][j]
		for d: int in [-1,1]:
			var centre := Vector3(-65,0,z)
			box(centre+Vector3(2.58*d,2.26,0),Vector3(.46,4.52,.82),NAVY,false)
			box(centre+Vector3(2.56*d,2.57,0),Vector3(.16,3,.87),tint,false)
			box(centre+Vector3(2*d,4.12,0),Vector3(1.42,.43,.78),NAVY,false,Vector3(0,0,-d*.75))
			box(centre+Vector3(6*d,1.22,0),Vector3(5,.48,.65),VIOLET,false)
			box(centre+Vector3(6*d,1.62,0),Vector3(5,.16,.66),tint,false)
			sign_text(centre+Vector3(0,5.62,.34*d),labels[j if d>0 else j+1],.72,LIGHT,0 if d>0 else PI)
			for i in 3:
				box(centre+Vector3(5.4*d+.53*i,3.1,0),Vector3(.31,1.25,.61),STEEL,false,Vector3(0,0,-.31))
		box(Vector3(-76.6,3.62,z),Vector3(4.68,2.05,.64),NAVY)
		box(Vector3(-76.6,2.65,z),Vector3(2.4,.11,.68),LEMON,false)
		box(Vector3(-47.2,3.5,z),Vector3(1,7,1.07),STEEL)
		box(Vector3(-46.67,4,z),Vector3(.12,4.4,.61),tint,false)


func _thruster(p: Vector3, r: float):
	cyl(p+Vector3.BACK*r*.61,r,1.4*r,STEEL,true,AXIAL,24,r*.55)
	cyl(p+Vector3.BACK*r*1.89,r*.55,1.23*r,SHALE,true,AXIAL,24,r*1.11)
	for j in 16:
		var a := TAU*j/16
		var rad := Vector3(cos(a),sin(a),0)
		beam(p+rad*r*.99,p+rad*r*.64+Vector3.BACK*r*1.32,.18,GOLD)
		beam(p+rad*r*.64+Vector3.BACK*r*1.32,p+rad*r*1.11+Vector3.BACK*r*2.48,.12,PEARL)
	for n in 4:
		cyl(p+Vector3.BACK*r*(2.52+.032*n),r*(1.13-.25*n),.34,[NAVY,LILAC,BLACK,ICE][n],false,AXIAL,24)
	hoop(p+Vector3.BACK*r*2.49,r*1.11,.19,WHITE)
	hoop(p+Vector3.BACK*r*1.31,r*.68,.27,ORANGE)


func _accommodation():
	for s: int in [-1,1]:
		_pilot_station(Vector3(XSHIP+s*3.14,0,-56.8),false)
		_pilot_station(Vector3(XSHIP+s*8.28,0,56),true)
		console_panel(Vector3(XSHIP+12*s,0,-56.7),0,STEEL)
		for j in 3:
			_plant_tray(Vector3(XSHIP+1.1+s*7.25,0,-45.15+3*j),j==1 and s>0)
		_bottle(Vector3(-49.42,0,-42.5+s*2.5),.93,MINT)
		for j in 3:
			_bunk(Vector3(-72 if s<0 else -55,0,-17.49+3.42*j),j if s<0 else j+3)
		for j in 4:
			locker(Vector3(-74.5 if s<0 else -50,0,-16.4+1.33*j),s*PI/2,AZURE if s<0 else VIOLET)
		_mess_table(Vector3(-59,0,-28+s*4),s>0)
		# Hide the service hatches from the central passage.
		box(Vector3(-77.4 if s<0 else -74,1.88,42*s),Vector3(.31,3.76,7.85),STEEL)
		box(Vector3(-74,1.88,14*s),Vector3(.31,3.76,7.85),STEEL)
		# Worktop and drinks dispensers along the wardroom partition.
		var p := Vector3(-68.89,0,-28+s*3)
		box(p+Vector3.UP*.52,Vector3(1.21,1.04,5),NAVY)
		box(p+Vector3.UP*1.07,Vector3(1.36,.11,5.1),PEARL,false)
		for j in 4:
			var spout := p+Vector3(-.18,1.55,j-1.5)
			box(spout,Vector3(.64,.84,.86),WHITE,false)
			box(spout+Vector3(.37,.02,0),Vector3(.12,.57,.64),BLACK,false)
			box(spout+Vector3(.47,.25,0),Vector3(.2,.18,.1),GOLD,false)
			cyl(spout+Vector3(.52,-.31,0),.11,.23,MINT)
			box(spout+Vector3(.2,-.94,0),Vector3(.93,.67,.9),STEEL,false)
		var counter := Vector3(-52,0,-28+s*3)
		box(counter+Vector3.UP*.56,Vector3(2,1.12,5.22),WHITE)
		for k in 4:
			cyl(counter+Vector3(0,1.23,k-1.5),.38,.22,NAVY)
			cyl(counter+Vector3(0,1.4,k-1.5),.34,.14,GOLD)
	_chart_table(Vector3(-56.4,0,-52.3))
	_planetarium()
	# The folded glider sits above the port instrument hood.
	var gp := Vector3(-68.16,1.79,-57.05)
	for d: int in [-1,1]:
		plank(gp+Vector3(0,.1,-.31),gp+Vector3(.19*d,0,.22),.19,.024,GOLD,false)
		beam(gp+Vector3(0,.1,-.31),gp+Vector3(.02*d,-.05,.2),.028,ORANGE)


func _pilot_station(p: Vector3, aft: bool):
	var d := -1 if aft else 1
	var yaw := PI if aft else 0.
	console_panel(p,yaw,NAVY)
	for j: int in [-1,1]:
		console_panel(p+Vector3(1.7*j,0,.4*d),yaw-j*d*.5,STEEL)
		var grip := p+Vector3(j*.47,1.22,d*.63)
		beam(grip-Vector3(0,.18,d*.25),grip,.038,STEEL)
		beam(grip-Vector3.RIGHT*.11,grip+Vector3.RIGHT*.11,.067,CORAL)
	var seat := p+Vector3.BACK*d*1.49
	cyl(seat+Vector3.UP*.31,.46,.62,BLACK,true)
	box(seat+Vector3.UP*.71,Vector3(.91,.22,.89),ORANGE,false)
	box(seat+Vector3(0,1.28,.42*d),Vector3(.93,1.28,.22),NAVY,false)
	box(seat+Vector3(0,1.84,.46*d),Vector3(.6,.47,.34),ORANGE,false)
	for k: int in [-1,1]:
		beam(seat+Vector3(k*.31,1.72,.27*d),seat+Vector3(0,.92,.17*d),.063,GOLD)
		box(seat+Vector3(k*.5,1,0),Vector3(.12,.19,.8),STEEL,false)


func _plant_tray(p: Vector3, watch: bool):
	box(p+Vector3.UP*.51,Vector3(6.5,1,2.3),WHITE)
	box(p+Vector3.UP*1.05,Vector3(6.24,.23,2.18),NAVY,false)
	for d: int in [-1,1]:
		beam(p+Vector3(3*d,0,0),p+Vector3(3*d,3.2,0),.081,GOLD)
		beam(p+Vector3(-3,.56,d*1.19),p+Vector3(3,.56,d*1.19),.097,STEEL)
	box(p+Vector3.UP*3.19,Vector3(6.5,.2,.78),STEEL,false)
	box(p+Vector3.UP*3.05,Vector3(6.17,.12,.71),LILAC,false)
	for k in 6:
		var stem := p+Vector3(k-2.5,1.19,0)
		cyl(stem,.39,.23,ORANGE)
		beam(stem,stem+Vector3.UP*.86,.034,MINT)
		for n in 7:
			var a := n*2.4
			var leaf := stem+Vector3(cos(a)*.24,.29+.082*n,sin(a)*.24)
			orb(leaf,Vector3(.78,.14,.34),"3bab71" if n%2 else "c2ea51",false,Vector3(0,-a,.4))
		var fruit := stem+Vector3(0,1.08,0)
		orb(fruit,Vector3(.49,.45,.52),ORANGE)
		if watch and k==0:
			for d: int in [-1,1]:
				orb(fruit+Vector3(-.2,.05,.1*d),Vector3.ONE*.145,PEARL)
				orb(fruit+Vector3(-.265,.065,.1*d),Vector3.ONE*.059,BLACK)
				var tip := fruit+Vector3(.05,.57,.23*d)
				beam(fruit,tip,.024,MINT)
				orb(tip,Vector3.ONE*.12,LEMON)

func _bunk(p: Vector3, j: int):
	var tint: String = [MINT,VIOLET,AZURE,ORANGE,CORAL,STEEL][j]
	var d := 1 if j<3 else -1
	box(p+Vector3(0,1.84,0),Vector3(1.61,3.68,3.1),NAVY)
	for n in 2:
		var bed := p+Vector3(.51*d,1.68*n,0)
		box(bed+Vector3.UP*.96,Vector3(.66,1.36,2.84),BLACK,false)
		box(bed+Vector3.UP*.36,Vector3(.91,.26,2.76),PEARL,false)
		box(bed+Vector3(0,.52,.47),Vector3(.96,.17,1.71),tint,false)
		box(bed+Vector3(0,.6,-.98),Vector3(.87,.22,.46),WHITE,false,Vector3(.22,0,0))
		box(bed+Vector3.UP*1.58,Vector3(.78,.061,2.37),LIGHT,false)
		box(bed+Vector3(.46*d,.69,.72),Vector3(.054,.13,1.36),STEEL,false)
		box(bed+Vector3(.47*d,.69,.59),Vector3(.061,.15,.12),GOLD,false)
	for t: int in [-1,1]:
		beam(p+Vector3(d,0,t*.26-.42),p+Vector3(d,2.48,t*.26-.42),.042,GOLD)
	for k in 7:
		box(p+Vector3(d,.23+.35*k,-.42),Vector3(.09,.06,.52),PEARL,false)
	if j==1:
		var sock := p+Vector3(1.09,1.17,-.42)
		box(sock,Vector3(.12,.39,.17),CORAL,false)
		box(sock+Vector3(.075,-.18,.03),Vector3(.23,.13,.17),CORAL,false)
		box(sock+Vector3.UP*.177,Vector3(.13,.08,.18),PEARL,false)


func _mess_table(p: Vector3, egg: bool):
	box(p+Vector3.UP*.84,Vector3(5,.18,1.84),WHITE)
	for s: int in [-1,1]:
		box(p+Vector3(1.83*s,.4,0),Vector3(.25,.8,1.57),STEEL,false)
		for j in 3:
			var q := p+Vector3(1.64*j-1.64,0,s*1.49)
			cyl(q+Vector3.UP*.24,.144,.48,STEEL)
			cyl(q+Vector3.UP*.48,.36,.12,ORANGE)
			var tray := q+Vector3(0,.97,-1.03*s)
			box(tray,Vector3(1.21,.06,.78),NAVY,false)
			cyl(tray+Vector3(.4,.17,0),.114,.31,GOLD)
			cyl(tray+Vector3(.4,.33,0),.095,.021,BLACK)
			cyl(tray+Vector3(-.18,.062,0),.317,.068,PEARL)
			if egg and j==0 and s>0:
				orb(tray+Vector3(-.22,.14,0),Vector3(.36,.06,.43),LIGHT)
				orb(tray+Vector3(-.22,.18,0),Vector3(.18,.14,.18),GOLD)
				for k in 9:
					var a := -1.+k*.25
					orb(tray+Vector3(-.22+.31*cos(a),.133,.31*sin(a)),Vector3(.094,.084,.122),ORANGE)
			else:
				box(tray+Vector3(-.11,.14,0),Vector3(.31,.09,.25),GOLD,false)


func _chart_table(p: Vector3):
	cyl(p+Vector3.UP*.44,.69,.88,NAVY,true)
	cyl(p+Vector3.UP*.93,1.89,.15,STEEL,true,Vector3.ZERO,32)
	cyl(p+Vector3.UP*1.02,1.81,.06,BLACK,false,Vector3.ZERO,32)
	for j in 4:
		hoop(p+Vector3.UP*1.06,.4+.37*j,.015,ICE,AXIAL,false,28)
		orb(p+Vector3(cos(1.81*j)*(.4+.37*j),1.09,sin(1.81*j)*(.4+.37*j)),Vector3.ONE*.17,GOLD)
	for j in 24:
		var a := TAU*j/24.
		box(p+Vector3(1.7*cos(a),1.061,1.7*sin(a)),Vector3(.14,.03,.052),PEARL,false,Vector3(0,-a,0))


func _planetarium():
	var at := Vector3(-76,0,-28)
	_chart_table(at)
	var centre := at+Vector3.UP*3
	orb(centre,Vector3.ONE*1.44,LEMON)
	beam(at+Vector3.UP,centre,.09,GOLD)
	for n in 5:
		var radius := 1.2+n*.67
		hoop(centre,radius,.018,STEEL,AXIAL,false,32)
		rotate_detail(centre,Vector3(0,.29/(1.+n*.75),0))
		var star := centre+Vector3(cos(n*2.2),0,sin(n*2.2))*radius
		orb(star,Vector3.ONE*(.32+.1*n),[CORAL,MINT,AZURE,VIOLET,GOLD][n])
		if n==4:
			hoop(star,.61,.064,LEMON,Vector3(.94,0,.3),false,24)
			hoop(star,.81,.037,GOLD,Vector3(.94,0,.3),false,24)
		fixed_detail()
	for s: int in [-1,1]:
		desk(Vector3(-79,0,-28+s*5.6),PI/2,STEEL)
		chair(Vector3(-78.1,0,-28+s*5.6),-PI/2,ORANGE)
		for j in 4:
			box(Vector3(-78.91,.814+.02*j,-28+s*5.6+j*.11),Vector3(.55,.02,.71),PEARL,false,Vector3(0,j*.3,0))
	# A pinhole star chart hides the bare pressure shell.
	box(Vector3(-81.22,3.5,-28),Vector3(.4,6.91,15.4),BLACK)
	for j in 130:
		var h := 3.46+3.23*cos(j*1.23)
		orb(Vector3(-80.97,h,-28+7.34*sin(j*9.1)),Vector3.ONE*(.044+.079*absf(cos(j))),LIGHT if j%4 else ICE)
	sign_text(Vector3(-80.94,5.71,-28),"OUR  FIRST  SKY",.61,LIGHT,PI/2)


func _work_deck():
	for s: int in [-1,1]:
		_medical(Vector3(-65+6*s,0,14),s>0)
		_flywheel(Vector3(-65+6*s,0,42),s)
		for j in 3:
			if s>0: crate(Vector3(-51.3,0,50+j*2.35),1.96,STEEL if j%2 else ORANGE)
			else: _bottle(Vector3(-79,0,51+j*2.4),1.,MINT if j==0 else STEEL)
		_probe_arm(Vector3(-54,0,28+s*5.2),s)
		crate(Vector3(-68.38,0,28+5*s),1.58,GOLD)
		crate(Vector3(-68.38,0,28+3*s),1.58,WHITE)
		crate(Vector3(-68.38,1.58,28+4*s),1.58,STEEL)
	_probe(Vector3(-55,0,28))
	_post_room()


func _medical(p: Vector3, occupied: bool):
	box(p+Vector3.UP*.48,Vector3(1.78,.96,3.84),MINT)
	box(p+Vector3.UP*1.04,Vector3(1.84,.18,3.92),WHITE,false)
	box(p+Vector3(0,1.22,-1.32),Vector3(1.14,.19,.67),DECK,false,Vector3(.23,0,0))
	hoop(p+Vector3(0,1.23,-1.26),1.26,.31,WHITE)
	hoop(p+Vector3(0,1.23,-.981),1.23,.088,ICE)
	console_panel(p+Vector3(0,0,-3.91),0,WHITE)
	var cabinet := p+Vector3(2.35,0,0)
	box(cabinet+Vector3.UP*1.18,Vector3(.88,2.36,3.2),WHITE)
	for k in 6:
		box(cabinet+Vector3(0,.21+.31*k,0),Vector3(.99,.28,3.05),STEEL,false)
		box(cabinet+Vector3(0,.21+.31*k,0),Vector3(1.08,.045,.62),PEARL,false)
	for k in 7:
		cyl(cabinet+Vector3(0,2.54,k*.42-1.25),.14,.36,MINT)
		cyl(cabinet+Vector3(0,2.75,k*.42-1.25),.15,.085,GOLD)
	if not occupied: return
	var at := p+Vector3.UP*1.31
	box(at,Vector3(.65,.38,.84),AZURE,false)
	box(at+Vector3(0,.11,-.74),Vector3(.62,.45,.49),STEEL,false)
	for d: int in [-1,1]:
		box(at+Vector3(.14*d,.35,-.76),Vector3(.14,.06,.099),ICE,false)
		cyl(at+Vector3(.49*d,0,0),.12,.68,GOLD,false,AXIAL)
		orb(at+Vector3(.49*d,0,.38),Vector3.ONE*.28,STEEL)
		cyl(at+Vector3(.17*d,0,.86),.12,.93,NAVY,false,AXIAL)
		box(at+Vector3(.17*d,.12,1.37),Vector3(.27,.48,.26),ORANGE,false)
	for k in 5:
		cyl(at+Vector3(.17,0,.64+.11*k),.155,.095,PEARL,false,AXIAL)


func _flywheel(p: Vector3, s: int):
	box(p+Vector3.UP*.69,Vector3(4.7,1.38,6.3),NAVY)
	cyl(p+Vector3.UP*3.54,2.84,3.4,STEEL,true,FLAT,32)
	for d: int in [-1,1]:
		var rotor := p+Vector3(d*1.9,3.54,0)
		hoop(rotor,2.62,.22,ORANGE,Vector3(0,PI/2,0))
		cyl(rotor,.8,.65,BLACK,false,FLAT)
		cyl(rotor,.46,.79,ICE,false,FLAT)
		rotate_detail(rotor,Vector3(s*.7,0,0))
		for k in 14:
			var a := TAU*k/14
			var rad := Vector3(0,cos(a),sin(a))
			box(rotor+rad*1.57,Vector3(.21,1.83,.26),PEARL if k%2 else GOLD,false,Vector3(a,0,0))
		fixed_detail()
		for k in 7:
			box(rotor+Vector3(d*.38,-2.42+.8*k,0),Vector3(.12,.1,5.2),NAVY,false)
		var pipe := p+Vector3(0,3.4,d*3.83)
		beam(pipe,pipe+Vector3.UP*3.71,.37,ORANGE)
		beam(pipe,pipe-Vector3.BACK*d*1.22,.37,ORANGE)
		cyl(pipe,.52,1.09,NAVY)
		cyl(pipe,.59,.42,LEMON)
	console_panel(p+Vector3(0,0,5),PI,NAVY)


func _probe_arm(p: Vector3, s: int):
	var elbow := p+Vector3(-2.3,4.9,-s)
	var wrist := p+Vector3(-.4,3.86,-3*s)
	cyl(p+Vector3.UP*.5,1.01,1,GOLD,true)
	beam(p+Vector3.UP,elbow,.32,ORANGE,true)
	beam(elbow,wrist,.25,GOLD)
	for q: Vector3 in [elbow,wrist]:
		cyl(q,.51,1.03,STEEL,false,AXIAL)
		cyl(q,.33,1.05,GOLD,false,AXIAL)
	for d: int in [-1,1]:
		beam(wrist,wrist+Vector3(.52*d,-.73,0),.081,PEARL)
		beam(wrist+Vector3(.52*d,-.73,0),wrist+Vector3(.52*d,-1.16,0),.081,STEEL)


func _probe(p: Vector3):
	box(p+Vector3.UP*.42,Vector3(5.5,.84,3.2),SHALE)
	cyl(p+Vector3.UP*1.84,1.1,3.62,ORANGE,true,FLAT,12)
	for s: int in [-1,1]:
		cyl(p+Vector3(1.71*s,1.84,0),1.16,.43,WHITE,false,FLAT)
		cyl(p+Vector3(2.09*s,1.84,0),.83,.47,NAVY,false,FLAT)
		cyl(p+Vector3(2.34*s,1.84,0),.59,.05,ICE,false,FLAT)
		box(p+Vector3(0,1.76,1.92*s),Vector3(2.7,.1,1.85),AZURE,false)
		for j in 6:
			box(p+Vector3(.51*j-1.27,1.83,1.92*s),Vector3(.038,.06,1.86),GOLD,false)
	_dish(p+Vector3.UP*2.72,.75)

func _post_room():
	box(Vector3(-80.3,2.6,28),Vector3(1.3,5.2,13.51),NAVY)
	for j in 11:
		box(Vector3(-79.55,2.6,21.45+1.31*j),Vector3(.41,5.2,.12),GOLD,false)
	for i in 7:
		box(Vector3(-79.58,.14+.82*i,28),Vector3(.46,.1,13.3),DECK,false)
		for j in 10:
			if (j*3+i)%5==0 or i==6: continue
			var p := Vector3(-79.28,.32+.82*i,22.1+1.31*j)
			box(p,Vector3(.53,.31,.89),PEARL if i%3 else ORANGE,false)
			box(p+Vector3(.1,0,0),Vector3(.38,.35,.094),GOLD,false)
	for s: int in [-1,1]:
		desk(Vector3(-71.24,0,28+s*4),-PI/2,ORANGE)
		chair(Vector3(-72.4,0,28+s*4),PI/2,AZURE)
		crate(Vector3(-77.44,0,28+s*4.81),1.07,GOLD)
		crate(Vector3(-77.44,1.07,28+s*4.81),.88,PEARL)
		for k in 5:
			box(Vector3(-71.28,.83+.034*k,28+s*4+.4),Vector3(.42,.04,.55),PEARL,false,Vector3(0,k*.18,0))
	var letter := Vector3(-79,1.86,28)
	box(letter,Vector3(.14,1.34,2.22),PEARL,false)
	for s: int in [-1,1]:
		beam(letter+Vector3(.09,.62,1.04*s),letter+Vector3(.09,-.11,0),.029,STEEL)
		orb(letter+Vector3(.15,.03,.102*s),Vector3(.08,.36,.23),CORAL,false,Vector3(s*.74,0,0))
	sign_text(letter+Vector3(.1,-.44,0),"HOME",.23,NAVY,PI/2)
	sign_text(Vector3(-70.36,3.26,28),"RETURN TO SENDER",.52,LIGHT,-PI/2)


func _sail_detail():
	for s: int in [-1,1]:
		for k in 3:
			var centre := Vector3(123,4,s*(35+k*29))
			var tilt := Vector3(0,0,.20+k*.11)
			var frame := Basis.from_euler(tilt)
			# Large individual cells, foil on the reverse, hinge seams on both faces.
			for i in 10:
				for j in 4:
					var p := centre+frame*Vector3(8.24*i-37.08,.55,5.75*j-8.625)
					box(p,Vector3(7.97,.12,5.47),AZURE if (i+j)%3 else VIOLET,false,tilt)
					box(p-frame.y*1.11,Vector3(7.97,.1,5.47),STEEL if (i+j)%3 else AZURE,false,tilt)
			for i in 41:
				var a := centre+frame.x*(2.06*i-41.2)
				box(a,Vector3(.072,1.31,23),GOLD if i%4==0 else PEARL,false,tilt)
			for d: int in [-1,1]:
				box(centre+frame.z*d*11.91,Vector3(84,1.54,.52),PEARL,false,tilt)
				box(centre+frame.x*d*41.69,Vector3(.67,1.54,24),GOLD,false,tilt)
			var joint := Vector3(72,0,centre.z)
			cyl(joint,3.15,6.2,STEEL,true,AXIAL)
			for j in 6:
				cyl(joint+Vector3(0,0,j-2.5),3.3,.31,GOLD if j%2 else NAVY,false,AXIAL)
			beam(joint,centre-frame.x*40,.92,WHITE,true)
			for d: int in [-1,1]:
				beam(joint+Vector3(0,0,8*d),centre-frame.x*41+Vector3(0,0,10*d),.32,GOLD)
		beam(Vector3(66,-2,s*14),Vector3(66,-2,s*103),.53,GOLD)
		for k in 10:
			var a := Vector3(66,-2,s*(15+k*8.8))
			beam(a,Vector3(72,0,a.z),.35,PEARL)
			beam(a,Vector3(72,0,a.z+8.8*s),.27,STEEL)
		var room := Vector3(70,0,11*s)
		box(room+Vector3.UP*.54,Vector3(9,1.08,5.1),WHITE)
		box(room+Vector3.UP*1.15,Vector3(8.8,.14,4.97),NAVY,false)
		for j in 8:
			for k in 4:
				box(room+Vector3(j*1.08-3.78,1.27,1.2*k-1.8),Vector3(1,.1,1.11),AZURE,false)
		for j in 5:
			box(room+Vector3(1.56*j-3.12,.58,0),Vector3(.13,.61,5.19),ORANGE,false)
		if s>0:
			var stars := [Vector2(-3,1),Vector2(-1.7,.8),Vector2(-.83,.1),Vector2(.35,-.35),Vector2(.98,-1.72),Vector2(2.62,-1.27),Vector2(2.47,.18)]
			for k in 7:
				var pt := room+Vector3(stars[k].x,1.43,stars[k].y)
				orb(pt,Vector3.ONE*.22,LIGHT)
				if k>0:
					beam(room+Vector3(stars[k-1].x,1.43,stars[k-1].y),pt,.018,ICE)
		else:
			for j in 10:
				box(room+Vector3(-2+.39*j,1.62,0),Vector3(.52,.1,3.42),GOLD,false,Vector3(0,0,.58 if j%2 else -.58))
		console_panel(room+Vector3(-8,0,0),PI/2,WHITE)
		chair(room+Vector3(-6.9,0,0),PI/2,ORANGE)
		_probe_arm(room+Vector3(8,0,1.5*s),s)
		for k in 5:
			lamp(room+Vector3(k*5-10,6.26,0),LIGHT)
		box(Vector3(57.4,3.9,s*12),Vector3(.36,3.3,9),NAVY,false)
		sign_text(Vector3(57.18,4,12*s),"SAIL LAB" if s>0 else "PV  /  07",.85,LEMON,-PI/2)
		box(Vector3(69,7.88,14*s),Vector3(21,.55,5),STEEL)
		for k in 3:
			var motor := Vector3(63+6*k,8.62,14*s)
			cyl(motor,2.29,.95,NAVY,true)
			hoop(motor+Vector3.UP*.44,2.15,.18,GOLD,AXIAL)
			rotate_detail(motor,Vector3(0,1.33*s,0))
			for j in 6:
				var a := TAU*j/6.
				box(motor+Vector3(cos(a),.53,sin(a)),Vector3(1.87,.12,.59),STEEL,false,Vector3(0,-a,.13))
			fixed_detail()
			cyl(motor+Vector3.UP*.63,.56,.19,WHITE)
	_dish(Vector3(70,7.6,0),4.6)
	# Closed circuit from shop to table, with orange isolation bands on the feeds.
	for s: int in [-1,1]:
		beam(Vector3(40,.58,s*9.61),Vector3(58,.58,s*9.61),.47,STEEL,true)
		for j in 7:
			cyl(Vector3(41+2.57*j,.58,s*9.61),.57,.38,ORANGE,false,FLAT)

func _extra_walks():
	# The shoulder strips skirt each Launch channel, including in solo play.
	for d: int in [-1,1]:
		walk_line([Vector3.ZERO,Vector3(27*d,0,7.8),Vector3(44*d,0,7.8),
			Vector3(44*d,0,0),Vector3(64*d,0,0)])
	walk_line([Vector3(-65,0,-57),Vector3(-65,0,57)])
	for s: int in [-1,1]:
		walk_line([Vector3(-65,0,0),Vector3(-77.9,0,0),Vector3(-77.9,0,9*s),
			Vector3(-76.1,0,12*s),Vector3(-76.1,0,23*s),Vector3(-73,0,24*s),
			Vector3(-73,0,32*s),Vector3(-76.1,0,33.3*s),Vector3(-76.1,0,37.34*s),
			Vector3(-65,0,37.34*s)])

func _detail_skins():
	# Engraved deck joints and flush tie-downs keep the berths legible up close.
	for s: int in [-1,1]:
		var base := Vector3(0,12,96*s)
		for j in 6:
			var p := base+Vector3(0,.005,s*(5.5*j-16.75))
			box(p,Vector3(43,.025,.057),NAVY,false)
			for n in 7:
				var joint := p+Vector3(6*n-18,.002,0)
				box(joint,Vector3(.057,.022,6),STEEL,false)
				cyl(joint,.34,.034,STEEL)
				cyl(joint,.24,.04,NAVY)
				box(joint,Vector3(.49,.045,.072),PEARL,false)
		for d: int in [-1,1]:
			box(Vector3(d*7.27,12.01,s*93),Vector3(.31,.032,31),WHITE,false)
			box(Vector3(d*8,12.01,s*93),Vector3(.13,.034,31),GOLD,false)
			for j in 5:
				var latch := Vector3(d*5.6,8.7,s*77)+Vector3(.0,-1.53*j,-s*5.6*j)
				# Anticollision lights hang from the inner edges of the split approach.
				beam(latch,latch+Vector3(3*d,1.5,0),.19,PEARL)
				cyl(latch,.39,1.02,NAVY)
				cyl(latch,.41,.47,LILAC)
			var warning := Vector3(8.7*d,14.16,108*s)
			box(warning,Vector3(4.7,4.32,.53),STEEL)
			box(warning,Vector3(4.5,3.98,.6),BLACK,false)
			for n in 8:
				box(warning+Vector3(0,1.04-n*.235,0),Vector3(3.6,.124,.72),PEARL if n else GOLD,false)
			for n in 3:
				box(warning+Vector3(1.2*n-1.21,-1.39,0),Vector3(.94,.42,.72),ICE,false)
		# A label on the inside face of the latch can be read from either base.
		var latch_foot := Vector3(-45,8,48*s)
		box(latch_foot,Vector3(3.65,3.3,4.12),NAVY,false)
		sign_text(latch_foot+Vector3(0,0,2.1*s),"01" if s>0 else "02",1.96,LIGHT,0 if s>0 else PI)
		for j in 3:
			box(Vector3(-43.4,1.48+j*1.42,48*s),Vector3(.39,1,3.88),BLACK,false,Vector3(.35,0,0))
		# Warm guide lights in the shop and the ship's recessed loading apron.
		for n in 7:
			var z := s*(9.65+n*7.5)
			box(Vector3(-48,.023,z),Vector3(.37,.06,5.9),GOLD,false)
			box(Vector3(-47.4,.019,z),Vector3(.18,.05,5.9),BLACK,false)
			box(Vector3(54+n*4,.013,5.8*s),Vector3(3.4,.045,.15),GOLD,false)
		for k in 3:
			var edge := Vector3(34,0,s*7.82)
			box(edge+Vector3(k*3-3,.03,0),Vector3(2.6,.076,.34),WHITE,false)
			box(Vector3(-34+k*3-3,.03,s*7.82),Vector3(2.6,.076,.34),WHITE,false)
		# Fittings at the extreme ends of the sail drives.
		for k in 3:
			cyl(Vector3(72,0,s*(102.2+k)),1.94,.58,GOLD if k%2 else BLACK,false,AXIAL)
		cyl(Vector3(72,0,s*104.9),.87,1.07,LILAC,false,AXIAL)
	# Hull markings and the rail visible in the missing top plates.
	for z in range(-57,58,3):
		box(Vector3(-65,.003,z),Vector3(34,.019,.04),STEEL,false)
		for d: int in [-1,1]:
			box(Vector3(-65+2.61*d,7.73,z),Vector3(.32,.95,.18),GOLD,false)
			box(Vector3(-65+2.61*d,.01,z+1),Vector3(.23,.022,.86),PEARL,false)
	for d: int in [-1,1]:
		beam(Vector3(-65+d*2.6,8.27,-58),Vector3(-65+d*2.6,8.27,58),.13,STEEL)
		beam(Vector3(-65+d*9.6,6.61,-58),Vector3(-65+d*9.6,6.61,58),.26,STEEL)
		for z in range(-55,58,4):
			cyl(Vector3(-65+d*9.6,6.61,z),.31,.14,GOLD,false,AXIAL)
		# Service jacket on the keel and two banks of radiator fins.
		beam(Vector3(-65+d*7,-15.5,-58),Vector3(-65+d*7,-15.5,58),.91,STEEL,true)
		for z in range(-54,57,6):
			cyl(Vector3(-65+d*7,-15.5,z),1.12,1.41,GOLD,false,AXIAL)
			box(Vector3(-65+d*7,-16.68,z),Vector3(.77,.18,.85),ICE,false)
		for z in range(-17,18,2):
			box(Vector3(-65+d*5,20.7,z),Vector3(2.3,1.67,1.17),NAVY,false,Vector3(.45,0,0))
			box(Vector3(-65+d*5,21.43,z+.38),Vector3(2.3,.14,1.17),ORANGE,false,Vector3(.45,0,0))
	# Manual handles guide a second approach to the service doors.
	for z in [-48,-36,-20,-8,8,20,36,48]:
		for d: int in [-1,1]:
			var door := Vector3(-74.39,1.51,z+d*.39)
			box(door,Vector3(.19,1,.19),GOLD,false)
			box(door+Vector3(-4.44,-.8,0),Vector3(.25,.23,.26),LEMON,false)
			for k in 3:
				box(Vector3(-66+k,.015,z+.73*d),Vector3(.72,.05,.21),LIGHT,false)

func _ballast():
	# Two crawl-through openings under the edge of the starboard deck serve
	# the propellant lines. A pilot can land in the gap from either end.
	box(Vector3(-64.9,-4.86,0),Vector3(32.4,.66,116),STEEL)
	stop_at("Propellant gallery",Vector3(-58,-4.53,-24))
	stop_at("Dorsal hold",Vector3(-65,8.1,25))
	for d: int in [-1,1]:
		for n in 4:
			var spine := Vector3(XSHIP+5.8*d,-9.45,-43.5+n*29)
			cyl(spine,4.37,22,WHITE,true,AXIAL,24)
			for s: int in [-1,1]:
				orb(spine+Vector3.BACK*s*10.75,Vector3.ONE*8.72,STEEL)
				cyl(spine+Vector3.BACK*s*8.81,4.5,.76,GOLD,false,AXIAL,24)
				cyl(spine+Vector3.BACK*s*6.87,4.5,.53,NAVY,false,AXIAL,24)
		for j in 2:
			var x := -65+d*(5.5+j*6.2)
			beam(Vector3(x,-2.1,-58),Vector3(x,-2.1,58),.59,ORANGE if j else STEEL,true)
			for k in range(-56,57,7):
				cyl(Vector3(x,-2.1,k),.62,.33,GOLD,false,AXIAL)
				cyl(Vector3(x,-2.1,k+.27),.67,.12,PEARL,false,AXIAL)
		for k in range(-52,53,7):
			var valve := Vector3(-65+d*5.5,-3.75,k)
			cyl(valve,.31,1.5,STEEL,true)
			cyl(valve+Vector3.UP*.85,.61,.39,NAVY)
			hoop(valve+Vector3.RIGHT*.4,.51,.082,CORAL,Vector3(0,PI/2,0),false,10)
			box(valve+Vector3.RIGHT*.4,Vector3(.14,.09,.96),CORAL,false)
			box(valve+Vector3.RIGHT*.4,Vector3(.14,.96,.09),CORAL,false)
			box(Vector3(-65+d*3.86,-1.35,k),Vector3(.26,.17,5.82),ICE,false)
			box(Vector3(-65+d*3.86,-4.52,k),Vector3(.18,.04,6.5),GOLD,false)
	# Pressurised shipping casks and a suspended grab in the upper hold.
	for k in range(-4,5):
		var p := Vector3(-74,8.1,k*12.6)
		box(p+Vector3.UP*.56,Vector3(6.4,1.12,11.8),NAVY)
		cyl(p+Vector3.UP*3.25,2.83,9.7,PEARL,true,AXIAL,20)
		for s: int in [-1,1]:
			cyl(p+Vector3(0,3.25,4.91*s),2.32,.29,STEEL,false,AXIAL,20)
			cyl(p+Vector3(0,3.25,5.09*s),1.74,.36,NAVY,false,AXIAL,20)
			cyl(p+Vector3(0,3.25,5.3*s),.89,.19,ORANGE,false,AXIAL,20)
			cyl(p+Vector3(0,3.25,3.7*s),2.94,.55,VIOLET,false,AXIAL,20)
			box(p+Vector3(3.42,1.62,s*3.7),Vector3(.68,3.24,.66),GOLD,false)
		box(p+Vector3(2.88,3.26,0),Vector3(.21,1.28,5.94),NAVY,false)
		sign_text(p+Vector3(3.05,3.28,0),"LH   /   0"+str(k+5),.56,LIGHT,PI/2)
		beam(Vector3(-71,17,k*12.6),Vector3(-58,17,k*12.6),.37,STEEL)
		box(Vector3(-65,16.57,k*12.6),Vector3(5,.15,.36),LIGHT,false)
	for s: int in [-1,1]:
		beam(Vector3(-65+s*3,16,-57),Vector3(-65+s*3,16,57),.46,GOLD)
		box(Vector3(-65+3*s,8.12,0),Vector3(.26,.07,117),LEMON,false)
		for n in 6:
			crate(Vector3(-59,8.1,s*(12+n*6.5)),3.24,ORANGE if n%2 else SHALE)
			crate(Vector3(-59,11.34,s*(12+n*6.5)),2.36,WHITE)
		box(Vector3(-65+3*s,15.5,-7),Vector3(2,1.4,4),NAVY)
		beam(Vector3(-65+3*s,15,-7),Vector3(-65+s*1.3,12,-7),.23,GOLD)
		box(Vector3(-65+s*1.3,12,-7),Vector3(1.12,.47,1.33),ORANGE,false)
	walk_line([Vector3(-65,8.1,-50),Vector3(-65,8.1,50)])
	walk_line([Vector3(-65,-4.53,-48),Vector3(-65,-4.53,48)])
