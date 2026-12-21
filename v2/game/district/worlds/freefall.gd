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
	floor_limit = -105.
	forest_floor()
	broken_crown()
	distant_peaks()
	mill()
	bathhouse()
	boat_cave()
	shrine()
	pilgrim_paving()
	flight([Vector3(0,179.903,-170.25), Vector3(0,147,-104),
		Vector3(1,107,-44), Vector3(0,78,-2), Vector3(-6,49,26),
		Vector3(-5,53,67), Vector3(0,49,127), Vector3(42,41,176),
		Vector3(116,38,154), Vector3(168,33,99), Vector3(172,27,24),
		Vector3(149,31,-48), Vector3(93,29,-66)])

func randf_span(lo: float, hi: float) -> float:
	return dice.randf_range(lo,hi)

func radial(a: float) -> Vector3:
	return Vector3(cos(a),0,sin(a))

func forest_floor():
	box(Vector3(0,-5,0),Vector3(68,10,80),LEAF)
	# These lobes connect the gable-roofed mill and the bathing caves to
	# the hill. Their irregular edges taper beneath the cloud line.
	for side in [-1,1]:
		var s := float(side)
		box(Vector3(s*72,-6,-s*13),Vector3(76,12,122),JADE)
		box(Vector3(s*28,-4,-s*52),Vector3(20,8,44),JADE)
		for j in 10:
			var p := Vector3(s*(101+randf_span(-2,3)),-18,(-65+j*12)*s)
			rock(p,Vector3(31,35,32),LEDGE)
		for j in 6:
			rock(Vector3(64*s,-37,-23*s)+radial(TAU*j/6.)*26,
				Vector3(50,randf_span(49,67),51),SHALE,false)
		var end := Vector3(0,12,s*96)
		box(end-Vector3.UP*4,Vector3(68,8,32),MOSS)
		plank(Vector3(0,0,s*40),Vector3(0,12,s*80),36,6,LEAF)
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
			hoop(ch+Vector3.UP*.05,radius,.07,SPRAY,Vector3(PI*.5,0,0))
		for j in 7:
			var q := ch+radial(TAU*j/7.)*6.4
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
		var toe := Vector3(8+j*.97,.023,100.+.17*(j%2))
		for k in 3:
			orb(toe+Vector3(0,0,.12*(k-1)),Vector3(.33,.03,.075),DEEP,false,Vector3(0,.3*(1-k),0))
	var p := Vector3(16.8,.19,100)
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
	var nest := Vector3(-36,1.12,13)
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
		var head := p+Vector3(randf_span(-.81,.81),0,(j-(n-1)*.5)*breadth/n)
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
		plank(a+d*5,b+e*5,5,.17,MOSS,false)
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
		beam(last,p,r,CHALK if i%2 else STONE,true,8)
		last=p

func distant_peaks():
	for i in 20:
		var a := TAU*i/20.
		var span := randf_span(16,41)
		var h := randf_span(39,108)
		var p := radial(a)*randf_span(228,370)+Vector3.UP*randf_span(-36,125)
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
				var r := Vector3(m*randf_span(2.7,5.4),0,q.z)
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
				box(path,Vector3(4.76,.058,1.73),STONE,false,Vector3(0,randf_span(-.12,.12),0))
