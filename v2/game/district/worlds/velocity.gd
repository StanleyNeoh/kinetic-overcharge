extends "res://district/site.gd"

# The first straight follows X. The scale cut, railway cars and side ramps
# stay open independently of the trial gates so walkers can explore them.
const TAR := "98999c@asphalt_02"
const YARD := "cbcac8@concrete_panels"
const STEEL := "8292a4@metal_plate"
const RUBBER := "232332"
const SKY := "7eeafa!"
const HEAT := "ffb62d!"
const GOLD := "ffb422"
const HONEY := "d06e19"
const DEEP := "343f53"
const GREY := "758396"
const IVORY := "ffefd4"
const WHITE := "f9fbfe!"
const CORAL := "ec5144"
const BLUE := "3175a7"
const MINT := "6ac8a7"
const AXLE := Vector3(PI*.5,0,0)
const RAIL := Vector3(0,0,PI*.5)
const FLAT := Vector3(PI*.5,0,0)

func build():
	floor_limit = -54.
	groundworks()
	turntable()
	for s in [-1,1]:
		high_track(s)
		loading_port(s)
		gantry(s)
		fan(s)
	mail_train()
	workshop()
	curve()
	freight()
	flight([Vector3(-204.35,38.903,0),Vector3(-146,30,0),Vector3(-32,20,0),Vector3(103,18,0),Vector3(159,19,0),
		Vector3(190,23,11),Vector3(206,26,42),Vector3(203,27,74),Vector3(182,27,108),Vector3(146,26,124),
		Vector3(62,31,126),Vector3(-72,31,126),Vector3(-176,22,122)])
	stop_at("Turntable",Vector3.ZERO)
	stop_at("Despatch",Vector3(-214,38,0))
	stop_at("Coach wash",Vector3(-25,12,100))
	stop_at("Diesel pens",Vector3(25,12,-100))
	stop_at("Inspection wagon",Vector3(-93,2.6,-35))
	stop_at("Night sorter",Vector3(-106,2.6,-46))
	stop_at("Scale tunnel",Vector3(81,-6,54))
	stop_at("Axle pit",Vector3(101,-6,54))
	stop_at("Badge press",Vector3(117,-6,35))
	stop_at("Curve engine",Vector3(149,2.6,33))

	# Prove both entrances to each concealed room and the lowered way through the scale.
	walk_line([Vector3(-122,0,-21.5),Vector3(-122,2.6,-30.5),Vector3(-122,2.6,-35),Vector3(-123,2.6,-35),
		Vector3(-123,2.6,-46),Vector3(-106,2.6,-46),Vector3(-92,2.6,-46),Vector3(-92,2.6,-35),
		Vector3(-93,2.6,-35),Vector3(-93,2.6,-30.5),Vector3(-93,0,-21.5)])
	walk_line([Vector3(148,0,19),Vector3(148,2.6,29),Vector3(148,2.6,33),Vector3(149,2.6,33)])
	walk_line([Vector3(-158,2.6,-35),Vector3(-30,2.6,-35)])
	walk_line([Vector3(37,0,54),Vector3(65,-6,54),Vector3(101,-6,54),Vector3(101,-6,44),Vector3(108.3,-6,44),
		Vector3(108.3,-6,39),Vector3(111,-6,39),Vector3(111,-6,35),Vector3(122,-6,35),Vector3(122,-6,39),
		Vector3(126,-6,39),Vector3(126,-6,54),Vector3(128,-6,54),Vector3(154,0,54)])

func strip(a: Vector3,b: Vector3,w: float,paint: String):
	plank(a,b,w,.026,paint,false)

func groundworks():
	# Split the slab around the working trench.
	box(Vector3(0,-4,-70),Vector3(540,8,200),TAR)
	box(Vector3(0,-4,118),Vector3(540,8,104),TAR)
	box(Vector3(-116.5,-4,48),Vector3(307,8,36),TAR)
	box(Vector3(212,-4,48),Vector3(116,8,36),TAR)
	box(Vector3(95.5,-7,48),Vector3(117,2,36),YARD)
	plank(Vector3(37,0,48),Vector3(65,-6,48),36,1,YARD)
	plank(Vector3(128,-6,48),Vector3(154,0,48),36,1,YARD)
	for z in [30.08,65.92]:
		box(Vector3(95.5,-3,z),Vector3(117,6,.16),YARD)
		for x in range(40,154,6):
			box(Vector3(x,.06,z),Vector3(4,.12,.5),GOLD,false)
	# Launch at the dispatch signal. A late dive fits beneath the cranes.
	box(Vector3(-221,19,0),Vector3(34,38,45),YARD)
	for s in [-1,1]:
		box(Vector3(-221,38.08,20*s),Vector3(34,.16,1),GOLD,false)
		for x in range(-236,-204,4): box(Vector3(x,39,22*s),Vector3(.2,2,.2),DEEP,false)
		box(Vector3(-221,40,22*s),Vector3(34,.14,.14),HEAT,false)
		box(Vector3(-204,21,s*18),Vector3(.6,34,1.6),GOLD,false)
		for i in range(3,17):
			var x := float(i*10*s)
			for side in [-1,1]:
				box(Vector3(x,.035,side*7),Vector3(4,.06,.25),IVORY,false)
				box(Vector3(x,.18,side*13),Vector3(.9,.36,.72),RUBBER,false)
				box(Vector3(x,.57,side*13),Vector3(.52,.42,.44),HEAT,false)
				strip(Vector3(x-1,.045,side*1.65),Vector3(x+1,.045,0),.55,GOLD)
		var p := Vector3(53*s,0,-20*s)
		channel(p)
		box(p+Vector3(0,.042,0),Vector3(10,.084,12),DEEP,false)
		for i in 4:
			for side in [-1,1]:
				strip(p+Vector3(3.6*side,.11,(i*2.5-3)*s),p+Vector3(0,.11,(i*2.5-4.6)*s),.5,SKY)
		for side in [-1,1]:
			box(p+Vector3(side*4.85,.1,0),Vector3(.3,.08,12),HEAT,false)
			box(p+Vector3(side*5.85,3,5.5*s),Vector3(.8,6,1),BLUE)
			box(p+Vector3(side*5.85,6,5.5*s),Vector3(.9,1,1.1),SKY,false)
	# The back of the west signal carries a miniature finish flag.
	box(Vector3(-169,6,-9),Vector3(.48,12,.48),IVORY)
	box(Vector3(-169,11,-9),Vector3(1.3,5,2.3),DEEP)
	for j in 3: cyl(Vector3(-168.28,12.45-j*1.45,-9),.54,.18,[CORAL,GOLD,SKY][j],false,RAIL)
	for i in 4:
		for j in 8: box(Vector3(-169.67,9.25+.5*j,-9.75+.5*i),Vector3(.06,.5,.5),IVORY if (i+j)%2 else RUBBER,false)

func turntable():
	cyl(Vector3.ZERO,24.5,.1,STEEL,false,Vector3.ZERO,64)
	for r in [7.,21.,23.,24.]:
		hoop(Vector3(0,.09,0),r,.07,GOLD if r==24 else RUBBER,FLAT,false,72)
	for i in 72:
		var yaw := TAU*i/72.
		var dir := Vector3.BACK.rotated(Vector3.UP,yaw)
		box(dir*22+Vector3(0,.09,0),Vector3(.5,.06,1.75),IVORY if i%6==0 else DEEP,false,Vector3(0,yaw,0))
		cyl(dir*23.58+Vector3(0,.13,0),.14,.1,HEAT if i%4==0 else GREY,false,Vector3.ZERO,6)
	for z in [-1.62,1.62]: box(Vector3(0,.125,z),Vector3(50,.06,.18),IVORY,false)
	for s in [-1,1]:
		var end := Vector3(s*17,0,-s*13)
		box(end+Vector3(0,1.1,0),Vector3(6.2,2.2,1.5),DEEP)
		box(end+Vector3(0,2.08,0),Vector3(6.25,.3,1.55),GOLD,false)
		for x in [-2,2]:
			beam(end+Vector3(x,1,0),end+Vector3(x,1,s*1.5),.38,RUBBER)
			cyl(end+Vector3(x,1,s*1.5),.59,.15,CORAL,false,AXLE)
		rails(Vector3(24*s,0,0),Vector3(61*s,0,-35*s),false)
	rails(Vector3(-199,0,0),Vector3(-25,0,0))
	rails(Vector3(25,0,0),Vector3(194,0,0))

func rails(a: Vector3,b: Vector3,ties := true):
	var lateral := a.direction_to(b).cross(Vector3.UP)
	for s in [-1,1]:
		var t: Vector3 = lateral*1.62*s+Vector3(0,.12,0)
		strip(a+t,b+t,.2,GREY)
	if ties:
		var count := ceili(a.distance_to(b)/2.25)
		for j in count:
			var p := a.lerp(b,float(j)/count)+Vector3(0,.07,0)
			strip(p-lateral*2.2,p+lateral*2.2,.36,DEEP)

func high_track(s: int):
	var shade := BLUE if s>0 else CORAL
	var glow := SKY if s>0 else HEAT
	# Freight humping bank, backed by a cross passage directly under the lip.
	box(Vector3(0,6,113*s),Vector3(74,12,54),YARD)
	plank(Vector3(0,0,48*s),Vector3(0,12,86*s),62,1.25,TAR)
	box(Vector3(0,1.94,68*s),Vector3(61.9,3.88,5),YARD)
	box(Vector3(0,.7,58*s),Vector3(61.9,1.4,6),YARD)
	for j in range(-25,26,10): lamp(Vector3(j,6.4,75*s),glow)
	for side in [-1,1]:
		var x: float = 27*side
		plank(Vector3(x,.09,48*s),Vector3(x,12.09,86*s),1.15,.075,shade,false)
		for i in 10:
			var f := (i+.5)/10.
			box(Vector3(x,.18+12*f,s*(48+38*f)),Vector3(.66,.2,.34),glow,false)
		box(Vector3(side*31,5.05,79*s),Vector3(.9,10.1,1.4),GOLD)
		box(Vector3(side*31,4.1,73*s),Vector3(.9,8.2,1.4),DEEP)
		plank(Vector3(side*31,8.1,73*s),Vector3(side*31,10.1,79*s),1.25,1.6,GOLD)
		box(Vector3(0,.04,(78+side*3)*s),Vector3(62,.08,.22),glow,false)
		walk_line([Vector3(0,12,96*s),Vector3(13.5*side,12,96*s),Vector3(13.5*side,12,86*s),
			Vector3(13.5*side,0,48*s),Vector3.ZERO])
	box(Vector3(0,17,119*s),Vector3(33,10,2),DEEP)
	sign_text(Vector3(0,17,117.94*s),"01   /   WASH" if s>0 else "02   /   DIESEL",3,glow,PI if s>0 else 0.)
	for x in [-26,26]:
		box(Vector3(x,12.05,99*s),Vector3(1,.1,21),shade,false)
		box(Vector3(x,12.05,114*s),Vector3(9,.1,.5),shade,false)
	if s>0: wash()
	else: diesel()

func wash():
	for x in [18,31]:
		for z in [92,110]:
			box(Vector3(x,16.5,z),Vector3(1.3,9,1.3),BLUE)
			cyl(Vector3(x,16.5,z+3),1.4,8,BLUE,true)
			for i in 12: cyl(Vector3(x,13.1+i*.58,z+3),1.6,.32,SKY if i%4==0 else DEEP)
		box(Vector3(x,21,102),Vector3(1.5,1.2,23),BLUE)
	for z in [92,110]:
		box(Vector3(24.5,21,z),Vector3(14,.8,1.1),BLUE)
		lamp(Vector3(24.5,20.47,z),SKY)
		for i in 8: box(Vector3(20+i*1.3,18,z),Vector3(.4,5,.22),MINT,false)
	box(Vector3(24,12.035,101),Vector3(6,.07,15),STEEL,false)
	for i in 10:
		var p := Vector3(23.8+.21*(i%2),12.08,103+i*.53)
		cyl(p,.125,.025,SKY)
		for toe in [-1,0,1]: cyl(p+Vector3(.1*toe,0,.155),.042,.025,SKY)
	box(Vector3(24,12.395,109),Vector3(1.4,.79,1.3),"bd8957")
	box(Vector3(24,12.32,108.34),Vector3(.85,.64,.035),RUBBER,false)
	for s in [-1,1]: orb(Vector3(24+s*.13,12.38,108.31),Vector3(.07,.12,.06),HEAT)

func diesel():
	for x in [20,29]:
		cyl(Vector3(x,16,-104),3.3,14,STEEL,true,AXLE)
		for i in [-1,1]:
			cyl(Vector3(x,16,-104+6*i),3.42,.52,CORAL,false,AXLE)
			box(Vector3(x,13,-104+5*i),Vector3(5,2,1),DEEP)
		beam(Vector3(x,16,-97),Vector3(x,16,-95),.36,RUBBER)
		beam(Vector3(x,16,-95),Vector3(x,13,-95),.36,RUBBER)
		beam(Vector3(x,13,-95),Vector3(x+2,13,-95),.36,HONEY)
	console_panel(Vector3(24,12,-96))
	cyl(Vector3(24,14,-95.8),.63,.24,IVORY,false,AXLE)
	for s in [-1,1]: cyl(Vector3(24+.21*s,14.19,-95.66),.088,.04,DEEP,false,AXLE,8)
	orb(Vector3(24,13.81,-95.64),Vector3(.57,.35,.065),RUBBER)
	beam(Vector3(24,14,-95.59),Vector3(23.55,14.03,-95.59),.037,CORAL)

func gantry(s: int):
	# A cantilever with a working trolley and a suspended ribbed container.
	var x := 105.*s
	for side in [-1,1]:
		var toe := Vector3(x,0,side*24)
		var head := Vector3(x,39,side*16)
		box(toe+Vector3(0,1,0),Vector3(12,2,8),YARD)
		for j in [-1,1]:
			var dx := Vector3(j*3,0,0)
			plank(toe+dx,head+dx,2.4,3.5,GOLD)
			plank(toe+dx*.36,head+dx,1,1.3,DEEP,false)
			box(toe+dx+Vector3(0,2,0),Vector3(2.6,4.2,4.2),RUBBER)
		for k in range(1,8):
			var spot := toe.lerp(head,k/8.)
			box(spot,Vector3(8,.9,2.3),GOLD,false)
			for h in [-1,1]:
				beam(spot+Vector3(3*h,0,0),spot+Vector3(-3*h,4.87,-side),.2,HONEY)
		box(head,Vector3(10,6,7),HONEY)
		cyl(head+Vector3(0,0,3.6*side),1.9,.4,DEEP,false,AXLE)
		cyl(head+Vector3(0,0,3.85*side),1.2,.4,GOLD,false,AXLE)
	var tip := Vector3(x,41,0)
	box(tip,Vector3(9,2.8,78),GOLD)
	for side in [-1,1]:
		box(tip+Vector3(4.2*side,5,0),Vector3(.65,1,77),GOLD,false)
		box(tip+Vector3(4.6*side,-.15,0),Vector3(.28,1.3,20),RUBBER,false)
		for j in range(-37,38,5):
			var p := tip+Vector3(4.16*side,1.4,j)
			beam(p,p+Vector3(0,3.6,0),.15,GOLD)
			beam(p,p+Vector3(0,3.6,5),.23,GOLD)
			box(p+Vector3(0,-2.9,0),Vector3(.5,.22,1.9),HEAT,false)
		beam(tip+Vector3(side*3,17,22*s),tip+Vector3(side*3,2,-33*s),.17,RUBBER)
		beam(tip+Vector3(side*3,17,22*s),tip+Vector3(side*3,2,36*s),.17,RUBBER)
		beam(tip+Vector3(side*3,17,22*s),tip+Vector3(side*3,2,16*s),.82,GOLD,true)
		cyl(tip+Vector3(side*3,17,22*s),.65,.88,CORAL)
	var trolley := tip+Vector3(0,-3,-30*s)
	box(trolley,Vector3(9,4,10),DEEP)
	for a in [-1,1]:
		for b in [-1,1]:
			beam(trolley+Vector3(3*a,0,3*b),trolley+Vector3(7*a,-12,3*b),.12,RUBBER)
			cyl(trolley+Vector3(4.6*a,1,b*2.8),1,.42,GOLD,false,RAIL)
	box(trolley-Vector3(0,12,0),Vector3(15,1,6),GOLD)
	container_case(trolley-Vector3(0,15.55,0),CORAL if s<0 else BLUE)
	sign_text(tip+Vector3(-4.8*s,0,0),"EXPRESS   //   0"+str(2+s),1.25,WHITE,-s*PI*.5)

func container_case(at: Vector3,paint: String,solid := true):
	box(at,Vector3(16,6,6),paint,solid)
	for s in [-1,1]:
		for j in 17: box(at+Vector3(-7.6+j*.95,0,3*s),Vector3(.48,5.5,.18),paint,false)
		for edge in [-1,1]:
			box(at+Vector3(0,edge*2.8,s*3),Vector3(16.15,.3,.33),DEEP,false)
			box(at+Vector3(s*8,0,edge*2.4),Vector3(.17,5.8,.14),GREY,false)
			box(at+Vector3(s*8,0,edge*1.1),Vector3(.17,5.8,.14),GREY,false)
		box(at+Vector3(6,-1.8,s*3.16),Vector3(2,.8,.04),IVORY,false)
		for i in 7: box(at+Vector3(5.4+i*.18,-1.8,s*3.19),Vector3(.08,.58,.02),RUBBER,false)

func fan(s: int):
	# A broad fan of diverging sidings and sleeper rows behind the train.
	for i in 5:
		var end := Vector3(117*s,0,(90.+i*10)*s)
		rails(Vector3(199*s,0,101*s),end)
		rails(end,Vector3(41*s,0,end.z))
		box(Vector3(42*s,1,end.z),Vector3(.8,2,5),DEEP)
		box(Vector3(42.6*s,1.68,end.z),Vector3(.44,.36,5.4),CORAL,false)
		for a in [-1,1]: cyl(Vector3(43*s,1,end.z+1.6*a),.42,.76,RUBBER,false,RAIL)
		if i in [0,2,4]:
			for j in 3:
				var at := Vector3(s*(57+20*j),0,end.z)
				bogies(at,8.)
				box(at+Vector3(0,2.2,0),Vector3(19,.6,5.6),DEEP)
				if i==2:
					cyl(at+Vector3(0,5.3,0),2.8,17,IVORY,true,RAIL)
					cyl(at+Vector3(0,5.3,0),2.9,2.2,CORAL,false,RAIL)
					cyl(at+Vector3(0,8.2,0),.8,.6,GREY)
				else: container_case(at+Vector3(0,5.5,0),GOLD if j%2 else BLUE)
	if s<0:
		var p := Vector3(-44,.075,-130)
		for dir in [-1,1]: box(p+Vector3(-2,0,dir*.23),Vector3(4,.08,.05),IVORY,false)
		for i in 14: box(p+Vector3(-.3*i,-.035,0),Vector3(.13,.04,.66),HONEY,false)
		box(p+Vector3(1.55,.32,0),Vector3(.05,.78,1.),RUBBER,false)
		tiny_train(p+Vector3(-1.05,.15,0),GOLD)

func tiny_train(p: Vector3,paint: String):
	for i in 3:
		var q := p-Vector3(.74*i,0,0)
		box(q+Vector3(0,.16,0),Vector3(.67,.31,.39),paint,false)
		for j in [-1,1]: cyl(q+Vector3(.19*j,0,0),.11,.5,DEEP,false,AXLE,8)
	box(p+Vector3(-.17,.4,0),Vector3(.33,.24,.35),paint,false)
	cyl(p+Vector3(.21,.39,0),.075,.25,paint)

func bogies(p: Vector3,span: float):
	for j in [-1,1]:
		var mid := p+Vector3(j*(span-1.25),0,0)
		box(mid+Vector3(0,1.5,0),Vector3(6,.9,3.6),RUBBER,false)
		for pair in [-1,1]:
			var q := mid+Vector3(1.55*pair,1,0)
			cyl(q,.28,4.5,DEEP,false,AXLE)
			for side in [-1,1]:
				cyl(q+Vector3(0,0,1.7*side),.95,.52,RUBBER,false,AXLE)
				cyl(q+Vector3(0,0,1.96*side),.68,.14,GREY,false,AXLE)
				cyl(q+Vector3(0,0,2.08*side),.26,.22,HONEY,false,AXLE)
		for side in [-1,1]:
			box(mid+Vector3(0,1.2,2.2*side),Vector3(4.45,.33,.3),DEEP,false)

func mail_train():
	rails(Vector3(-186,0,-35),Vector3(-16,0,-35))
	# One continuous sill with level articulated joints. A 3.6 m aisle runs
	# through all five wagons. The north doors also serve the auxiliary van.
	box(Vector3(-93,1.38,-35),Vector3(144,2.44,3),RUBBER)
	box(Vector3(-93,2.24,-35),Vector3(144,.72,9),STEEL)
	for j in 5:
		var p := Vector3(-151+j*29,2.6,-35)
		var paint: String = [CORAL,BLUE,GOLD,MINT,BLUE][j]
		bogies(p-Vector3(0,2.6,0),11.)
		box(p+Vector3(0,5.6,0),Vector3(27.8,.5,9.25),STEEL)
		for side in [-1,1]:
			for edge in [-1,1]:
				box(p+Vector3(edge*8.5,2.68,side*4.36),Vector3(10.8,5.36,.28),paint)
				box(p+Vector3(edge*13.75,2.68,side*3.12),Vector3(.3,5.36,2.48),IVORY)
				box(p+Vector3(edge*13.75,4.8,0),Vector3(.3,1.1,4.1),DEEP,false)
				for i in 10:
					box(p+Vector3(edge*(3.5+i*1.07),2.7,side*4.52),Vector3(.53,4.9,.15),paint,false)
				for y in [.24,4.96]:
					box(p+Vector3(edge*8.45,y,side*4.56),Vector3(10.95,.23,.15),IVORY,false)
			box(p+Vector3(0,4.7,side*4.36),Vector3(6.3,1.3,.28),DEEP)
			box(p+Vector3(0,3.95,side*4.22),Vector3(5.5,.14,.15),HEAT,false)
			if side==1 or j not in [1,2]:
				plank(p+Vector3(0,0,side*4.5),p+Vector3(0,-2.6,side*13.5),5.7,.5,STEEL)
				for edge in [-1,1]:
					strip(p+Vector3(2.5*edge,.05,side*4.5),p+Vector3(2.5*edge,-2.55,side*13.5),.28,GOLD)
		for i in range(-12,13,4): lamp(p+Vector3(i,5.21,0),WHITE)
		var title: String = ["RECEIVING","WAYBILLS","X-RAY","BONDED","RELEASE"][j]
		sign_text(p+Vector3(0,4.68,4.53),title,.7,WHITE)
	# East–west traversable guest rooms converge on a side sleeper van.
	bogies(Vector3(-107.5,0,-46),15.)
	box(Vector3(-107.5,1.1,-46),Vector3(35,2.,3.3),RUBBER)
	box(Vector3(-107.5,2.2,-46),Vector3(36,.8,13),STEEL)
	box(Vector3(-107.5,6.95,-46),Vector3(36,.4,13),BLUE)
	box(Vector3(-107.5,4.7,-52.35),Vector3(36,4.2,.3),BLUE)
	for x in [-125.35,-89.65]: box(Vector3(x,4.7,-46),Vector3(.3,4.2,13),BLUE)
	box(Vector3(-107.5,4.7,-44),Vector3(22,4.2,.4),BLUE)
	for x in [-119,-96]: box(Vector3(x,4.7,-42),Vector3(.4,4.2,5),BLUE)
	for x in [-121,-94]:
		box(Vector3(x,3.5,-41),Vector3(2,1.8,.48),HONEY)
		for i in 5: box(Vector3(x,3+i*.3,-40.73),Vector3(1.96,.04,.08),IVORY,false)
	# Sleeper tucked behind the postal sorting equipment.
	var bed := Vector3(-108,2.6,-50)
	box(bed+Vector3(0,.31,0),Vector3(2.25,.62,1.05),DEEP)
	box(bed+Vector3(0,.69,0),Vector3(2.2,.18,1),IVORY,false)
	box(bed+Vector3(-.32,.81,0),Vector3(1.6,.13,1.03),MINT,false)
	orb(bed+Vector3(.81,.89,0),Vector3(.5,.24,.85),IVORY)
	desk(Vector3(-111,2.6,-50))
	chair(Vector3(-111,2.6,-48.95))
	cyl(Vector3(-111.3,3.52,-50),.113,.21,CORAL)
	hoop(Vector3(-111.18,3.55,-50),.07,.016,CORAL,Vector3.ZERO,false,9)
	for i in 4:
		var x := -108.6+i*.43
		box(Vector3(x,4.38,-52.15),Vector3(.36,.45,.045),IVORY,false)
		box(Vector3(x,4.42,-52.11),Vector3(.3,.3,.04),BLUE,false)
		orb(Vector3(x,4.42,-52.08),Vector3(.2,.22,.07),GOLD)
		locker(Vector3(-104+i,2.6,-51.8))
	for x in [-119,-111,-104,-96]: lamp(Vector3(x,6.68,-48))
	mail_tools()
	van_fittings()

func mail_tools():
	# Receiving wagon with loaded pallets and fork trolley.
	for j in 3:
		var x := -162.+2.25*j
		for i in 8: box(Vector3(x-.8+i*.22,2.71,-38),Vector3(.18,.21,1.7),HONEY,false)
		crate(Vector3(x,2.82,-38),1.45,"c89062")
	for s in [-1,1]:
		box(Vector3(-146,2.72,-32+s*.48),Vector3(2.1,.16,.23),GOLD,false)
		cyl(Vector3(-145,2.73,-32+s*.48),.125,.24,DEEP,false,AXLE)
	beam(Vector3(-147,2.71,-32),Vector3(-147.4,3.75,-32),.08,RUBBER)
	box(Vector3(-147.4,3.75,-32),Vector3(.12,.12,.82),GOLD,false)
	# Waybill office, envelope rack and a paired dispatch counter.
	for x in [-127,-40]:
		desk(Vector3(x,2.6,-38))
		chair(Vector3(x,2.6,-37.2))
		console_panel(Vector3(x-2,2.6,-38))
		chair(Vector3(x-2,2.6,-37.1))
		for j in 4:
			box(Vector3(x-.38+j*.25,3.425+j*.007,-38),Vector3(.28,.019,.35),IVORY,false,Vector3(0,j*.16,0))
		cyl(Vector3(x+.68,3.59,-38),.17,.35,GOLD,false,RAIL)
		for i in 5: locker(Vector3(x+8+i,2.6,-38.85),0.,BLUE)
	box(Vector3(-125.74,3.97,-38.92),Vector3(1.46,2.73,.44),DEEP)
	for i in 3:
		for j in 8:
			var p := Vector3(-126.19+i*.45,2.97+j*.3,-38.62)
			box(p,Vector3(.396,.25,.18),HONEY,false)
			box(p+Vector3(0,.035,.08),Vector3(.33,.14,.12),IVORY,false)
	box(Vector3(-123.6,2.623,-39.3),Vector3(.64,.03,.39),IVORY,false)
	box(Vector3(-123.44,2.65,-39.42),Vector3(.1,.02,.1),CORAL,false)
	# Inspection belt under a luminous monitor. A contraband toy silhouettes inside the kettle.
	box(Vector3(-99,3,-38),Vector3(6,.8,1.6),BLUE)
	for i in 21: cyl(Vector3(-101.8+i*.28,3.45,-38),.12,1.56,GREY,false,AXLE,8)
	crate(Vector3(-100.8,3.58,-38),.84,"c89062")
	box(Vector3(-98.4,5.03,-38.9),Vector3(4.3,2.9,.36),RUBBER)
	box(Vector3(-98.4,5.03,-38.69),Vector3(4,2.6,.06),"167ba1!",false)
	orb(Vector3(-98.4,5.03,-38.62),Vector3(2.63,1.56,.1),SKY)
	hoop(Vector3(-97.12,5.07,-38.62),.46,.068,SKY,Vector3.ZERO,false,18)
	beam(Vector3(-99.4,4.91,-38.62),Vector3(-100.14,5.58,-38.62),.13,SKY)
	box(Vector3(-98.4,5.8,-38.62),Vector3(1.6,.13,.1),SKY,false)
	tiny_train(Vector3(-97.65,4.89,-38.41),RUBBER)
	# Locked cages sit clear of both aisle and vestibules.
	for x in [-72,-56,-27]:
		for i in 3: crate(Vector3(x+1.6*i,2.6,-32),1.48,"bd8957")
		for j in 18: box(Vector3(x-.88+.29*j,4.24,-32.9),Vector3(.034,3.21,.04),GREY,false)
		for j in 9: box(Vector3(x+1.6,2.76+.36*j,-32.9),Vector3(5,.045,.05),GREY,false)
		box(Vector3(x,3.86,-32.95),Vector3(.3,.31,.22),GOLD,false)
	for x in [-107.5,-78.5]:
		box(Vector3(x,4.61,-35),Vector3(1,4.1,4.5),"222e4830",false)
		box(Vector3(x,6.7,-35),Vector3(.61,.81,4.5),RUBBER,false)

func workshop():
	# Low weighing tunnel carries an actual ore wagon.
	box(Vector3(78.5,-.5,48),Vector3(27,1,36),YARD)
	rails(Vector3(53,0,48),Vector3(160,0,48),false)
	bogies(Vector3(78.5,0,48),10.)
	box(Vector3(78.5,2,48),Vector3(25,1.2,6),RUBBER)
	for s in [-1,1]:
		box(Vector3(78.5,4.6,48+s*2.8),Vector3(24,4.5,.6),CORAL)
		box(Vector3(78.5+s*11.79,4.6,48),Vector3(.5,4.5,6),HONEY)
		for i in 12:
			box(Vector3(67.5+2*i,4.6,48+s*3.18),Vector3(.3,4.6,.35),DEEP,false)
			rock(Vector3(68+1.89*i,5.4,48+s*.85),Vector3(3.52,4+sin(i),3.4),GREY,false)
		box(Vector3(78.5,-5.87,49+s*10),Vector3(26,.26,1),GOLD,false)
		for x in range(67,93,4): lamp(Vector3(x,-1.12,48+s*8))
	# Scale cage and cat chart.
	box(Vector3(78,-5.953,52),Vector3(17,.094,10),STEEL,false)
	console_panel(Vector3(78,-6,38))
	chair(Vector3(78,-6,39))
	box(Vector3(78,-4.01,37),Vector3(5,4,.35),DEEP)
	sign_text(Vector3(78,-3.13,37.22),"04  /  818 kg",.52,HEAT)
	box(Vector3(79.59,-4.76,37.23),Vector3(1.71,1.25,.07),RUBBER,false)
	for j in 12:
		var h := .28+j*.025+.112*sin(j)
		box(Vector3(78.96+j*.112,-5.14+h*.5,37.28),Vector3(.074,h,.036),IVORY,false)
	sign_text(Vector3(79.59,-4.28,37.31),"MISO     /     kg",.16,IVORY)
	# Sawtooth-roofed maintenance shop with a wide west cut and east ramp.
	box(Vector3(111,6.2,48),Vector3(38,1,36),STEEL)
	for z in [30.3,65.7]:
		box(Vector3(111,3,z),Vector3(38,6,.56),YARD)
		for i in 7:
			var x := 93.+6*i
			box(Vector3(x,1.7,z),Vector3(.51,11.8,.91),BLUE)
			box(Vector3(x,-2.7,z),Vector3(.9,6.6,1.4),GOLD)
			box(Vector3(x,3,z),Vector3(1.1,.35,1.6),SKY,false)
		for i in 4:
			box(Vector3(96.5+i*9,3,z),Vector3(6,2.5,.62),BLUE,false)
			box(Vector3(96.5+i*9,3,z),Vector3(5.45,1.55,.64),SKY,false)
	for i in 4:
		var x := 92.+9.5*i
		plank(Vector3(x,7,48),Vector3(x+9.5,10,48),36,.54,YARD)
		box(Vector3(x+9.5,8.32,48),Vector3(.42,3.25,36),BLUE)
		box(Vector3(x+9.5,8.32,48),Vector3(.48,2,35),SKY,false)
		box(Vector3(x,5,48),Vector3(.68,1.3,36),GOLD)
		for z in [36,45,54,61]: lamp(Vector3(x,4.29,z),WHITE)
	# Enclosed room for retired tooling, two unmarked openings beside the press and curtain.
	box(Vector3(109,0,34),Vector3(.4,12,8),YARD)
	box(Vector3(124,0,34),Vector3(.4,12,8),YARD)
	box(Vector3(116.5,0,40),Vector3(15,12,.44),YARD)
	for x in [109,124]:
		box(Vector3(x,1.6,39),Vector3(.4,8.5,2.4),YARD)
		for j in range(4):
			box(Vector3(x+.27,0.5,38+j*.15),Vector3(.2,12,.14),CORAL,false)
	# Passage and door clearances. A small stamped roundel marks the second entrance.
	cyl(Vector3(123,-4,40.33),.3,.06,GOLD,false,AXLE,8)
	desk(Vector3(117,-6,32))
	chair(Vector3(117,-6,33.2))
	for i in 11:
		var x := 111.+i
		cyl(Vector3(x,-4,30.48),.38,.45,DEEP,false,AXLE,8)
		cyl(Vector3(x,-4,30.76),.3,.16,GOLD,false,AXLE,8)
		cyl(Vector3(x,-4,30.87),.15,.12,HONEY,false,AXLE,3+i%6)
	for i in 5: locker(Vector3(115+i,-6,39),PI,CORAL)
	# Washer, duck and discarded bearings.
	box(Vector3(97,-5.45,33),Vector3(4,1.1,2),STEEL)
	box(Vector3(97,-4.88,33),Vector3(3.72,.04,1.68),MINT,false)
	for i in 3: hoop(Vector3(96+i,-4.82,32.6),.23,.045,GREY,FLAT,false,12)
	orb(Vector3(97,-4.7,33.31),Vector3(.47,.31,.46),GOLD)
	orb(Vector3(97,-4.49,33.46),Vector3(.31,.34,.31),GOLD)
	box(Vector3(97,-4.51,33.64),Vector3(.21,.061,.19),CORAL,false)
	for s in [-1,1]:
		orb(Vector3(97+.083*s,-4.445,33.568),Vector3(.045,.045,.045),RUBBER)
		hoop(Vector3(97+1.5*s,-3.1,31),.98,.095,BLUE)
	for i in 7: box(Vector3(95+i*.63,-5.975,35),Vector3(.17,.056,1.1),RUBBER,false)
	# Lathe, hanging wheelset, safety posts.
	box(Vector3(103.4,-5.18,41),Vector3(6,1.64,2),BLUE)
	cyl(Vector3(103.4,-3.88,41),.47,4,GREY,false,RAIL)
	for s in [-1,1]:
		box(Vector3(103.4+2.3*s,-3.91,41),Vector3(1,1.14,1.8),DEEP)
		hoop(Vector3(103.4+s,-4.6,42.14),.35,.04,HEAT)
		var x: float = 110.+2.2*s
		cyl(Vector3(x,-2.5,58),1.83,.49,RUBBER,true,RAIL)
		cyl(Vector3(x,-2.5,58),1.55,.64,GREY,false,RAIL)
		beam(Vector3(x,-1,58),Vector3(110,4.8,58),.088,GOLD)
		box(Vector3(121,0,53+s*7),Vector3(1.56,12,1.56),GOLD)
		box(Vector3(121,-2.1,53+s*5),Vector3(1,1,4),GREY)
		box(Vector3(121,-.1,53+s*7),Vector3(1.8,1.8,1.8),DEEP,false)
	cyl(Vector3(110,-2.5,58),.44,6,DEEP,false,RAIL)
	for i in 3: crate(Vector3(97+2*i,-6,62),1.85)
	for x in [97,99]:
		console_panel(Vector3(x,-6,42))
		chair(Vector3(x,-6,43))
	sign_text(Vector3(110,3.4,65.23),"CARRIER   /   05",1.5,WHITE,PI)

func curve():
	# A half circle with tilted concrete banking. Each painted chevron points
	# down-track. The inner cable run stays low enough for a pilot to recover.
	var centre := Vector3(151,0,64)
	var n := 28
	for i in n:
		var axis := Vector3.FORWARD.rotated(Vector3.UP,-PI*(i+.5)/n)
		plank(centre+axis*62,centre+axis*90+Vector3(0,26,0),10.4,2.5,YARD)
		for r in [70.,87.]:
			var p: Vector3 = centre+axis*r+Vector3(0,(r-62)*26/28+.7,0)
			var lat := axis.cross(Vector3.UP)
			beam(p-lat*r*.056,p+lat*r*.056,.31,GOLD)
		if i%2==0:
			var q := centre+axis*78+Vector3(0,16.1,0)
			var tang := axis.cross(Vector3.UP)
			for s in [-1,1]:
				beam(q+tang*2,q-tang*2+axis*s*3.3+Vector3(0,s*3,0),.69,HEAT)
			box(centre+axis*88+Vector3(0,12,0),Vector3(3,24,3),DEEP)
			cyl(centre+axis*88+Vector3(0,26,0),.54,2.3,HEAT)
	for r in [54,57]:
		hoop(centre+Vector3(0,.08,0),r,.1,GREY,FLAT,false,96)
	locomotive()

func locomotive():
	# Cab, nose, sun visor, split windshield and walk-in engineer station.
	var p := Vector3(149,2.6,33)
	bogies(Vector3(140,0,33),12.)
	box(Vector3(140,1.15,33),Vector3(29,2.9,7),RUBBER)
	box(Vector3(140,2.4,33),Vector3(30,.4,8),GOLD,false)
	box(Vector3(135,4.7,33),Vector3(18,4.2,7.4),BLUE)
	for s in [-1,1]:
		for i in 16:
			box(Vector3(127+i,4.7,33+3.7*s),Vector3(.55,2.5,.24),DEEP,false)
		box(p+Vector3(-3.94,1.45,2.55*s),Vector3(.23,2.9,2.36),GOLD)
		box(p+Vector3(2.42,.66,3.77*s),Vector3(4.1,1.32,.29),BLUE)
		box(p+Vector3(4.25,2.04,3.62*s),Vector3(.38,4.08,.38),GOLD)
		box(p+Vector3(4.72,.5,2.69*s),Vector3(.35,.42,1.2),IVORY,false)
		cyl(p+Vector3(4.74,1.25,2.31*s),.34,.25,WHITE,false,RAIL)
		box(p+Vector3(0,4.12,3.79*s),Vector3(9.74,.54,.43),GOLD)
		cyl(Vector3(127,7.26,33+1.18*s),.56,1.2,DEEP)
	box(p+Vector3(4.26,.89,0),Vector3(.49,1.78,7.5),BLUE)
	box(p+Vector3(4.19,2.85,0),Vector3(.28,2.12,.27),DEEP)
	box(p+Vector3(.4,4.51,0),Vector3(10.75,.57,8.42),STEEL)
	box(p+Vector3(4.17,4.27,0),Vector3(3,.35,8.4),CORAL)
	lamp(p+Vector3(.62,4.13,0),WHITE)
	console_panel(p+Vector3(2.8,0,0),-PI*.5)
	chair(p+Vector3(1.77,0,0),-PI*.5)
	plank(p+Vector3(-1,0,-4),Vector3(148,0,19),3.65,.39,STEEL)
	# Trophy in a recessed dash between the front windows.
	var cup := p+Vector3(4.17,1.85,1.1)
	box(cup,Vector3(.41,.15,.52),DEEP,false)
	cyl(cup+Vector3(0,.2,0),.058,.28,GOLD)
	cyl(cup+Vector3(0,.47,0),.083,.31,GOLD,false,Vector3.ZERO,10,.22)
	for s in [-1,1]:
		hoop(cup+Vector3(0,.46,.21*s),.111,.025,GOLD,Vector3(0,PI*.5,0),false,12)
	for x in [131,135,139]:
		cyl(Vector3(x,6.82,33),1.48,.21,DEEP)
		for i in 6: box(Vector3(x,6.97,33),Vector3(.12,.22,2.64),GREY,false,Vector3(0,PI*i/6,0))

func freight():
	# The sorting wall steps down near the bends. High ballast escarpments,
	# woodlands and a distant line of traction poles frame the whole yard.
	for s in [-1,1]:
		for i in range(12):
			var p := Vector3(s*(40+17*i),3,-s*(100+7*(i%3)))
			for j in 1+(i%3):
				container_case(p+Vector3(0,6*j,0),[BLUE,GOLD,CORAL,MINT,IVORY][(i+j)%5])
		for k in range(-9,10):
			var xx := 27*k
			var p := Vector3(xx,0,(167+(k%3)*9)*s)
			rock(p,Vector3(49,29+20*(1+cos(k*1.2)),52),"847973@rock_face_03",false,Vector3(0,k*.8,0))
			rock(p+Vector3(0,0,56*s),Vector3(94,114+31*sin(k*3.),87),"79818b@rock_face_03",false,Vector3(0,k,0))
			tree(Vector3(xx+5,0,(142+2.2*(k%5))*s),10+5*cos(k+1.))
			grass(Vector3(xx,0,145*s),1.5)
			if k%2==0:
				box(Vector3(xx,14,149*s),Vector3(.6,28,.6),DEEP)
				box(Vector3(xx,26,149*s),Vector3(.7,.4,7),DEEP,false)
				cyl(Vector3(xx,28,149*s),.42,1.,HEAT)
				if k<8:
					for d in [-3,3]:
						var a := Vector3(xx,26,149*s+d)
						beam(a,a+Vector3(27,-2,0),.083,DEEP)
						beam(a+Vector3(27,-2,0),a+Vector3(54,0,0),.083,DEEP)
		for i in 10:
			rock(Vector3(282*s,0,34*i-155),Vector3(36,56+28*sin(i*1.18),66),"847973@rock_face_03",false)
		for k in 5:
			var p := Vector3(-141*s,0,(26+10*k)*s)
			container_case(p+Vector3(0,3,0),[IVORY,GOLD,BLUE,CORAL,IVORY][k])
			if k%2==0: container_case(p+Vector3(0,9,0),BLUE)
		for k in 18:
			grass(Vector3(-68*s,0,(31+.46*k)*s),.6+.2*sin(k))
	# Siding ladder, repeating steel lamps and idle spare wheels.
	for s in [-1,1]:
		for x in [-179,-68,66,180]:
			var p := Vector3(x,0,17*s)
			cyl(p+Vector3(0,9,0),.21,18,GREY,true)
			beam(p+Vector3(0,17,0),p+Vector3(0,18,-3*s),.2,DEEP)
			lamp(p+Vector3(0,18,-3*s),WHITE)
	for x in [44,49,54,59]:
		cyl(Vector3(x,1.27,73),.31,5,GREY,false,AXLE)
		for s in [-1,1]:
			cyl(Vector3(x,1.27,73+1.8*s),1.27,.4,RUBBER,true,AXLE)
			cyl(Vector3(x,1.27,73+2.05*s),.94,.12,STEEL,false,AXLE)

func loading_port(s: int):
	var team := BLUE if s==1 else CORAL
	var lamp_tint := SKY if s==1 else HEAT
	# Numbered loading portals straddle the bank, well beyond each spawn exit.
	for side in [-1,1]:
		var x := 23.*float(side)
		container_case(Vector3(x,15,89*s),team if side==1 else GOLD)
		if side<0: container_case(Vector3(x,21,89*s),IVORY)
		var a := Vector3(x,6,60*s)
		box(a,Vector3(13,6,6),STEEL)
		for j in 7:
			box(a+Vector3(j*1.92-5.76,2.65,-3.12*s),Vector3(.63,.68,.36),GOLD,false)
		container_case(a+Vector3(0,6,0),team)
		# Cable spools preloaded beside the crane bed.
		for k in 2:
			var p := Vector3(x+float(k*7-3),6,29*s)
			box(p-Vector3(0,4.5,0),Vector3(6.4,3,7.2),DEEP)
			cyl(p,2.67,5.1,HONEY,true,AXLE)
			for face in [-1,1]:
				cyl(p+Vector3(0,0,2.58*face),3,.42,GOLD,false,AXLE)
				cyl(p+Vector3(0,0,2.8*face),1.37,.2,DEEP,false,AXLE)
				cyl(p+Vector3(0,0,2.93*face),.5,.15,IVORY,false,AXLE)
		for i in 4:
			var z := (61.+i*7.)*s
			var h := (absf(z)-48.)*12./38.
			for j in 6:
				var px: float = side*(8.4+j*.92)
				box(Vector3(px,h+.085,z),Vector3(.44,.062,2.4),IVORY,false,Vector3(-s*.307,0,.0))
		var support := Vector3(17*side,0,72*s)
		box(support+Vector3(0,16.5,0),Vector3(2,17.8,2.3),DEEP)
		box(support+Vector3(0,10.6,0),Vector3(3.6,6,3.8),team)
		box(support+Vector3(0,17,0),Vector3(2.08,4,2.5),lamp_tint,false)
		beam(support+Vector3(0,19,0),support+Vector3(-side*6,24,0),.62,GOLD,true)
		box(support+Vector3(0,26.7,0),Vector3(1.6,1.6,1.6),lamp_tint,false)
	box(Vector3(0,25,72*s),Vector3(39,3.4,3),GOLD)
	box(Vector3(0,25,72*s),Vector3(23,2.96,3.18),RUBBER,false)
	for facing in [-1,1]:
		sign_text(Vector3(0,25,72*s+1.65*facing),"01   /   COACH WASH" if s>0 else "02   /   DIESEL",1.79,lamp_tint,PI if facing<0 else 0.)
	for i in range(-13,14,3):
		box(Vector3(i,23.16,72*s),Vector3(1.55,.38,1.37),WHITE,false)
	for i in 6:
		var z := 87.+i*2.5
		for side in [-1,1]:
			box(Vector3(side*13,12.06,s*z),Vector3(.45,.1,1.6),lamp_tint,false)
	# Distinct low silhouettes just beyond the rim of the turntable.
	var p := Vector3(-27.*s,0,11*s)
	box(p+Vector3(0,1.2,0),Vector3(7,2.4,4),team)
	box(p+Vector3(-1.4,3.5,0),Vector3(3.2,2.25,4),GOLD)
	for k in [-1,1]:
		box(p+Vector3(-1.4,3.71,k*2.03),Vector3(2.87,1.21,.12),DEEP,false)
		for j in [-1,1]:
			cyl(p+Vector3(2.36*k,.91,j*2),.92,.62,RUBBER,false,AXLE)
			cyl(p+Vector3(2.36*k,.91,j*2.34),.57,.13,GREY,false,AXLE)
		box(p+Vector3(3.61,2.6,k*1.4),Vector3(.44,5.2,.44),DEEP)
		box(p+Vector3(5.46,.25,k*1.4),Vector3(3.85,.25,.53),HONEY,false)


# Rolling post office. Ceiling rails carry the bags from wagon to wagon.
func van_fittings():
	for j in 5:
		var p := Vector3(-151+j*29,2.6,-35)
		for s in [-1.,1.]:
			box(p+Vector3(0,.012,1.68*s),Vector3(28.7,.021,.09),IVORY,false)
			box(p+Vector3(0,4.92,2.5*s),Vector3(28,.12,.15),GOLD,false)
			for x in [-12,-8,-4,4,8,12]:
				box(p+Vector3(x,2.65,4.14*s),Vector3(.15,5.3,.1),DEEP,false)
				box(p+Vector3(x,5.18,2.5*s),Vector3(.11,.36,.13),RUBBER,false)
				box(p+Vector3(x,.026,1.68*s),Vector3(.65,.014,.2),GOLD,false)
		for x in [-10,10]:
			box(p+Vector3(x,5.15,0),Vector3(.24,.36,8.5),DEEP,false)
			box(p+Vector3(x,4.96,0),Vector3(.19,.04,3.9),WHITE,false)
	# Stamped sacks at the west end of the sleeper. A narrow counter for the
	# next shift faces the mail clock, with a mug, radio and printed timetable.
	for x in [-123.,-119.,-115.,-111.,-107.,-103.,-99.,-95.,-91.]:
		box(Vector3(x,4.72,-52.12),Vector3(.12,4.17,.1),DEEP,false)
		box(Vector3(x,6.67,-48.15),Vector3(.14,.16,8),IVORY,false)
	for y in [2.8,5.72,6.48]:
		box(Vector3(-107.5,y,-52.11),Vector3(35.45,.12,.11),IVORY,false)
		box(Vector3(-107.5,y,-44.29),Vector3(21.99,.12,.12),DEEP,false)
	box(Vector3(-107.5,2.616,-46.1),Vector3(35.46,.028,1.68),DEEP,false)
	for x in range(-124,-90,2):
		box(Vector3(x,2.635,-45.44),Vector3(1.18,.01,.06),GOLD,false)
	for i in 7:
		var q := Vector3(-122.5+i*.84,2.6,-50.46+.35*(i%2))
		orb(q+Vector3.UP*.59,Vector3(.91,1.26,.99),IVORY,true)
		cyl(q+Vector3.UP*1.21,.08,.28,HONEY,false,Vector3.ZERO,9,.23)
		box(q+Vector3(0,.65,.48),Vector3(.31,.21,.018),CORAL if i%2 else BLUE,false)
	box(Vector3(-97,3.49,-51.22),Vector3(5,.15,.93),HONEY)
	for x in [-99.,-97.,-95.]:
		box(Vector3(x,3.,-51.23),Vector3(.12,.82,.88),RUBBER)
		chair(Vector3(x,2.6,-50),0,DEEP)
	box(Vector3(-98.91,3.8,-51.31),Vector3(.66,.48,.27),RUBBER,false)
	for i in 6: box(Vector3(-99.12+i*.052,3.81,-51.16),Vector3(.024,.25,.028),GREY,false)
	cyl(Vector3(-98.74,3.8,-51.15),.08,.063,GOLD,false,AXLE)
	beam(Vector3(-99,4,-51.31),Vector3(-99.41,4.72,-51.31),.019,GREY)
	cyl(Vector3(-95,3.69,-51.3),.119,.24,IVORY)
	box(Vector3(-97,4.74,-52),Vector3(2.8,1.64,.1),DEEP,false)
	sign_text(Vector3(-97,5.25,-51.93),"NIGHT MAIL",.31,GOLD)
	for i in 4:
		sign_text(Vector3(-97,4.9-i*.24,-51.932),["22 45     QUARRY","23 00     PIER  4","01 15     THEATRE","02 30     SUMMIT"][i],.15,IVORY)
	cyl(Vector3(-111,5.11,-51.97),.68,.16,IVORY,false,AXLE,32)
	for i in 12:
		var angle := i*TAU/12
		box(Vector3(-111+.54*sin(angle),5.11+.54*cos(angle),-51.87),Vector3(.04,.114,.02),RUBBER,false,Vector3(0,0,-angle))
	beam(Vector3(-111,5.11,-51.84),Vector3(-111.34,5.11,-51.84),.04,RUBBER)
	beam(Vector3(-111,5.11,-51.83),Vector3(-111.23,5.54,-51.83),.024,CORAL)
