@tool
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
	# Nadir runs below the hull. Leave space below the lowest gate at -44 m.
	flight_bounds(Catalog.ORBIT,-98.)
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
	_parcel_exchange()
	_orchard()
	_pelican()
	_polaris()
	_baleen()
	for s: int in [-1,1]:
		var sign_at := Vector3(-19.82,17.34,s*88)
		_convoy_sign(sign_at,"ORCHARD   +76 m",9.6,1.74,ICE,PI*.5-s*.53)
		beam(sign_at,Vector3(-19.82,14.8,s*88),.19,STEEL)
		_convoy_sign(Vector3(-38.1,3.44,s*13.44),"ORCHARD   +76 m",8.6,1.66,ICE,PI*.5-s*.53)
		beam(Vector3(-38.1,3.44,s*13.44),Vector3(-35.7,.23,s*13.44),.18,WHITE)


func _table():
	cyl(Vector3(0,-1,0),39,2,DECK,true,Vector3.ZERO,64)
	cyl(Vector3(0,-4,0),36,4,STEEL,true,Vector3.ZERO,48,38)
	cyl(Vector3(0,-8,0),27,4,NAVY,true,Vector3.ZERO,48,34)
	cyl(Vector3(0,-11,0),17,2,WHITE,true,Vector3.ZERO,32)
	for s in [-1,1]:
		box(Vector3(42*s,-1,0),Vector3(22,1.94,21),SHALE)
		box(Vector3(43*s,-2.72,0),Vector3(19,1.36,19),NAVY)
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
		box(segment-Vector3.UP*1.42,Vector3(4.12,1.33,51),NAVY)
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


func _pilot_station(p: Vector3, aft: bool, spacing := 1.7):
	var d := -1 if aft else 1
	var yaw := PI if aft else 0.
	console_panel(p,yaw,NAVY)
	for j: int in [-1,1]:
		console_panel(p+Vector3(spacing*j,0,.4*d),yaw-j*d*.5,STEEL)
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

# Return convoy. Every high deck has its own silhouette and an exposed
# arrival edge. Keep each channel outside the roof and wing envelopes.
const LEAF := "51b975"
const LIME := "c8e35c"
const GLASS := "183864"
const BRASS := "dfa35a"
const WHEEL := Vector3(-139,76,20)
const PELICAN := Vector3(-272,155,66)
const SCOPE := Vector3(-236,234,186)
const BALEEN := Vector3(-108,312,154)

func _rise(at: Vector3, next: Vector3):
	channel(at)
	cyl(at-Vector3.UP*1.26,23,2.44,DECK,true,Vector3.ZERO,32)
	cyl(at-Vector3.UP*3.12,18,1.32,NAVY,true,Vector3.ZERO,32,22)
	cyl(at-Vector3.UP*4.71,11,1.99,SHALE,true,Vector3.ZERO,24,18)
	for r in [8,13.5,16,22.8]:
		hoop(at-Vector3.UP*.175,r,.21,ICE if r!=16 else BLACK,AXIAL,false,36)
	for k in 24:
		var a := k*TAU/24.
		var dir := Vector3(cos(a),0,sin(a))
		box(at+dir*18,Vector3(2,.064,1.12),GOLD if k%3 else PEARL,false,Vector3(0,-a,0))
		box(at+dir*21.9-Vector3.UP*1.91,Vector3(2.7,2.97,3.5),WHITE if k%3 else GOLD,false,Vector3(0,-a,0))
		box(at+dir*23.27-Vector3.UP*1.33,Vector3(.18,.47,2.76),ICE,false,Vector3(0,-a,0))
		box(at+dir*19-Vector3.UP*3.7,Vector3(4,1.94,1.42),STEEL,false,Vector3(0,-a,0))
	var guide := (next-at).slide(Vector3.UP).normalized()
	var label := "PELICAN" if next==PELICAN else ("POLARIS" if next==SCOPE else "BALEEN")
	for d: int in [-1,1]:
		var post := at+(Vector3.BACK if absf(guide.x)>absf(guide.z) else Vector3.RIGHT)*d*21.2
		beam(post,post+Vector3.UP*3.53,.14,NAVY)
		_convoy_sign(post+Vector3.UP*3.67,label,7.44,1.66,LEMON,atan2(at.x-post.x,at.z-post.z))
	for i in 3:
		for d: int in [-1,1]:
			var tip := at+guide*(5-i*3)+Vector3.UP*.09
			plank(tip,tip+guide.cross(Vector3.UP)*d*5-guide*2.2,1,.09,ICE,false)


func _convoy_sign(at: Vector3, caption: String, w: float, h: float, tint := LIGHT, yaw := 0.):
	var front := Vector3.BACK.rotated(Vector3.UP,yaw)
	box(at,Vector3(w,h,.23),BLACK,false,Vector3(0,yaw,0))
	box(at+Vector3.DOWN*h*.43,Vector3(w,.06*h,.28),tint,false,Vector3(0,yaw,0))
	sign_text(at+front*.15,caption,minf(h*.61,w*1.23/caption.length()),tint,yaw)


func _work_shed(p: Vector3, width: float, depth: float, tint: String):
	# Open gable ends and interrupted side walls let pilots enter from above.
	var r := width*.5
	var z := depth*.5
	var bays := ceili(depth/5)
	for s: int in [-1,1]:
		var a := p+Vector3(r*s,5.3,0)
		var b := p+Vector3(1.36*s,7.3,0)
		plank(a,b,depth,.36,WHITE)
		beam(a-Vector3.BACK*z,a+Vector3.BACK*z,.39,tint)
		beam(b-Vector3.BACK*z,b+Vector3.BACK*z,.17,ICE)
		for k in bays+1:
			var off := Vector3(0,0,(float(k)/bays-.5)*depth)
			var col := p+Vector3(s*r,0,0)+off
			box(col+Vector3.UP*2.62,Vector3(.38,5.24,.45),STEEL)
			box(col+Vector3.UP*1.41,Vector3(.62,2.82,.66),tint,false)
			for h in [.31,2.16,2.51]:
				box(col+Vector3.UP*h,Vector3(.66,.16,.7),NAVY,false)
			beam(a+off,b+off,.16,STEEL)
			beam(a+off-Vector3.UP*1.6,a.lerp(b,.54)+off,.14,BRASS)
			beam(a.lerp(b,.27)+off-Vector3.UP*.52,a.lerp(b,.76)+off-Vector3.UP*.52,.092,LIGHT)
			if k<bays and k!=bays/2:
				var panel := col+Vector3.BACK*depth/bays*.5
				box(panel+Vector3.UP*.55,Vector3(.28,1.1,depth/bays),SHALE)
				box(panel+Vector3.UP*1.13,Vector3(.35,.12,depth/bays),tint,false)
				box(panel+Vector3.UP*4.76,Vector3(.32,.82,depth/bays),NAVY,false)


func _bin_wall(p: Vector3, columns: int, rows: int, tint: String, s := 1):
	var w := 1.16*columns
	var h := .71*rows
	box(p+Vector3.UP*h*.5,Vector3(w+.25,h+.18,.94),NAVY)
	for j in columns:
		for k in rows:
			var centre := p+Vector3((j+.5)*1.16-w*.5,k*.71+.36,s*.5)
			var open := (j+2*k)%7==1
			if open: centre.z+=.28*s
			box(centre,Vector3(1.09,.61,.71),tint if (j+k)%4 else STEEL,false)
			box(centre+Vector3(0,.04,.36*s),Vector3(.44,.14,.05),BLACK,false)
			box(centre+Vector3(0,.079,.414*s),Vector3(.36,.054,.06),PEARL,false)
			box(centre+Vector3(-.37,-.14,.37*s),Vector3(.23,.12,.046),LIGHT,false)
			box(centre+Vector3(.42,.19,.37*s),Vector3(.1,.1,.046),LEMON if open else ICE,false)
			if open:
				for f in 3:
					box(centre+Vector3(0,.35,.09*s*f),Vector3(.79,.23,.034),[GOLD,PEARL,MINT][f],false)


func _courier(p: Vector3, rescue: bool):
	var tint := CORAL if rescue else ORANGE
	box(p+Vector3.UP*1.94,Vector3(4.2,2.34,9.2),WHITE)
	orb(p+Vector3(0,2.05,-4.22),Vector3(4.14,2.54,4.32),PEARL,true)
	orb(p+Vector3(0,2.42,-4.47),Vector3(3.95,2.44,4.44),GLASS)
	box(p+Vector3(0,3.28,.7),Vector3(3.9,.38,7.68),tint,false)
	for s: int in [-1,1]:
		for n in 2:
			beam(p+Vector3(0,2.26,-6.8+n),p+Vector3(s*1.64,3.33,-4.21+n),.062,WHITE)
		box(p+Vector3(3.64*s,1.87,1.17),Vector3(4.9,.59,4.78),SHALE,true,Vector3(0,-s*.26,.07*s))
		box(p+Vector3(5.62*s,2.86,2),Vector3(.43,2.31,3.1),tint,true,Vector3(-.42,0,-.29*s))
		for n in 3:
			box(p+Vector3(2.13*s,2.34,-2.34+1.73*n),Vector3(.14,1.1,1.44),NAVY,false)
			box(p+Vector3(2.22*s,2.41,-2.34+1.73*n),Vector3(.08,.83,1.26),GLASS,false)
			box(p+Vector3(2.28*s,2.6,-2.47+1.73*n),Vector3(.03,.081,.85),ICE,false)
		var engine := p+Vector3(3.18*s,2.37,2.77)
		cyl(engine,.94,5.68,WHITE,true,AXIAL)
		for n in 6:
			cyl(engine+Vector3.BACK*(1.32+.29*n),1.03,.18,NAVY if n%2 else tint,false,AXIAL)
		cyl(engine+Vector3.BACK*2.98,.82,.39,BLACK,false,AXIAL)
		cyl(engine+Vector3.BACK*3.21,.59,.11,ICE,false,AXIAL)
		cyl(engine-Vector3.BACK*2.93,.81,.27,NAVY,false,AXIAL)
		for n in 9:
			var a := n*TAU/9.
			box(engine+Vector3(.42*cos(a),.42*sin(a),-3.12),Vector3(.68,.11,.09),STEEL,false,Vector3(0,0,a+.32))
		beam(p+Vector3(s*1.76,.23,-4),p+Vector3(s*1.76,.23,4),.19,NAVY)
		for n in [-3,3]:
			beam(p+Vector3(s*1.76,.23,n),p+Vector3(s*1.5,1.22,n),.14,GOLD)
		box(p+Vector3(s*1.42,2.02,4.71),Vector3(.73,1.95,.33),STEEL,false)
		box(p+Vector3(s*1.42,2.02,4.91),Vector3(.34,1.68,.09),LEMON,false)
		for j in 6:
			box(p+Vector3(s*1.41,3.51,j-1),Vector3(.65,.11,.59),PEARL,false)
	if rescue:
		for v in [Vector3(1.79,.14,.54),Vector3(.54,.14,1.79)]:
			box(p+Vector3(0,3.51,.97),v,WHITE,false)
	else:
		_dish(p+Vector3(0,3.52,.63),.56)


func _parcel_exchange():
	var terminal := Vector3(222,0,0)
	box(Vector3(144,-1,0),Vector3(126,2,18),DECK)
	box(Vector3(144,-3.1,0),Vector3(122,2.2,12),NAVY)
	for s: int in [-1,1]:
		beam(Vector3(82,-2,8*s),Vector3(202,-2,8*s),.78,GOLD)
		box(Vector3(143,.66,5.8*s),Vector3(112,1.32,3.18),STEEL)
		for j in 112:
			var roller := Vector3(87.5+j,1.29,5.8*s)
			cyl(roller,.21,2.98,PEARL,false,AXIAL,8)
			box(roller+Vector3(0,-.08,1.61*s),Vector3(.62,.24,.13),BLACK,false)
			if j%3==0:
				box(roller-Vector3(0,.58,1.6*s),Vector3(1.73,.17,.14),LEMON,false)
			if j%4==1 and j>9:
				crate(roller+Vector3.UP*.21,1.3+.39*sin(j),[BRASS,ORANGE,WHITE,AZURE,MINT][j%5])
			if j%8==0:
				var brace := roller+Vector3(0,-4.12,1.92*s)
				beam(brace,brace+Vector3(7.94,1.88,0),.17,WHITE)
				beam(brace+Vector3.UP*1.88,brace+Vector3.RIGHT*7.94,.17,WHITE)
				box(roller+Vector3(0,-1.27,-2.1*s),Vector3(5.8,.053,.19),GOLD,false)
		for x in [93,161]:
			var upright := Vector3(x,0,8*s)
			box(upright+Vector3.UP*4.5,Vector3(2,9,1.42),WHITE)
			for j in 6:
				box(upright+Vector3(0,1.43*j+.8,0),Vector3(2.05,.72,1.5),ORANGE,false)
				box(upright+Vector3(0,1.43*j+.8,-.78*s),Vector3(1.3,.28,.14),ICE,false)
			if s==1:
				box(Vector3(x,9,0),Vector3(2,1.24,18),NAVY)
				_convoy_sign(Vector3(x-1.2,9,0),"CARGO  /  XR",13,1.62,ICE,-PI/2)
				for j in 12:
					box(Vector3(x,8.32,j-5.5),Vector3(1.3,.19,.71),ICE,false)
	# The freight hall sits between two latching saddles.
	box(terminal-Vector3.UP*1.5,Vector3(55,3,78),DECK)
	cyl(terminal-Vector3.UP*5,25,4,SHALE,true,Vector3.ZERO,12,28)
	for s: int in [-1,1]:
		var dock := terminal+Vector3(0,0,s*55)
		cyl(dock-Vector3.UP*1.5,24,2.92,STEEL,true,Vector3.ZERO,24)
		cyl(dock-Vector3.UP*4.5,14,3.1,NAVY,true,Vector3.ZERO,24,21)
		hoop(dock,22.7,.17,GOLD,AXIAL)
		for k in 32:
			var a := k*TAU/32
			var edge := dock+Vector3(cos(a),0,sin(a))*23.4
			box(edge-Vector3.UP*1.49,Vector3(1.6,2.66,3.54),WHITE if k%4 else ORANGE,false,Vector3(0,-a,0))
			box(edge-Vector3.UP*.16,Vector3(1.68,.41,1.7),LEMON,false,Vector3(0,-a,0))
		for d: int in [-1,1]:
			var pad := dock+Vector3.RIGHT*(d*9.14)
			hoop(pad,7.6,.12,LIGHT,AXIAL,false,24)
			_courier(pad,false)
			console_panel(pad+Vector3(-4,0,6),0,STEEL)
			chair(pad+Vector3(-4,0,7),0,AZURE)
		_work_shed(terminal+Vector3(0,0,s*19),36,26,ORANGE if s>0 else ICE)
		for n in 3:
			_bin_wall(terminal+Vector3(10*n-10,0,29*s),7,5,AZURE if s<0 else BRASS,-s)
			for j in 3:
				var shelf := terminal+Vector3(n*10-11+j*2,0,s*18)
				crate(shelf,1.88,[MINT,WHITE,ORANGE][j])
				if n!=1: crate(shelf+Vector3.UP*1.88,1.54,STEEL)
		for n in 4:
			var p := terminal+Vector3(n*6-11,0,s*11)
			desk(p,0,PEARL)
			chair(p+Vector3.BACK,0,ORANGE)
			console_panel(p+Vector3.RIGHT*2,0,STEEL)
		_convoy_sign(terminal+Vector3(0,5.36,s*5.78),"COLD STORE" if s<0 else "BAGGAGE",15,2,LIGHT,PI if s>0 else 0.)
		stop_at("Skiff cradles" if s>0 else "Express apron",dock)
		stop_at("Baggage claim" if s>0 else "Cold freight",terminal+Vector3(0,0,s*15))
	stop_at("Power truss",Vector3(148,0,0))
	stop_at("Parcel exchange",terminal)
	walk_line([Vector3(64,0,0),terminal,terminal+Vector3(19,0,0)])
	_freight_finds()


func _eyes_at(p: Vector3, span: float):
	for s: int in [-1,1]:
		orb(p+Vector3(s*span,0,0),Vector3.ONE*span*.91,PEARL)
		orb(p+Vector3(s*span,0,span*.42),Vector3.ONE*span*.53,BLACK)


func _freight_finds():
	var toy := Vector3(93,1.91,5.1)
	orb(toy,Vector3(2.26,.58,.54),BRASS)
	orb(toy+Vector3(1.05,.3,0),Vector3(.7,.71,.66),BRASS)
	_eyes_at(toy+Vector3(1.05,.38,.31),.12)
	orb(toy+Vector3(1.05,.21,.41),Vector3(.22,.17,.17),NAVY)
	beam(toy-Vector3.RIGHT,toy+Vector3(-1.44,.46,0),.063,BRASS)
	for d: int in [-1,1]:
		orb(toy+Vector3(1.05+d*.3,.26,.16),Vector3(.18,.63,.18),NAVY)
		for s: int in [-1,1]:
			orb(toy+Vector3(d*.69,-.28,s*.21),Vector3(.24,.3,.24),BRASS)
	var smile := Vector3(211,.81,11)
	crate(smile,.68,ORANGE,false)
	_eyes_at(smile+Vector3(0,.22,.35),.12)
	for j in 9:
		orb(smile+Vector3(.044*j-.176,.39+.093*sin(PI*j/8),.36),Vector3.ONE*.048,BLACK)
	var bird := Vector3(211,.58,-31)
	orb(bird,Vector3(.89,1.18,.98),NAVY)
	orb(bird+Vector3(0,-.043,.21),Vector3(.73,1.01,.79),PEARL)
	orb(bird+Vector3.UP*.64,Vector3.ONE*.88,BLACK)
	_eyes_at(bird+Vector3(0,.73,.39),.16)
	cyl(bird+Vector3(0,.54,.48),.172,.34,GOLD,false,AXIAL,6,0.)
	for d: int in [-1,1]:
		orb(bird+Vector3(.17*d,-.46,.35),Vector3(.31,.18,.47),ORANGE)
		orb(bird+Vector3(.47*d,.05,0),Vector3(.26,.91,.48),BLACK,false,Vector3(0,0,d*.46))
	orb(bird+Vector3(.72,-.23,.32),Vector3(.51,.67,.51),AZURE)
	var model := Vector3(227.14,1.22,61.33)
	box(model,Vector3(.74,.04,.23),ORANGE,false)
	cyl(model,.083,.53,WHITE,false,AXIAL)
	box(model+Vector3(0,.093,.2),Vector3(.054,.19,.16),ORANGE,false)
	beam(model,model-Vector3.UP*.16,.032,NAVY)
	var letter := Vector3(229,2.2,10)
	for d: int in [-1,1]:
		beam(letter+Vector3(d,0,0),letter+Vector3(d,-2.2,0),.056,STEEL)
	box(letter,Vector3(2.83,1.71,.16),PEARL)
	for s: int in [-1,1]:
		beam(letter+Vector3(1.36*s,.79,.09),letter+Vector3(0,-.21,.09),.019,STEEL)
	for n in 14:
		box(letter+Vector3(1.31-.2*n,-.78,.1),Vector3(.14,.09,.04),CORAL if n%2 else AZURE,false)
	var stamp := letter+Vector3(1.01,.44,.11)
	box(stamp,Vector3(.58,.62,.06),VIOLET,false)
	cyl(stamp,.086,.42,WHITE,false,FLAT)
	box(stamp-Vector3.RIGHT*.126,Vector3(.056,.34,.11),GOLD,false)
	sign_text(letter+Vector3(-.61,-.48,.12),"BY STAR",.22,NAVY)

func _orchard():
	var hub := WHEEL
	for j in 32:
		var a := TAU*j/32.
		var dir := Vector3(cos(a),0,sin(a))
		var tangent := Vector3(-sin(a),0,cos(a))
		var spin := Vector3(0,-a,0)
		var p := hub+dir*50
		box(p-Vector3.UP*1.26,Vector3(21,2.52,11.97),DECK,true,spin)
		box(p-Vector3.UP*3.22,Vector3(18,1.44,10.6),MINT,false,spin)
		for s: int in [-1,1]:
			var edge := p+dir*9.74*s
			box(edge-Vector3.UP*1.57,Vector3(1.91,3.27,9.55+1.87*s),WHITE,false,spin)
			box(edge-Vector3.UP*1.44,Vector3(2,1.08,9.44+1.87*s),NAVY,false,spin)
			box(edge-Vector3.UP*1.26,Vector3(2.1,.39,7.33+1.87*s),ICE,false,spin)
			beam(edge-Vector3.UP*3.21,p-Vector3.UP*6.83,.29,BRASS)
			beam(edge-Vector3.UP*3.21,p-Vector3.UP*6.83+tangent*4,.18,PEARL)
			if j%8 in [2,3,4,5,6]:
				var bed := p+dir*6.1*s
				box(bed+Vector3.UP*.56,Vector3(5,1.12,7.4),PEARL,true,spin)
				box(bed+Vector3.UP*1.09,Vector3(4.64,.22,7.16),NAVY,false,spin)
				for d: int in [-1,1]:
					var hose := bed+dir*d*2.5+Vector3.UP*.72
					beam(hose-tangent*3.43,hose+tangent*3.43,.14,ORANGE if s>0 else AZURE)
					var plant := bed+tangent*(d*1.69)+Vector3.UP*1.18
					_fruit_tree(plant,2.49+.71*cos(j*4+d*1.6),j+s+d)
					for m in 3:
						grass(plant+dir*(m-1)*1.39+tangent*d*.81,.85,LIME)
		if j%8 in [2,4,6]:
			var apex := p+Vector3.UP*12.1
			for d: int in [-1,1]:
				var end := p+dir*d*10
				var shoulder := end+Vector3.UP*7.54-dir*d*1.57
				beam(end,shoulder,.31,WHITE,true)
				beam(shoulder,apex,.26,WHITE,true)
				beam(end+Vector3.UP*2,shoulder-dir*d*.57,.112,LEMON)
				beam(apex-Vector3.UP*.86,shoulder-Vector3.UP*.27,.114,MINT)
			beam(apex,apex-Vector3.UP*3,.084,NAVY)
			cyl(apex-Vector3.UP*3,1.36,.77,BRASS,false,Vector3.ZERO,12,.46)
			cyl(apex-Vector3.UP*3.41,1.29,.12,LIGHT)
		beam(p-Vector3.UP*6.83-tangent*4.97,p-Vector3.UP*6.83+tangent*4.97,.58,STEEL)
	for d: int in [-1,1]:
		for dir: Vector3 in [Vector3.RIGHT,Vector3.BACK]:
			var end := hub+dir*d*49
			plank(hub-Vector3.UP*.04,end-Vector3.UP*.04,12,1.7,SHALE)
			for j in 8:
				for s: int in [-1,1]:
					var at := hub+dir*d*(12+j*3.79)+dir.cross(Vector3.UP)*s*5.6
					beam(at-Vector3.UP*2.14,at-Vector3.UP*2.14+dir*d*3.8,.44,ORANGE)
					beam(at-Vector3.UP*1.61,at-Vector3.UP*4.45-dir*d*1.89,.11,STEEL)
					beam(at-Vector3.UP*1.61,at-Vector3.UP*4.45+dir*d*1.89,.11,STEEL)
					cyl(at,.19,.58,NAVY)
					cyl(at+Vector3.UP*.43,.14,.31,LEMON)
		var kiosk := hub+Vector3.BACK*50*d
		box(kiosk-Vector3.UP*.91,Vector3(28,1.82,24),DECK)
		_work_shed(kiosk,22,18,ORANGE if d>0 else MINT)
		_convoy_sign(kiosk+Vector3(0,5.61,-8.72*d),"JUICE  BAR" if d>0 else "SEEDS",14,1.84,LIGHT,PI if d>0 else 0.)
	cyl(hub-Vector3.UP*1.5,15,3,DECK,true,Vector3.ZERO,32)
	cyl(hub-Vector3.UP*5.71,9,5.48,NAVY,true,Vector3.ZERO,24,14)
	for s: int in [-1,1]:
		var plant := hub+Vector3.BACK*s*8
		cyl(plant+Vector3.UP*1.64,3.3,3.28,STEEL,true)
		for n in 4:
			cyl(plant+Vector3.UP*(.56+.67*n),3.37,.19,MINT)
		for n in 12:
			var a := TAU*n/12.
			var tap := plant+Vector3(cos(a),0,sin(a))*2.81
			beam(tap+Vector3.UP*3.27,tap+Vector3.UP*5.1,.16,BRASS)
			beam(tap+Vector3.UP*5.1,plant+Vector3.UP*6.2,.11,MINT)
		orb(plant+Vector3.UP*3.41,Vector3(4.9,1.54,4.9),ICE)
		beam(plant+Vector3.UP*6.2,plant+Vector3.UP*16,.51,STEEL)
		for j in 4:
			cyl(plant+Vector3.UP*(8.4+j*1.76),1.64-j*.27,.55,WHITE)
		orb(plant+Vector3.UP*16.4,Vector3.ONE*1.42,LEMON)
		# Telescoping stays hold the wheel level with Moth's upper arc.
		beam(Vector3(-82,70,s*13+20),Vector3(-68,21,s*11+20),.91,WHITE,true)
		beam(Vector3(-81,70,s*13+20),Vector3(-72,21,s*11+20),.39,ORANGE)
	_rise(Vector3(-213,76,20),PELICAN)
	stop_at("Orchard rim",hub+Vector3.RIGHT*50)
	stop_at("Juice bar",hub+Vector3(0,0,46))
	stop_at("Seed library",hub+Vector3(0,0,-46))
	stop_at("Watering hub",hub)
	walk_line([hub+Vector3.RIGHT*54,hub-Vector3.RIGHT*54])
	_orchard_finds()


func _fruit_tree(p: Vector3, h: float, seed_id: int):
	var tint: String = [ORANGE,GOLD,CORAL][posmod(seed_id,3)]
	beam(p,p+Vector3.UP*h,.14,BRASS)
	for j in 5:
		var a := j*2.4+seed_id
		var radius := Vector3(cos(a),0,sin(a))
		var tip := p+radius*(1.24-.12*j)+Vector3.UP*(h+.49*j-.61)
		beam(p+Vector3.UP*h*.71,tip,.074,BRASS)
		orb(tip,Vector3(1.81,1.27,1.44),LEAF if j<3 else LIME,false,Vector3(0,-a,.37))
		for n in 3:
			var b := n*TAU/3.
			var fruit := tip+Vector3(.54*cos(b),-.45,.56*sin(b))
			orb(fruit,Vector3(.37,.43,.37),tint)
			beam(fruit,fruit+Vector3.UP*.46,.025,LEAF)


func _orchard_finds():
	var library := WHEEL-Vector3.BACK*50
	for s: int in [-1,1]:
		_bin_wall(library+Vector3(5*s,0,-6.7),8,6,MINT)
		var clerk := library+Vector3(s*6,0,2)
		console_panel(clerk,PI,STEEL)
		chair(clerk-Vector3.BACK,PI,ORANGE)
		for j in 3:
			desk(clerk+Vector3(0,0,2+j*1.52),0,PEARL)
	var snail := library+Vector3(2.78,1.76,-5.69)
	orb(snail,Vector3(.93,.22,.38),LIME)
	orb(snail+Vector3(-.11,.24,0),Vector3(.59,.58,.51),VIOLET)
	hoop(snail+Vector3(-.11,.25,.24),.155,.032,LILAC,Vector3.ZERO,false,12)
	for s: int in [-1,1]:
		var eye := snail+Vector3(.46+s*.1,.42,.13)
		beam(snail+Vector3.RIGHT*.33,eye,.032,LIME)
		orb(eye,Vector3.ONE*.126,BLACK)
	var bar := WHEEL+Vector3.BACK*50
	box(bar+Vector3.UP*.58,Vector3(17,1.16,2.5),VIOLET)
	box(bar+Vector3.UP*1.22,Vector3(17.5,.14,2.7),WHITE,false)
	for j in 9:
		var at := bar+Vector3(1.8*j-7.2,0,0)
		cyl(at-Vector3.BACK*2+Vector3.UP*.41,.13,.82,STEEL)
		cyl(at-Vector3.BACK*2+Vector3.UP*.84,.39,.18,ORANGE)
		cyl(at+Vector3.UP*1.34,.61,.17,NAVY)
		for n in 6:
			var fruit := at+Vector3(.39*cos(n),1.59,.39*sin(n))
			orb(fruit,Vector3.ONE*.36,[ORANGE,LIME,CORAL][j%3])
		if j!=4: orb(at+Vector3.UP*1.81,Vector3.ONE*.47,LIME)
		var tap := at+Vector3.BACK*6
		_bottle(tap,.55,[ORANGE,MINT,CORAL][j%3])
	box(bar+Vector3.UP*1.84,Vector3.ONE*.49,GOLD,false)
	orb(bar+Vector3(.11,2.19,0),Vector3(.44,.14,.19),LEAF,false,Vector3(0,0,.52))
	var nest := WHEEL+Vector3(45,0,-5)
	for j in 3:
		var hive := nest+Vector3(j*2.6,0,0)
		for k in 5:
			cyl(hive+Vector3.UP*(.24+.45*k),1.04,.41,GOLD,false,Vector3.ZERO,6)
			box(hive+Vector3(0,.2+.45*k,.92),Vector3(.96,.18,.11),NAVY,false)
		cyl(hive+Vector3.UP*2.63,1.29,.72,MINT,false,Vector3.ZERO,6,0.)
	var bee := nest+Vector3(2.6,1.88,1.73)
	orb(bee,Vector3(.91,.59,.64),GOLD)
	for k in 3:
		cyl(bee+Vector3.RIGHT*(.17*k-.23),.31,.07,BLACK,false,FLAT)
	for s: int in [-1,1]:
		cyl(bee+Vector3(-.09,.34,.13*s),.14,.53,PEARL,false,FLAT)
		orb(bee+Vector3(-.4,.34,.13*s),Vector3.ONE*.21,ICE)
	orb(bee+Vector3.RIGHT*.4,Vector3.ONE*.42,BLACK)
	_eyes_at(bee+Vector3(.42,.051,.19),.094)
	var cap := WHEEL+Vector3(0,3.66,10.64)
	cyl(cap,.13,.85,PEARL)
	orb(cap+Vector3.UP*.48,Vector3(.98,.52,.98),AZURE)
	for j in 6:
		orb(cap+Vector3(.33*cos(j),.66,.33*sin(j)),Vector3.ONE*.14,WHITE)
	var cat := WHEEL+Vector3(-31,.26,4.68)
	orb(cat,Vector3(1.41,.56,.91),ORANGE)
	orb(cat+Vector3(.44,.32,-.06),Vector3.ONE*.67,BRASS)
	for s: int in [-1,1]:
		cyl(cat+Vector3(.44+.18*s,.64,-.04),.12,.32,ORANGE,false,Vector3.ZERO,4,0.)
		box(cat+Vector3(.44+.14*s,.39,-.35),Vector3(.12,.026,.05),BLACK,false)
	for n in 12:
		var mark := WHEEL+Vector3(-13-n*1.38,.024,4.23+.21*cos(n*PI))
		cyl(mark,.128,.04,BRASS)
		for t in 3:
			cyl(mark+Vector3(-.14,.001,t*.1-.1),.05,.04,BRASS)

func _pelican():
	var h := PELICAN
	box(h-Vector3.UP*1.72,Vector3(48,3.44,84),WHITE)
	box(h-Vector3.UP*5,Vector3(39,3.12,80),CORAL)
	box(h-Vector3.UP*7.21,Vector3(30,1.38,77),NAVY)
	orb(h+Vector3(0,-5.1,-40),Vector3(43,10,36),WHITE,true)
	cyl(h+Vector3(0,-1.42,-39),19,2.76,DECK,true,Vector3.ZERO,24)
	_work_shed(h-Vector3.BACK*33,38,15,AZURE)
	_convoy_sign(h+Vector3(0,5.96,-25.8),"DISPATCH",17,2,ICE)
	for d: int in [-1,1]:
		var wing := h+Vector3(d*44,-1.21,6)
		box(wing,Vector3(58,2.42,38),WHITE,true,Vector3(0,-d*.21,0))
		box(wing-Vector3.UP*2.1,Vector3(56,1.78,31),CORAL,true,Vector3(0,-d*.21,0))
		for j in 9:
			var spar := wing+Vector3(d*(j*5-16),1.21,(j*5-16)*.21)
			box(spar,Vector3(.11,.045,38),STEEL,false,Vector3(0,-d*.21,0))
			for s: int in [-1,1]:
				var flap := spar+Vector3(-d*s*3.83,-1.44,s*18.42)
				box(flap,Vector3(4.8,2.71,1.7),SHALE,false,Vector3(0,-d*.21,0))
				box(flap+Vector3.UP*1.37,Vector3(4.62,.12,1.29),CORAL,false,Vector3(0,-d*.21,0))
				box(flap+Vector3(0,0,s*.87),Vector3(2.19,.52,.45),LIGHT,false,Vector3(0,-d*.21,0))
		# Red cross on the open rescue wing, visible from the orchard.
		for size: Vector3 in [Vector3(14,.07,4.45),Vector3(4.45,.08,14)]:
			box(wing+Vector3(0,1.24,0),size,CORAL,false,Vector3(0,-d*.21,0))
		# Outboard turbofans carry the lifting wing and the twin vertical fins.
		var jet := h+Vector3(d*61,0,11)
		cyl(jet,5.29,36,STEEL,true,AXIAL,24)
		cyl(jet,5.44,28,WHITE,false,AXIAL,24)
		for k in 7:
			cyl(jet+Vector3.BACK*(13.9-k*1.33),5.51,.62,CORAL if k%2 else NAVY,false,AXIAL,24)
		_thruster(jet+Vector3.BACK*17,4.91)
		cyl(jet-Vector3.BACK*18.37,5.4,1.12,NAVY,false,AXIAL,24)
		for j in 18:
			var a := j*TAU/18.
			box(jet+Vector3(cos(a)*3,sin(a)*3,-19.2),Vector3(4.13,.51,.61),STEEL,false,Vector3(.19,0,a+.39))
		cyl(jet-Vector3.BACK*19.38,1.72,3,ORANGE,false,-AXIAL,16,.11)
		box(jet+Vector3(0,9,15),Vector3(1.72,22,10),CORAL,true,Vector3(.43,0,-d*.29))
		box(jet+Vector3(2.58*d,17.2,19.25),Vector3(1.84,2.35,10.27),WHITE,false,Vector3(.43,0,-d*.29))
		# Hangar ribs, edge lighting and overhead cable trays.
		for j in 7:
			var column := h+Vector3(22.6*d,0,-20+j*8)
			if j!=4 and j!=3:
				box(column+Vector3.UP*5,Vector3(1.16,10,1.42),STEEL)
				for n in 4:
					box(column+Vector3.UP*(.69+n*.73),Vector3(1.22,.39,1.47),GOLD,false)
				beam(column+Vector3.UP*5.77,column+Vector3(-d*5,9.69,0),.4,WHITE)
			var beam_end := column+Vector3.UP*10
			beam(beam_end,beam_end-Vector3.RIGHT*22.6*d,.37,NAVY)
			beam(beam_end-Vector3.UP*.59,beam_end-Vector3.UP*.59-Vector3.RIGHT*19*d,.12,LIGHT)
		box(h+Vector3(13*d,10.6,4),Vector3(21,1.1,51),SHALE)
		for j in 2:
			var shuttle := h+Vector3(d*11,0,-8+j*19)
			_courier(shuttle,true)
			hoop(shuttle,7.7,.081,GOLD,AXIAL,false,24)
			_probe_arm(shuttle+Vector3(7.6*d,0,5),1)
			for k in 3:
				_bottle(shuttle+Vector3(8.54*d,0,-k*1.14),.46,MINT)
		for j in 3:
			var dispatch := h+Vector3(d*(4+j*5),0,-36)
			_pilot_station(dispatch,false,2.)
			locker(dispatch+Vector3(0,0,8.7),PI,CORAL)
		for j in 2:
			_bin_wall(h+Vector3(d*12,0,23+j*8),10,5,STEEL,-1)
		for j in 4:
			crate(h+Vector3((8+j*3)*d,0,35),2.67,ORANGE if j%2 else AZURE)
	var ward := h+Vector3(-38,0,4)
	_work_shed(ward,24,23,CORAL)
	for s: int in [-1,1]:
		for d: int in [-1,1]:
			_medical(ward+Vector3(d*5,0,s*5),false)
		_bin_wall(ward+Vector3(0,0,9.8*s),5,4,PEARL,-s)
	_convoy_sign(ward-Vector3.BACK*11+Vector3.UP*5.52,"PRACTICE  WARD",14,1.94,LEMON,PI)
	_convoy_sign(h+Vector3(24.21,10.74,0),"PELICAN   /   02",33,3.9,LIGHT,PI/2)
	_rise(Vector3(-270,155,125),SCOPE)
	stop_at("Pelican wing",h+Vector3(43,0,6))
	stop_at("Rescue hangar",h)
	stop_at("Dispatch cabin",h+Vector3(0,0,-33))
	stop_at("Practice ward",ward)
	walk_line([h+Vector3(0,0,-43),h+Vector3.BACK*40])
	_rescue_finds(ward)


func _rescue_finds(ward: Vector3):
	var bear := ward+Vector3(5,1.49,-5)
	orb(bear,Vector3(.69,.58,.86),BRASS)
	orb(bear+Vector3(0,.19,-.57),Vector3.ONE*.74,BRASS)
	cyl(bear+Vector3(0,.52,-.57),.42,.24,CORAL,false,Vector3.ZERO,12,.28)
	cyl(bear+Vector3(0,.41,-.57),.49,.081,WHITE)
	_eyes_at(bear+Vector3(0,.23,-.21),.128)
	orb(bear+Vector3(0,.11,-.174),Vector3(.18,.12,.13),BLACK)
	for d: int in [-1,1]:
		orb(bear+Vector3(.36*d,.39,-.58),Vector3.ONE*.24,BRASS)
		orb(bear+Vector3(.37*d,0,0),Vector3(.28,.31,.62),BRASS)
		orb(bear+Vector3(.21*d,0,.56),Vector3(.37,.4,.48),BRASS)
	var scan := ward+Vector3(-11.91,2.6,0)
	box(scan,Vector3(.26,4.2,3.7),NAVY)
	box(scan+Vector3.RIGHT*.18,Vector3(.18,3.88,3.4),GLASS,false)
	for k in 9:
		var rib := scan+Vector3(.31,1.41-k*.29,0)
		for s: int in [-1,1]:
			beam(rib,rib+Vector3(0,-.21,s*(1.2-.09*k)),.058,ICE)
	beam(scan+Vector3(.31,1.56,0),scan+Vector3(.31,-1.66,0),.123,ICE)
	var wrench := scan+Vector3(.51,.14,.54)
	beam(wrench,wrench+Vector3(0,-.89,-.91),.109,LEMON)
	for s: int in [-1,1]:
		beam(wrench,wrench+Vector3(0,.31+.16*s,.31-.16*s),.08,LEMON)
	var pineapple := PELICAN+Vector3(4,1.45,-35.72)
	orb(pineapple,Vector3(.58,.86,.56),GOLD)
	for n in 8:
		var a := TAU*n/8
		orb(pineapple+Vector3(cos(a)*.144,.52,sin(a)*.144),Vector3(.44,.09,.16),LEAF,false,Vector3(0,-a,.97))
	_eyes_at(pineapple+Vector3(0,.11,.25),.1)
	_headset(pineapple,.39,NAVY)
	var duck := PELICAN+Vector3(8,2.86,35)
	hoop(duck,.71,.18,ORANGE,AXIAL,false,16)
	orb(duck,Vector3(.92,.62,.99),GOLD)
	orb(duck+Vector3(0,.46,.28),Vector3.ONE*.69,GOLD)
	_eyes_at(duck+Vector3(0,.54,.57),.14)
	orb(duck+Vector3(0,.39,.69),Vector3(.45,.13,.41),ORANGE)
	for d: int in [-1,1]:
		box(duck+Vector3.RIGHT*.72*d,Vector3(.42,.4,.34),WHITE,false)


func _headset(p: Vector3, r: float, tint: String):
	for n in 10:
		var a := PI*n/10
		beam(p+Vector3(cos(a),sin(a),0)*r,p+Vector3(cos(a+PI/10),sin(a+PI/10),0)*r,.044,tint)
	for s: int in [-1,1]:
		cyl(p+Vector3.RIGHT*r*s,.18,.18,BLACK,false,FLAT)
		cyl(p+Vector3.RIGHT*(r+.081)*s,.135,.18,tint,false,FLAT)
	beam(p-Vector3.RIGHT*r,p+Vector3(-.1,-.16,r),.022,STEEL)
	orb(p+Vector3(-.1,-.16,r),Vector3(.17,.096,.091),NAVY)

func _polaris():
	var p := SCOPE
	var primary := p+Vector3(0,36,19)
	var focus := primary-Vector3.BACK*42
	box(p-Vector3.UP*1.62,Vector3(106,3.24,36),DECK)
	box(p-Vector3.UP*4.3,Vector3(101,2.12,22),STEEL)
	cyl(p+Vector3(0,-2.36,6),33,4.6,SHALE,true,Vector3.ZERO,36)
	cyl(p+Vector3(0,-7.16,6),22,5,NAVY,true,Vector3.ZERO,36,31)
	# Axial hex coordinates give nested rings of six, twelve, eighteen ...
	# Raised mirror segments face the secondary. Each has three rear actuators.
	for q in range(-6,7):
		for r in range(-6,7):
			if absi(q+r)>6: continue
			var x := 4.46*(q+.5*r)
			var y := 3.862*r
			var centre := primary+Vector3(x,y,-.004*(x*x+y*y))
			cyl(centre,2.54,1.18,STEEL,false,AXIAL,6)
			cyl(centre-Vector3.BACK*.68,2.42,.23,[BRASS,GOLD,"ffd474"][posmod(q+2*r,3)],false,AXIAL,6)
			cyl(centre+Vector3.BACK*.72,1.41,.33,NAVY,false,AXIAL,6)
			for n in 3:
				var a := TAU*n/3.
				var arm := centre+Vector3(cos(a),sin(a),0)*1.72
				beam(arm,centre+Vector3.BACK*2.32,.117,PEARL)
				cyl(arm+Vector3.BACK*.69,.31,.29,ORANGE,false,AXIAL,8)
				cyl(arm+Vector3.BACK*.98,.12,.41,BLACK,false,AXIAL,8)
	hoop(primary,30,1.43,WHITE,Vector3.ZERO,true,36)
	hoop(primary+Vector3.BACK*3,29,.84,STEEL,Vector3.ZERO,false,36)
	hoop(primary-Vector3.BACK*1.13,30,.34,ICE,Vector3.ZERO,false,36)
	for j in 36:
		var a := TAU*j/36
		var radial := Vector3(cos(a),sin(a),0)
		var anchor := primary+radial*30
		box(anchor,Vector3(3.58,1.63,5.37),ORANGE if j%3==0 else SHALE,false,Vector3(0,0,a))
		box(anchor+radial*1.71,Vector3(.36,1.17,3.34),LEMON,false,Vector3(0,0,a))
		var hub := primary+Vector3.BACK*5
		beam(anchor+Vector3.BACK*3,hub+Vector3.BACK*3,.25,STEEL)
		beam(anchor+Vector3.BACK*3,primary+radial*26-Vector3.BACK,.22,BRASS)
		if j%6==0:
			beam(anchor,focus,.43,WHITE,true)
			beam(anchor+radial*2,focus+radial*4,.21,ORANGE)
			for k in 9:
				var mark := anchor.lerp(focus,.1*k+.05)
				beam(mark,mark+radial*(2+.2*k),.14,STEEL)
	# The black baffle and its brass collars are large enough to land on.
	cyl(focus,4.2,11,NAVY,true,AXIAL,24)
	for j in 8:
		cyl(focus+Vector3.BACK*(1.31*j-4.5),4.71,.48,BRASS if j%2 else PEARL,false,AXIAL,24)
	cyl(focus-Vector3.BACK*5.65,3.34,.39,GLASS,false,AXIAL,24)
	hoop(focus-Vector3.BACK*5.89,2.8,.25,LILAC)
	for s: int in [-1,1]:
		var foot := p+Vector3(23*s,0,13)
		cyl(foot+Vector3.UP*1.61,5.67,3.22,WHITE,true)
		for n in 4:
			cyl(foot+Vector3.UP*(.43+n*.77),5.76,.26,NAVY)
		beam(foot,primary+Vector3.RIGHT*29*s,1.26,STEEL,true)
		beam(foot,primary+Vector3(12*s,-26,0),1.12,GOLD,true)
		beam(foot,primary+Vector3(23*s,-19,-1),.67,PEARL)
		var lab := p+Vector3(s*39,0,1)
		_work_shed(lab,22,29,BRASS if s<0 else VIOLET)
		_convoy_sign(lab+Vector3(0,5.66,-14),"MIRROR PLANT" if s<0 else "TRACKING",16,1.98,LIGHT,PI)
		for n in 2:
			_bin_wall(lab+Vector3(9*n-4.5,0,12.38),7,6,STEEL if s<0 else AZURE,-1)
		for n in 3:
			for d: int in [-1,1]:
				var station := lab+Vector3(6*d,0,n*6-7)
				if s>0:
					console_panel(station,PI/2*d*-1,STEEL)
					chair(station-Vector3.RIGHT*d*1.17,PI/2*d*-1,ORANGE)
					console_panel(station+Vector3.BACK*2,PI/2*d*-1,NAVY)
				else:
					_polisher(station)
		stop_at("Mirror plant" if s<0 else "Tracking room",lab)
		for n in 12:
			var jack := p+Vector3(s*(4*n+4),-1.95,-17.9)
			box(jack,Vector3(3.74,3.67,1.45),WHITE,false)
			box(jack-Vector3.BACK*.81,Vector3(2.9,2.63,.22),NAVY,false)
			for k in 5:
				box(jack+Vector3(0,.94-k*.44,-.99),Vector3(2.53,.16,.26),ICE if k==4 else STEEL,false)
	# Low landing lip towards Pelican and a wide side exit for the final ascent.
	_rise(Vector3(-170,234,182),BALEEN)
	stop_at("Polaris alignment deck",p)
	stop_at("Primary mirror",p+Vector3(0,0,15))
	walk_line([p+Vector3(-22,0,-11),p+Vector3(22,0,-11)])
	_scope_finds()


func _polisher(p: Vector3):
	cyl(p+Vector3.UP*.54,1.73,1.08,STEEL,true)
	cyl(p+Vector3.UP*1.14,1.67,.16,PEARL)
	cyl(p+Vector3.UP*1.26,1.22,.12,GOLD,false,Vector3.ZERO,6)
	for n in 6:
		var a := TAU*n/6.
		var arm := p+Vector3(cos(a),0,sin(a))*1.42
		box(arm+Vector3.UP*1.31,Vector3(.44,.32,.37),BLACK,false,Vector3(0,-a,0))
		cyl(arm+Vector3.UP*1.56,.13,.21,ORANGE)
	var motor := p+Vector3(1.66,0,0)
	cyl(motor+Vector3.UP*1.43,.3,2.86,NAVY)
	beam(motor+Vector3.UP*2.66,p+Vector3.UP*2.24,.17,ORANGE)
	cyl(p+Vector3.UP*1.83,.14,.97,STEEL)
	cyl(p+Vector3.UP*1.43,.69,.19,WHITE)


func _scope_finds():
	var rig := SCOPE+Vector3(-39,0,8)
	desk(rig,0,STEEL)
	var lens := rig+Vector3(-.48,1.31,0)
	cyl(lens,.12,.42,GOLD,false,FLAT)
	cyl(lens+Vector3.RIGHT*.24,.15,.12,BLACK,false,FLAT)
	cyl(lens+Vector3.RIGHT*.31,.13,.04,ICE,false,FLAT)
	for j in 3:
		var a := TAU*j/3
		beam(lens,lens+Vector3(cos(a)*.29,-.51,sin(a)*.29),.031,BRASS)
	orb(rig+Vector3(.65,.97,0),Vector3.ONE*.31,AZURE)
	var chart := SCOPE+Vector3(39,2.71,10)
	box(chart,Vector3(7.74,4.12,.32),GLASS)
	var dots := [Vector2(-3,1.56),Vector2(-3,-1.56),Vector2(-1.2,0),Vector2(0,1),Vector2(1.66,1),Vector2(3,0),Vector2(1.66,-1),Vector2(0,-1),Vector2(-1.2,0),Vector2(-3,1.56)]
	for j in dots.size()-1:
		var star := chart+Vector3(dots[j].x,dots[j].y,-.21)
		orb(star,Vector3.ONE*.21,LEMON)
		beam(star,chart+Vector3(dots[j+1].x,dots[j+1].y,-.21),.038,ICE)
	orb(chart+Vector3(1.74,.31,-.23),Vector3.ONE*.3,LIGHT)
	var owl := SCOPE+Vector3(5,1.86,18)
	beam(owl+Vector3(-3,-.69,0),owl+Vector3(3,-.69,0),.15,STEEL)
	for d: int in [-1,1]:
		beam(owl+Vector3(3*d,-.69,0),owl+Vector3(3*d,-1.86,0),.14,STEEL)
		orb(owl+Vector3(.48*d,-.21,0),Vector3(.25,.89,.51),STEEL)
		cyl(owl+Vector3(.24*d,.86,0),.19,.41,STEEL,false,Vector3.ZERO,4,0.)
		cyl(owl+Vector3(.24*d,.42,-.42),.22,.09,GOLD,false,AXIAL)
		cyl(owl+Vector3(.24*d,.42,-.47),.12,.11,BLACK,false,AXIAL)
	orb(owl,Vector3(1.04,1.21,.92),PEARL)
	orb(owl+Vector3.UP*.46,Vector3(1.22,.83,.94),DECK)
	cyl(owl+Vector3(0,.17,-.51),.13,.22,BRASS,false,-AXIAL,5,0.)

func _baleen():
	var p := BALEEN
	box(p-Vector3.UP*1.15,Vector3(40,2.3,89),DECK)
	cyl(p+Vector3(0,-1.5,-41),19,3,DECK,true,Vector3.ZERO,32)
	orb(p+Vector3(0,-9.33,-38),Vector3(46,18.5,55),AZURE,true)
	orb(p+Vector3(0,-13.69,-41),Vector3(43,15,51),PEARL,true)
	# A blue listening vessel with a split tail and an open flank for boarding.
	for n in range(-12,12):
		var a := TAU*n/24.
		var radial := Vector3(cos(a),sin(a),0)
		var tint := AZURE if n>=-3 or n<=-10 else PEARL
		var side := p+radial*20.64
		var rot := Vector3(0,0,a)
		var missing := n in [0,1,2,10,11,-12]
		for j in 9:
			if missing and j>=3 and j<=5: continue
			var mid := side+Vector3.BACK*(j-4)*9.84
			box(mid,Vector3(1.28,5.52,9.91),tint,true,rot)
			box(mid+radial*.69,Vector3(.16,5.22,9.42),GLASS if n in [1,11] else tint,false,rot)
			box(mid+radial*.84,Vector3(.21,5.33,.27),STEEL,false,rot)
			if n in [1,11]:
				for d: int in [-1,1]:
					box(mid+Vector3.BACK*2.34*d+radial*.87,Vector3(.09,3.1,3.79),ICE,false,rot)
			elif n<=-4 and n>=-9:
				for k in 3:
					box(mid+radial*.91+Vector3(0,0,3*k-3),Vector3(.21,4.47,.58),SHALE,false,rot)
			elif j%3==1:
				box(mid+radial*.98,Vector3(.25,2.37,1.66),ORANGE,false,rot)
	# Ribbed roof with a long dorsal aerial.
	for n in 9:
		var rib := p+Vector3.BACK*(n-4)*9.84
		for j in range(3,9):
			var a := TAU*j/24
			var b := TAU*(j+1)/24
			beam(rib+Vector3(cos(a),sin(a),0)*19.84,rib+Vector3(cos(b),sin(b),0)*19.84,.41,PEARL)
			beam(rib+Vector3(cos(a),sin(a),0)*19.4,rib+Vector3(cos(b),sin(b),0)*19.4,.13,ICE)
		box(rib+Vector3.UP*21.3,Vector3(5.6,1.32,9.31),NAVY,false)
		for k in 3:
			var aerial := rib+Vector3((k-1)*1.61,22,0)
			var tip := aerial+Vector3(0,5+6*cos((n-4)*.49)+k*1.61,3.2)
			beam(aerial,tip,.28,WHITE)
			orb(tip,Vector3.ONE*.94,LILAC)
	cyl(p+Vector3.BACK*58,20,28,AZURE,true,AXIAL,24,7)
	cyl(p+Vector3.BACK*75,7,8,PEARL,true,AXIAL,16,4)
	for j in 6:
		cyl(p+Vector3.BACK*(47+4*j),19.22-1.87*j,.91,MINT,false,AXIAL,24)
	for d: int in [-1,1]:
		var fin := p+Vector3(d*28,-1.11,3)
		box(fin,Vector3(27,2.22,19),AZURE,true,Vector3(0,-d*.31,0))
		box(fin-Vector3.UP*2.1,Vector3(25,2.39,17),PEARL,true,Vector3(0,-d*.31,0))
		for j in 9:
			box(fin+Vector3(d*(j*2.44-8),1.064,(j*2.44-8)*.31),Vector3(.71,.11,16),ICE if j%3 else WHITE,false,Vector3(0,-d*.31,0))
		var tail := p+Vector3(d*16,3,83)
		orb(tail,Vector3(39,5,17),AZURE,true,Vector3(0,-d*.39,.22*d))
		for j in 8:
			var fluke := tail+Vector3(d*(3.37*j-9),.74*j-1.91,1.22*j-3.69)
			beam(fluke-Vector3.BACK*6,fluke+Vector3.BACK*6,.49,MINT)
		beam(p+Vector3.BACK*77,tail,.86,WHITE)
		var eye := p+Vector3(21*d,-7,-44)
		orb(eye,Vector3(3,6.7,6.7),BLACK)
		cyl(eye+Vector3.RIGHT*1.36*d,2.23,.42,ICE,false,FLAT)
		cyl(eye+Vector3.RIGHT*1.67*d,1.32,.47,NAVY,false,FLAT)
		for n in 7:
			var brow := eye+Vector3(d*.5,3.4,n-3)
			orb(brow,Vector3(.71,.62,1.3),MINT)
	# Recording room at the taper. The central gangway leads to the auditorium.
	for s: int in [-1,1]:
		for n in 6:
			_reel_bank(p+Vector3((4.4+5.34*(n%3))*s,0,29+10*(n/3)))
		for n in 3:
			console_panel(p+Vector3(6.4*s,0,14+n*3),-PI/2*s,STEEL)
			chair(p+Vector3(5.33*s,0,14+n*3),-PI/2*s,VIOLET)
			_bin_wall(p+Vector3(s*13,0,14+n*4),7,5,NAVY,1)
		for k in 4:
			var row := p+Vector3(s*9,0,-11-k*4.21)
			box(row+Vector3.UP*.17,Vector3(13,.34,2.28),SHALE)
			for j in 6:
				var seat := row+Vector3(j*1.94-4.85,.34,0)
				chair(seat,0,VIOLET if k%2 else AZURE)
				box(seat+Vector3(0,1.16,.22),Vector3(.67,.33,.19),ORANGE,false)
				for d: int in [-1,1]:
					box(seat+Vector3(.39*d,.73,0),Vector3(.14,.11,.68),PEARL,false)
					box(seat+Vector3(.39*d,.41,0),Vector3(.11,.62,.62),NAVY,false)
					box(seat+Vector3(.39*d,.81,-.23),Vector3(.081,.06,.11),ICE,false)
		_convoy_sign(p+Vector3(-s*19.1,11.72,0),"BALEEN   /   RADIO",23,2.7,LIGHT,-s*PI/2)
		beam(p+Vector3(16*s,0,-37),p+Vector3(16*s,10,-37),.41,STEEL)
		for j in 4:
			var stack := p+Vector3(14*s,2+j*3,-37.5)
			box(stack,Vector3(3,2.91,2.1),NAVY)
			cyl(stack+Vector3.BACK,1.31,.39,STEEL,false,AXIAL)
			cyl(stack+Vector3.BACK*1.26,1.1,.41,BLACK,false,AXIAL)
			cyl(stack+Vector3.BACK*1.45,.43,.25,VIOLET,false,AXIAL)
			hoop(stack+Vector3.BACK*1.42,1.05,.08,LILAC,Vector3.ZERO,false,16)
	_organ(p+Vector3(0,0,-35))
	_musical_finds()
	stop_at("Baleen boarding fin",p-Vector3.RIGHT*30+Vector3.BACK*4)
	stop_at("Listening cabin",p-Vector3.BACK*18)
	stop_at("Recording racks",p+Vector3.BACK*23)
	stop_at("Radio organ",p-Vector3.BACK*31)
	stop_at("Whale bow",p-Vector3.BACK*53)
	walk_line([p+Vector3.BACK*42,p-Vector3.BACK*31])


func _reel_bank(p: Vector3):
	box(p+Vector3.UP*2.3,Vector3(4.91,4.6,1.97),NAVY)
	for j in 4:
		var base := p+Vector3(0,.41+j*.65,-1.01)
		box(base,Vector3(4.55,.62,.11),STEEL,false)
		for k in 10:
			box(base+Vector3(k*.41-1.86,0,-.084),Vector3(.34,.39,.11),BLACK,false)
			box(base+Vector3(k*.41-1.86,.036,-.15),Vector3(.19,.052,.04),LEMON if k%3 else ICE,false)
	for d: int in [-1,1]:
		var hub := p+Vector3(1.18*d,3.53,-1.11)
		cyl(hub,.97,.22,BRASS,false,AXIAL)
		cyl(hub-Vector3.BACK*.146,.83,.13,BLACK,false,AXIAL)
		cyl(hub-Vector3.BACK*.231,.26,.09,PEARL,false,AXIAL)
		for k in 6:
			var a := TAU*k/6.
			box(hub+Vector3(.57*cos(a),.57*sin(a),-.23),Vector3(.73,.08,.071),PEARL,false,Vector3(0,0,a))
	if p.x<BALEEN.x or p.z>BALEEN.z+30 or p.x>BALEEN.x+5:
		beam(p+Vector3(-1.18,2.59,-1.27),p+Vector3(1.18,2.59,-1.27),.028,BRASS)
	else:
		var prev := Vector3.ZERO
		for j in 33:
			var a := TAU*j/32
			var curve := p+Vector3(.81*pow(sin(a),3),3.2+.052*(13*cos(a)-5*cos(2*a)-2*cos(3*a)-cos(4*a)),-1.43)
			if j>0: beam(prev,curve,.042,CORAL)
			prev = curve


func _organ(p: Vector3):
	for n in 37:
		var pipe := p+Vector3((n-18)*.62,0,-4)
		var h := 6.1+8.4*absf(cos(n*PI/18))
		cyl(pipe+Vector3.UP*h*.5,.29,h,BRASS,false,Vector3.ZERO,10)
		for y in [1,2.6,h-.72,h-.12]:
			cyl(pipe+Vector3.UP*y,.316,.14,LEMON if y>4 else STEEL)
		box(pipe+Vector3(0,3.32,.28),Vector3(.32,.66,.083),BLACK,false)
		box(pipe+Vector3(0,3.64,.34),Vector3(.39,.095,.05),PEARL,false)
		beam(pipe+Vector3.UP*.39,p+Vector3((n-18)*.26,.57,0),.053,GLASS)
	box(p+Vector3.UP*.57,Vector3(11,1.14,2),NAVY)
	for n in 49:
		var key_at := p+Vector3((n-24)*.21,1.18,.51)
		box(key_at,Vector3(.191,.11,.82),WHITE if n!=24 else GOLD,false)
		if n%7 in [0,1,3,4,5]:
			box(key_at+Vector3(.1,.081,-.18),Vector3(.12,.1,.51),BLACK,false)
		box(key_at+Vector3(0,.22,-1.25),Vector3(.15,.52,.21),STEEL,false)
		box(key_at+Vector3(0,.49,-1.25),Vector3(.14,.046,.19),ICE if n%2 else LILAC,false)
	var star := p+Vector3(0,1.48,.71)
	for k in 5:
		var a := k*TAU/5
		beam(star,star+Vector3(sin(a),cos(a),0)*.21,.069,LEMON)
	beam(star,star-Vector3.UP*.26,.021,BRASS)
	chair(p+Vector3.BACK*1.67,0,CORAL)


func _musical_finds():
	var seat := BALEEN+Vector3(-8.03,.91,-11)
	orb(seat,Vector3(.78,.56,.82),BLACK)
	orb(seat+Vector3(0,-.11,-.15),Vector3(.64,.32,.71),PEARL)
	for d: int in [-1,1]:
		orb(seat+Vector3(d*.13,.079,-.36),Vector3.ONE*.13,PEARL)
		orb(seat+Vector3(d*.13,.079,-.42),Vector3.ONE*.059,BLACK)
	for d: int in [-1,1]:
		orb(seat+Vector3(.23*d,.21,.38),Vector3(.44,.1,.28),BLACK)
	_headset(seat,.43,CORAL)
