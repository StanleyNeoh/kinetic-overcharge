@tool
extends "res://district/site.gd"

# The central island is cut away at the sides. Two constant-grade footpaths
# carry heavy objects while the open crown and the mist reward aerial entry.
const CHALK := "fffcf1@concrete_panels"
const LEDGE := "dddfca@concrete_panels"
const SHALE := "7c8983@rock_face_03"
const JADE := "96edcf@aerial_grass_rock"
const LEAF := "c5ec89@aerial_grass_rock"
const MOSS := "b2ce84@aerial_grass_rock"
const STONE := "f2e8d9@marble_01"
const OAK := "794634"
const ASH := "bb7e49"
const REED := "d6b567"
const DEEP := "402e31"
const INK := "263345"
const BRONZE := "c4894d"
const GOLD := "ffc870"
const LIGHT := "ffe891!"
const AQUA := "42d5c4"
const SPRAY := "bdfafc!"
const ORCHID := "ef658d"
const MILL := Vector3(-82,0,45)
const BATH := Vector3(77,0,-44)
var dice := RandomNumberGenerator.new()

func build():
	dice.seed = 618712
	flight_bounds(Catalog.FREEFALL,-64.)
	landscape(floor_limit,"e0f6ff@sky")
	forest_floor()
	broken_crown()
	distant_peaks()
	mill()
	bathhouse()
	boat_cave()
	shrine()
	pilgrim_paving()
	market()
	potters_stair()
	aqueduct()
	flight([Vector3(0,179.903,-170.25), Vector3(0,147,-104),
		Vector3(1,107,-44), Vector3(0,78,-2), Vector3(-6,49,26),
		Vector3(-5,53,67), Vector3(0,49,127), Vector3(42,41,176),
		Vector3(116,38,154), Vector3(168,33,99), Vector3(172,27,24),
		Vector3(149,31,-48), Vector3(93,29,-66)])

func randf_span(lo: float, hi: float) -> float:
	return dice.randf_range(lo,hi)

func radial(a: float) -> Vector3:
	return Vector3(cos(a),0,sin(a))

func bedrock(centre: Vector3, width: float, depth: float):
	var height := centre.y-floor_limit
	box(centre-Vector3.UP*height*.5,Vector3(width,height,depth),SHALE)

func forest_floor():
	box(Vector3(0,-5,0),Vector3(68,10,80),LEAF)
	bedrock(Vector3(0,-10,0),68,80)
	# These lobes connect the gable-roofed mill and the bathing caves to
	# the hill. Their irregular edges taper beneath the cloud line.
	for side in [-1,1]:
		var s := float(side)
		box(Vector3(s*72,-6,-s*13),Vector3(76,12,122),JADE)
		bedrock(Vector3(s*72,-12,-s*13),76,122)
		box(Vector3(s*26,-4,-s*57),Vector3(16,8,34),JADE)
		bedrock(Vector3(s*26,-8,-s*57),16,34)
		bedrock(Vector3(0,-2,s*60),36,40)
		for j in 10:
			var p := Vector3(s*(101+randf_span(-2,3)),-18,(-65+j*12)*s)
			rock(p,Vector3(31,35,32),LEDGE)
		for j in 6:
			rock(Vector3(64*s,-37,-23*s)+radial(TAU*j/6.)*26,
				Vector3(50,randf_span(49,67),51),SHALE,false)
		var end := Vector3(0,12,s*96)
		box(end-Vector3.UP*4,Vector3(68,8,32),MOSS)
		bedrock(end-Vector3.UP*8,68,32)
		plank(Vector3(0,0,s*40),Vector3(0,12,s*80),36,16,LEAF)
		for lane in [-14.,14.]:
			walk_line([end,end+Vector3.RIGHT*lane,Vector3(lane,12,s*80),
				Vector3(lane,0,s*40),Vector3.ZERO])
		# Fans of limestone embedded in grass trace the slope instead of paint.
		for j in 10:
			var t := (j+.5)*.1
			var pt := Vector3(0,12*t,(40.+40*t)*s)
			for bank in [-1,1]:
				var offset := 9.+4.*sin(t*TAU)
				plank(pt+Vector3(offset*bank,-.565,-2.*s),pt+Vector3(offset*bank,.635,2.*s),8.,.24,LEDGE,false)
				grass(pt+Vector3(bank*16.,0,randf_span(-.74,.74)),.38)
			rock(pt+Vector3(s*(25.+3*sin(t*TAU)),-7,0),Vector3(14,19,18),LEDGE)
			rock(pt+Vector3(-s*25,-16,0),Vector3(16,30,23),SHALE,false)
		for k in 8:
			rock(end+Vector3(k*10-36,-16,11),Vector3(21,30,20),CHALK)
		for k in 4:
			rock(end+Vector3(0,-37,0)+radial(k*PI*.5)*14,Vector3(35,71,36),SHALE,false)
		for bank in [-1,1]:
			var base := end+Vector3(bank*25,0,s*5)
			if side>0: giant_fig(base,bank)
			else: flutes(base)
			for j in 9:
				var tuft := base+radial(TAU*j/9.)*6.
				shrub(tuft,randf_span(.43,1.45))
				flower(tuft+Vector3.UP*.68,.65)
		var ch := Vector3(33*s,0,-s*19)
		channel(ch)
		for radius in [4.,4.6,5.]:
			hoop(ch-Vector3.UP*.04,radius,.07,SPRAY,Vector3(PI*.5,0,0))
		for j in 7:
			var q := ch+radial(TAU*j/7.)*8.9
			cyl(q+Vector3.UP*.4,.4,.8,LEDGE)
			cyl(q+Vector3.UP*.82,.35,.1,SPRAY)
		for j in 7:
			var plate := Vector3(s*randf_span(66,99),0,s*randf_span(18,43))
			if s>0 and plate.x>93: continue
			tree(plate,randf_span(8,19),"broadleaf")
			shrub(plate,1.7)
		stop_at("Fig clearing" if side>0 else "Basalt springs",end)
	# A split ring of low limestone and orchids marks the dry objective.
	for k in 56:
		var angle := k*TAU/56.
		var edge := radial(angle)
		var pt := edge*24.
		box(pt+Vector3.UP*.015,Vector3(.48,.035,2.47),LEDGE,false,Vector3(0,-angle,0))
		if absf(edge.z)>.76 or absf(edge.z)<.3 or k%5==0: continue
		var p := edge*(25.+2.*sin(k*8.))
		if p.distance_to(Vector3(33,0,-19))<9 or p.distance_to(Vector3(-33,0,19))<9: continue
		if k%3==0: rock(p,Vector3(4,4.9,5),CHALK)
		shrub(p,1.3)
		flower(p+Vector3.UP*.75,1.35)
	stop_at("Orchid bed",Vector3.ZERO)
	fig_tracks()
	falls_walk()

func flower(p: Vector3, h: float):
	beam(p,p+Vector3.UP*h,h*.038,"42765b")
	for i in 6:
		var a := TAU*i/6.
		orb(p+Vector3.UP*h+radial(a)*h*.21,Vector3(.46,.13,.23)*h,
			ORCHID if i%2 else "ffd3be",false,Vector3(0,-a,.35))
	orb(p+Vector3.UP*h,Vector3(.28,.28,.28)*h,GOLD)

func giant_fig(p: Vector3, side: int):
	var trunk := p+Vector3(-side*3,19,1)
	beam(p,trunk,3.5,OAK,true)
	for j in 7:
		var d := radial(j*TAU/7.)
		var root := p+d*4+Vector3.UP*2
		beam(trunk.lerp(p,.56),root,1.62,OAK,true)
		beam(root,p+d*9.,1.18,OAK,true)
		var limb := trunk+d*8.+Vector3.UP*randf_span(.1,7.)
		beam(trunk-Vector3.UP*5,limb,1.32,OAK,true)
		rock(limb+Vector3.UP*4,Vector3(18,12,16),JADE if j%2 else MOSS,false)
		tendril(limb,randf_span(5,12))

func tendril(p: Vector3, height: float):
	var foot := p-Vector3.UP*height
	beam(p,foot,.08,"335e48")
	for j in 6:
		orb(foot+Vector3((j%2-.5)*.4,height*j*.14,0),Vector3(.54,.9,.37),"91bd4c",false,Vector3(0,0,.52 if j%2 else -.52))

func flutes(p: Vector3):
	for j in 7:
		var q := p+Vector3(2.5*(j%3-1),0,j*2-6)
		var ht := randf_span(7,20)
		cyl(q+Vector3.UP*ht*.48,2.3,ht,SHALE,true,Vector3(.09,.4,.15),6)
		cyl(q+Vector3.UP*ht*.48+Vector3(-.15,1,.09)*ht*.5,2.28,.25,JADE,false,Vector3(.09,.4,.15),6)
	# Seven shell chimes tucked under a leaning lip.
	if p.x>0:
		var ledge := p+Vector3(-4,4,3.5)
		box(ledge,Vector3(6,.2,.18),OAK)
		for j in 7:
			var q := ledge+Vector3(j*.47-2.8,0,0)
			beam(q,q-Vector3.UP*(2.-.16*j),.024,REED)
			orb(q-Vector3.UP*(2.-.16*j),Vector3(.42,.57,.42)*(1.-j*.073),STONE)
			hoop(q-Vector3.UP*(2.-.16*j)+Vector3.FORWARD*.2,.11-j*.008,.027,BRONZE,Vector3.ZERO,false,8)

func fig_tracks():
	for j in 9:
		var toe := Vector3(8+j*.97,12.015,100.+.17*(j%2))
		for k in 3:
			orb(toe+Vector3(0,0,.12*(k-1)),Vector3(.33,.03,.075),DEEP,false,Vector3(0,.3*(1-k),0))
	var p := Vector3(16.8,12.19,100)
	orb(p,Vector3(1.1,.37,.38),"9eb455")
	orb(p+Vector3.RIGHT*.48,Vector3(.53,.34,.53),"b1d969")
	for s in [-1,1]:
		orb(p+Vector3(.57,.1,.2*s),Vector3.ONE*.1,INK)
		for x in [-.28,.28]:
			beam(p+Vector3.RIGHT*x,p+Vector3(x-.12,-.14,.36*s),.071,"9eb455")
	beam(p+Vector3.LEFT*.47,p+Vector3(-1.12,-.16,.31),.07,"9eb455")

# White water breaks into separate streams for the last ten metres.
# A dry limestone tunnel on the back side stays usable from both ends.
func falls_walk():
	var lip := Vector3(-48,80,0)
	cascade(lip,80,28)
	orb(Vector3(-42,.019,0),Vector3(24,.09,38),"2f9c9c")
	orb(Vector3(-45,.04,0),Vector3(15,.09,27),AQUA)
	for i in 32:
		var a := TAU*i/32.
		var p := Vector3(-42+cos(a)*12,.09,sin(a)*19)
		if p.x>=-39 and p.z>=12: p.z=11.
		if i%3==1:
			rock(p,Vector3(2.,randf_span(.72,2.45),1.65),CHALK)
		else:
			grass(p,randf_span(.48,1.4))
	for j in 8:
		var p := Vector3(-71,.01,-18+j*5)
		rock(p,Vector3(13,18,8),SHALE)
		rock(p+Vector3(11,9,0),Vector3(21,7,12),CHALK)
		rock(p+Vector3(10,11,0),Vector3(20,6,10),MOSS,false)
		tendril(p+Vector3(16,8,0),randf_span(3,6))
		if j%2==0:
			rock(p+Vector3(18,3,0),Vector3(3,12,3),LEDGE)
			shrub(p+Vector3(16,0,0),1.2)
		for k in 4:
			var stem := p+Vector3(7+randf_span(-1,1),0,k*.97)
			for n in 7:
				var d := radial(n*TAU/7.)
				beam(stem,stem+d*.55+Vector3.UP*1.7,.035,"b5d671")
				orb(stem+d*.94+Vector3.UP*1.45,Vector3(1.17,.14,.37),"87ce6e",false,Vector3(0,-n*TAU/7.,-.54))
	stop_at("Fern tunnel",Vector3(-60,0,0))
	# Airborne nest above fallen spoons on the orchid bank.
	var nest := Vector3(-37,1.12,9)
	tree(nest-Vector3.UP*1.12,7,"dead")
	for n in 3: flower(nest+radial(n*2.)*.82,1.23)
	for n in 3: hoop(nest+Vector3.UP*(n*.07),.38+n*.08,.055,OAK,Vector3(PI*.5,0,0),false,11)
	for n in 7:
		var v := radial(n*TAU/7.)
		beam(nest+v*.19,nest+v*.65+Vector3.UP*.25,.021,STONE)
		orb(nest+v*.70+Vector3.UP*.27,Vector3(.21,.08,.14),"d5edff")
	# Water runs south through an open timber channel to the wheel.
	var top := Vector3(-62,12,43)
	plank(Vector3(-49,13,5),top,3.4,1.1,OAK)
	plank(Vector3(-49,13.03,5),top+Vector3.UP*.04,3.05,.08,AQUA,false)
	for j in 4:
		var foot := Vector3(-49,13,5).lerp(top,j/4.)
		beam(foot,foot-Vector3.UP*13.,.26,DEEP,true)

func cascade(p: Vector3, length: float, breadth: float):
	box(p-Vector3.UP*length*.5,Vector3(1.15,length,breadth),"3dbada@Waterfall",false)
	var n := ceili(breadth*1.8)
	for j in n:
		var head := p+Vector3(randf_span(-.81,.81),.03*(j%3+1),(j-(n-1)*.5)*breadth/n)
		var foot := head+Vector3(randf_span(.1,1.65),-length,0)
		var tint := ["49cfe6@Waterfall","85f5ee!","35bbde@Waterfall","d1ffff@Waterfall"][j%4] as String
		beam(head,foot,randf_span(.13,.44),tint)
		orb(foot,Vector3(4,randf_span(.8,4.7),2.3),"d0fcffa8!")
		for k in 2:
			orb(foot+Vector3(randf_span(.2,2.5),randf_span(1,5),0),Vector3.ONE*randf_span(.12,.52),SPRAY)
		var drop := head.lerp(foot,randf_span(.18,.84))+Vector3.RIGHT
		beam(drop,drop+Vector3.UP*length*.13,.075,SPRAY)

func broken_crown():
	# The broken annulus is a true open eye. Limestone bedrock and inclined
	# piers hold up an incomplete series of arches around the inside lip.
	for i in 24:
		var angle := TAU*i/24.
		var d := radial(angle)
		var e := radial(angle+TAU/24.)
		var a := d*52+Vector3.UP*80
		var b := e*52+Vector3.UP*80
		if i in [4,5,8,17,19,20]: continue
		plank(a,b,16,6,CHALK)
		plank(a+d*5+Vector3.UP*.04,b+e*5+Vector3.UP*.04,5,.17,MOSS,false)
		rock(a-Vector3.UP*7,Vector3(16,13,18),LEDGE)
		if i%3!=0: tendril(a-Vector3.UP*4-d*6.,randf_span(8,26))
		if i in [3,7,13,15,18,23]: continue
		pier(a,12.)
		if i in [0,1,9,10,11,21]:
			arch_walk(a,b,9.,1.7)
		if i in [0,11,21]: tree(a+d*5,20,"broadleaf")
	for q in [Vector3(52,0,-2),Vector3(-58,0,-35),Vector3(32,0,43),Vector3(-36,0,54)]:
		var p: Vector3 = q
		var target := p.normalized()*52+Vector3.UP*76
		var knuckle := p.lerp(target,.5)+p.normalized()*9.
		beam(p,knuckle,4.3,LEDGE,true,8)
		beam(knuckle,target,3.45,CHALK,true,8)
		for j in 5:
			var joint := knuckle.lerp(target,j/5.)
			rock(joint,Vector3(11,16,12),JADE if j%3==1 else LEDGE)
			tendril(joint-p.normalized()*5,randf_span(7,16))
	# The rim feeds a pool before the water divides into ribbons.
	orb(Vector3(-54,80,0),Vector3(15,.37,31),AQUA)
	stop_at("Shattered crown",Vector3(47,80,2))
	# Independent floating pond above the axis of the trial.
	var start := Vector3(0,179,-185)
	box(start-Vector3.UP*2,Vector3(42,4,30),CHALK)
	cyl(start-Vector3.UP*20,5,34,LEDGE,true,Vector3.ZERO,9,21)
	for n in 12:
		rock(start-Vector3.UP*10+radial(n*TAU/12.)*13,Vector3(16,19,13),LEDGE)
	orb(start+Vector3(-4,.01,-6),Vector3(29,.23,13),AQUA)
	for s in [-1,1]:
		pier(start+Vector3(12*s,0,10),8.)
		tree(start+Vector3(17*s,0,-9),14,"bamboo")
		beam(start+Vector3(-10,0,5+s*.73),start+Vector3(-3,0,5+s*.73),.49,OAK,true)
		cyl(start+Vector3(-7,.57,-5-s*3.),.64,.1,STONE,false,Vector3(PI*.5,0,0))
	stop_at("Header pond",start)
	for j in 5:
		var v := start+Vector3(0,.03,j*2.+3)
		for s in [-1,1]:
			beam(v+Vector3(s*1.2,0,-.76),v,.10,LIGHT)
	for s in [-1,1]:
		var left := Vector3(s*16,178,-186)
		var right := Vector3(s*38,84,-39)
		for j in 34:
			var t := j/34.
			var q := left.lerp(right,t)-Vector3.UP*22*sin(PI*t)
			hoop(q,3.63,.44,INK,Vector3(0,PI*.5,j%2*PI*.5),false,9)

func pier(p: Vector3, h: float):
	for s in [0.,h-1.55]:
		box(p+Vector3.UP*(s+.52),Vector3(4.5,1.04,4.5),STONE,p.length()<200.)
		cyl(p+Vector3.UP*(s+1.14),2.21,.3,BRONZE)
		cyl(p+Vector3.UP*(s+1.40),2.07,.30,CHALK)
	cyl(p+Vector3.UP*h*.5,1.58,h,STONE,true)
	for i in 12:
		cyl(p+Vector3.UP*h*.5+radial(i*TAU/12.)*1.5,.17,h-2.,LEDGE)

func arch_walk(a: Vector3,b: Vector3,h: float,r: float):
	var last := a+Vector3.UP*h
	var sections := 5 if a.length()>200. else 8
	for i in range(1,sections+1):
		var t := i*PI/sections
		var p := a.lerp(b,.5-.5*cos(t))+Vector3.UP*(h+sin(t)*a.distance_to(b)*.5)
		beam(last,p,r if i%2 else r*.97,CHALK if i%2 else STONE,true,8)
		last=p

func distant_peaks():
	for i in 20:
		var a := TAU*i/20.
		var span := randf_span(16,41)
		var h := randf_span(39,108)
		var p := radial(a)*randf_span(228,370)+Vector3.UP*randf_span(-36,125)
		# Leave the clay road and the western stair free of outlying peaks.
		if p.x < -80 and p.z < 90: p.x = -490 + p.x*.3
		cyl(p-Vector3.UP*h*.5,span*.13,h,LEDGE,true,Vector3.ZERO,9,span)
		cyl(p-Vector3.UP*.48,span,1.,MOSS,true,Vector3.ZERO,9)
		for j in 6:
			var v := p+radial(j*TAU/6.)*span
			rock(v-Vector3.UP*14,Vector3(17,24,22),CHALK,false)
			if j%3==0: tendril(v,randf_span(12,31))
		if i%2==0:
			pier(p-Vector3.RIGHT*6,13.)
			pier(p+Vector3.RIGHT*6,13.)
			arch_walk(p-Vector3.RIGHT*6,p+Vector3.RIGHT*6,9.,1.84)
		else: tree(p,22,"broadleaf")
		if i%5==0: cascade(p-Vector3.RIGHT*span,h+93,8)
		for j in 8:
			var bank := radial(a)*randf_span(140,400)+radial(j*TAU/8.)*60.
			orb(bank-Vector3.UP*randf_span(60,89),Vector3(138,44,112),"e0f6ff")

# Traditional mill. The receive door admits whole sack carts, while the
# two hidden openings on the second row are masked by stored materials.
func mill():
	var p := MILL
	box(p+Vector3(0,-.1,0),Vector3(37,.24,25),ASH)
	for j in 42:
		box(p+Vector3(-18+j*.86,.024,0),Vector3(.032,.008,25),OAK,false)
	for s in [-1,1]:
		plank(p+Vector3(0,10,0),p+Vector3(0,6,14*s),40,.48,"af4736")
		for j in 37:
			beam(p+Vector3(j-18,10,0),p+Vector3(j-18,6,14*s),.10,"e56d39")
		beam(p+Vector3(-20,6,14*s),p+Vector3(20,6,14*s),.23,DEEP)
		for end in [-18,18]:
			for k in 12:
				var y := 9.32-k*.278
				box(p+Vector3(end,(y+5.72)*.5,(k+.5)*s),Vector3(.4,y-5.72,1.02),ASH,false)
	for x in [-12,0,12]:
		for z in [-12,0,12]:
			var opening: bool = z==0 or abs(x)==12
			mill_wall(p+Vector3(x,0,z),false,opening)
	for x in [-18,-6,6,18]:
		for z in [-6,6]:
			var opening: bool = x==-6 or (x==6 and z==-6) or (x==-18 and z==6) or (x==18 and z==6)
			mill_wall(p+Vector3(x,0,z),true,opening)
		for z in [-12,0,12]:
			box(p+Vector3(x,3,z),Vector3(.52,6,.52),DEEP)
	for x in [-12,0,12]:
		for z in [-6,6]:
			lamp(p+Vector3(x,5.2,z))
			hoop(p+Vector3(x,5.05,z),.83,.06,BRONZE,Vector3(PI*.5,0,0))
			for k in range(-4,5,2):
				box(p+Vector3(x+k,5.66,z),Vector3(.18,.32,12),OAK,false)
	sign_text(p+Vector3(12,4,12.29),"SPRING MILL",.68,LIGHT)
	sign_text(p+Vector3(-12,4,12.29),"GRAIN    /    SCALES",.55,REED)
	waterwheel(Vector3(-62,5.9,43))
	# Millstones, drive gear above and a small tachometer.
	var grinder := p+Vector3(3,0,-2.7)
	for k in 2:
		cyl(grinder+Vector3.UP*(.47+k*.77),1.63,.73,LEDGE,true)
		hoop(grinder+Vector3.UP*(.47+k*.77),1.63,.067,INK,Vector3(PI*.5,0,0))
	cyl(grinder+Vector3.UP*3.2,.19,4.1,DEEP)
	cyl(grinder+Vector3.UP*4.65,1.21,.28,ASH)
	for j in 16:
		var a := TAU*j/16.
		box(grinder+Vector3.UP*4.65+radial(a)*1.24,Vector3(.38,.46,.21),OAK,false,Vector3(0,-a,0))
	cyl(grinder+Vector3(-1.17,2.31,0),.23,1.3,ASH,false,Vector3.ZERO,8,.71)
	for j in 36:
		orb(grinder+radial(j*2.1)*randf_span(1.72,2.47)+Vector3.UP*.04,Vector3(.24,.025,.11),STONE)
	gauge_board(p+Vector3(-3,1.52,-11.71))
	# Receiving trolley, hoist and sacks.
	var cart := p+Vector3(15.57,0,8.)
	box(cart+Vector3.UP*.8,Vector3(2,.23,3),ASH,true)
	for s in [-1,1]:
		beam(cart+Vector3(.8*s,.8,0),cart+Vector3(.8*s,1.16,-2.42),.09,OAK)
		for z in [-.8,.8]:
			cyl(cart+Vector3(s*.92,.44,z),.46,.24,OAK,false,Vector3(0,0,PI*.5))
			hoop(cart+Vector3(s*.92,.44,z),.45,.07,INK,Vector3(0,PI*.5,0))
		sack(cart+Vector3(.36*s,.91,.45))
		beam(cart+Vector3(.8*s,.96,0),cart+Vector3.UP*3.28,.062,REED)
	cyl(cart+Vector3.UP*4.8,.56,.42,DEEP,false,Vector3(PI*.5,0,0))
	beam(cart+Vector3.UP*3.24,cart+Vector3.UP*5.58,.06,REED)
	# Granary bins.
	for j in 3:
		var bin := p+Vector3(-16.25,0,-9.5+j*3.45)
		box(bin+Vector3.UP*.79,Vector3(2.5,1.5,2.9),OAK)
		orb(bin+Vector3.UP*1.56,Vector3(2.39,.55,2.76),REED)
		sign_text(bin+Vector3(1.28,.9,0),"0"+str(j+1),.43,LIGHT,PI*.5)
		for s in [-1,1]: box(bin+Vector3(1.26,.8,1.27*s),Vector3(.08,1.62,.16),ASH,false)
	for j in 27:
		orb(p+Vector3(-15+j*.29,.046,-9.4+sin(j*.22)*.34),Vector3(.086,.07,.12),REED)
	orb(p+Vector3(-6.2,.08,-9.4),Vector3(.1,.36,.32),INK)
	# Accounts desk, scales and beam balance.
	var weigh := p+Vector3(-15.39,0,9.6)
	desk(weigh,0,ASH)
	chair(weigh+Vector3.BACK*1.18)
	book(weigh+Vector3(-.5,.83,.12))
	var pivot := weigh+Vector3(.43,1.69,0)
	beam(pivot-Vector3.UP*.89,pivot,.044,BRONZE)
	beam(pivot-Vector3.RIGHT*.47,pivot+Vector3.RIGHT*.47,.034,GOLD)
	for s in [-1,1]:
		var pan := pivot+Vector3(.36*s,-.37,0)
		cyl(pan,.18,.059,BRONZE)
		for k in 3:
			beam(pan+radial(TAU*k/3.)*.165,pan+Vector3.UP*.37,.012,REED)
	for i in 8: box(weigh+Vector3(i*.069-.12,.845,-.26),Vector3(.034,.05,.18),REED,false)
	# Wheelwright's hand tools and chart.
	var shop := p+Vector3(9.3,0,-9.76)
	desk(shop)
	chair(shop+Vector3(.16,0,1.18))
	for i in 4:
		beam(shop+Vector3(-.64+i*.27,.83,-.24),shop+Vector3(-.59+i*.27,.83,.24),.039,OAK)
		box(shop+Vector3(-.62+i*.27,.83,-.24),Vector3(.13,.09,.2),INK,false)
	for j in 3:
		var paddle := p+Vector3(15.43+j*.61,0,-7.7)
		box(paddle+Vector3.UP*1.24,Vector3(.1,2.48,.18),OAK,false)
		box(paddle+Vector3.UP*.98,Vector3(.18,1.5,.83),ASH,false)
		if j<2: cyl(paddle+Vector3.UP*1.4,.06,.22,INK,false,Vector3(0,0,PI*.5))
		else:
			for k in 14:
				var v := paddle+Vector3(.105,.44+.08*k,sin(k*.55)*.19)
				beam(v,v+Vector3(0,.08,(sin((k+1)*.55)-sin(k*.55))*.19),.036,AQUA)
			for k in [0,13]: orb(paddle+Vector3(.115,.44+.08*k,sin(k*.55)*.19),Vector3(.09,.15,.15),LIGHT)
	# A concealed way through the store and a recess beside the drive.
	for j in 7:
		sack(p+Vector3(-3.92,0,4.+j*.71))
		if j%2==1: sack(p+Vector3(-3.92,1.,4.+j*.71))
	box(p+Vector3(-3.92,.88,6.13),Vector3(.64,1.76,4.89),REED)
	for j in 8: box(p+Vector3(j*.52-2,1.47,1.8),Vector3(.47,2.94,.12),ASH,false)
	box(p+Vector3(0,1.45,1.85),Vector3(4,2.9,.13),OAK)
	var bed := p+Vector3(1,0,8)
	box(bed+Vector3.UP*.05,Vector3(5.9,.07,3.38),REED,false)
	for j in 32: box(bed+Vector3(.17*j-2.6,.09,0),Vector3(.027,.015,3.3),OAK,false)
	for s in [-1,1]:
		beam(bed+Vector3(2.7*s,0,0),bed+Vector3(2.7*s,2.45,0),.15,OAK,true)
	for j in 12:
		var x := (j-6)*.44
		var v := bed+Vector3(x,.76+x*x*.19,0)
		plank(v,v+Vector3(.44,.0836*(2*x+.44),0),1.2,.072,ORCHID if j%3==0 else STONE,false)
		if j%3: continue
		var bird := v+Vector3(0,2.3,.32)
		beam(bird,bed+Vector3(x,5.5,.32),.012,INK)
		for s in [-1,1]:
			box(bird+Vector3(.17*s,0,0),Vector3(.4,.025,.22),STONE,false,Vector3(.1,0,.56*s))
	lantern(bed+Vector3(2.28,.45,1.29))
	stop_at("Miller's refuge",p+Vector3(0,0,5))
	stop_at("Grindstones",p+Vector3(0,0,-6))
	stop_at("Weigh room",p+Vector3(-12,0,6))

func mill_wall(p: Vector3, turn: bool, open: bool):
	var x := Vector3.BACK if turn else Vector3.RIGHT
	var slab := Vector3(.33,5.8,4.22) if turn else Vector3(4.22,5.8,.33)
	for s in [-1,1]:
		var q: Vector3 = p+x*3.9*s
		box(q+Vector3.UP*2.91,slab,ASH)
		for i in 8:
			box(q+Vector3.UP*(i*.71+.44),slab*Vector3(1.08,.015,1.08),OAK,false)
		box(p+x*1.9*s+Vector3.UP*2.9,Vector3(.46,5.8,.46),OAK,false)
	if open:
		box(p+Vector3.UP*4.68,slab*Vector3(1,.39,1),OAK)
	else:
		box(p+Vector3.UP*.62,slab*Vector3(1,.22,1),OAK)
		box(p+Vector3.UP*5.,slab*Vector3(1,.28,1),OAK)
		for i in range(-3,4):
			box(p+x*i*.52+Vector3.UP*2.77,Vector3(.12,3.38,.12),DEEP,i%2==0)
		box(p+Vector3.UP*2.42,slab*Vector3(1,.034,1),OAK,false)

func waterwheel(p: Vector3):
	beam(p+Vector3.LEFT*19,p+Vector3.RIGHT*2.5,.4,DEEP,true)
	rotate_detail(p,Vector3(.39,0,0))
	for s in [-1,1]:
		var hub: Vector3 = p+Vector3.RIGHT*s*1.55
		hoop(hub,4.98,.32,OAK,Vector3(0,PI*.5,0))
		hoop(hub,4.55,.13,BRONZE,Vector3(0,PI*.5,0))
		for j in 12:
			var v := Vector3.UP.rotated(Vector3.RIGHT,j*TAU/12.)
			beam(hub,hub+v*4.95,.17,ASH)
			orb(hub+v*4.95+Vector3.RIGHT*s*.28,Vector3.ONE*.19,BRONZE)
	for j in 24:
		var a := TAU*j/24.
		var d := Vector3.UP.rotated(Vector3.RIGHT,a)
		box(p+d*5.2,Vector3(3.3,.81,.25),ASH,false,Vector3(a,0,0))
	fixed_detail()
	hoop(p,5.13,1.46,OAK,Vector3(0,PI*.5,0),true,12)
	cyl(p,.83,3.4,OAK,true,Vector3(0,0,PI*.5),20)
	cyl(p+Vector3.RIGHT*1.69,.91,.5,BRONZE,false,Vector3(0,0,PI*.5))
	orb(p-Vector3.UP*5.9,Vector3(11,.14,16),AQUA)
	for i in 12: orb(p+Vector3(randf_span(-2,2),-5.58,randf_span(-4,4)),Vector3.ONE*.82,SPRAY)

func sack(p: Vector3):
	orb(p+Vector3.UP*.51,Vector3(.83,1.12,.79),REED)
	cyl(p+Vector3.UP*1.04,.12,.3,REED,false,Vector3.ZERO,9,.27)
	cyl(p+Vector3.UP*.99,.21,.07,OAK)

func gauge_board(p: Vector3):
	box(p,Vector3(2.6,1.33,.16),DEEP)
	for j in 3:
		var dial := p+Vector3(j*.82-.82,.1,.08)
		cyl(dial,.34,.09,STONE,false,Vector3(PI*.5,0,0))
		beam(dial+Vector3.BACK*.065,dial+Vector3(.19-.18*j,.18,.065),.022,INK)
		for k in 3:
			box(dial+Vector3(.14*k-.14,-.48,.06),Vector3(.09,.08,.05),LIGHT if j==k else AQUA,false)

func book(p: Vector3):
	for s in [-1,1]:
		box(p+Vector3(.137*s,0,0),Vector3(.264,.04,.38),STONE,false)
		for i in 6:
			box(p+Vector3(.143*s,.024,i*.048-.12),Vector3(.185,.009,.012),INK,false)

func lantern(p: Vector3):
	cyl(p,.21,.55,LIGHT)
	for s in [-1,1]: cyl(p+Vector3.UP*.32*s,.27,.11,BRONZE)
	hoop(p+Vector3.UP*.41,.12,.025,OAK,Vector3.ZERO,false,8)

# The bath is carved into travertine. Columns and bamboo screens instead
# of the mill's timber partitions. Warm tea is served beside the open pool.
func bathhouse():
	var p := BATH
	cyl(p-Vector3.UP*.41,22,.88,STONE,true,Vector3.ZERO,24)
	for j in 20:
		var a := TAU*j/20.
		var v := p+radial(a)*21
		if j in [0,1,4,5,9,10,11,15,16]: continue
		rock(v+Vector3.UP*3.15,Vector3(8.4,13,7.6),CHALK)
		tendril(v-radial(a)*4+Vector3.UP*7.,5.5)
		tree(v+Vector3.UP*7.,randf_span(7,14),"bamboo")
	for side in [-1,1]:
		var bank := p+Vector3(11*side,8,0)
		rock(bank,Vector3(29,5,36),CHALK)
		rock(bank+Vector3.UP*2,Vector3(27,4,29),MOSS)
		for j in 7: shrub(bank+Vector3.UP*3.6+radial(TAU*j/7.)*8,2.47)
		for z in [-12,12]:
			var basin := p+Vector3(side*5.5,0,z)
			cyl(basin+Vector3.UP*3.4,.84,6.8,LEDGE,true)
			for k in 4:
				cyl(basin+Vector3.UP*(.23+k*1.8),.93,.18,BRONZE)
	for j in 4:
		for s in [-1,1]:
			if s==-1 and j in [1,2]: continue
			var strut := p+Vector3(6*s,0,-10+j*4)
			rock(strut+Vector3.UP*3,Vector3(2.8,8.4,3.8),LEDGE)
	# The concealed nursery fits behind the north mineral lip. Each opening
	# has an offset screen with a full-height return around one end.
	box(p+Vector3(0,3,-12),Vector3(12,6,.76),LEDGE)
	for x in [-3.9,3.9]:
		box(p+Vector3(x,3,0),Vector3(4.2,6,.7),LEDGE)
	for x in [-6,6]:
		box(p+Vector3(x,3,-1),Vector3(1,6,2),LEDGE)
		box(p+Vector3(x,3,-10),Vector3(1,6,4),LEDGE)
	box(p+Vector3(6,3,-5),Vector3(.8,6,6),LEDGE)
	for side in [-1,1]:
		var split := p+Vector3(side*11,0,0)
		for j in 6:
			cyl(split+Vector3(j*.26-1.,2.35,0),.125,4.7,REED)
		box(split+Vector3(-.36,2.35,0),Vector3(1.53,4.7,.23),OAK)
		var ray := p+Vector3(side*14.,4.5,-5)
		beam(ray,ray+Vector3.BACK*15,.17,OAK)
		for j in 4:
			var hook := ray+Vector3.BACK*(j*4.)
			beam(hook,hook-Vector3.UP*.96,.033,BRONZE)
			lantern(hook-Vector3.UP*1.29)
	# Head gate, brass wheels and a gravity-fed bamboo spout.
	var gate := p+Vector3(15,0,8)
	box(gate+Vector3.UP*1.35,Vector3(2.6,2.62,1.5),SHALE)
	gauge_board(gate+Vector3(0,1.7,.81))
	for x in [-.8,.8]:
		var pipe := gate+Vector3(x,0,0)
		cyl(pipe+Vector3.UP*3.1,.3,5.65,BRONZE)
		hoop(pipe+Vector3(0,.61,1.),.38,.055,"d35341")
		for i in 3:
			beam(pipe+Vector3(0,.61,1.),pipe+Vector3(0,.61,1.)+Vector3.UP.rotated(Vector3.BACK,i*TAU/3.)*.38,.035,INK)
		beam(pipe+Vector3.UP*5.95,pipe+Vector3(0,4.63,-20.),.23,REED)
		for j in 12:
			cyl(pipe+Vector3(0,5.95-.11*j,-1.65*j),.26,.08,MOSS,false,Vector3(PI*.5-.065,0,0))
	beam(gate+Vector3(0,5.95,0),gate+Vector3(-12,4.7,0),.24,REED)
	beam(gate+Vector3(-12,4.7,0),gate+Vector3(-12,.75,0),.05,SPRAY)
	# Raised chalk soaking tubs. Both can be skirted along the dry centre.
	for s in [-1,1]:
		var tub := p+Vector3(s*3.27,0,8)
		cyl(tub+Vector3.UP*.37,2.22,.66,CHALK,true,Vector3.ZERO,14)
		cyl(tub+Vector3.UP*.71,2.,.062,AQUA,false,Vector3.ZERO,14)
		hoop(tub+Vector3.UP*.78,2.13,.12,STONE,Vector3(PI*.5,0,0),false,14)
		for j in 5: hoop(tub+Vector3.UP*.75,.37*j+.15,.014,SPRAY,Vector3(PI*.5,0,0),false,16)
		for j in 2:
			bowl(tub+Vector3(.52*j,.93,2.),.2)
	# Towels, personal baskets, sandals, two-handled urn.
	var towels := p+Vector3(-11,0,-10.)
	box(towels+Vector3.UP*.64,Vector3(6.2,.22,.91),ASH)
	for s in [-1,1]: box(towels+Vector3(2.72*s,.33,0),Vector3(.19,.66,.85),OAK)
	for j in 4:
		var bin := towels+Vector3(1.17*j-2.38,.75,0)
		cyl(bin+Vector3.UP*.34,.37,.68,REED,false,Vector3.ZERO,12,.45)
		for k in 4:
			hoop(bin+Vector3.UP*(k*.147+.11),.38+k*.02,.027,OAK,Vector3(PI*.5,0,0),false,10)
		orb(bin+Vector3.UP*.69,Vector3(.79,.26,.69),STONE)
		sign_text(bin+Vector3(0,.35,.437),str(j+1),.23,DEEP)
	for j in 3:
		box(towels+Vector3(2.32,.83+.135*j,0),Vector3(.9,.13,.68),STONE if j%2 else AQUA,false)
	for s in [-1,1]:
		orb(towels+Vector3(2.23+s*.15,.104,.97),Vector3(.24,.09,.53),OAK)
		hoop(towels+Vector3(2.23+s*.15,.13,1.03),.115,.047,REED,Vector3.ZERO,false,9)
	for j in 18:
		var reed := p+Vector3(-8.57,0,-8.+j*.255)
		cyl(reed+Vector3.UP*1.81,.127,3.62,REED,false,Vector3.ZERO,7)
	box(p+Vector3(-8.57,1.81,-5.81),Vector3(.15,3.62,4.51),OAK)
	# Water and seed stores, concealed in the service space behind the reed.
	var nursery := p+Vector3(0,0,-6.)
	for j in 3:
		var table := nursery+Vector3(3.2*j-3.2,0,-3.49)
		desk(table)
		box(table+Vector3.UP*.86,Vector3(1.71,.11,.78),DEEP,false)
		for k in 7:
			var fungus := table+Vector3(k*.218-.67,.91,randf_span(-.21,.21))
			toadstool(fungus,randf_span(.19,.54))
	chair(nursery+Vector3(-.16,.04,-2.38),0,REED)
	box(nursery+Vector3(0,2.12,-5.5),Vector3(4.2,1.68,.26),OAK)
	box(nursery+Vector3(0,2.12,-5.33),Vector3(3.88,1.44,.12),INK,false)
	sign_text(nursery+Vector3(0,2.1,-5.22),"SPORES    07\nMIST   /   92%",.35,SPRAY)
	for j in 11: toadstool(p+Vector3(-7.48+j*.69,.04,-2.7),randf_span(.21,.57))
	rock(p+Vector3(0,1.47,2.52),Vector3(5.62,3.42,1.7),CHALK)
	for j in 6:
		toadstool(p+Vector3(-2.25+j*.85,.04,3.04),randf_span(.3,.74))
	# Bamboo court overlooks the intake.
	var garden := p+Vector3(12,0,-8)
	for j in 4:
		var pot := garden+Vector3(1.35*j-1.8,0,-.29)
		cyl(pot+Vector3.UP*.61,.43,1.22,BRONZE,true,Vector3.ZERO,11,.64)
		tree(pot+Vector3.UP*1.12,4.72,"bamboo")
		shrub(pot+Vector3.UP*.95,.82)
	for j in 3: chair(garden+Vector3(j*.93-.98,0,2.23),PI,ASH)
	tea_table(p+Vector3(-12,0,8))
	stop_at("Glow nursery",nursery)
	stop_at("Spring court",garden+Vector3.FORWARD*2.2)
	stop_at("Towel cave",p+Vector3(-12,0,-5))
	stop_at("Mineral baths",p+Vector3(0,0,8))

func toadstool(p: Vector3, height: float):
	cyl(p+Vector3.UP*height*.48,.12*height,height*.96,STONE)
	orb(p+Vector3.UP*height,Vector3(.91,.55,.91)*height,"62ffcc!")

func bowl(p: Vector3,r: float):
	cyl(p+Vector3.UP*.44*r,r*.48,r*.86,STONE,false,Vector3.ZERO,10,r)
	cyl(p+Vector3.UP*.88*r,r*.86,.021,OAK)

func tea_table(p: Vector3):
	cyl(p+Vector3.UP*.65,1.17,.13,OAK,true)
	cyl(p+Vector3.UP*.32,.26,.62,ASH)
	orb(p+Vector3.UP*.94,Vector3(.46,.45,.46),JADE)
	hoop(p+Vector3(.2,.95,0),.14,.038,JADE,Vector3.ZERO,false,11)
	beam(p+Vector3(-.18,.96,0),p+Vector3(-.36,1.09,0),.048,JADE)
	cyl(p+Vector3.UP*1.13,.15,.065,BRONZE)
	for i in 4:
		var d := radial(TAU*i/4.)
		bowl(p+d*.78+Vector3.UP*.72,.12)
		cyl(p+d*1.89+Vector3.UP*.43,.4,.14,ASH,true)
		cyl(p+d*1.89+Vector3.UP*.21,.15,.42,DEEP)
	var frog := p+Vector3(0,.68,1.89)
	orb(frog,Vector3(.5,.34,.43),"99de47")
	for s in [-1,1]:
		orb(frog+Vector3(.127*s,.12,.14),Vector3.ONE*.16,STONE)
		orb(frog+Vector3(.127*s,.13,.216),Vector3.ONE*.067,INK)
		orb(frog+Vector3(.2*s,-.12,.19),Vector3(.18,.08,.32),JADE)
	cyl(frog+Vector3.UP*.31,.35,.18,REED,false,Vector3.ZERO,16,.045)
	var stove := p+Vector3(-2.95,0,2.17)
	cyl(stove+Vector3.UP*.69,.61,1.32,INK,true)
	cyl(stove+Vector3.UP*3.74,.21,4.8,DEEP)
	box(stove+Vector3(0,.69,.59),Vector3(.55,.42,.06),"ff9e38!",false)
	for i in 4:
		box(stove+Vector3(.14*i-.2,.69,.629),Vector3(.044,.45,.04),DEEP,false)

func boat_cave():
	var p := Vector3(-91,0,8)
	rock(p+Vector3.UP*10.,Vector3(41,11,29),LEDGE)
	rock(p+Vector3.UP*14.,Vector3(37,7,24),JADE,false)
	for j in 7:
		var a := PI*.5+j*PI/6.
		var column := p+Vector3(cos(a)*15,1,sin(a)*12)
		rock(column,Vector3(7,23,8),CHALK)
		tendril(column+Vector3(2,6,0),randf_span(2.,5.))
	for s in [-1,1]:
		for j in 6:
			cyl(p+Vector3(-14+j*5,6.5,s*8.),.1,4.4,LEDGE,false,Vector3.ZERO,7,.88)
	orb(p,Vector3(16,.096,14),REED)
	# The hull rests on two rocks. From knee height the nesting family is visible.
	var hull := p+Vector3(0,1.23,0)
	for s in [-1,1]:
		rock(p+Vector3(2.74*s,.43,0),Vector3(1.82,1.64,1.38),SHALE)
		for j in 14:
			var z: float = s*(1.3-.095*absf(j-6.5))
			box(hull+Vector3(.5*j-3.25,0,z),Vector3(.57,.77,.13),ASH,false,Vector3(.36*s,0,0))
	for j in 14:
		box(hull+Vector3(.5*j-3.25,.41,0),Vector3(.506,.13,2.77-.19*absf(j-6.5)),OAK,false)
	for j in 5:
		var t := p+Vector3(1.5-j*.75,.23,sin(j)*.23)
		var r := .58 if j==0 else .31
		orb(t,Vector3(1.46,.92,1.18)*r,BRONZE)
		orb(t+Vector3(r*.69,.02,0),Vector3.ONE*r*.57,ORCHID)
		for s in [-1,1]:
			orb(t+Vector3(.71,.05,.24*s)*r,Vector3.ONE*.12,INK)
			for x in [-1,1]: orb(t+Vector3(x*.42,-.26,.42*s)*r,Vector3.ONE*r*.43,ASH)
	stop_at("Shell grotto",p+Vector3.BACK*4)

func shrine():
	var p := Vector3(138,7,35)
	plank(Vector3(94,0,24),Vector3(130,7,35),11,2.6,OAK)
	for j in 24:
		var a := Vector3(94,0,24).lerp(Vector3(130,7,35),j/24.)
		var b := Vector3(94,0,24).lerp(Vector3(130,7,35),(j+.97)/24.)
		plank(a+Vector3.UP*.04,b+Vector3.UP*.04,11.23,.15,ASH if j%3 else REED,false)
		if j%4==0:
			for s in [-1,1]:
				var v := a+Vector3(-1.55*s,0,5.1*s)
				cyl(v,.24,3.1,OAK,true)
				lantern(v+Vector3.UP*1.78)
	cyl(p-Vector3.UP*22,4.7,43,LEDGE,true,Vector3.ZERO,12,19)
	cyl(p-Vector3.UP*.5,19,1.,JADE,true,Vector3.ZERO,12)
	for j in 10:
		var foot := p+radial(j*TAU/10.)*16
		rock(foot-Vector3.UP*11.,Vector3(10,21,11),CHALK)
		if j in [4,5,6]: continue
		tree(foot,randf_span(9,17),"bamboo")
		for i in 4:
			shrub(foot+radial(j+i)*2.,1.47)
	for x in [-6.,6.]:
		for z in [-6.,6.]: pier(p+Vector3(x,0,z),12)
		beam(p+Vector3(x,12,-7),p+Vector3(x,12,7),.52,OAK,true)
	for z in [-6.,0.,6.]: beam(p+Vector3(-7,12,z),p+Vector3(7,12,z),.56,DEEP,true)
	for s in [-1,1]:
		plank(p+Vector3(0,16,0),p+Vector3(0,12.5,8*s),17,.37,"2f7471")
		for j in 15: beam(p+Vector3(j-7,16,0),p+Vector3(j-7,12.5,8*s),.11,"50948a")
	# Overlapping bands leave the bell open underneath.
	for j in 9:
		hoop(p+Vector3.UP*(5.+j*.58),3.4-.14*j,.37,BRONZE if j%4 else GOLD,Vector3(PI*.5,0,0),false,20)
	cyl(p+Vector3.UP*10.13,2.27,.92,BRONZE,true)
	beam(p+Vector3.UP*10.,p+Vector3.UP*12.,.54,OAK)
	beam(p+Vector3.UP*4.,p+Vector3.UP*10.,.09,REED)
	var seedling := p+Vector3.UP*3.82
	orb(seedling,Vector3(.69,.91,.69),ASH)
	for s in [-1,1]: orb(seedling+Vector3(.13*s,.08,.311),Vector3.ONE*.071,INK)
	for i in 8: orb(seedling+Vector3(.045*i-.16,-.123+.008*(i-3.5)*(i-3.5),.31),Vector3.ONE*.05,DEEP)
	stop_at("Bell shrine",p)

# Broken steps, flower drifts and a mosaic show the course of the old
# footpath. Flush surfaces keep the ground uninterrupted around the hill.
func pilgrim_paving():
	var mosaic := Vector3.UP*.035
	cyl(mosaic,8.3,.055,STONE,false,Vector3.ZERO,36)
	for k in 12:
		var d := radial(k*TAU/12.)
		orb(d*4.2+Vector3.UP*.067,Vector3(6.4,.017,1.71),JADE if k%2 else "4b958b",false,Vector3(0,-k*TAU/12.,0))
	cyl(Vector3.UP*.077,1.55,.05,BRONZE,false,Vector3.ZERO,16)
	for radius in [1.8,7.66,8.14]:
		hoop(mosaic+Vector3.UP*.047,radius,.046,BRONZE,Vector3(PI*.5,0,0))
	for s in [-1.,1.]:
		for j in 15:
			for m in [-1.,1.]:
				var q := Vector3((6.+j*.47)*m,.01,(9.+j*2.1)*s)
				var off := randf_span(.1,1)
				box(q+Vector3(0,0,off),Vector3(randf_span(2.6,5.1),.052,1.86),
					STONE if j%5 else LEDGE,false,Vector3(0,randf_span(-.22,.22),0))
				var r := Vector3(m*(absf(q.z)*.35+randf_span(2.7,5.4)),0,q.z)
				flower(r,randf_span(.19,.61))
				grass(r+Vector3(.14,0,.21),.6)
		for k in 12:
			var leaf := Vector3((9+k*2)*s,.018,-sin(k*.4)*2.)
			box(leaf,Vector3(1.81,.064,3.97),LEDGE,false,Vector3(0,randf_span(-.18,.18),0))
		for side in [-1.,1.]:
			var o := Vector3(side*18,12,s*86)
			pier(o,5.8)
			cyl(o+Vector3.UP*6.24,.8,1.24,LIGHT)
			cyl(o+Vector3.UP*6.83,1.02,.32,BRONZE)
			box(o+Vector3(0,3.6,-s*1.9),Vector3(1.8,4.83,.12),AQUA if s>0 else ORCHID,false)
			for k in 5:
				var tuft := Vector3((16+k*.44)*side,12,(80+k*.73)*s)
				shrub(tuft,randf_span(.41,1.17))
				flower(tuft+Vector3.UP*.43,randf_span(.65,1.18))
			for j in 9:
				var path := Vector3(side*(13.-j*.78),12.024,(80.9+1.81*j)*s)
				var yaw := randf_span(-.12,.12)
				if j<8: box(path,Vector3(4.76,.058,1.73),STONE,false,Vector3(0,yaw,0))

# The potters work uphill, from the clay beds to the pouring pot.
const CHINA := "ffefcc"
const BLUE := "31538e"
const TEAL := "27686d"
const CLAY := "cd6844"
const TILE := "9d3c31"
const TERRACES := ["Willow bank","Basket court","Wheel school","Drying garden",
	"Cobalt gallery","Brush house","Pine yard","Twin kilns","Mending hall","First pour"]
const SLIP := Vector3(-151,0,-18)
const POUR := Vector3(-361,400,-228)
const GLAZE := Vector3(-151,200,-228)
const CIRCLE := Vector3(PI*.5,0,0)

func clay_bank(p: Vector3, width: float, depth: float, h: float):
	box(p-Vector3.UP*2,Vector3(width,4,depth),MOSS)
	var span := minf(width,depth)
	var count := ceili(maxf(width,depth)/10.)
	for i in count:
		var u := (i+.5)/count-.5
		var lip := p+Vector3(width*u if width>depth else 0,0,depth*u if width<=depth else 0)
		var drop := h*randf_span(.65,1.15)
		# Recess the last buttress beneath the sloped aqueduct approach.
		var inset := 3.8 if p==GLAZE and i==count-1 else 2.
		cyl(lip-Vector3.UP*(drop*.5+inset),3.,drop,SHALE,true,Vector3.ZERO,8,span*.54)
		for s in [-1.,1.]:
			var edge := lip+Vector3(0,0,depth*.455*s) if width>depth else lip+Vector3(width*.455*s,0,0)
			var root := edge.lerp(lip,.5)-Vector3.UP*drop*.81
			beam(root,edge-Vector3.UP*6,4.,LEDGE,true,8)
			rock(edge-Vector3.UP*6.5,Vector3(13,12,13),CHALK)
			rock(edge-Vector3.UP*2.8,Vector3(12,5,11),JADE,false)
			tendril(edge+(edge-lip).normalized()*4-Vector3.UP*4,randf_span(6,21))

func spring_step(p: Vector3, way: Vector3):
	channel(p)
	# Inlaid rings and chevrons. Keep the full launch column unobstructed.
	for j in 3:
		hoop(p-Vector3.UP*.04,4.3+j*.41,.064,SPRAY if j!=1 else TEAL,CIRCLE,false,20)
	var across := way.cross(Vector3.UP)
	for i in 3:
		var tip := p+way*(i*1.55-.8)
		for s in [-1.,1.]:
			plank(tip+Vector3.UP*.018,tip+Vector3.UP*.018-way*1.32+across*2.35*s,.36,.055,LIGHT,false)
	for s in [-1.,1.]:
		var post: Vector3 = p+across*7.5*s
		cyl(post+Vector3.UP*1.2,.38,2.4,STONE,true,Vector3.ZERO,8,.26)
		cyl(post+Vector3.UP*2.46,.47,.2,BRONZE)
		cyl(post+Vector3.UP*2.73,.33,.42,SPRAY)
		cyl(post+Vector3.UP*3.,.48,.23,BLUE,false,Vector3.ZERO,8,.08)

# Each aisle has its own stone retaining face, offset workshop and garden.
func potters_stair():
	var last := SLIP
	var heading := Vector3.FORWARD
	for i in 10:
		var p := last+heading*42+Vector3.UP*40
		var span := [58.,54.,60.,66.,44.,54.,59.,67.,56.,64.][i] as float
		var north := i<5
		var cross_axis := Vector3.LEFT if north else Vector3.FORWARD
		var body := p+cross_axis*(span*.5-(16. if i==9 else 22.))
		clay_bank(body,span if north else 32.,32. if north else span,48.+(i%3)*16.)
		# A spillway lands on the outer shoulder, with the main walking line dry.
		if i!=5:
			var spill := p-cross_axis*14.
			var lip := spill-heading*16.8
			var gutter := last-cross_axis*14.
			plank(gutter+Vector3.UP*.01,lip-Vector3.UP*39.99,5.16,1.7,CHALK)
			plank(gutter+Vector3.UP*.02,lip-Vector3.UP*39.98,4.1,.13,AQUA,false)
			for s in [-1.,1.]:
				beam(gutter+cross_axis*2.28*s,lip-Vector3.UP*40+cross_axis*2.28*s,.38,LEDGE)
			if north:
				for j in 9:
					var src := lip+cross_axis*(j-4)*.42
					beam(src,src-Vector3.UP*40,.29,"49cfe6@Waterfall")
					orb(src-Vector3.UP*40,Vector3(1.4,randf_span(.6,2.),2.),SPRAY)
			else: cascade(lip,40,4.2)
			var source := spill+heading*(-10. if i==9 else 13.)
			plank(lip+Vector3.UP*.012,source+Vector3.UP*.012,5.,1.6,LEDGE)
			plank(lip+Vector3.UP*.025,source+Vector3.UP*.025,4.2,.13,AQUA,false)
			for j in 9:
				if i==9: continue
				var tuft := spill+heading*(j*3.4-14.)-cross_axis*randf_span(3.2,6.1)
				grass(tuft,randf_span(.7,2.))
				if j%2: flower(tuft,1.12)
		for j in 6:
			var edge := p+cross_axis*(span-(18. if i==9 else 24.))+heading*(-12.+4.7*j)
			if (j+i)%3==0: tree(edge,randf_span(9.,23.),"bamboo" if i%3 else "broadleaf")
			shrub(edge,randf_span(.82,2.34))
			flower(edge-cross_axis*1.4,1.3)
		var sign_base := p+cross_axis*9.-heading*11.
		if i==4: sign_base = p+Vector3(-11,0,10)
		if i==9: sign_base = p+Vector3(11,0,8)
		var yaw := 0. if north else PI*.5
		var side := Vector3.RIGHT.rotated(Vector3.UP,yaw)
		for s in [-1.,1.]: cyl(sign_base+side*2.7*s+Vector3.UP*1.6,.14,3.2,OAK)
		box(sign_base+Vector3.UP*2.3,Vector3(6.1,1.36,.28),TEAL,true,Vector3(0,yaw,0))
		sign_text(sign_base+Vector3.UP*2.3-heading*.16,TERRACES[i].to_upper(),.45,LIGHT,yaw)
		spring_step(last,heading)
		stop_at(TERRACES[i],p-heading*10.)
		var bench := p+cross_axis*20.
		match i:
			0: willow(bench)
			1: weaver(bench)
			2: wheel_school(bench)
			3: greenware(bench)
			4: cobalt(p+Vector3(-14,0,-6))
			5: brush_house(bench)
			6: pine_yard(bench)
			7:
				kiln(bench+Vector3(-7.13,0,-3),18.)
				kiln(bench+Vector3(7.13,0,-3),29.)
			8: mender(bench)
			9: first_pour()
		if i==4: heading = Vector3.LEFT
		last = p

# A pot is a thrown body, constricted neck and painted rim. The motifs
# vary by firing and are repeated on the larger ware at the top.
func jar(p: Vector3, r: float, tint: String, stripe: String, motif := false):
	cyl(p+Vector3.UP*r*.21,r*.53,r*.42,tint,false,Vector3.ZERO,12,r*.91)
	orb(p+Vector3.UP*r*.83,Vector3(2.,1.83,2.)*r,tint)
	cyl(p+Vector3.UP*r*1.61,r*.46,r*.52,tint,false,Vector3.ZERO,12)
	for h in [1.69,1.86]: cyl(p+Vector3.UP*r*h,r*.55,r*.12,stripe,false,Vector3.ZERO,12)
	cyl(p+Vector3.UP*r*1.93,r*.41,r*.022,DEEP,false,Vector3.ZERO,12)
	cyl(p+Vector3.UP*r*.92,r*1.01,r*.18,stripe,false,Vector3.ZERO,12)
	if motif:
		for j in 8:
			var a := TAU*j/8.
			orb(p+radial(a)*r*.86+Vector3.UP*r*1.28,Vector3(.14,.47,.26)*r,stripe,false,Vector3(0,-a,.52))

func woven(p: Vector3,r: float, layers := 6):
	var height := layers*r*.21
	cyl(p+Vector3.UP*height*.5,r*.8,height,REED,false,Vector3.ZERO,10,r)
	for k in layers:
		var y := (k+.5)*r*.21
		hoop(p+Vector3.UP*y,r*(.8+.2*y/height),.065*r,ASH if k%3 else OAK,CIRCLE,false,10)
	for k in 10:
		var d := radial(k*TAU/10.)
		beam(p+d*r*.8,p+d*r+Vector3.UP*height,r*.055,REED)
	cyl(p+Vector3.UP*(height+.01),r*.91,.025,OAK,false,Vector3.ZERO,10)

func tile_house(p: Vector3,w: float,d: float,h: float,tint: String):
	# Open access from all four sides. A high ridge and two lower wings.
	for s in [-1.,1.]:
		var eave := p+Vector3(0,h,s*(d*.5+1.3))
		var ridge := p+Vector3.UP*(h+2.7)
		plank(ridge,eave,w+3.,.31,tint)
		beam(eave-Vector3.RIGHT*(w*.5+1.5),eave+Vector3.RIGHT*(w*.5+1.5),.21,DEEP)
		for k in ceili((w+3.)/.5):
			var off := Vector3((k+.5)*.5-(w+3.)*.5,.05,0)
			beam(ridge+off,eave+off,.085,CLAY if tint==TILE else BLUE)
			cyl(eave+off,.13,.14,CHINA,false,CIRCLE,8)
		for x in [-1.,1.]:
			var post := p+Vector3(x*w*.49,0,s*d*.49)
			cyl(post+Vector3.UP*h*.5,.22,h,OAK,true,Vector3.ZERO,10)
			for y in [.32,h-.49]:
				cyl(post+Vector3.UP*y,.33,.47,ASH)
				cyl(post+Vector3.UP*(y+.1),.34,.08,BRONZE)
			cyl(post+Vector3.UP*.14,.42,.28,STONE)
			for toward in [Vector3.LEFT*x,Vector3.FORWARD*s]:
				beam(post+Vector3.UP*(h-1.5),post+Vector3.UP*(h-.36)+toward*1.56,.15,ASH)
			var glow := post+Vector3(-x*.65,h-.95,s*.73)
			beam(glow,glow+Vector3.UP*.95,.033,REED)
			lantern(glow)
		var end := p+Vector3(s*w*.49,h-.27,0)
		beam(end-Vector3.BACK*d*.59,end+Vector3.BACK*d*.59,.23,OAK)
		beam(end,end+Vector3.UP*2.9,.22,ASH)
		for j in 6:
			var end_cap := end+Vector3(0,2.9+.062*j*j,0)
			beam(end_cap+Vector3.RIGHT*(j*.47*s),end_cap+Vector3.RIGHT*((j+1)*.47*s)+Vector3.UP*(.062*(2*j+1)),.24,tint)
		beam(p+Vector3(-w*.53,h-.22,s*d*.49),p+Vector3(w*.53,h-.22,s*d*.49),.22,OAK)
	beam(p+Vector3(-w*.5,h+2.65,0),p+Vector3(w*.5,h+2.65,0),.28,tint)
	for j in 4:
		var mat := p+Vector3(w*(j-1.5)*.2,0,0)
		box(mat,Vector3(w*.193,.027,d*.72),REED,false)
		for s in [-1.,1.]: box(mat+Vector3(s*w*.094,.013,0),Vector3(.062,.013,d*.72),OAK,false)


func handcart(p: Vector3):
	for i in 11: box(p+Vector3(0,.84,(i-5)*.28),Vector3(2.28,.18,.27),ASH,false)
	for s in [-1.,1.]:
		var hub := p+Vector3(1.23*s,.72,0)
		hoop(hub,.64,.08,OAK,Vector3(0,PI*.5,0),false,16)
		cyl(hub,.22,.26,BRONZE,false,Vector3(0,0,PI*.5),10)
		for i in 9:
			beam(hub,hub+Vector3.UP.rotated(Vector3.RIGHT,i*TAU/9.)*.64,.049,ASH)
		beam(p+Vector3(.85*s,.75,-1.54),p+Vector3(.85*s,1.11,3.),.093,OAK)
		for i in 3: box(p+Vector3(1.04*s,.98+.18*i,0),Vector3(.14,.15,3.),OAK,false)
		for z in [-1.3,1.3]: box(p+Vector3(.94*s,.92,z),Vector3(.15,1.1,.17),ASH,false)

func vendor(p: Vector3, side: float, n: int):
	var dye: String = [TILE,TEAL,BLUE,ORCHID][n%4]
	for i in 14:
		var a := p+Vector3((i-6.5)*.61,4.8,0)
		var fabric := dye if i%2 else CHINA
		for s in [-1.,1.]:
			var b := a+Vector3(0,-1.35,3.41*s)
			plank(a,b,.612,.08,fabric,false)
			orb(b,Vector3(.62,.8,.11),fabric)
	for x in [-3.72,3.72]:
		for z in [-3.,3.]:
			var post := p+Vector3(x,0,z)
			cyl(post+Vector3.UP*1.84,.11,3.68,OAK)
			for h in [.24,3.4]: cyl(post+Vector3.UP*h,.14,.13,BRONZE)
		beam(p+Vector3(x,3.55,-3),p+Vector3(x,3.55,3),.1,ASH)
		beam(p+Vector3(x,3.55,0),p+Vector3(x,4.8,0),.12,OAK)
		lantern(p+Vector3(x,3.05,2.89*side))
	beam(p+Vector3(-4.3,4.7,0),p+Vector3(4.3,4.7,0),.12,OAK)
	var counter := p+Vector3(0,0,side*1.82)
	box(counter+Vector3.UP*.88,Vector3(5.47,.18,1.23),OAK)
	for j in 16: box(counter+Vector3((j-7.5)*.333,.4,.41*side),Vector3(.32,.8,.21),ASH,false)
	for x in [-2.47,2.47]:
		box(counter+Vector3(x,.41,0),Vector3(.25,.82,1.1),DEEP,false)
	for j in 6:
		if n==2 and j in [2,3]: continue
		jar(counter+Vector3((j-2.5)*.85,.97,0),.25+.042*((j+n)%4),CHINA,dye,true)
	var rear := p+Vector3(0,0,-side*2.)
	for j in 4: jar(rear+Vector3((j-1.5)*1.47,0,0),.56+.09*(j%2),dye,REED,true)
	woven(rear+Vector3(3.32,0,0),.63,5)
	chair(p+Vector3(2.57,0,0),PI if side>0 else 0.,OAK)
	if n==2:
		var toy := counter+Vector3(0,.97,0)
		box(toy+Vector3.UP*.27,Vector3(.75,.54,.52),ASH,false)
		for s in [-1.,1.]:
			plank(toy+Vector3.UP*.82,toy+Vector3(0,.55,.38*s),1.,.08,TILE,false)
		var hub := toy+Vector3(.14,.31,.34)
		hoop(hub,.29,.026,DEEP,Vector3.ZERO,false,12)
		for j in 8:
			var d := Vector3.UP.rotated(Vector3.BACK,j*TAU/8.)
			beam(hub,hub+d*.29,.015,OAK)
			box(hub+d*.3,Vector3(.12,.05,.13),OAK,false,Vector3(0,0,j*TAU/8.))

func market():
	var p := Vector3(-164,0,27)
	clay_bank(Vector3(-161,0,13),102.,96.,47.)
	bedrock(Vector3(-161,-4,13),102,96)
	for s in [-1.,1.]:
		for j in 5:
			var stall := p+Vector3((j-2)*13,0,-s*11.4)
			if s>0 and j==3: continue
			vendor(stall,s,j if s>0 else j+5)
			flower(stall+Vector3(4.89,0,1.8*s),1.3)
			shrub(stall+Vector3(5,0,1.8*s),1.2)
		for j in 9:
			var foot := p+Vector3((j-4)*10,0,27*s)
			if s<0 and foot.x>-185: continue
			tree(foot,randf_span(9,18),"broadleaf")
			for k in 4:
				var leaf := foot+radial(k*PI*.5)*randf_span(1.5,3.2)
				shrub(leaf,randf_span(.6,1.9))
				flower(leaf+Vector3.UP*.42,1.16)
	for j in 7:
		var arch := p+Vector3(-39,0,j*10-53)
		pier(arch,9.)
		if j>0: arch_walk(arch-Vector3.BACK*10,arch,6.3,1.2)
	for x in [-120.,-176.]:
		for s in [-1.,1.]:
			var a := Vector3(x,0,27+5*s)
			cyl(a+Vector3.UP*3.52,.34,7.04,OAK,true)
			for h in [.53,5.76,6.84]: cyl(a+Vector3.UP*h,.5,.31,BRONZE)
		box(Vector3(x,6.2,27),Vector3(.49,1.62,11.64),TILE)
		sign_text(Vector3(x+.27,6.24,27),"CLAY    /    MARKET",.84,LIGHT,PI*.5)
	var cart := p+Vector3(6,0,-5)
	handcart(cart)
	var carp := cart+Vector3(0,1.29,0)
	orb(carp,Vector3(.9,.76,1.48),CLAY)
	for s in [-1.,1.]:
		orb(carp+Vector3(.26*s,0,-.88),Vector3(.46,.12,.83),CHINA,false,Vector3(0,-.58*s,0))
		orb(carp+Vector3(.31*s,.18,.35),Vector3.ONE*.18,CHINA)
		orb(carp+Vector3(.34*s,.21,.4),Vector3.ONE*.104,INK)
		for j in 3:
			orb(carp+Vector3(.36*s,.18,(j-1)*.3),Vector3(.18,.26,.28),CHINA)
	cyl(carp+Vector3(0,.07,.78),.19,.043,GOLD,false,CIRCLE)
	stop_at("Clay market",p)
	walk_line([Vector3(-104,0,27),p,Vector3(-151,0,27),SLIP+Vector3.BACK*9])
	stop_at("Slip pools",SLIP+Vector3.BACK*9)
	for i in 4:
		var tank := SLIP+Vector3(-20-(i%2)*11,0,-7+floorf(i*.5)*14)
		cyl(tank+Vector3.UP*.47,4.,.94,LEDGE,true,Vector3.ZERO,16)
		cyl(tank+Vector3.UP*.94,3.79,.05,CLAY if i%2 else REED)
		for j in 16:
			var a := j*PI*.125
			box(tank+radial(a)*4.+Vector3.UP*.59,Vector3(.55,1.18,1.52),CHALK,false,Vector3(0,-a,0))
		for s in [-1.,1.]:
			var shaft := tank+Vector3(2*s,1.,.4)
			beam(shaft,shaft+Vector3(1.9,2.6,-.2),.087,OAK)
			box(shaft+Vector3(.25,.39,0),Vector3(.62,1.13,.15),ASH,false,Vector3(0,0,-.63))
		for j in 3: woven(tank+Vector3(5,0,(j-1)*1.4),.58,4)
	var screen := SLIP+Vector3(-13,1.,7)
	for side in [-1.,1.]:
		box(screen+Vector3(side,0,0),Vector3(.12,.18,2.4),OAK)
		for z in [-1.,1.]: cyl(screen+Vector3(side,-.5,z),.08,1.,ASH)
	for i in 14:
		beam(screen+Vector3(-1,0,(i-6.5)*.18),screen+Vector3(1,0,(i-6.5)*.18),.03,REED)
		beam(screen+Vector3((i-6.5)*.15,0,-1.2),screen+Vector3((i-6.5)*.15,0,1.2),.03,REED)
	rock(screen+Vector3.UP*.18,Vector3(.58,.49,.51),GOLD,false)
	beam(screen+Vector3(-.18,.35,-.08),screen+Vector3(.15,.4,.07),.053,BLUE)

func aqueduct():
	var a := GLAZE+Vector3(21.99,0,0)
	var b := Vector3(-18,179,-185)
	var d := a.direction_to(b)
	var side := d.cross(Vector3.DOWN).normalized()
	# Extend the sloping face into the bank so its end cap stays buried.
	plank(a-d*.25,b,10.,1.72,CHALK)
	plank(a+Vector3.UP*.024+side*3.,b+Vector3.UP*.024+side*3.,2.36,.09,AQUA,false)
	for offset in [-4.78,1.61,4.61]:
		beam(a+side*offset,b+side*offset,.24,STONE)
		for j in 16:
			var p: Vector3 = a.lerp(b,j/16.)+side*offset
			cyl(p+Vector3.UP*.56,.27,1.12,LEDGE)
			cyl(p+Vector3.UP*1.14,.36,.12,BRONZE)
			if j%4==0: lantern(p+Vector3.UP*1.56)
			if offset<0:
				beam(p+Vector3.UP*.92,p+Vector3.UP*.92+(b-a)/16.,.13,LEDGE)
	for j in 6:
		var u := a.lerp(b,j/6.)-Vector3.UP*12
		var v := u+(b-a)/6.
		cyl(u-Vector3.UP*8.,1.38,16,LEDGE,true,Vector3.ZERO,8,3.28)
		for s in [-1.,1.]:
			var top: Vector3 = u+side*3.*s
			arch_walk(top,v+side*3.*s,0.,1.12)
			beam(top,u-Vector3.UP*5,1.6,CHALK)
			beam(top,top+Vector3.UP*11.,1.12,STONE)
			tendril(top+side*1.1*s,randf_span(5,17))
			for k in range(1,6):
				var rib := top+(v-u)*k/6.
				beam(rib+Vector3.UP*9.,rib+Vector3.UP*(sin(PI*k/6.)*7.),.37,CHALK)
	var lion := a.lerp(b,.5)-side*4.78+Vector3.UP*1.68
	orb(lion,Vector3(.79,.99,.83),BRONZE)
	for j in 11:
		orb(lion+Vector3.UP.rotated(Vector3.BACK,j*TAU/11.)*.41,Vector3.ONE*.28,GOLD)
	for s in [-1.,1.]:
		orb(lion+Vector3(.16*s,.1,.37),Vector3.ONE*.097,INK)
		orb(lion+Vector3(.25*s,.43,0),Vector3(.23,.35,.24),BRONZE)
	orb(lion+Vector3(0,-.14,.39),Vector3(.38,.19,.09),TILE)
	stop_at("Lion aqueduct",a.lerp(b,.5))
	walk_line([a,a.lerp(b,.5),b])


func drying_rack(p: Vector3, tint: String, stripe: String, rows: int):
	for s in [-1.,1.]:
		box(p+Vector3(s*3.23,rows*.5,0),Vector3(.13,rows+.2,1.18),OAK)
		beam(p+Vector3(s*3.23,rows,.5),p+Vector3(-s*3.23,0,.5),.067,ASH)
	for j in rows:
		var shelf := p+Vector3.UP*(j+.26)
		box(shelf-Vector3.UP*.062,Vector3(6.8,.124,1.1),ASH,true)
		for k in 7:
			var at := shelf+Vector3((k-3)*.88,0,.06)
			jar(at,.315+.043*((j+k)%3),tint,stripe,(j+k)%2==0)

func willow(p: Vector3):
	for j in 4:
		var tray := p+Vector3(-3+6*(j%2),0,-6+floorf(j*.5)*11)
		box(tray+Vector3.UP*.41,Vector3(4,.82,8),ASH,true)
		box(tray+Vector3.UP*.823,Vector3(3.74,.04,7.72),AQUA,false)
		for s in [-1.,1.]:
			box(tray+Vector3(1.95*s,.8,0),Vector3(.16,.32,8.1),OAK,false)
			box(tray+Vector3(0,.8,3.94*s),Vector3(4,.32,.15),OAK,false)
		for k in 7:
			beam(tray+Vector3(.16*k-1.66,.87,3.3),tray+Vector3(.16*k-1.5,.87,-3.5),.069,REED)
		for k in 3:
			var bundle := tray+Vector3(2.91*signf(tray.x-p.x),0,(k-1)*2.51)
			for rod in 13:
				var d := radial(rod*TAU/13.)
				beam(bundle+d*.39,bundle+d*.51+Vector3.UP*randf_span(2.9,4.7),.097,REED)
			for y in [.52,2.28]: hoop(bundle+Vector3.UP*y,.55,.044,OAK,CIRCLE,false,10)
		if j==3:
			var hull := tray+Vector3(.69,.88,2.)
			orb(hull,Vector3(1.4,.35,.49),TILE)
			cyl(hull+Vector3.UP*.74,.034,1.52,DEEP)
			for k in 10:
				box(hull+Vector3(-.351+k*.031,.28+k*.098,0),Vector3(.65-.06*k,.11,.042),CHINA,false)
			box(hull+Vector3(.26,1.41,0),Vector3(.55,.21,.07),ORCHID,false)
	var pole := p+Vector3(8.43,0,5)
	cyl(pole+Vector3.UP*1.15,.15,2.3,OAK)
	var last := pole+Vector3.RIGHT*.25
	for j in 36:
		var tip := pole+radial((j+1)*PI/6.)*.25+Vector3.UP*(j+1)*.052
		beam(last,tip,.094,"44954f")
		last = tip
	orb(last,Vector3(.32,.23,.38),"44954f")
	for s in [-1.,1.]:
		orb(last+Vector3(.1*s,.05,.11),Vector3.ONE*.064,INK)
		beam(last+Vector3.BACK*.25,last+Vector3(.07*s,0,.34),.015,TILE)
	beam(last,last+Vector3.BACK*.25,.02,TILE)

func weaver(p: Vector3):
	tile_house(p,14,13,5.,TILE)
	for i in 6:
		var seat := p+Vector3((i%3-1)*3.87,0,(floorf(i*.33334)-.5)*8.6)
		woven(seat,.83,6)
		woven(seat+Vector3.RIGHT*1.52,.55,2+i%3)
		chair(seat+Vector3.BACK*1.63,0.,ASH)
		for j in 8:
			var tip := seat+radial(j*TAU/8.)*.85
			beam(tip+Vector3.UP*.68,tip+Vector3.UP*1.67,.024,REED)
	var rabbit := p+Vector3(-3.87,1.17,4.3)
	orb(rabbit,Vector3(.64,.55,.58),CHINA)
	for s in [-1.,1.]:
		var ear := rabbit+Vector3(.17*s,.44,0)
		orb(ear,Vector3(.18,.62,.14),CHINA,false,Vector3(0,0,-.23*s))
		orb(ear+Vector3.BACK*.034,Vector3(.11,.51,.12),ORCHID,false,Vector3(0,0,-.23*s))
		orb(rabbit+Vector3(.127*s,.07,.26),Vector3.ONE*.073,INK)
	var hive := p+Vector3(6.8,3.,1.5)
	beam(hive,hive+Vector3.UP*2.,.04,REED)
	for j in 8: cyl(hive+Vector3.UP*(j-4)*.16,.61-.021*(j-4)*(j-4),.162,REED)
	orb(hive+Vector3.BACK*.6,Vector3(.24,.21,.051),DEEP)
	var bee := hive+Vector3(-.31,.75,.56)
	orb(bee,Vector3(.42,.27,.27),GOLD)
	for s in [-1.,1.]:
		orb(bee+Vector3(.063*s,0,0),Vector3(.07,.28,.28),DEEP)
		orb(bee+Vector3(0,.16,.12*s),Vector3(.13,.29,.085),CHINA,false,Vector3(.72*s,0,0))
	for z in [-7.,7.]:
		var a := p+Vector3(11.56,0,z)
		pier(a,11.)
	arch_walk(p+Vector3(11.56,0,-7),p+Vector3(11.56,0,7),7.,1.2)

func wheel_school(p: Vector3):
	tile_house(p,18.,15.,5.,TILE)
	for j in 6:
		var at := p+Vector3(2.54*j-6.35,0,1.)
		chair(at+Vector3.BACK*1.42,0.,OAK)
		cyl(at+Vector3.UP*.21,.81,.18,OAK)
		cyl(at+Vector3.UP*.56,.16,.85,BRONZE)
		cyl(at+Vector3.UP*.9,.64,.15,ASH)
		for k in 8:
			var d := radial(k*PI*.25)
			beam(at+Vector3.UP*.31,at+Vector3.UP*.31+d*.75,.042,REED)
		if j<5: jar(at+Vector3.UP*.98,.27+j*.045,CLAY,TILE)
		var pan := at+Vector3(.6,0,-1.32)
		cyl(pan+Vector3.UP*.08,.48,.16,INK)
		for k in 9: rock(pan+radial(k*2.4)*.28+Vector3.UP*.19,Vector3(.19,.18,.21),CLAY,false)
	for i in 3:
		var table := p+Vector3((i-1)*2.18,0,-5)
		desk(table,0.,OAK)
		if i!=1: book(table+Vector3.UP*.84)
	var mug := p+Vector3(0,1.13,-5)
	cyl(mug,.34,.62,CHINA)
	cyl(mug+Vector3.UP*.32,.28,.022,DEEP)
	for i in 4: hoop(mug+radial(i*PI*.5)*.33,.21,.049,BLUE,Vector3(0,-i*PI*.5,0),false,10)
	var snail := p+Vector3(6.35,1.06,1.)
	orb(snail,Vector3(.96,.19,.36),REED)
	orb(snail+Vector3.UP*.25,Vector3(.56,.56,.35),CLAY)
	for j in 32:
		var a := j*PI*.125
		beam(snail+Vector3(0,.25,.14)+Vector3.UP.rotated(Vector3.BACK,a)*j*.007,
			snail+Vector3(0,.25,.14)+Vector3.UP.rotated(Vector3.BACK,a+PI*.125)*(j+1)*.007,.028,TILE)
	for s in [-1.,1.]:
		var eye := snail+Vector3(.51,.27,.1*s)
		beam(snail+Vector3.RIGHT*.36,eye,.026,CLAY)
		orb(eye,Vector3.ONE*.083,INK)
	drying_rack(p+Vector3(-4,0,5.87),CLAY,TILE,3)

func greenware(p: Vector3):
	for i in 6:
		var at := p+Vector3(10*(i%2)-5,0,9*(floorf(i*.5)-1.))
		drying_rack(at,CHINA,REED,3+i%2)
		for side in [-1.,1.]:
			var post := at+Vector3(3.89*side,0,0)
			tree(post,randf_span(7.,11.),"bamboo")
			shrub(post,.88)
	var slab := p+Vector3(4,0,5)
	box(slab+Vector3.UP*.38,Vector3(4.,.76,1.56),LEDGE)
	for j in 5:
		var toe := slab+Vector3(.57*(j-2),.768,.2*(j%2))
		for k in [-1.,0.,1.]:
			orb(toe+Vector3(.08,0,k*.09),Vector3(.31,.024,.1),CLAY,false,Vector3(0,-k*.55,0))
	var vase := p+Vector3(10,0,9)
	jar(vase,1.,TEAL,CHINA,true)
	cyl(vase+Vector3.UP*1.96,.41,.05,AQUA)
	flower(vase+Vector3.UP*1.93,.65)

func copy_table(p: Vector3, blue: bool):
	desk(p,0.,ASH)
	chair(p+Vector3.BACK*1.16,0.,OAK)
	jar(p+Vector3(-.59,.82,-.12),.21,CHINA,BLUE)
	for j in 7:
		var brush := p+Vector3(-.59,1.13,-.12)
		var tip := brush+Vector3((j-3)*.084,.48+sin(j)*.12,cos(j)*.21)
		beam(brush,tip,.027,REED)
		beam(tip,tip+(tip-brush)*.31,.034,BLUE if blue else TILE)
	for i in 3:
		var pot := p+Vector3(.62,.88,(i-1)*.248)
		cyl(pot,.11,.12,INK)
		cyl(pot+Vector3.UP*.063,.092,.013,[AQUA,BLUE,TEAL][i] if blue else [REED,TILE,CLAY][i])
	book(p+Vector3.UP*.84)


func cobalt(p: Vector3):
	tile_house(p,12.,14.,4.9,TEAL)
	for j in 2:
		drying_rack(p+Vector3(0,0,-5+j*10),BLUE,CHINA,3)
	for j in 4:
		var pan := p+Vector3(2.6*(j%2)-1.3,0,-1.68+floorf(j*.5)*3.36)
		cyl(pan+Vector3.UP*.45,1.18,.9,CHINA,true,Vector3.ZERO,12)
		hoop(pan+Vector3.UP*.95,1.14,.092,BRONZE,CIRCLE,false,12)
		cyl(pan+Vector3.UP*.91,1.09,.032,[TEAL,AQUA,BLUE,INK][j])
		if j==2:
			cyl(pan+Vector3(-.32,.96,0),.49,.06,GOLD)
			cyl(pan+Vector3(-.17,.98,-.11),.43,.047,BLUE)
			for k in 3:
				var star := pan+Vector3(.41+.15*(k%2),.95,k*.47-.47)
				for m in 5:
					beam(star,star+radial(m*TAU/5.)*.19,.031,LIGHT)
		else:
			beam(pan+Vector3.UP*.93,pan+Vector3(.93,1.9,.74),.064,REED)
	for s in [-1.,1.]:
		for k in 3:
			var vat := p+Vector3(4.55*s,0,(k-1)*2.7)
			woven(vat,.67,5)
			for j in 12:
				rock(vat+Vector3.UP*.74+radial(j*2.4)*.44,Vector3(.29,.25,.31),BLUE if s>0 else CLAY,false)

func brush_house(p: Vector3):
	tile_house(p,22,16,6.,TEAL)
	for j in 8:
		copy_table(p+Vector3((j%4-1.5)*4.52,0,floorf(j*.25)*5-2.8),j%2==0)
	for s in [-1.,1.]:
		drying_rack(p+Vector3(s*5.31,0,-6.72),CHINA,BLUE,4)
		for j in 8:
			var plate := p+Vector3((j-3.5)*2.47,3.72,s*7.71)
			beam(plate+Vector3.UP*.75,plate+Vector3.UP*2.29,.037,OAK)
			cyl(plate,.84,.092,CHINA,false,CIRCLE)
			hoop(plate,.71,.067,BLUE,Vector3.ZERO,false,12)
			for k in 6:
				var a := k*PI/3.
				orb(plate+Vector3.UP.rotated(Vector3.BACK,a)*.35,Vector3(.18,.52,.16),BLUE if j%2 else TILE,false,Vector3(0,0,a))
	var bat := p+Vector3(2.,8.03,0)
	orb(bat,Vector3(.39,.73,.34),INK)
	for s in [-1.,1.]:
		orb(bat+Vector3(.19*s,0,0),Vector3(.2,.78,.24),DEEP,false,Vector3(0,0,.26*s))
		orb(bat+Vector3(.074*s,-.21,.129),Vector3.ONE*.058,LIGHT)
		cyl(bat+Vector3(.11*s,-.42,0),.012,.24,INK,false,Vector3.ZERO,7,.093)
	var chart := p+Vector3(2.26,.86,2.2)
	box(chart,Vector3(.71,.043,.62),TEAL,false)
	for k in 14:
		if k in [1,6,9]: continue
		cyl(chart+radial(k*TAU/14.)*.24+Vector3.UP*.08,.027,.126,CHINA)
		beam(chart+radial(k*TAU/14.)*.24+Vector3.UP*.128,chart+radial((k+1)*TAU/14.)*.24+Vector3.UP*.128,.021,CHINA)
	beam(chart+Vector3(-.24,.13,0),chart+Vector3(-.3,.018,0),.035,AQUA)

func logs(p: Vector3, count: int):
	for j in count:
		for k in count-j:
			var log_end := p+Vector3((k-.5*(count-j-1))*.71,j*.62+.36,1.9)
			beam(log_end,log_end-Vector3.BACK*3.8,.35,OAK,false,10)
			cyl(log_end,.286,.047,REED,false,CIRCLE,10)
			cyl(log_end+Vector3.BACK*.026,.12,.024,ASH,false,CIRCLE,8)
	for s in [-1.,1.]:
		for z in [-1.21,1.21]:
			cyl(p+Vector3(count*.36*s,.82,z),.12,1.64,ASH)

func pine_yard(p: Vector3):
	for x in [-10.,10.]:
		for j in 4:
			var stack := p+Vector3(x,0,(j-1.5)*5.24)
			logs(stack,6-j%2)
			tree(stack+Vector3(signf(x)*3.56,0,0),randf_span(13.,25.),"pine")
	for s in [-1.,1.]:
		var cart := p+Vector3(s*4.,0,-5.)
		handcart(cart)
		logs(cart+Vector3.UP*.94,3)
		for z in [-1.,1.]:
			var foot := p+Vector3(2.*s,0,3.5+1.5*z)
			beam(foot,foot+Vector3(-2.*s,1.96,0),.14,ASH)
	var stump := p+Vector3(0,1.56,3.5)
	beam(stump+Vector3.FORWARD*3.,stump+Vector3.BACK*3.,.54,OAK)
	cyl(stump+Vector3.BACK*3.,.47,.07,REED,false,CIRCLE)
	for j in 5:
		hoop(stump+Vector3.BACK*3.035,.093+j*.08,.018,ASH,Vector3.ZERO,false,13)
	var head := stump+Vector3(.12,.31,3.1)
	box(head,Vector3(.58,.43,.22),INK,false,Vector3(0,0,.43))
	beam(head,head+Vector3(-.59,1.13,.33),.069,ASH)
	var blade := p+Vector3(0,2.26,2.)
	box(blade,Vector3(5.1,.4,.1),INK,false)
	for j in 22:
		box(blade+Vector3((j-10.5)*.215,-.19,0),Vector3(.146,.152,.1),BRONZE,false,Vector3(0,0,.7))
	for s in [-1.,1.]: cyl(blade+Vector3.RIGHT*2.52*s,.096,.84,ASH)

func kiln(p: Vector3, height: float):
	# Firebrick shell over a recessed grate, with graduated chimney bands.
	cyl(p+Vector3.UP*2.71,4.56,5.42,TILE,true,Vector3.ZERO,16,4.29)
	cyl(p+Vector3.UP*6.41,4.3,2.01,TILE,true,Vector3.ZERO,16,2.12)
	cyl(p+Vector3.UP*(7.+height*.5),2.19,height,CLAY,true,Vector3.ZERO,12,1.36)
	for j in 14:
		var y := j*height/14.
		cyl(p+Vector3.UP*(7.+y),2.3-.83*j/14.,.27,DEEP if j%3==0 else TILE,false,Vector3.ZERO,12)
	cyl(p+Vector3.UP*(7.01+height),1.26,.09,INK)
	for j in 10:
		for k in 24:
			var a := (k+.5*(j%2))*TAU/24.
			var brick := p+Vector3.UP*(.26+j*.536)+radial(a)*(4.52-.026*j)
			box(brick,Vector3(.34,.49,1.07),CLAY if (k+j)%3 else TILE,false,Vector3(0,-a,0))
	var mouth := p+Vector3(0,1.25,4.78)
	orb(mouth,Vector3(4.51,4.46,.82),INK)
	orb(mouth+Vector3.BACK*.19,Vector3(3.93,3.87,.68),"ff902a!")
	for j in 15:
		var a := PI*(j-7)/15.
		box(mouth+Vector3.UP.rotated(Vector3.BACK,a)*2.46,Vector3(.49,.57,1.54),LEDGE,false,Vector3(0,0,a))
	for j in 7: cyl(mouth+Vector3((j-3)*.51,0,.59),.054,2.56,INK)
	box(mouth+Vector3(0,-1.,1.5),Vector3(4.7,.48,2.3),SHALE)
	for j in 37:
		rock(mouth+Vector3(randf_span(-2.2,2.2),-.72,randf_span(.7,2.47)),Vector3(.48,.32,.42),INK if j%4 else "ff902a!",false)
	if height>21.:
		var egg := mouth+Vector3(0,-.12,1.83)
		orb(egg,Vector3(.91,1.24,.86),"ff902a!")
		for k in 7:
			beam(egg+Vector3((k-3)*.066,k*.129-.41,.397),egg+Vector3((2-k)*.067,k*.129-.29,.394),.034,LIGHT)
	else:
		for s in [-1.,1.]:
			var boot := mouth+Vector3(.34*s,-1.25,3.8)
			cyl(boot+Vector3.UP*.4,.231,.8,CLAY)
			cyl(boot+Vector3.UP*.81,.189,.028,INK)
			orb(boot+Vector3(0,.17,.18),Vector3(.47,.32,.87),CLAY)
			for k in 4: box(boot+Vector3(0,.37+k*.088,.23),Vector3(.23,.032,.042),REED,false)
	for s in [-1.,1.]: logs(p+Vector3(4.19*s,0,7.84),4)


func repaired_bowl(p: Vector3,r: float, butterfly: bool):
	cyl(p+Vector3.UP*r*.43,.47*r,.86*r,BLUE,false,Vector3.ZERO,12,r)
	cyl(p+Vector3.UP*r*.87,.93*r,.04*r,DEEP,false,Vector3.ZERO,12)
	for k in 12:
		if butterfly and k==3: continue
		var a := (k-.5)*TAU/12.
		var b := (k+.5)*TAU/12.
		beam(p+Vector3.UP*r*.9+radial(a)*r,p+Vector3.UP*r*.9+radial(b)*r,.047*r,GOLD)
		if k%3: continue
		var seam := p+Vector3.UP*r*.9+radial(a)*r
		var crack := p+Vector3.UP*r*.46+radial(a-.27)*r*.8
		beam(seam,crack,.034*r,GOLD)
		beam(crack,p+radial(a)*r*.51,.035*r,GOLD)
	if butterfly:
		var pin := p+Vector3(0,.92,.98)*r
		for s in [-1.,1.]:
			orb(pin+Vector3(.24*s,.11,0),Vector3(.31,.55,.071),GOLD,false,Vector3(0,0,-s*.72))
			orb(pin+Vector3(.14*s,-.14,0),Vector3(.18,.26,.064),GOLD,false,Vector3(0,0,s*.67))
			beam(pin,pin+Vector3(.12*s,.35,0),.014,BRONZE)
		cyl(pin,.04,.36,BRONZE)

func mender(p: Vector3):
	tile_house(p,24.,17.,5.2,TEAL)
	# Three open bays under latticed clerestories. The long bench
	# reads from the launch apron, the parts shelves face the rear aisle.
	for s in [-1.,1.]:
		for x in [-8.,0.,8.]:
			var panel := p+Vector3(x,4.18,8.26*s)
			box(panel,Vector3(7.83,1.43,.12),CHINA,false)
			for k in 18: box(panel+Vector3((k-8.5)*.441,0,0),Vector3(.044,1.48,.18),OAK,false)
			for k in 4: box(panel+Vector3(0,(k-1.5)*.47,0),Vector3(7.91,.066,.21),OAK,false)
		for k in 4:
			var stock := p+Vector3(10.84*s,0,(k-1.5)*3.62)
			woven(stock,.82,5)
			for n in 7:
				var a := n*TAU/7.
				box(stock+radial(a)*.42+Vector3.UP*.94,Vector3(.35,.31,.08),CHINA if n%2 else BLUE,false,Vector3(.6,-a,0))
	for j in 3: drying_rack(p+Vector3((j-1)*7.13,0,-6.81),CHINA,BLUE,3)
	for j in 8:
		var surface := p+Vector3((j-3.5)*1.82,0,-1.43)
		copy_table(surface,j%2==0)
		for k in 3:
			box(surface+Vector3((k-1)*.16,.862,-.27),Vector3(.115,.086,.212),GOLD,false)
		var display := surface+Vector3.BACK*6.4
		desk(display,0.,OAK)
		repaired_bowl(display+Vector3.UP*.83,.66,j==4)
	stop_at("Gold bench",p+Vector3(0,0,2.8))

func first_pour():
	var p := POUR
	# Narrow cantilever beyond the root of the island for the diving start.
	plank(p+Vector3(0,0,16),p+Vector3(0,0,19.4),9.,1.24,STONE)
	for s in [-1.,1.]:
		beam(p+Vector3(3.51*s,-6.,13.),p+Vector3(3.51*s,-1.,18.8),.53,ASH)
	# Cobalt slip and gilded leaves on the full-size model. The handle
	# remains open for a fly-through and the spout feeds the first gutter.
	var base := p+Vector3(-3,0,-3.8)
	var pot := base+Vector3.UP*10.28
	cyl(base+Vector3.UP*1.2,8.24,2.4,STONE,true,Vector3.ZERO,20)
	orb(pot,Vector3(22,19.2,22),CHINA,true)
	cyl(pot+Vector3.UP*8.9,7.25,2.18,BLUE,true,Vector3.ZERO,20,6.67)
	cyl(pot+Vector3.UP*10.66,8.25,1.4,CHINA,true,Vector3.ZERO,20,6.)
	orb(pot+Vector3.UP*11.3,Vector3(12.2,2.1,12.2),CHINA,true)
	cyl(pot+Vector3.UP*12.75,1.68,1.25,BRONZE)
	orb(pot+Vector3.UP*13.9,Vector3(4.3,2.64,4.3),BLUE,true)
	hoop(pot+Vector3(-11.2,1.,0),7.7,1.35,BLUE,Vector3.ZERO,true,26)
	hoop(pot+Vector3(-11.2,1.,0),8.78,.34,GOLD,Vector3.ZERO,false,26)
	for s in [-1.,1.]:
		for j in 3:
			var y: float = s*(5.74+j*.47)
			var radius := sqrt(1.-y*y/(9.6*9.6))*11.
			hoop(pot+Vector3.UP*y,radius,.256,BLUE if j!=1 else GOLD,CIRCLE,false,32)
	for j in 18:
		var a := j*TAU/18.
		var d := radial(a)
		var bloom := pot+d*10.86+Vector3.UP*sin(j*PI*.5)*1.82
		orb(bloom,Vector3(.73,1.12,1.12),GOLD,false,Vector3(0,-a,0))
		for k in 6:
			var turn := k*TAU/6.
			orb(bloom+Vector3.UP.rotated(d,turn)*1.2-d*.16,Vector3(.67,1.96,.62),BLUE,false,Vector3(turn,-a,0))
		var branch := bloom-Vector3.UP*2.2-d*.28
		beam(branch,branch+Vector3(0,-1,1.62).rotated(Vector3.UP,-a),.13,TEAL)
	var elbow := pot+Vector3(13.,.58,6.)
	var spout := p+Vector3(13.,18.3,14.)
	beam(pot+Vector3(5.,-3.,2.),elbow,3.11,CHINA,true,14)
	beam(elbow,spout,2.32,CHINA,true,14)
	beam(spout-Vector3.UP*.19,spout+Vector3.UP*.38,2.82,BLUE,true,14)
	cascade(spout+Vector3.UP*.82,19.12,3.25)
	# The pavilion and tasting service stand on the back shoulder.
	var patio := p+Vector3(0,0,-30)
	tile_house(patio,23.,14.,5.3,TEAL)
	for s in [-1.,1.]:
		drying_rack(patio+Vector3(6.42*s,0,-5.6),CHINA,BLUE,3)
		for j in 3:
			var garden := patio+Vector3(13.2*s,0,(j-1)*5.)
			tree(garden,randf_span(8.,18.),"bamboo")
			jar(garden,.91,CHINA,BLUE,true)
	for j in 3:
		var table := patio+Vector3((j-1)*6.81,0,1.71)
		cyl(table+Vector3.UP*.84,1.79,.14,DEEP,true)
		cyl(table+Vector3.UP*.41,.32,.82,ASH)
		jar(table+Vector3.UP*.91,.42,CHINA,BLUE,true)
		for k in 6:
			var d := radial(k*TAU/6.)
			var cup := table+d*1.26+Vector3.UP*.91
			cyl(cup,.35,.054,CHINA,false,Vector3.ZERO,12)
			cyl(cup+Vector3.UP*.25,.17,.43,CHINA,false,Vector3.ZERO,12,.29)
			cyl(cup+Vector3.UP*.46,.26,.036,OAK)
			hoop(cup+Vector3(.24,.26,0),.118,.033,BLUE,Vector3.ZERO,false,9)
			chair(table+d*2.34,PI*.5-k*TAU/6.,OAK)
	var mouse := patio+Vector3(-1.26,1.48,1.71)
	orb(mouse,Vector3(.37,.32,.44),CHINA)
	orb(mouse+Vector3.BACK*.22,Vector3.ONE*.072,ORCHID)
	for s in [-1.,1.]:
		orb(mouse+Vector3(.16*s,.14,0),Vector3(.17,.22,.08),ORCHID)
		orb(mouse+Vector3(.091*s,.062,.169),Vector3.ONE*.046,INK)
		for j in 3: beam(mouse+Vector3.BACK*.19,mouse+Vector3(.32*s,.067*(j-1),.21),.009,OAK)
	stop_at("Tea pavilion",patio+Vector3.FORWARD*3.)
