@tool
extends "res://district/site.gd"

# PETREL | X east, Z south, keel and both dry docks at chart datum.
const DECK := "96bfc3@concrete_panels"
const INK := "192535"
const NAVY := "264459"
const IRON := "c7d9e1@concrete_panels"
const GUN := "58798f"
const TEAL := "47969f"
const COPPER := "d7714c"
const BRASS := "edab46"
const SUN := "ffce50"
const LEMON := "ffe08d!"
const EMBER := "fb6540"
const RED := "c44436"
const SKY := "63eafa!"
const PEARL := "fff6d6"
const FOAM := "b2e7df"
const LIME := "9fe3ae"
const OAK := "905636"
const TAN := "cf9862"
const CLOUD := "a4b6b8@concrete_panels"
const GRANITE := "657883@rock_face_03"
const MOSS := "95ad87@aerial_grass_rock"
const FLAT := Vector3(PI/2,0,0)
const ACROSS := Vector3(0,0,PI/2)
const SIDE := Vector3(0,PI/2,0)

func v(x: float,y: float,z: float) -> Vector3:
	return Vector3(x,y,z)

func build():
	flight_bounds(Catalog.UNDERTOW,-5.)
	dock()
	for s: int in [-1,1]:
		slip(s)
	hull()
	holds()
	west_quay()
	soundings()
	basin()
	platework()
	weather_deck()
	deck_marks()
	engine_room()
	cabins()
	gantry()
	keeper()
	bearing()
	fish_road()
	packet_landing()
	glassworks()
	storm_station()

func bearing():
	flight([v(-149.35,42.903,0),v(-100,22,0),v(-53,14,0),v(0,12,0),
		v(58,12,0),v(121,14,0),v(157,16,15),v(181,15,51),v(180,13,96),
		v(159,11,134),v(119,10,154),v(56,10,158),v(-16,10,158),
		v(-88,13,155),v(-148,19,128),v(-170,24,76)])
	stop_at("Compass",Vector3.ZERO)
	stop_at("Moon pool",v(-64,0,18))
	stop_at("Spare lens",v(-166,0,0))
	stop_at("Lantern",v(-152,42,0))
	stop_at("Petrel breach",v(58,0,0))
	stop_at("Boilers",v(51,0,-36))
	stop_at("Hydrophones",v(73,0,-50))
	stop_at("Galley",v(72,0,24))
	stop_at("Crew berths",v(72,0,38))
	stop_at("Dive shop",v(72,0,52))
	stop_at("Weather deck",v(55,26,9))
	stop_at("Wheelhouse",v(58,26,-47))
	walk_line([Vector3.ZERO,v(-40,0,0),v(-40,0,19),v(-90,0,19),v(-90,0,0),
		v(-146,0,0),v(-146,0,9),v(-166,0,9),v(-166,0,-9),v(-146,0,-9),v(-146,0,0)])
	walk_line([Vector3.ZERO,v(51,0,0),v(51,0,-53),v(74,0,-53),v(74,0,-36),v(51,0,-36)])
	walk_line([v(64,0,0),v(64,0,24),v(72,0,24),v(64,0,24),v(64,0,38),v(72,0,38),
		v(64,0,38),v(64,0,52),v(72,0,52),v(64,0,52),v(64,0,12),v(42,0,12),
		v(42,0,18),v(42,13,55),v(42,13,58),v(54,13,58),v(54,13,55),v(54,26,18),
		v(54,26,10),v(40,26,10),v(40,26,-47),v(58,26,-47),v(76,26,-47)])

func dock():
	cyl(v(0,-3.5,0),34,7,CLOUD,true,Vector3.ZERO,72)
	box(v(28.5,-3.02,0),v(15,5.96,50),IRON)
	# Brass and blue rose cut into the graving dock.
	for radius in [8,21,22,23.5]:
		hoop(v(0,.035,0),radius,.055,BRASS if radius!=22 else INK,FLAT,false,72)
	for j in 64:
		var angle := TAU*j/64
		var out := Vector3.BACK.rotated(Vector3.UP,angle)
		box(out*22.7+v(0,.05,0),v(.24,.04,1.25 if j%4==0 else .65),NAVY,false,v(0,angle,0))
		if j%8: continue
		var tip := out*(20 if j%16==0 else 14)
		var edge := Vector3.RIGHT.rotated(Vector3.UP,angle)*3
		for s: int in [-1,1]:
			var root := out*4+edge*s
			plank(root+v(0,.06,0),tip+v(0,.06,0),.45,.04,BRASS if s==1 else NAVY,false)
			plank(root+v(0,.06,0),v(0,.06,0),.45,.04,NAVY,false)
	for s: int in [-1,1]:
		var pad := v(28,0,s*15)
		channel(pad)
		cyl(pad,5.9,.07,INK,false,Vector3.ZERO,32)
		hoop(pad,5.86,.036,SKY,FLAT)
		for k: int in [-1,1]:
			var leg := pad+v(6*k,0,0)
			cyl(leg+v(0,4,0),.46,8,TEAL,true)
			cyl(leg+v(0,8,0),.48,.6,LEMON)
			for i in 4:
				plank(pad+v(k*3.6,.08,i*2-2),pad+v(0,.08,i*2-3.7),.55,.06,SKY,false)

func slip(s: int):
	box(v(0,5,s*100),v(66,14,32),CLOUD)
	for k: int in [-1,1]:
		var outer := 13.5*k
		var top_end := v(11*k,12,84*s)
		var low_end := v(11*k,0,28*s)
		plank(low_end,top_end,16,1.25,IRON)
		walk_line([v(0,12,96*s),v(outer,12,96*s),v(outer,12,84*s),v(outer,0,28*s),v(outer,0,12*s),Vector3.ZERO])
		# Landings under each side of the ways leave a wet trench at centre.
		for z: int in [40,56,72]:
			var h := 12.*(z-28)/56.-1.
			box(v(k*11,(h-6)*.5,z*s),v(15,h+6,2.5),GUN)
		for x in [3.5,18.5]:
			var delta := v((x-11)*k,.065,0)
			plank(low_end+delta,top_end+delta,.45,.04,BRASS,false)
		for z in range(32,84,4):
			var p := v(k*11,12.*(z-28)/56.,z*s)
			box(p+v(0,.025,0),v(14,.06,.16),NAVY,false,v(-s*atan(12./56.),0,0))
	# The two lips are tied together above the last section of trench.
	plank(v(0,12*44./56,72*s),v(0,12,84*s),6,1.25,IRON)

func hull():
	box(v(58,-3,0),v(44,6,124),GUN)
	# Hatch in the weather deck above the return leg of the cargo incline.
	box(v(58,25.4,-22),v(44,1.2,80),DECK)
	box(v(43,25.4,40),v(14,1.2,44),DECK)
	box(v(69,25.4,40),v(22,1.2,44),DECK)
	box(v(54,25.4,58),v(8,1.2,8),DECK)
	for k: int in [-1,1]:
		var x := 58+k*21.5
		box(v(x,23.5,0),v(1,3,30),GUN)
		for s: int in [-1,1]:
			box(v(x,12.5,38.5*s),v(1,25,47),GUN)
			# Lower ship has a ceiling over the accommodation and engine side.
			box(v(70,5.3,38.5*s),v(18,.6,47),IRON)
	# Plate sections trace a taper from the shoulders to a knife-edge bow.
	for idx in 18:
		var t := (idx+.5)/18.
		var beam_width := 22.*(1.-t*t)
		box(v(58,10,-63-idx*2),v(beam_width*2,32,2),GUN)
	for idx in 6:
		var beam_width := 22.*sqrt(1.-pow((idx+.5)/6.,2.))
		box(v(58,10,63+idx*2),v(beam_width*2,32,2),GUN)
	# Both legs turn onto a common landing. Pilots can still pass below it.
	plank(v(42,0,18),v(42,13,55),8,1,IRON)
	box(v(48,12.5,58.5),v(20,1,7),IRON)
	plank(v(54,13,55),v(54,26,18),8,1,IRON)
	for s: int in [-1,1]:
		box(v(58,11,15*s),v(44,14,1),GUN)
		box(v(58,21.5,15*s),v(44,7,1),TEAL)

func holds():
	# Hydrophone booth behind the compressors. Two independent doors.
	box(v(66,2.5,-46.5),v(.4,5,9),TEAL)
	box(v(66,2.5,-58.5),v(.4,5,7),TEAL)
	box(v(69,2.5,-42),v(6,5,.4),TEAL)
	box(v(77.5,2.5,-42),v(3,5,.4),TEAL)
	for z: int in [17,31,45,61]:
		box(v(73.5,2.5,z),v(11,5,.38),TEAL)
	for z: int in [24,38,52]:
		for s: int in [-1,1]:
			box(v(68,2.5,z+s*4.5),v(.36,5,5),TEAL)
		box(v(68,4,z),v(.36,2,4),TEAL)
	box(v(68,2.5,60),v(.36,5,2),TEAL)
	for s: int in [-1,1]:
		box(v(58,26.65,-47+10*s),v(30,1.3,.4),PEARL)
		box(v(58,31.5,-47+10*s),v(30,1,.4),PEARL)
		for k: int in [-1,1]:
			box(v(58+15*k,26.65,-47+6*s),v(.4,1.3,8),PEARL)
			box(v(58+15*k,31.5,-47+6*s),v(.4,1,8),PEARL)
	box(v(58,32.5,-47),v(35,1,23),IRON)

func west_quay():
	for s: int in [-1,1]:
		box(v(-64,-3,24*s),v(84,6,24),CLOUD)
	box(v(-36,-3,0),v(28,6,24),CLOUD)
	box(v(-91,-3,0),v(30,6,24),CLOUD)
	box(v(-125,-1,0),v(38,2,12),OAK)
	box(v(-163,-3,0),v(38,6,32),CLOUD)
	box(v(-163,6,0),v(28,1,24),CLOUD)
	box(v(-177,3,0),v(.6,6,24),CLOUD)
	box(v(-149,3,0),v(.6,6,14),CLOUD)
	box(v(-160,3,0),v(.6,6,14),GUN)
	for s: int in [-1,1]:
		box(v(-163,3,12*s),v(28,6,.6),CLOUD)
	cyl(v(-163,24,0),10,34.8,CLOUD,true,Vector3.ZERO,32,6)
	cyl(v(-163,41.5,0),10,1,NAVY,true,Vector3.ZERO,32)
	box(v(-153,41.5,0),v(8,1,9),NAVY)

# Hardware shared between the shore crew and the ship.
func bitt(p: Vector3):
	cyl(p+v(0,.13,0),.84,.26,INK)
	cyl(p+v(0,.65,0),.41,1,BRASS,true)
	cyl(p+v(0,1.23,0),.59,.23,SUN)
	for j in 4: hoop(p+v(0,.36+.14*j,0),.46,.068,TAN,FLAT,false,14)

func drum(p: Vector3,r: float):
	cyl(p+v(0,r,0),r*.8,r*1.8,INK,true,FLAT)
	for s: int in [-1,1]:
		cyl(p+v(0,r,s*r*.92),r,r*.12,OAK,false,FLAT)
		for j in 4:
			box(p+v(0,r,s*r),v(.19*r,1.96*r,.08*r),TAN,false,v(0,0,.785*j))
		cyl(p+v(0,r,s*r*1.1),r*.25,r*.32,IRON,false,FLAT)
	for j in 11: cyl(p+v(0,r,(j-5)*r*.15),r*.825,r*.127,NAVY,false,FLAT,24)

func ring_buoy(p: Vector3):
	for j in 16:
		var a := TAU*j/16.
		beam(p+v(cos(a),sin(a),0)*.65,p+v(cos(a+PI/8),sin(a+PI/8),0)*.65,.15,PEARL if j%4==0 else EMBER)
	hoop(p,.86,.028,TAN,Vector3.ZERO,false,20)

func rail(a: Vector3,b: Vector3):
	var count := ceili(a.distance_to(b)/3.2)
	for j in count+1:
		var post := a.lerp(b,j/float(count))
		beam(post,post+v(0,1.3,0),.061,BRASS)
	for h in [.55,1.28]:
		beam(a+v(0,h,0),b+v(0,h,0),.065,BRASS)

func mast(p: Vector3,h: float):
	cyl(p+v(0,h*.5,0),.55,h,PEARL,true,Vector3.ZERO,12,.24)
	for i in 3:
		var pivot := p+v(0,h*(.55+.17*i),0)
		var r := 7-i*2
		beam(pivot-v(r,0,0),pivot+v(r,0,0),.16,NAVY)
		for s: int in [-1,1]:
			beam(pivot+v(r*s,0,0),pivot+v(0,h*.11,0),.04,INK)
			cyl(pivot+v(r*s,.34,0),.18,.7,SKY if i<2 else EMBER)
	beam(p+v(0,h,0),p+v(0,h+4,0),.06,INK)
	cyl(p+v(0,h+4,0),.32,.7,"ff5734!")
	# Several signal pennants along a gently sagging forestay.
	for s: int in [-1,1]:
		var end := p+v(8*s,0,9)
		var cable := p+v(0,h*.93,0)
		for j in 9:
			var t := (j+1)/9.
			var pt := (p+v(0,h*.93,0)).lerp(end,t)-v(0,sin(t*PI)*1.25,0)
			beam(cable,pt,.05,INK)
			if j<7:
				box(pt+v(.9,0,.1),v(1.85,1.04,.09),[SUN,EMBER,PEARL,SKY][j%4],false,v(.2,-.16,.16))
				box(pt+v(1.65,.12,.22),v(.25,1.01,.1),[INK,PEARL,EMBER,TEAL][j%4],false,v(.2,-.16,.16))
			cable = pt

func gull(p: Vector3,worker := false):
	for s: int in [-1,1]:
		beam(p+v(.088*s,.08,0),p+v(.1*s,.38,0),.034,BRASS)
		orb(p+v(.1*s,.055,.04),v(.12,.08,.28),SUN)
	orb(p+v(0,.45,0),v(.41,.42,.92),PEARL)
	orb(p+v(0,.55,-.18),v(.47,.26,.82),IRON)
	orb(p+v(0,.56,-.53),v(.37,.12,.38),INK)
	orb(p+v(0,.73,.32),v(.37,.37,.36),PEARL)
	for s: int in [-1,1]: orb(p+v(.132*s,.76,.424),v(.068,.07,.07),INK)
	beam(p+v(0,.71,.44),p+v(0,.68,.71),.061,BRASS)
	if worker:
		cyl(p+v(0,.875,.37),.26,.04,SUN)
		orb(p+v(0,.9,.32),v(.42,.29,.44),SUN)
		box(p+v(0,1,.32),v(.054,.15,.36),BRASS,false)

func pier_kit(s: int):
	var stripe := "4099d9" if s>0 else EMBER
	var light := SKY if s>0 else "ff6944!"
	stop_at("Cable yard" if s>0 else "Rescue slip",v(-19,12,s*96))
	for k: int in [-1,1]:
		var base := v(21*k,12,89*s)
		box(base+v(0,.045,10*s),v(.38,.08,30),stripe,false)
		for i in 7:
			box(v(17*k,12.04,(87+i*4)*s),v(2.7,.06,.35),PEARL,false,v(0,.46*s*k,0))
		bitt(base)
		bitt(base+v(10*k,0,-3*s))
		rail(v(33*k,12,90*s),v(33*k,12,115*s))
		# The rescue crew have a pair of davits. The riggers have a winding engine.
		var pivot := v(k*27,12,s*92)
		cyl(pivot+v(0,.5,0),1.65,1,INK,true)
		cyl(pivot+v(0,4,0),.7,8,IRON,true)
		for j in 4: cyl(pivot+v(0,4+1.2*j,0),.71,.62,stripe)
		var tip := pivot+v(-k*6,10,-6*s)
		beam(pivot+v(0,7,0),tip,.36,BRASS,true)
		beam(pivot+v(0,5,0),tip,.18,BRASS)
		beam(tip,tip-v(0,4,0),.07,INK)
		cyl(tip-v(0,4,0),.33,.57,light)
		if s<0:
			ring_buoy(pivot+v(0,2,.76))
			crate(pivot+v(-k*3,0,0),2.5,EMBER)
			crate(pivot+v(-k*3,0,3),1.6,NAVY)
		else:
			drum(pivot+v(-k*3,0,-2),1.9)
		for j in 4:
			var foot := v(k*18.95,12*(11+13*j)/56.,s*(39+13*j))
			cyl(foot,.21,2.4,NAVY)
			cyl(foot+v(0,1.3,0),.25,.53,light)
			cyl(foot+v(0,1.62,0),.29,.1,INK)
		# Fender, illuminated tide scale and splash wall below the lip.
		box(v(25*k,4,83.75*s),v(15,16,.5),TEAL)
		for j in 8: box(v(k*22,j*1.75-2,83.4*s),v(1.3 if j%2 else 2,.24,.21),PEARL,false)
		for j in 3: hoop(v(k*29,1+j*4,83.25*s),1.21,.45,INK)
		for j in 3:
			var pt := v(k*18,12,110*s)+v(k*5*j,0,0)
			crate(pt,3.7,[TEAL,COPPER,IRON][j])
			if j!=1: crate(pt+v(0,3.7,0),3.1,BRASS)
		# Small salvage barges stand by the slips at water level.
		var boat := v(k*27,-4.5,54*s)
		lifeboat(boat,2.25,TEAL if s>0 else EMBER)
		beam(boat+v(0,1,9*s),v(30*k,11,84*s),.1,TAN)
	# A low breakwater behind each start.
	for k: int in [-1,1]:
		var gap := 7 if s<0 else 0
		box(v((16.25+gap*.5)*k,13,115.5*s),v(32.5-gap,2,1),TEAL)
		box(v((16.25+gap*.5)*k,14.1,115.5*s),v(32.5-gap,.25,1.1),stripe,false)
	mast(v(-11,12,111*s),15)
	if s<0: gull(v(-21,13.35,-89),true)
	else:
		var bed := v(24,12,100)
		for k: int in [-1,1]:
			box(bed+v(k*.7,.52,0),v(.21,1.37,3),BRASS,true,v(0,0,-k*.52))
			box(bed+v(0,.18,k),v(2,.36,.3),NAVY)
		lifeboat(bed+v(0,.78,0),.44,RED)
		beam(bed+v(0,1,0),bed+v(0,2.4,0),.04,OAK)
		for j in 9:
			box(bed+v(0,1.41+.1*j,-.4+.045*j),v(.038,.105,.8-.09*j),SUN if j%3==0 else PEARL,false)

func lifeboat(p: Vector3,f: float,colour: String):
	orb(p,v(3,1.55,7.8)*f,colour,true)
	orb(p+v(0,.25,0)*f,v(3.15,1.2,7.9)*f,INK)
	orb(p+v(0,.46,0)*f,v(2.62,1,7.14)*f,OAK)
	for k: int in [-1,1]:
		for j in 9:
			var a := PI*(j+.5)/9.
			var lip := p+v(sin(a)*1.39*k,.67,cos(a)*3.54)*f
			box(lip,v(.32,.37,1.22*sin(a)+.42)*f,PEARL if j==2 or j==6 else colour,false,v(0,-k*atan2(.48*cos(a),sin(a)),0))
		beam(p+v(1.14*k,.95,-2.45)*f,p+v(1.14*k,1,2.45)*f,.055*f,TAN)
	for z: float in [-1.5,0.,1.5]:
		box(p+v(0,.98,z)*f,v(2.34,.11,.39)*f,TAN,false)

func basin():
	for s: int in [-1,1]:
		for k: int in [-1,1]:
			bitt(v(17*k,0,19*s))
			drum(v(20*k,0,8*s),1.6)
			crate(v(19*k,0,12*s),1.25,BRASS)
			# Short shields made of steel fender blocks.
			box(v(8*k,1.25,23*s),v(6,2.5,1.5),GUN,true,v(0,.25*s*k,0))
			box(v(8*k,2.55,23*s),v(6,.11,1.46),BRASS,false,v(0,.25*s*k,0))
			ring_buoy(v(8*k,1.2,21.99*s))
		for z in range(32,74,6):
			box(v(0,12.*(z-28)/56.-1.85,z*s),v(12,1.3,.82),COPPER)
		pier_kit(s)

func platework():
	# Flared rubbing strakes and double rows of scuttles follow the shell.
	for k: int in [-1,1]:
		var x := 58.+22*k
		var yaw := k*PI/2
		for i in 18:
			var edge := 58.+k*22*(1.-pow((i+.5)/18.,2))
			var z := -63.-i*2
			for band in [[0,10,RED],[6,2,INK],[20,1,PEARL],[25,2,PEARL]]:
				box(v(edge,band[0],z),v(.36+i*.14,band[1],2.04),band[2],false,v(0,k*atan(.07*i),0))
			if i%3==1:
				beam(v(edge,26,z),v(edge,27.4,z),.1,BRASS)
		for i in 6:
			var edge := 58.+k*22*sqrt(1.-pow((i+.5)/6.,2.))
			for band in [[0,10,RED],[6,2,INK],[20,1,PEARL],[25,2,PEARL]]:
				box(v(edge,band[0],63+i*2),v(.4+i*.53,band[1],2.15),band[2],false)
		for s: int in [-1,1]:
			var z := 38.5*s
			for band in [[0,10,RED],[6,2,INK],[20,.8,PEARL],[25,2,PEARL]]:
				box(v(x,band[0],z),v(.58,band[1],47),band[2],false)
			sign_text(v(x+k*.46,10,z),"P E T R E L    /    07",2.42,PEARL,yaw)
			rail(v(x,26,15*s),v(x,26,62*s))
			for j in 12:
				var port := v(x,16,s*(17+j*3.87))
				cyl(port+v(k*.12,0,0),1.05,.33,INK,false,ACROSS)
				cyl(port+v(k*.31,0,0),.78,.085,LEMON if j%3 else NAVY,false,ACROSS)
				beam(port+v(k*.37,-.81,0),port+v(k*.37,.81,0),.075,IRON)
				# Oxide tears below a drain or hatch.
				var streak := .6+sin(j*1.54)*.36
				for n in 3:
					box(port+v(k*.04,3.6-streak*(1+n)*.41,.26*(n-1)),v(.16,streak*(1+n)*.82,.2),COPPER,false)
				box(port+v(0,-1,1.8),v(.25,15,.16),NAVY,false)
				for h in [7.5,13,18,22]:
					cyl(port+v(.18*k,h-16,1.8),.094,.16,IRON,false,ACROSS,8)
			# Section number and curved top corners of the open ribs.
			box(v(x,12,15.5*s),v(2.12,24,1.8),COPPER)
			beam(v(x,16,15*s),v(x,22,9*s),.71,IRON,true)
			for j in 4:
				cyl(v(x+.97*k,5+j*3,15.5*s),.33,.33,SKY,false,ACROSS)
			box(v(x+.3*k,23.8,0),v(.21,2.2,30),TEAL,false)
		rail(v(x,26,-15),v(x,26,15))
	for x in range(38,80,6):
		box(v(x,23.6,0),v(1,2.3,30),IRON)
		for s: int in [-1,1]:
			beam(v(x,17,s*14.5),v(x,22.5,s*9),.46,COPPER,true)
			box(v(x,13,s*14.25),v(.78,18,.72),NAVY)
			box(v(x,11,s*13.83),v(.34,12,.19),SKY,false)
			# Lit hutches open in both directions from the transverse tunnel.
			box(v(x,4.15,14*s),v(4,.27,.8),BRASS,false)
			lamp(v(x,3.91,14*s),SKY)
		box(v(x,22.4,0),v(.45,.2,11),LEMON,false)
	for s: int in [-1,1]:
		for x in [37.5,47,58.9,67.7,78]:
			box(v(x,2,s*14.9),v(1.3,4,1.6),COPPER)
		sign_text(v(53,6,13.5*s),"ENGINE   /   01" if s<0 else "CREW   /   02",1.15,LEMON,0 if s<0 else PI)
		for z in [-6,6]:
			box(v(57,.02,z+s*.21),v(43,.04,.2),PEARL,false)
	# Paint continuous anti-slip lines up the gangway.
	for x: int in [42,54]:
		for s: int in [-1,1]:
			var a := v(x+3.75*s,.076 if x==42 else 26.076,18)
			var b := v(x+3.75*s,13.076,55)
			plank(a,b,.28,.045,SUN,false)
			rail(a,b)
			for j in 12:
				box(a.lerp(b,(j+.5)/12)+v(s*.14,.64,0),v(.15,.32,.48),LEMON,false)
	rail(v(50,26,18),v(50,26,54))
	rail(v(58,26,18),v(58,26,54))
	rail(v(50,26,54),v(58,26,54))

func weather_deck():
	# A pair of vermilion funnels in ivory collars, linked by copper ventilation runs.
	for z: int in [-19,1]:
		var p := v(60,26,z)
		cyl(p+v(0,1.5,0),8,3,PEARL,true,Vector3.ZERO,24,7)
		cyl(p+v(0,10,0),5.6,17,RED,true,Vector3.ZERO,24)
		cyl(p+v(0,14,0),5.65,3,PEARL,false,Vector3.ZERO,24)
		cyl(p+v(0,19,0),5.68,3,INK,true,Vector3.ZERO,24)
		cyl(p+v(0,20.6,0),5.77,.45,IRON,false,Vector3.ZERO,24)
		cyl(p+v(0,20.84,0),5.21,.14,INK,false,Vector3.ZERO,24)
		for j in 8:
			var d := Vector3.BACK.rotated(Vector3.UP,PI*j*.25)
			beam(p+d*5.7+v(0,2,0),p+d*5.7+v(0,13,0),.23,COPPER)
			beam(p+d*5.7+v(0,13,0),p+d*5.2+v(0,14,0),.23,COPPER)
			beam(p+d*5.7+v(0,5,0),p+d*10,.085,INK)
		for j in 9: box(p+v(-5.76,5+j*.88,0),v(.12,.1,1.4),BRASS,false)
		for k: int in [-1,1]:
			beam(p+v(k*8,0,0),p+v(k*8,6.5,0),.68,IRON,true)
			beam(p+v(k*8,6.5,0),p+v(k*5,6.5,0),.68,IRON)
	# Split stern, davits and boats in chocks.
	for x: int in [41,74]:
		for z: int in [38,55]:
			var p := v(x,26,z)
			for k: int in [-1,1]:
				box(p+v(0,.38,4*k),v(5,.76,.52),OAK)
				var foot := p+v(4,.12,k*4)
				beam(foot,foot+v(0,6,0),.28,PEARL,true)
				beam(foot+v(0,6,0),foot+v(-4,7,0),.25,PEARL,true)
				beam(foot+v(-4,7,0),foot+v(-4,1.9,0),.055,INK)
			lifeboat(p+v(0,2,0),1.7,EMBER)
		bitt(v(x,26,23))
	var basket := v(41,29.88,38)
	cyl(basket+v(0,.18,0),.48,.36,OAK)
	hoop(basket+v(0,.39,0),.46,.05,TAN,FLAT)
	for i in 7:
		orb(basket+v(sin(i*1.7)*.29,.41+i*.025,cos(i*1.7)*.29),v(.28,.28,.28),"ff8519")
	mast(v(58,26,-74),22)
	mast(v(60,26,65),32)
	for s: int in [-1,1]:
		drum(v(58+s*7,26,-67),2)
		drum(v(58+s*6,26,-83),1.4)
		beam(v(58+s*7,26.5,-66),v(58+s*7,26.5,-84),.15,INK)
		# Oversize stockless anchors on the flared bow.
		var p := v(58+19*s,15,-77)
		hoop(p,1,.35,INK,SIDE)
		beam(p,p+v(s,-8,0),.5,INK)
		for k: int in [-1,1]:
			beam(p+v(s,-8,0),p+v(s,-6,3.6*k),.48,INK)
			beam(p+v(s,-6,3.6*k),p+v(s,-4.3,3.9*k),.62,INK)
	bridge()

func wheel(p: Vector3,r: float,tint: String):
	hoop(p,r,.065*r,tint)
	cyl(p,.22*r,.24*r,BRASS,false,FLAT)
	for i in 8:
		var d := v(cos(i*PI/4),sin(i*PI/4),0)
		beam(p,p+d*r*1.19,.045*r,tint)
		orb(p+d*r*1.2,Vector3.ONE*.15*r,BRASS)

func bridge():
	for k: int in [-1,1]:
		for j in 11:
			box(v(43+j*3,29,-47+k*10),v(.29,4,.38),NAVY)
		for s: int in [-1,1]:
			for j in 4:
				box(v(58+15*k,29,-47+s*(2+j*2.62)),v(.4,4,.2),NAVY)
		box(v(58,32.26,-47+k*11.5),v(35,.23,.14),LEMON,false)
		var q := v(58+k*12,26,-53)
		console_panel(q)
		chair(q+v(0,0,.98))
		console_panel(q+v(-k*2,0,0))
		ring_buoy(v(58+k*11,27,-36.68))
		for j in 3: lamp(v(58+k*(3+5*j),31.94,-47))
	# Projecting wings, wing telegraphs and the bridge crown.
	for s: int in [-1,1]:
		box(v(58+18*s,25.75,-47),v(9,.54,12),PEARL)
		rail(v(58+22*s,26,-53),v(58+22*s,26,-41))
		cyl(v(58+19*s,27,-51),.36,2,BRASS,true)
		cyl(v(58+19*s,28,-51),.56,.52,INK,false,FLAT)
		cyl(v(58+19*s,28,-50.73),.45,.03,PEARL,false,FLAT)
		beam(v(58+19*s,28,-50.68),v(58+19*s+.3,28.2,-50.68),.05,RED)
		orb(v(58+s*11,34,-47),v(6,6,6),PEARL,true)
		cyl(v(58+s*11,33.65,-47),3.1,1.3,NAVY)
	mast(v(58,33,-47),25)
	box(v(58,42,-47),v(17,2,1.5),TEAL,true,v(0,.43,0))
	box(v(58,43,-47),v(17,.21,1.7),SKY,false,v(0,.43,0))
	# Conning station and radar sweep.
	var helm := v(58,26,-52)
	cyl(helm+v(0,.72,0),.37,1.44,BRASS,true)
	wheel(helm+v(0,1.41,.46),.89,OAK)
	for k: int in [-1,1]:
		console_panel(helm+v(3*k,0,-2))
		chair(helm+v(3*k,0,-1))
	var radar := v(66,27.6,-55)
	box(radar-v(0,.5,0),v(2.75,2.2,.66),INK)
	cyl(radar,.94,.74,NAVY,false,FLAT)
	for i in 4: hoop(radar+v(0,0,.39),.22*(i+1),.011,LIME)
	beam(radar+v(0,0,.41),radar+v(.65,.59,.41),.035,SKY)
	for i in 5: orb(radar+v(.52*cos(i*14),.6*sin(i*7),.41),v(.09,.09,.06),LEMON)
	# Chart fixes on the aft table.
	var chart := v(54,26.82,-40)
	for k: int in [-1,1]: desk(chart+v(.9*k,-.82,0))
	box(chart,v(2,.03,.8),PEARL,false)
	for i in 6:
		rock(chart+v(-.85+i*.28,.014,sin(i*2)*.23),v(.36,.02,.2),TEAL,false)
		beam(chart+v(-.79+i*.22,.04,.09*cos(i)),chart+v(-.63+i*.22,.04,.09*cos(i+1)),.012,INK)
	cyl(chart+v(.65,.04,.12),.11,.05,SUN)
	for k: int in [-1,1]:
		box(chart+v(.65,.08,.12),v(.05,.02,.38),RED,false,v(0,k*.74,0))
	for i in 4: locker(v(63+i,26,-37.66),PI,TEAL)

func engine_room():
	# Boilers occupy the tall side of the hold. The sight glass and service
	# controls sit at eye level, with a human-width route round each drum.
	for z: int in [-25,-44]:
		var boiler := v(44,0,z)
		cyl(boiler+v(0,7,0),5,14,TEAL,true,Vector3.ZERO,24)
		orb(boiler+v(0,14,0),v(10,6,10),COPPER,true)
		beam(boiler+v(0,16,0),boiler+v(0,25,0),1.8,IRON,true)
		for j in 6: cyl(boiler+v(0,1+j*2.5,0),5.12,.35,INK)
		for j in 12:
			var axis := Vector3.BACK.rotated(Vector3.UP,j*PI/6)
			for h in [1,6,11]: orb(boiler+axis*5.1+Vector3.UP*h,Vector3.ONE*.24,IRON)
		var vent := boiler+v(0,2,5)
		cyl(vent,1.35,.6,INK,false,FLAT)
		cyl(vent+v(0,0,.31),1.06,.05,LEMON,false,FLAT)
		for j in range(-3,4): box(vent+v(j*.29,0,.4),v(.13,1.95,.18),INK,false)
		for k: int in [-1,1]:
			var valve := vent+v(k*2.65,-.22,-.47)
			beam(valve-v(0,1.72,0),valve+v(0,7,0),.22,BRASS)
			beam(valve+v(0,7,0),valve+v(0,7,-1.5),.22,BRASS)
			wheel(valve+v(0,0,.42),.53,EMBER)
			cyl(valve+v(0,1,.31),.37,.28,INK,false,FLAT)
			cyl(valve+v(0,1,.47),.29,.07,PEARL,false,FLAT)
			beam(valve+v(0,1,.53),valve+v(.18*k,1.2,.53),.028,RED)
		var plant := v(59,0,z-1)
		box(plant+v(0,.55,0),v(5,1.1,8),NAVY)
		cyl(plant+v(0,2.6,0),2.1,7,IRON,true,FLAT)
		for j in range(-3,4):
			cyl(plant+v(0,2.6,j),2.2,.19,COPPER,false,FLAT)
		for k: int in [-1,1]:
			cyl(plant+v(0,2.6,3.65*k),1.8,.29,INK,false,FLAT)
			cyl(plant+v(0,2.6,3.9*k),.76,.64,BRASS,false,FLAT)
		beam(plant+v(0,3,0),plant+v(0,14,0),.7,IRON)
		beam(plant+v(0,14,0),boiler+v(0,14,0),.7,IRON)
		console_panel(plant+v(0,0,5))
		chair(plant+v(1,0,6.4),-.44)
	for j in 4:
		beam(v(38,7+j,-62),v(38,7+j,-15),.34,COPPER if j%2 else BRASS)
		box(v(51,23,-21-12*j),v(28,3,1),IRON)
		beam(v(51,21,-21-12*j),v(51,6,-21-12*j),.05,INK)
		lamp(v(51,6,-21-12*j))
	for j in 7:
		crate(v(39+3*j,0,-60),2.7,COPPER if j%2 else TEAL)
		if j%2: crate(v(39+3*j,2.7,-60),2.6,IRON)
	# Service appliances mask the listening booth when seen from the breach.
	for x in [68,71,74,77]:
		cyl(v(x,2,-23),1.4,4,TEAL,true)
		for h in [.3,3.4]: cyl(v(x,h,-23),1.44,.17,BRASS)
		beam(v(x,4,-23),v(x,4,-18),.24,COPPER)
		crate(v(x,0,-29),2,IRON)
	for j in 9:
		box(v(65.75,2,-49+j*.68),v(.16,1.2+.8*sin(j*2),.2),SKY,false)
		box(v(74,3,-41.7+j*.66),v(.2,.22,.24),SKY,false)
	console_panel(v(70,0,-60))
	chair(v(70,0,-59))
	desk(v(73,0,-60))
	chair(v(73,0,-58.9))
	for j in 5: locker(v(78.5,0,-55-j),-PI/2,IRON)
	lamp(v(74,4.91,-54),SKY)
	# Echogram and a brass-edged projection plate.
	var base := v(73,1,-57.8)
	cyl(base-v(0,.5,0),1,1,NAVY,true)
	cyl(base,1.04,.15,BRASS)
	cyl(base+v(0,.1,0),.86,.1,SKY)
	var whale := base+v(0,.83,0)
	orb(whale,v(1.78,.76,.68),SKY)
	orb(whale-v(0,.16,0),v(1.68,.5,.66),PEARL)
	orb(whale+v(.75,.13,0),v(1,.31,.29),SKY,false,v(0,0,.34))
	for k: int in [-1,1]:
		orb(whale+v(1.13,.26,k*.25),v(.32,.1,.59),SKY,false,v(0,-.49*k,0))
		orb(whale+v(-.44,.04,.28*k),Vector3.ONE*.1,INK)
		orb(whale+v(.03,-.17,.41*k),v(.64,.12,.27),SKY,false,v(0,-.55*k,-.4))
		for j in 5: orb(whale+v(-.4+k*.028*j,.51+j*.11,0),Vector3.ONE*.06,SKY)
	for j in 41:
		box(v(72+j*.115,1.7,-61.89),v(.08,.2+absf(sin(j*.24)*sin(j*3.7)),.1),SKY,false)

func cabins():
	bulkheads()
	for z: int in [24,38,52]:
		var title := "MESS" if z==24 else ("BERTHS" if z==38 else "DIVE SHOP")
		sign_text(v(67.76,3.79,z),title,.48,PEARL,-PI/2)
		lamp(v(64,4.91,z))
		for k: int in [-1,1]:
			lamp(v(74+k*2,4.91,z))
			box(v(67.7,1.54,z+k*2.12),v(.31,3.1,.21),BRASS,false)
			box(v(73.68,.35,z+k*6.69),v(11,.7,.09),COPPER,false)
			cyl(v(79.49,2.6,z+3*k),1,.2,BRASS,false,ACROSS)
			cyl(v(79.36,2.6,z+3*k),.83,.08,SKY,false,ACROSS)
			box(v(74,.024,z+3*k),v(5,.048,2),TEAL,false)
			for i in range(-3,4): box(v(74+i*.62,.055,z+3*k),v(.18,.02,1.93),NAVY,false)
	# Galley stove and sink under the pans.
	box(v(73, .52,18),v(8,1.04,1.26),IRON)
	for j in 7:
		box(v(70+j,.53,18.65),v(.9,.8,.046),TEAL,false)
		box(v(70+j,.76,18.69),v(.38,.07,.061),PEARL,false)
		beam(v(70+j,2.3,17.6),v(70+j,2.94,17.6),.052,OAK)
		cyl(v(70+j,2.25,17.6),.32,.16,COPPER,false,FLAT)
		box(v(70+j,3.69,17.81),v(.96,1,.92),PEARL,false)
		box(v(70+j,3.48,18.31),v(.35,.07,.08),INK,false)
	for dx in [71,72,73,74]:
		cyl(v(dx,1.06,18),.42,.08,INK)
		cyl(v(dx,1.115,18),.3,.05,EMBER)
	var pot := v(73,1.37,18)
	cyl(pot,.38,.47,IRON)
	cyl(pot+v(0,.24,0),.39,.05,BRASS)
	var rose := "fb8290"
	orb(pot+v(0,.4,0),v(.56,.65,.56),rose)
	for k: int in [-1,1]:
		orb(pot+v(.1*k,.43,.27),Vector3.ONE*.109,INK)
	for j in 8:
		var d := Vector3.BACK.rotated(Vector3.UP,TAU*j/8.)
		beam(pot+v(0,.3,0),pot+d*.42+v(0,.34,0),.051,rose)
		beam(pot+d*.42+v(0,.34,0),pot+d*.46+v(0,.08,0),.051,rose)
		orb(pot+d*.46+v(0,.08,0),Vector3.ONE*.135,rose)
	box(v(75.8,1.06,18),v(1.19,.03,.94),NAVY,false)
	beam(v(75.8,1,17.5),v(75.8,1.61,17.5),.06,PEARL)
	beam(v(75.8,1.61,17.5),v(75.8,1.61,18),.06,PEARL)
	for x: int in [73,75]:
		desk(v(x,0,26))
		for k: int in [-1,1]:
			chair(v(x,0,26+k),PI if k<0 else 0,EMBER)
			cyl(v(x,.85,26+k*.24),.2,.042,PEARL)
			cyl(v(x+.4,.92,26+k*.24),.105,.21,TEAL)
			orb(v(x,.91,26+k*.24),v(.29,.12,.18),TAN)
	for j in 3: locker(v(78.56,0,19+j),-PI/2,PEARL)
	# Three pairs of bunks and boot lockers. A stuffed bear has the top bunk.
	for x: int in [71,74,77]:
		for y: float in [.56,2.04]:
			box(v(x,y,32.6),v(1.64,.25,2.64),OAK)
			box(v(x,y+.2,32.6),v(1.56,.2,2.55),PEARL,false)
			box(v(x,y+.34,33.03),v(1.56,.21,1.71),TEAL,false)
			orb(v(x,y+.4,31.73),v(1.12,.29,.64),PEARL)
			for k: int in [-1,1]:
				box(v(x+k*.81,y+.14,33.85),v(.085,1.64,.085),BRASS,false)
		for j in 6: box(v(x+.61,.3+j*.38,34),v(.39,.07,.08),BRASS,false)
		for k: int in [-1,1]: locker(v(x+.48*k,0,44.3),PI,TEAL)
		sign_text(v(x,1.5,43.86),"B "+str(x-70),.19,PEARL,PI)
	desk(v(78.2,0,38),-PI/2)
	chair(v(77.2,0,38),-PI/2)
	var teddy := v(74,2.73,32.12)
	orb(teddy,v(.38,.46,.41),TAN)
	orb(teddy+v(0,.32,0),Vector3.ONE*.5,OAK)
	orb(teddy+v(0,.26,.21),v(.28,.2,.14),TAN)
	orb(teddy+v(0,.3,.29),Vector3.ONE*.072,INK)
	for k: int in [-1,1]:
		orb(teddy+v(k*.2,.5,0),Vector3.ONE*.18,TAN)
		orb(teddy+v(k*.1,.36,.227),Vector3.ONE*.053,INK)
		orb(teddy+v(k*.21,0,.12),Vector3.ONE*.22,OAK)
		orb(teddy+v(k*.14,-.18,.19),Vector3.ONE*.19,TAN)
	# Dive repair. Twin oxygen cylinders, wetsuit hooks and a brass helmet.
	for j in 6:
		var tank := v(70+j,0,59.8)
		cyl(tank+v(0,.93,0),.38,1.86,BRASS,true)
		orb(tank+v(0,1.85,0),v(.76,.44,.76),BRASS)
		for h in [.4,1.49]: cyl(tank+v(0,h,0),.4,.17,INK)
		cyl(tank+v(0,2.11,0),.096,.3,IRON)
		hoop(tank+v(0,2.26,0),.19,.04,EMBER,FLAT,false,12)
	for x in [71,73,75]: desk(v(x,0,46))
	for j in 4: hoop(v(75+.9*j,1.69,45.34),.42,.042,EMBER if j%2 else SUN)
	var helmet := v(73,1.45,46)
	cyl(helmet-v(0,.43,0),.55,.39,COPPER)
	orb(helmet,Vector3.ONE*1.16,BRASS)
	cyl(helmet+v(0,0,.46),.41,.14,OAK,false,FLAT)
	cyl(helmet+v(0,0,.55),.34,.06,NAVY,false,FLAT)
	orb(helmet+v(0,.04,.6),v(.41,.23,.07),EMBER)
	for x in [-.08,.06]: orb(helmet+v(x,.04,.62),v(.044,.206,.06),PEARL)
	for k: int in [-1,1]: orb(helmet+v(-.21,.041+k*.062,.6),v(.115,.15,.04),SUN)
	orb(helmet+v(.135,.075,.64),Vector3.ONE*.046,INK)
	for j in 4: locker(v(78.3,0,48+j),-PI/2,EMBER)
	crate(v(77,0,57),1.8,OAK)
	crate(v(77,1.8,57),1.25,IRON)

func gantry():
	# A straddle crane carries the trolley above a completely open central bay.
	for s: int in [-1,1]:
		var z := s*23
		box(v(-63,1,z),v(46,2,4),INK)
		for k: int in [-1,1]:
			var foot := v(-63+18*k,0,z)
			var top := v(-63+6*k,39,z)
			for i in 4:
				cyl(foot+v((i-1.5)*2,1,s*2),.97,.6,IRON,false,FLAT)
				cyl(foot+v((i-1.5)*2,1,s*2.4),.39,.26,BRASS,false,FLAT)
			beam(foot,top,1.62,BRASS,true,8)
			beam(foot+v(k*2,0,0),top+v(k*2,0,0),.5,RED)
			for j in 9:
				var pad := foot.lerp(top,(j+.25)/9.)
				box(pad,v(4.9,.95,3.9),NAVY,false,v(0,0,.29*k))
				box(pad-v(0,0,2.03*s),v(.39,1.02,.26),LEMON,false)
			beam(foot+v(-k*4,3,0),v(-63-k*5,33,z),.53,COPPER,true)
			# A ladder and resting landings visible from the quay.
			var p := foot+v(0,0,s*2.2)
			var q := top+v(0,0,s*2.2)
			for j in 43: box(p.lerp(q,j/43.),v(1.45,.09,.16),IRON,false,v(0,0,.3*k))
			for n: int in [-1,1]: beam(p+v(n*.69,0,0),q+v(n*.69,0,0),.07,NAVY)
			box(v(-63+6*k,40,0),v(2.1,4.1,68),BRASS)
			box(v(-63+6*k,42.4,0),v(2.35,.68,68),GUN)
			for n in range(-33,34,6):
				beam(v(-63+7.1*k,38,n),v(-63+7.1*k,42,n+3),.17,OAK)
				beam(v(-63+7.1*k,42,n+3),v(-63+7.1*k,38,n+6),.17,OAK)
		box(v(-63,38,z),v(17,3,4),BRASS)
		rail(v(-70,43,33*s),v(-70,43,-33*s))
		# Capped rollers plus the blue tide lights from the concept.
		for j in range(6):
			var p := v(-49-j*5.4,0,12*s)
			cyl(p,.62,11,TEAL,true)
			cyl(p+v(0,5.5,0),.69,1.28,SKY)
			cyl(p+v(0,6.26,0),.78,.3,IRON)
			for y in [0,1,2,3]: cyl(p+v(0,y,0),.71,.25,COPPER)
		for j in 14: box(v(-50-j*2,.034,13.5*s),v(.84,.06,2),BRASS,false,v(0,.55,0))
		for j in 3:
			drum(v(-100,0,s*(21+j*5)),2)
			crate(v(-28,0,s*(22+j*4)),3,TEAL if j%2 else BRASS)
		if s<0:
			rail(v(-103,0,-35),v(-96,0,-35))
			rail(v(-84,0,-35),v(-25,0,-35))
		else: rail(v(-103,0,35),v(-25,0,35))
	# Diver No. 4 is lifted just off the water, to one side of the race line.
	var bell := v(-63,1,-9)
	box(bell+v(0,43,0),v(16,3,9),COPPER)
	for k: int in [-1,1]:
		cyl(bell+v(4*k,45,0),2,3,INK,false,FLAT)
		for n: int in [-1,1]: beam(bell+v(4*k,45,1.42*n),bell+v(k,9,n*.32),.087,INK)
		cyl(bell+v(3.48*k,2,0),1,.39,BRASS,false,ACROSS)
		cyl(bell+v(3.69*k,2,0),.8,.14,SKY,false,ACROSS)
	orb(bell+v(0,4.55,0),Vector3.ONE*7,COPPER,true)
	cyl(bell+v(0,2,0),3.5,5,COPPER,true)
	for y in [0,4,5]: cyl(bell+v(0,y,0),3.62,.23,BRASS)
	cyl(bell+v(0,1.9,3.48),1.23,.4,BRASS,false,FLAT)
	cyl(bell+v(0,1.9,3.71),.98,.1,SKY,false,FLAT)
	hoop(bell+v(0,8.53,0),1.2,.27,INK)
	for j in 10:
		var a := j*PI*.2
		orb(bell+v(cos(a)*1.1,1.9+sin(a)*1.1,3.72),Vector3.ONE*.17,INK)
	# Coiled slack on the service line from the trolley.
	var last := bell+v(2,42,0)
	for j in 35:
		var next := bell+v(2+sin(j*.66),41-j,cos(j*.66))
		beam(last,next,.13,TEAL)
		last = next
	# Stolen lunch.
	var crab := v(-70,.89,15.1)
	crate(crab-v(0,.89,0),.89,TAN)
	orb(crab+v(0,.17,0),v(.56,.28,.37),EMBER)
	for k: int in [-1,1]:
		orb(crab+v(.13*k,.34,.1),Vector3.ONE*.1,INK)
		for j in 3:
			beam(crab+v(.15*k,.2,0),crab+v(.43*k,0,j*.17-.2),.035,RED)
		beam(crab+v(.15*k,.2,0),crab+v(.34*k,.34,.18),.047,EMBER)
		orb(crab+v(.34*k,.34,.23),v(.18,.15,.23),EMBER)
	for j in 4: box(crab+v(0,.38+.043*j,.3),v(.38,.04,.26),[TAN,LIME,RED,TAN][j],false)

func keeper():
	# The timber walk runs out through a kelp garden at the base of the lens.
	for j in 41: box(v(-106.5-j,.035,0),v(.94,.07,12),TAN if j%3 else OAK,false)
	for s: int in [-1,1]:
		rail(v(-106,0,s*5.91),v(-144,0,s*5.91))
		for j in range(106,144,6):
			cyl(v(-j,-2,s*5.8),.47,7,OAK,true)
			cyl(v(-j,1.51,s*5.8),.46,.55,SKY)
		for x in range(-174,-151,5):
			lamp(v(x,5.4,s*9),SKY)
		for j in range(-7,8,2):
			box(v(-149,2.8,j),v(1,5.6,.21),COPPER,false)
		ring_buoy(v(-161,2.8,s*12.4))
	# Second partition conceals the lens bench from the two sea doors.
	for x in [-175,-171,-167,-163]:
		crate(v(x,0,11),1.7,OAK)
		crate(v(x,0,-11),1.5,NAVY)
	for j in range(4):
		locker(v(-159.3,0,-5+j),PI/2,TEAL)
		drum(v(-151.6,0,4-j*3),1)
		desk(v(-175,0,-4+2*j),PI/2,OAK)
		chair(v(-174,0,-4+2*j),PI/2)
		cyl(v(-175,.98,-4+2*j),.28,.32,BRASS)
		orb(v(-175,1.36,-4+2*j),v(.49,.53,.49),LEMON)
	lamp(v(-168,5.4,0))
	lamp(v(-155,5.4,0))
	desk(v(-170,0,5),PI,OAK)
	chair(v(-170,0,4),PI)
	# A familiar ladle shape in an unfamiliar sky.
	var lens := v(-170,2,5)
	cyl(lens,1.22,.38,BRASS,false,FLAT)
	cyl(lens-v(0,0,.23),1.08,.09,NAVY,false,FLAT)
	var point := lens+v(-.83,.49,-.31)
	for d: Vector2 in [Vector2(-.83,.49),Vector2(-.55,.39),Vector2(-.31,.11),Vector2(.07,0),Vector2(.28,-.45),Vector2(.73,-.44),Vector2(.76,.08),Vector2(.07,0)]:
		var next := lens+v(d.x,d.y,-.31)
		beam(point,next,.014,FOAM)
		orb(next,Vector3.ONE*.095,LEMON)
		point = next
	# Small lathe facing the partition.
	desk(v(-161,0,2),-PI/2)
	for s: int in [-1,1]:
		box(v(-161,1.07,2+.73*s),v(.78,.53,.3),TEAL,false)
	beam(v(-161,1.13,1.3),v(-161,1.13,2.7),.15,BRASS)
	wheel(v(-161,1.14,2.91),.26,EMBER)
	for j in range(4):
		var h := 6.5+j*8.75
		cyl(v(-163,h+4.375,0),10.08-j,8.75,RED if j%2 else PEARL,false,Vector3.ZERO,32,9.08-j)
		cyl(v(-163,h,0),10.2-j,.24,NAVY,false,Vector3.ZERO,32)
		for k: int in [-1,1]:
			box(v(-163,h+4,k*(9.55-j)),v(1.47,2.4,.58),INK,false)
			box(v(-163,h+4,k*(9.9-j)),v(.91,1.94,.14),LEMON,false)
	cyl(v(-163,43,0),5,2,RED,true,Vector3.ZERO,24)
	cyl(v(-163,52,0),6,1,INK,true,Vector3.ZERO,24)
	cyl(v(-163,55,0),6,5,RED,true,Vector3.ZERO,24,.29)
	cyl(v(-163,59,0),.15,5,INK)
	cyl(v(-163,61,0),.31,1,"ff6142!")
	orb(v(-163,47.8,0),v(6,7,6),LEMON,true)
	for j in 12:
		var d := Vector3.BACK.rotated(Vector3.UP,TAU*j/12.)
		beam(v(-163,44,0)+d*4.91,v(-163,52,0)+d*4.91,.15,NAVY)
		cyl(v(-163,44.6+j*.55,0),3.58,.14,BRASS)
		if j in [2,3,4]: continue
		rail(v(-163,42,0)+d*9.91,v(-163,42,0)+d.rotated(Vector3.UP,PI/6)*9.91)
	for s: int in [-1,1]:
		box(v(-152,42.04,s*3.6),v(6,.08,.25),SUN,false)
		beam(v(-157,35,s*3.6),v(-149.3,41.18,s*3.6),.34,RED)

# The offshore swell uses moving normals. Keep the silhouette and collision
# at the same height on all graphics settings.
var tide: MeshInstance3D
var water_paint: ShaderMaterial
var ocean_lod := -1

func quality(district, options: Dictionary):
	super.quality(district,options)
	if not tide: return
	var density := 242 if options.background else (156 if options.detail else 82)
	if density != ocean_lod: make_surface(density)
	water_paint.set_shader_parameter("rocking",options.motion)
	water_paint.set_shader_parameter("chop",district.scan("rock_face_03") if options.surfaces else null)
	water_paint.set_shader_parameter("etched",options.surfaces)

func make_surface(density: int):
	ocean_lod = density
	var water := PlaneMesh.new()
	water.size = Vector2(720,720)
	water.subdivide_width = density
	water.subdivide_depth = density
	tide.mesh = water
	tide.custom_aabb = AABB(v(-2700,-3,-2700),v(5400,6,5400))

func soundings():
	# Fix the contact plane at the waterline for every graphics preset.
	# Moving normals and whitecaps give the sea motion without moving the floor.
	var water_body := StaticBody3D.new()
	var surface := CollisionShape3D.new()
	var plane := BoxShape3D.new()
	plane.size = v(5100,1.,5100)
	surface.shape = plane
	water_body.position.y = -5.5
	water_body.add_child(surface)
	add_child(water_body)
	solids += 1
	if _render:
		tide = MeshInstance3D.new()
		tide.name = "Standing waves"
		tide.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		tide.position.y = -5.
		water_paint = ShaderMaterial.new()
		water_paint.shader = Shader.new()
		water_paint.shader.code = SWELL
		tide.material_override = water_paint
		make_surface(82)
		add_child(tide)
	coast()

const SWELL := """
shader_type spatial;
render_mode cull_disabled;
uniform bool rocking = false;
uniform bool etched = false;
uniform sampler2D chop : repeat_enable, filter_linear_mipmap;
varying vec3 surf;

void vertex() {
	// Dense inshore mesh. Stretch the outer strips towards the horizon.
	vec2 p = VERTEX.xz;
	vec2 off = max(abs(p) - vec2(235.0), vec2(0.0));
	p += sign(p) * off * off * 0.14;
	float time = rocking ? TIME : 0.0;
	vec3 a = vec3(dot(p,vec2(.17,.067)) - time*1.19,
		dot(p,vec2(-.077,.211)) + time*1.53,
		dot(p,vec2(.27,.22)) - time*1.9);
	float weight = .39 + .61*smoothstep(85.0,169.0,length(p));
	vec3 scale = vec3(1.09,.62,.34);
	float height = dot(sin(a),scale);
	vec3 slope = cos(a)*scale*weight;
	VERTEX = vec3(p.x,0.,p.y);
	NORMAL = normalize(vec3(-dot(slope,vec3(.17,-.077,.27)),1.,-dot(slope,vec3(.067,.211,.22))));
	surf = vec3(p,height);
}

void fragment() {
	float t = rocking ? TIME : 0.0;
	vec2 p = surf.xy;
	float wind = dot(p,vec2(.87,.35));
	float streak = sin(wind*1.65 + sin(p.y*.7-.88*t) - t*2.17);
	float wash = .35*streak + .65*sin(.83*wind + .56*sin(.29*p.y) - 1.44*t);
	if (etched) {
		float a = texture(chop,p*.047 + vec2(-.041,.017)*t).r;
		float b = texture(chop,p.yx*.13 + vec2(.024,.093)*t).r;
		wash = (a+b-1.0)*1.37 + .33*wash;
	}
	float crest = smoothstep(1.22,1.73,surf.z + 1.15*wash + .16*streak);
	float fresnel = pow(1.0-clamp(dot(NORMAL,VIEW),0.,1.),3.);
	float flecks = smoothstep(.84,.98,wash);
	float tone = clamp(.22 + surf.z*.21 + .24*wash + .2*fresnel,0.,1.);
	vec3 deep = vec3(.06,.138,.207);
	vec3 shoal = vec3(.145,.36,.412);
	vec3 salt = vec3(.55,.76,.81);
	vec3 colour = mix(mix(deep,shoal,tone), salt,clamp(crest*.91+.36*flecks,.0,1.));
	ALBEDO = colour;
	ROUGHNESS = .31+.44*crest;
	EMISSION = colour*(.07+.16*crest+.21*fresnel);
}
"""

func coast():
	var rng := RandomNumberGenerator.new()
	rng.seed = 70304
	# Low islands lie west of the lens. Remote basalt cliffs feather out
	# eastwards to leave a readable horizon on the shipping route.
	for j in 54:
		var angle := TAU*j/54
		if j in [11,12,13,14,15,18,19,52,53]: continue
		var axis := Vector3.BACK.rotated(Vector3.UP,angle)
		var d := 318.+55.*sin(angle*6)+rng.randf_range(-13,13)
		if axis.z<-.1: d += 149. # Sheltered anchorage beyond the fish road.
		var height := 18.+rng.randf_range(22,97)*(.63+.33*sin(angle*5))
		var p := axis*d-v(0,9,0)
		rock(p,v(100,height*2,74),GRANITE,true,v(.1,angle,.13))
		for i in 3:
			var island := p-axis*(i+1)*9+v(cos(i*3)*18,0,sin(i*4)*18)
			rock(island,v(46,height*(1.78-i*.41),37),GRANITE,i==2,v(-.02,angle+.33*i,.19))
		if j%4==2:
			rock(p+v(0,height*.58,0),v(55,height*.63,40),MOSS,false,v(.1,angle,.13))
	for s: int in [-1,1]:
		var p := v(38,-3,158+s*34)
		rock(p,v(39,76,31),GRANITE,true,v(-.14*s,.19,0))
		rock(p+v(-8,-2,s*11),v(28,54,26),GRANITE,true,v(.23,.43,-.2))
		rock(p+v(12,-2,s*4),v(22,64,29),GRANITE,true)
		rock(p+v(1,25,0),v(28,32,28),GRANITE,true)
		rock(p+v(0,37,0),v(18,11,18),MOSS,true)
		buoy(v(25,-5,158+s*17))
		buoy(v(92,-5,158+s*20))
		buoy(v(139,-5,6+s*22))
		buoy(v(181+s*19,-5,74))
		buoy(v(-74,-5,154+s*17))
		for i in 9:
			var pt := v(-114-i*9,-6,s*(17+7*sin(i*1.37)))
			if i>3: pt.z += s*12
			rock(pt,v(18,10+rng.randf()*9,14),GRANITE,true,v(.12,i,.09))
			rock(pt+v(-2,-1,6*s),v(12,9,13),MOSS,false,v(-.29,i,.27))
			kelp(pt+v(0,0,-7*s))
		for j in 4:
			var weed := v(-112-j*9,-5,s*6.6)
			kelp(weed)
			rock(weed-v(1,1,0),v(5,5,3),MOSS,false)
		for j in 6:
			kelp(v(-52-j*4,-6,s*11))
		for j in 6:
			var knuckle := v(98+14*sin(j),-5,-43-j*11)
			if s>0: knuckle = v(100+j*9,-7,44+j*9)
			rock(knuckle,v(18,11+j*2,17),GRANITE,true,v(.1,j,.1))
	rock(v(38,33,158),v(30,16,82),GRANITE,true,v(.04,.05,.04))
	rock(v(37,37,157),v(18,9,65),MOSS,true,v(.015,.06,-.022))
	# A small flock in the lee of the keep.
	for j in 9:
		var p := v(-152-j*4,22+sin(j)*3,-36-j*2)
		for s: int in [-1,1]:
			beam(p,p+v(.8*s,.46,.06),.14,PEARL)
			beam(p+v(.8*s,.46,.06),p+v(1.71*s,.23,.27),.1,INK)

func buoy(p: Vector3):
	cyl(p,2.4,4,EMBER,true,Vector3.ZERO,12,1.38)
	cyl(p+v(0,.1,0),2.26,.61,INK)
	cyl(p+v(0,1.91,0),1.68,.5,BRASS)
	for j in 3:
		var d := Vector3.BACK.rotated(Vector3.UP,TAU*j/3.)
		beam(p+v(0,2,0)+d*1.2,p+v(0,8,0)+d*.53,.17,EMBER)
	cyl(p+v(0,7.9,0),1,.43,IRON)
	cyl(p+v(0,9,0),.79,2,SKY)
	cyl(p+v(0,10,0),1,.42,INK)

func kelp(p: Vector3):
	for j in 6:
		var d := Vector3.BACK.rotated(Vector3.UP,2.4*j+p.z)
		var tip := p+v(0,2.73+sin(j*1.8),0)+d*(1.2+cos(j))
		var stem := p+d*1.5
		beam(stem-v(0,1,0),tip,.068,"296d65",false,5)
		for k in 3:
			var mid := stem.lerp(tip,.27+.23*k)
			var sprig := (d*.69+v(.33,.48,-.19)).rotated(Vector3.UP,k*PI)
			beam(mid,mid+sprig,.14,"5f9363" if k%2 else "97bc71",false,5)

func deck_marks():
	# Make the service routes and plate joints read from above.
	for x: int in [38,42,47,69,74,78]:
		box(v(x,26.04,-2),v(.15,.05,118),PEARL if x in [38,78] else NAVY,false)
	for j in 23:
		var z := -58.+j*5.3
		if z<18:
			box(v(58,26.031,z),v(43.6,.03,.106),NAVY,false)
		else:
			box(v(43,26.031,z),v(13.6,.03,.106),NAVY,false)
			box(v(69,26.031,z),v(21.6,.03,.106),NAVY,false)
		for x in [37,79]:
			box(v(x,26.06,z),v(.46,.08,3.4),SUN,false)
			cyl(v(x,26.38,z+2),.18,.75,IRON)
			cyl(v(x,26.79,z+2),.19,.21,LEMON)
	for j in 27:
		for k: int in [-1,1]:
			box(v(54+4.53*k,26.066,18.4+j*1.33),v(.75,.06,.62),BRASS,false,v(0,k*.49,0))
	for j in 14:
		for x in [39,75]:
			box(v(x,26.065,-36+j*4.13),v(.23,.057,2.2),PEARL,false)
	# Stern service circle, bollards and cabin skylights on the inboard edge.
	hoop(v(63,26.054,49),4,.074,PEARL,FLAT)
	for k: int in [-1,1]:
		box(v(63+k*1.22,26.07,49),v(.61,.08,4.55),PEARL,false)
		bitt(v(58+10*k,26,68))
		bitt(v(58+13*k,26,-72))
	box(v(63,26.07,49),v(2,.08,.51),PEARL,false)
	for j in 4:
		var p := v(64,26,21+5*j)
		box(p+v(0,.43,0),v(5,.86,3.42),PEARL)
		box(p+v(0,.91,0),v(4.55,.14,3.13),TEAL,false)
		for x in range(-2,3):
			box(p+v(x,.95,0),v(.12,.12,3.26),NAVY,false)
	# Lifelines slope across the rounded quarters of the stern.
	for k: int in [-1,1]:
		var stern := v(58+k*22,26,62)
		var bow := v(58+k*22,26,-62)
		for j in 6:
			var a := PI*(j+1)/12.
			var t := (j+1)/6.
			var aft := v(58+k*21.8*cos(a),26,62+11.5*sin(a))
			var fore := v(58+k*21.8*(1-t*t),26,-62-35*t)
			rail(stern,aft)
			rail(bow,fore)
			beam(stern-v(0,1,0),aft-v(0,1,0),.55,PEARL)
			beam(bow-v(0,1,0),fore-v(0,1,0),.55,PEARL)
			stern = aft
			bow = fore
		# Timber fenders extend beyond the seaward exit of the breach.
		var end := v(89,0,13*k)
		box(end-v(0,.65,0),v(18,1.3,5),OAK)
		box(end+v(0,.01,2*k),v(18,.1,.32),PEARL,false)
		for i in 17:
			box(end+v(-8+i,.026,0),v(.93,.06,4.84),TAN,false)
		for i in 3:
			var p := end+v(8-i*6,0,k*1.7)
			cyl(p-v(0,2,0),.66,7,NAVY,true)
			cyl(p+v(0,1.66,0),.71,.39,SKY)
			hoop(p-v(0,2,0),.82,.31,INK,FLAT,false,12)

# The colour of the overhead service line follows each space's equipment.
func bulkheads():
	for z in [24.,38.,52.]:
		var paint := BRASS if z==24 else (FOAM if z==38 else EMBER)
		for k in [-1.,1.]:
			var end: float = z+k*6.7
			box(v(73.62,4.57,end),v(10.9,.31,.15),NAVY,false)
			box(v(73.62,4.33,end),v(10.9,.08,.15),paint,false)
			for x in [68.38,77.89]:
				box(v(x,2.49,end),v(.24,4.97,.32),NAVY,false)
				box(v(x,2.48,end-k*.17),v(.07,4.85,.06),BRASS,false)
				beam(v(x,4.45,end-k*.3),v(x,4.45,z),.125,paint)
				for i in 6:
					cyl(v(x,4.45,z+k*(.68+i)),.16,.086,INK,false,FLAT)
			for i in 8:
				box(v(76.65,2.05+i*.11,end),v(1.04,.06,.14),GUN,false)
			box(v(68.31,1.5,z+k*2.12),v(.18,3,.18),paint,false)
			box(v(68.32,3.08,z+k*4.24),v(.11,1.74,2.31),PEARL,false)
			box(v(68.39,3.08,z+k*4.24),v(.07,1.56,2.13),NAVY,false)
			for i in 5:
				box(v(68.44,2.65+i*.18,z+k*4.24),v(.046,.046,1.73-.08*i),FOAM,false)
			box(v(68.44,3.59,z+k*4.5),v(.04,.14,1.05),paint,false)
		box(v(68.31,3.08,z),v(.18,.14,4.36),paint,false)
		for x in [69,77]:
			box(v(x,4.78,z),v(.37,.31,13.36),GUN,false)
			for n in range(-5,6,2): box(v(x,4.6,z+n),v(.14,.05,1.49),LEMON,false)
		for n in range(-6,7,2):
			box(v(73.44,.01,z+n),v(10.34,.018,.032),NAVY,false)
	# Chalkboard on the galley bulkhead and a signed order tucked behind its rail.
	box(v(73.26,2.4,30.69),v(4.85,2.5,.17),OAK,false)
	box(v(73.26,2.4,30.58),v(4.61,2.3,.08),NAVY,false)
	sign_text(v(73.26,3.15,30.5),"PETREL   /   MESS",.36,SUN,PI)
	sign_text(v(73.26,2.39,30.5),"06   PORRIDGE\n12   CHOWDER\n18   SURPRISE",.27,PEARL,PI)
	box(v(73.26,1.22,30.53),v(4.85,.1,.24),OAK,false)
	for i in 3: cyl(v(72.47+i*.32,1.31,30.48),.035,.23,PEARL if i<2 else SKY,false,ACROSS)

# North anchorage. At each end of the road a broad stairless slip reaches
# the water. A second, raised route back enters the north team's dry dock.
func fish_road():
	box(v(0,-1,-130),v(520,2,20),DECK)
	box(v(-90,-.8,-78),v(16,1.6,84),OAK)
	for j in 84:
		box(v(-90,-.04,-36.5-j),v(15.9,.12,.972),TAN if j%4 else OAK,false)
	for k: int in [-1,1]:
		var x := -90+7.5*k
		rail(v(x,0,-36),v(x,0,-119))
		for i in 9:
			var p := v(x,0,-38-i*10)
			dock_pile(p)
			if i%2==0:
				cyl(p+v(0,2.3,0),.2,2.5,NAVY)
				cyl(p+v(0,3.5,0),.39,.9,SKY)
				cyl(p+v(0,4,0),.48,.16,BRASS)
		# Timber wings behind the road and recovery slips on its south face.
		box(v(k*196,-.8,-151),v(128,1.6,22),OAK)
		for i in 128:
			box(v(k*(132.5+i),-.047,-151),v(.966,.12,22),OAK if i%5==0 else TAN,false)
		plank(v(k*250,0,-120),v(k*250,-5,-98),12,.68,GUN)
		walk_line([v(k*250,-5,-98),v(k*250,0,-120),v(k*250,0,-130),v(k*250,0,-153)])
		for j in range(8,260,8):
			for z in [-120.5,-161.5 if j>=136 else -139.5]:
				if z==-120.5 and (j==248 or j==256 or (k<0 and abs(j-90)<11)): continue
				if z==-139.5 and ((k<0 and abs(j-90)<16) or j<26): continue
				var p := v(k*j,0,z)
				dock_pile(p)
				if j%24==0:
					bitt(p+v(0,0,-2 if z==-120.5 else 2))
				if j%32==0:
					beam(p,p+v(0,7.6,0),.15,NAVY)
					var arm := p+v(-2*k,7,0)
					beam(p+v(0,7,0),arm,.13,COPPER)
					beam(p+v(0,5,0),arm,.075,COPPER)
					lamp(arm)
		for j in range(16,245,4):
			if k<0 and abs(j-90)<10: continue
			for z in [-127,-133]:
				box(v(k*j,.002,z),v(2.55,.01,.1),PEARL,false)
	for i in range(-228,235,34):
		if abs(i+90)<26 or abs(i)<41 or abs(i-94)<26: continue
		trawler(v(i,-4.8,-105),i)
		beam(v(i,-3,-117),v(i,0,-120),.11,TAN)
	box(v(8,-.75,-150),v(34,1.5,20),DECK)
	plank(v(0,12,-116),v(0,0,-149),13,.8,IRON)
	for k: int in [-1,1]:
		plank(v(k*6.1,12.012,-116),v(k*6.1,.012,-149),.36,.03,SUN,false)
		rail(v(k*6.4,12,-116),v(k*6.4,0,-149))
		var signpost := v(k*11.5,15.03,-115.46)
		box(signpost,v(8.32,1.86,.39),INK)
		sign_text(signpost+v(0,0,.235),"MARKET" if k<0 else "GLASSWORKS",.93,PEARL)
	# A second marker above the south cable yard points out the west turn.
	box(v(-22,14.89,85),v(7.94,1.57,.23),NAVY)
	sign_text(v(-22,14.89,85.15),"HIGH POST",.9,SUN)
	for k: int in [-1,1]:
		beam(v(-22+k*3,11.95,85),v(-22+k*3,14.89,85),.116,BRASS)
		beam(v(-25.46,14.89,85.16),v(-24.92,14.89+k*.41,85.16),.08,SKY)
	walk_line([v(0,12,-96),v(0,12,-116),v(0,0,-149),v(0,0,-154),v(18,0,-154),
		v(18,0,-130),v(250,0,-130)])
	walk_line([v(-90,0,0),v(-90,0,-117)])
	walk_line([v(-90,0,-117),v(-90,0,-122),v(-104,0,-122),v(-104,0,-130),v(-250,0,-130)])
	walk_line([v(-90,0,-122),v(-76,0,-122),v(-76,0,-130),v(18,0,-130)])
	for x in [-55,-34,34,55,76,97,118]:
		net_rack(v(x,0,-136),x)
	stop_at("Fish road",v(-90,0,-118))
	stop_at("Packet landing",v(-250,0,-153))
	stop_at("Fish auction",v(-177,0,-133))
	stop_at("Glassworks",v(161,0,-140))
	stop_at("Light tender",v(250,0,-153))

func dock_pile(p: Vector3):
	cyl(p-v(0,2.4,0),.54,7,OAK,true,Vector3.ZERO,8)
	for h in [-4,-1,.21,.84]:
		cyl(p+v(0,h,0),.58,.2,NAVY,false,Vector3.ZERO,8)
	cyl(p+v(0,1.12,0),.52,.09,PEARL,false,Vector3.ZERO,8)
	for j in 4:
		var a := j*PI/2.
		orb(p+v(.55*cos(a),.83,.55*sin(a)),Vector3.ONE*.15,BRASS)

func trawler(p: Vector3,lot: int):
	var paint: String = [RED,TEAL,BRASS,NAVY,COPPER][posmod(lot,5)]
	orb(p,v(9,6,27),paint,true)
	orb(p+v(0,1,0),v(9.28,4.42,27.4),INK)
	box(p+v(0,2.33,0),v(7,.78,18),OAK)
	box(p+v(0,2.91,0),v(6,.38,16),TAN)
	for s: int in [-1,1]:
		for i in 13:
			var a := PI*(i+.5)/13.
			var lip := p+v(4.16*s*sin(a),2.41,11.9*cos(a))
			box(lip,v(.56,1.4,3.15*maxf(.4,sin(a))),paint,false,v(0,-s*atan2(.35*cos(a),sin(a)),0))
			if i in [4,6,8]:
				hoop(lip+v(s*.51,-.59,0),.71,.225,INK,SIDE,false,12)
				beam(lip+v(0,.54,0),lip+v(s*.51,.22,0),.081,TAN)
		box(p+v(s*2.53,4.1,3),v(.32,2,6),PEARL)
		box(p+v(s*2.53,6.62,3),v(.32,.66,6),paint)
		for j in 4: box(p+v(s*2.53,5.59,.11+j*1.9),v(.23,1.6,.23),NAVY,false)
		for j in 3:
			box(p+v(j*1.68-1.68,3.88,3+s*2.91),v(1.68,1.56,.22),PEARL,false)
			if j==1: continue
			box(p+v(j*1.68-1.68,5.58,3+s*2.91),v(.17,1.84,.22),NAVY,false)
		crate(p+v(s*1.94,3.1,-4.3),1.72,TEAL)
		for j in 3: cyl(p+v(s*1.91,3.81,-6.6+j*.63),.3,1.4,BRASS)
	box(p+v(0,7,3),v(6.32,.52,7),paint)
	chair(p+v(0,3.1,3))
	wheel(p+v(0,4.2,1.86),.57,BRASS)
	beam(p+v(0,3.1,1.84),p+v(0,4.2,1.84),.15,NAVY)
	mast(p+v(0,7.26,3),10+posmod(lot,6))

# Open-sided timber sheds. Central aisle through both gables. Bench at back.
func shed(p: Vector3,title: String,paint: String):
	for s: int in [-1,1]:
		for k: int in [-1,1]:
			var leg := p+v(k*6,0,s*5)
			box(leg+v(0,2.32,0),v(.42,4.64,.42),OAK)
			for h in [.41,3.91]: box(leg+v(0,h,0),v(.53,.37,.53),BRASS,false)
			beam(leg+v(0,2.96,0),leg+v(-k*1.65,4.51,0),.12,OAK)
			beam(leg+v(0,2.96,0),leg+v(0,4.51,-1.65*s),.12,OAK)
		box(p+v(0,4.51,5*s),v(12.8,.39,.36),OAK)
		for i in 14:
			var a := p+v(i-6.5,6.52,0)
			plank(a,a+v(0,-1.95,s*6.5),1,.16,paint if i%2==0 else PEARL,false)
			box(a+v(0,-2.24,s*6.5),v(.998,.62,.13),paint if i%2==0 else PEARL,false)
		lamp(p+v(3.3*s,4.38,0))
	box(p+v(0,4.43,6.63),v(9,1.27,.24),NAVY)
	sign_text(p+v(0,4.43,6.79),title,.85,PEARL)
	box(p+v(0,2.12,-4.93),v(12,4.24,.32),TEAL)
	for i in 11:
		box(p+v(i-5,2,-4.71),v(.083,4,.13),NAVY,false)
	box(p+v(0,.88,-3),v(10,.24,1.71),OAK)
	for j in 5:
		for s: int in [-1,1]:
			box(p+v(j*2-4,.43,-3+s*.61),v(.15,.86,.18),OAK,false)
		box(p+v(j*2-4,2.9,-4.53),v(1.78,.86,.23),INK,false)
		box(p+v(j*2-4,2.9,-4.38),v(1.52,.67,.11),SKY if j==0 else FOAM,false)


func market_cart(p: Vector3,paint: String):
	box(p+v(0,.81,0),v(3.4,.3,2.1),OAK)
	for s: int in [-1,1]:
		box(p+v(0,1.17,s),v(3.4,.42,.1),paint,false)
		beam(p+v(-1,.74,s*.82),p+v(3.53,1.18,s*.82),.069,OAK)
		box(p+v(s*1.66,1.17,0),v(.09,.42,1.98),paint,false)
		for k: int in [-1,1]:
			var axle := p+v(.99*k,.61,1.12*s)
			hoop(axle,.53,.08,INK,Vector3.ZERO,false,12)
			cyl(axle,.13,.39,BRASS,false,FLAT,8)
			for i in 4: box(axle,v(1.06,.062,.082),TAN,false,v(0,0,i*.7854))

func herrings(p: Vector3,prize := false):
	box(p+v(0,.07,0),v(2.82,.14,1.28),FOAM,false)
	for k: int in [-1,1]:
		box(p+v(0,.13,.67*k),v(2.88,.29,.08),TEAL,false)
		box(p+v(1.42*k,.13,0),v(.08,.29,1.34),TEAL,false)
		for i in 4:
			var q := p+v(k*.69,.26,i*.31-.46)
			var blue := prize and k==1 and i==2
			orb(q,v(1.04,.36,.292),"2560a4" if blue else (GUN if i%2 else TEAL))
			orb(q+v(.02,-.06,.041),v(.91,.25,.29),PEARL)
			orb(q+v(.33,.086,.092),Vector3.ONE*.092,INK)
			for s: int in [-1,1]:
				orb(q+v(-.48,.08*s,0),v(.31,.13,.115),COPPER,false,v(0,0,-.48*s))
			if blue:
				cyl(q+v(.24,.22,0),.19,.14,SUN,false,Vector3.ZERO,8)
				for j in 6:
					var a := j*PI/3
					cyl(q+v(.24+.15*cos(a),.34,.15*sin(a)),.072,.17,BRASS,false,Vector3.ZERO,6,.01)

func parcel(p: Vector3,paint: String):
	box(p+v(0,.26,0),v(.91,.52,.73),paint,false)
	box(p+v(0,.26,0),v(.06,.54,.751),TAN,false)
	box(p+v(0,.26,0),v(.93,.54,.06),TAN,false)
	box(p+v(.22,.54,0),v(.27,.02,.32),PEARL,false)
	for j in 3: box(p+v(.22,.553,.065*j),v(.21,.01,.018),INK,false)

func packet_landing():
	var signs := ["ICE FISH","OYSTERS","AUCTION","HIGH TEA","POT REPAIR","PACKET POST"]
	for i in 6:
		var p := v(-142-i*19,0,-153)
		shed(p,signs[i],[TEAL,RED,BRASS,LIME,COPPER,RED][i])
		walk_line([p+v(0,0,23),p,p+v(0,0,-1.55)])
		var cart := p+v(5,0,16)
		market_cart(cart,TEAL if i%2 else RED)
		if i<3: herrings(cart+v(0,.96,0))
		else:
			for j in 3: parcel(cart+v(j-1,.96,0),RED if j==0 else OAK)
		for s: int in [-1,1]:
			var side := p+v(s*5,0,2)
			if i==3:
				desk(side)
				chair(side-v(0,0,.9),PI)
				chair(side+v(0,0,.9))
			else:
				for j in 3:
					crate(side+v(0,0,(j-1)*1.55),1.42,[TEAL,COPPER,OAK][j])
				crate(side+v(0,1.42,0),1.24,TAN)
		var q := p+v(0,1,-3)
		match i:
			0:
				for j in 3: herrings(q+v(j*3-3,0,0),j==1)
			1:
				for j in 8:
					var tray := q+v(j*1.19-4.16,0,0)
					box(tray+v(0,.06,0),v(1.05,.12,1.41),NAVY,false)
					for k in 9:
						var shell := tray+v((k%3)*.34-.34,.14,floorf(k/3.)*.4-.4)
						orb(shell,v(.28,.18,.38),FOAM)
						orb(shell+v(0,.1,-.09),v(.28,.1,.37),GUN,false,v(.74,0,0))
						orb(shell+v(0,.071,.042),Vector3.ONE*.11,PEARL)
			2:
				for s: int in [-1,1]:
					herrings(q+v(s*3.1,0,0))
					var tray := q+v(s,0,0)
					cyl(tray+v(0,.06,0),.62,.12,BRASS)
					for j in 3:
						var arm := v(cos(j*TAU/3),0,sin(j*TAU/3))
						beam(tray+arm*.57,tray+v(0,1.3,0),.024,INK)
					beam(tray+v(0,1.3,0),q+v(0,1.5,0),.06,COPPER)
					if s>0:
						orb(tray+v(0,.38,0),v(.64,.52,.64),RED)
						hoop(tray+v(-.3,.45,0),.18,.046,RED,Vector3.ZERO,false,12)
						beam(tray+v(.22,.34,0),tray+v(.52,.61,0),.073,RED)
						cyl(tray+v(0,.67,0),.21,.08,SUN)
					else: cyl(tray+v(0,.29,0),.16,.36,GUN)
				beam(q,q+v(0,1.66,0),.081,BRASS)
			3:
				for j in 13:
					var cup := q+v((j-6)*.69,0,.21)
					cyl(cup+v(0,.039,0),.29,.07,PEARL)
					cyl(cup+v(0,.2,0),.151,.26,TEAL)
					cyl(cup+v(0,.332,0),.13,.009,OAK)
					if j==5: wheel(cup+v(.225,.2,0),.168,BRASS)
					else: hoop(cup+v(.17,.18,0),.084,.029,TEAL,Vector3.ZERO,false,8)
			4:
				for j in 5:
					var pot := q+v((j-2)*1.92,.63,0)
					for n in 5: hoop(pot+v(n*.36-.72,0,0),.62,.026,OAK,SIDE,false,12)
					for n in 14:
						var bar := pot+v(0,sin(n*PI/7),cos(n*PI/7))*.62
						beam(bar-v(.74,0,0),bar+v(.74,0,0),.033,TAN)
					if j==3: orb(pot-v(0,.33,0),Vector3.ONE*.53,LEMON)
			5:
				for j in 9:
					for n in (j%3)+1: parcel(q+v(j-4,.54*n,0),RED if j%2==0 else TEAL)
				gull(q+v(0,1.08,0))
				box(q+v(0,1.62,.694),v(.56,.33,.034),PEARL,false)
				cyl(q+v(0,1.62,.73),.084,.04,RED,false,FLAT,8)

func flask(p: Vector3,paint: String):
	cyl(p+v(0,.31,0),.17,.62,paint,false,Vector3.ZERO,8)
	cyl(p+v(0,.68,0),.17,.12,paint,false,Vector3.ZERO,8,.074)
	cyl(p+v(0,.84,0),.073,.23,paint,false,Vector3.ZERO,8)
	cyl(p+v(0,.94,0),.1,.067,TAN,false,Vector3.ZERO,8)
	cyl(p+v(0,.29,0),.175,.18,PEARL,false,Vector3.ZERO,8)

func glassworks():
	var signs := ["SALT","ANNEAL","COOLING","PRISMS","SPARES","LIGHT TENDER"]
	for i in 6:
		var p := v(142+i*19,0,-153)
		if i==1 or i==2: p.z -= 2
		if i<4:
			shed(p,signs[i],[TEAL,COPPER,GUN,BRASS][i])
		else:
			mast(p+v(0,0,-6),19+6*(i-4))
			for s: int in [-1,1]:
				for j in 3: buoy(p+v(s*4,-1.13,j*6-4))
		walk_line([v(p.x,0,-130),v(p.x,0,-153),v(p.x,0,-154.51)])
		var cart := p+v(-5,0,16)
		market_cart(cart,COPPER)
		for j in 3:
			orb(cart+v(j-1,1.42,0),v(.99,1.25,1.7),PEARL)
			cyl(cart+v(j-1,1.96,0),.19,.19,TAN)
		var q := p+v(0,1,-3)
		match i:
			0:
				var star := cart+v(1,2.02,.29)
				for n in 5:
					var a := PI*.4*n
					beam(star,star+v(sin(a),.08*cos(a),cos(a))*.45,.093,COPPER)
				for n in 8:
					var sack := q+v((n-3.5)*1.2,.6,0)
					orb(sack,v(1.1,1.49,1.32),TAN)
					cyl(sack+v(0,.5,0),.48,.17,PEARL)
					rock(sack+v(0,.59,0),v(.9,.57,.87),PEARL,false)
			1:
				for j in 3:
					var oven := q+v((j-1)*3,0,0)
					cyl(oven+v(0,1,0),1.29,2,COPPER)
					orb(oven+v(0,1.84,0),v(2.57,1.82,2.57),RED)
					cyl(oven+v(0,7,0),.68,9,NAVY,true)
					for n in 9: cyl(oven+v(0,3+n,0),.71,.16,BRASS)
					cyl(oven+v(0,.91,1.27),.67,.42,INK,false,FLAT)
					cyl(oven+v(0,.91,1.49),.56,.09,LEMON,false,FLAT)
					for n in 4:
						beam(oven+v(n*.25-.4,.91,1.52),oven+v(n*.28-.42,.54,2.88),.041,GUN)
			2:
				for j in 22:
					for n in 3:
						flask(q+v((j-10.5)*.43,0,n*.49-.49),[LIME,TEAL,BRASS,RED][(j+n)%4])
				var storm := q+v(0,0,1.07)
				cyl(storm+v(0,.54,0),.42,1.08,NAVY)
				cyl(storm+v(0,1.23,0),.21,.31,NAVY)
				cyl(storm+v(0,1.42,0),.27,.13,BRASS)
				var last := storm+v(.13,.96,.43)
				for a: Vector3 in [v(-.16,.49,.43),v(.13,.52,.43),v(-.12,.12,.43)]:
					beam(last,storm+a,.043,LEMON)
					last = storm+a
			3:
				for j in 7:
					var lens := q+v(j*1.31-3.93,1,0)
					var tint: String = [RED,EMBER,SUN,LIME,SKY,"5186ee","9255ac"][j]
					beam(lens-v(0,1,0),lens,.13,BRASS)
					cyl(lens,.61,.28,BRASS,false,FLAT)
					cyl(lens+v(0,0,.15),.54,.14,tint,false,FLAT)
					box(lens+v(0,-.987,.54),v(1.21,.027,.6),tint,false)
			4:
				var house := p+v(4,0,9.8)
				box(house+v(0,.49,-.23),v(.61,.98,.61),OAK)
				orb(house+v(.19,.43,.088),Vector3.ONE*.12,BRASS)
				cyl(house+v(.61,1.5,-.56),.17,1.7,INK)
				for j in 4: orb(house+v(.6+.12*j,2.39+.21*j,-.54),Vector3.ONE*(.23+.054*j),FOAM)
			5:
				var key := p+v(4,1.61,8)
				cyl(key,.89,3.32,TEAL)
				beam(key,key+v(0,0,1.92),.15,BRASS)
				for s: int in [-1,1]: hoop(key+v(s*.43,0,1.92),.45,.095,BRASS)


func storm_station():
	for i in 7:
		var p := v(-90,i*40,-130-i*25)
		if i<6: updraft(p,i)
		if i==0: continue
		var tier: String = ["","Freight scale","Pressure bank","Wireless watch","Kite loft","Fog station","High post"][i]
		var span: int = [0,34,42,27,37,29,48][i]
		var paint: String = [NAVY,BRASS,TEAL,PEARL,COPPER,RED,GUN][i]
		box(p-v(0,1.24,0),v(2*span,2.48,21),DECK)
		for s: int in [-1,1]:
			for k: int in [-1,1]:
				pier_leg(p+v(s*15,0,k*7),i,paint)
				var arm := p+v(15*s,-12,k*7)
				beam(arm,p+v(s*(span-2),-2,k*7),.71,paint,true,8)
				beam(arm,p+v(s*2,-2,k*7),.63,NAVY,true,8)
				rail(p+v(9*s,0,k*10),p+v(s*span,0,k*10))
			box(p+v(0,-1.4,s*10.56),v(2*span,.91,.25),paint,false)
			for j in range(-span+2,span-1,4):
				box(p+v(j,-1.4,s*10.72),v(2.8,.32,.17),LEMON if abs(j)<8 else INK,false)
			rail(p+v(s*span,0,-10),p+v(s*span,0,10))
			box(p+v(s*10,-2.83,10.8),v(9.5,4.9,.48),NAVY)
			sign_text(p+v(s*10,-2.83,11.08),"%02d"%i,3.84,SUN)
		stop_at(tier,p+v(10,0,2))
		# Walk around the field on its southern side to avoid the upward impulse.
		walk_line([p+v(-span+3,0,2),p+v(-8,0,2),p+v(-8,0,8.61),
			p+v(8,0,8.61),p+v(8,0,2),p+v(span-3,0,2)])
		match i:
			1: freight(p)
			2: pressure(p)
			3: wireless(p)
			4: kite_loft(p)
			5: fog_station(p)
			6: high_post(p)

func updraft(p: Vector3,i: int):
	channel(p)
	box(p-v(0,.038,0),v(10,.088,12),INK,false)
	for s: int in [-1,1]:
		box(p+v(5*s,.005,0),v(.23,.024,12),SKY,false)
		for j in 3:
			plank(p+v(s*4,.023,j*3-.7),p+v(0,.023,j*3-3.2),.54,.021,SKY,false)
		for k: int in [-1,1]:
			var post := p+v(6.5*s,0,7*k)
			cyl(post+v(0,2,0),.29,4,TEAL)
			cyl(post+v(0,4,0),.42,1.3,SKY)
			cyl(post+v(0,4.71,0),.47,.16,INK)
		if i==0:
			box(p+v(s*11,2,6),v(.34,4,.42),BRASS)
			box(p+v(s*11,4,6),v(8.55,2,.42),NAVY)
			sign_text(p+v(s*11,4,6.25),"HIGH POST",1.21,SUN)

func pier_leg(p: Vector3,level: int,paint: String):
	var depth := level*40.+6
	cyl(p-v(0,(depth+2.48)*.5,0),2.49,depth-2.48,NAVY,true,Vector3.ZERO,12)
	for i in level:
		var q := p-v(0,40*i,0)
		cyl(q-v(0,20,0),2.58,37.5,IRON,false,Vector3.ZERO,12)
		for n in 4:
			cyl(q-v(0,6+10*n,0),2.68,1.49,paint,false,Vector3.ZERO,12)
		for s: int in [-1,1]:
			var pipe := q+v(3*s,0,0)
			beam(pipe-v(0,2.5,0),pipe-v(0,40,0),.51,COPPER,false,8)
			for j in 5:
				cyl(pipe-v(0,5+8*j,0),.65,.43,NAVY,false,Vector3.ZERO,8)


# First lift. A timber loading jib with a chain hoist over a bank of parcels.
func freight(p: Vector3):
	var turn := p+v(-28,0,-5)
	cyl(turn+v(0,.64,0),3.43,1.28,INK,true)
	cyl(turn+v(0,1.57,0),3.22,.58,BRASS)
	for j in 24:
		var d := Vector3.BACK.rotated(Vector3.UP,j*PI/12)
		cyl(turn+d*2.88+v(0,1.91,0),.126,.19,INK,false,Vector3.ZERO,8)
	var hook := turn+v(12,15,0)
	for s: int in [-1,1]:
		var leg := turn+v(0,0,s*1.67)
		var top := leg+v(0,16,0)
		beam(leg,top,.51,BRASS,true,8)
		beam(leg+v(-1.5,0,0),top,.32,COPPER,false,8)
		var end := hook+v(0,0,s*1.67)
		beam(leg+v(0,10,0),end,.41,BRASS,true,8)
		beam(leg+v(0,7,0),end,.41,BRASS,true,8)
		beam(top,end,.064,INK)
		for j in 8:
			var one := (leg+v(0,7,0)).lerp(end,j/8.)
			var two := (leg+v(0,10,0)).lerp(end,(j+.5)/8.)
			beam(one,two,.14,BRASS)
			beam(two,(leg+v(0,7,0)).lerp(end,(j+1)/8.),.14,BRASS)
		box(leg+v(-2.25,6,0),v(3,4,2.25),GUN)
		beam(leg+v(-2.25,8,0),top,.17,INK)
	console_panel(turn+v(3.45,0,0))
	chair(turn+v(3.45,0,.94))
	cyl(hook,.86,4.2,INK,false,FLAT)
	for s: int in [-1,1]:
		wheel(hook+v(0,0,2.11*s),.79,BRASS)
		for j in 28:
			hoop(hook+v(.6*s,-.34*j,0),.202,.049,INK,SIDE if j%2 else Vector3.ZERO,false,8)
		for k: int in [-1,1]:
			beam(hook+v(.6*s,-9.3,0),hook+v(s*2,-11,k*1.53),.084,COPPER)
	box(hook-v(0,11.12,0),v(4.7,.34,3.74),OAK)
	for k in 3:
		for j in 2:
			crate(hook+v(1.41*k-1.41,-10.94,1.42*j-.71),1.38,TEAL if j else RED)
	# The timepiece faces the aisle below the basket.
	var clock := p+v(-16,0,-4.79)
	crate(clock,1.8,RED)
	cyl(clock+v(0,.96,.92),.67,.14,BRASS,false,FLAT)
	cyl(clock+v(0,.96,1),.58,.06,PEARL,false,FLAT)
	for i in 12:
		var a := i*PI/6
		beam(clock+v(.43*sin(a),.96+.43*cos(a),1.04),clock+v(.52*sin(a),.96+.52*cos(a),1.04),.024,INK)
	box(clock+v(0,1.21,1.065),v(.067,.5,.046),INK,false)
	box(clock+v(0,1.1,1.094),v(.096,.28,.046),RED,false)
	# The weighing pan and counterweight are linked by an overhead beam.
	var pan := p+v(18,0,-4)
	for j in 3:
		cyl(pan+v(0,.18+.31*j,0),2.48-j*.14,.3,[NAVY,BRASS,TEAL][j])
	for j in 12:
		var a := j*PI/6
		var nest := pan+v(.69*cos(a),1.03,.69*sin(a))
		for n in 4:
			box(nest+v(0,n*.061,0),v(.125,.086,.79),OAK if n%2 else TAN,false,v(.1,-a,.061*n))
	orb(pan+v(0,1.5,0),v(.84,1.19,.84),PEARL)
	beam(pan+v(0,0,-2.6),pan+v(0,5,-2.6),.35,BRASS)
	wheel(pan+v(0,4,-2.2),1.12,RED)
	for j in 4:
		for k in 3:
			var box_at := p+v(23+j*2.46,0,-6+k*2.37)
			crate(box_at,2.24,[GUN,TEAL,BRASS][k])
			for n in (j+k)%3+1:
				parcel(box_at+v(0,2.24+n*.54,0),RED)
	for s: int in [-1,1]: market_cart(p+v(s*18,0,6),RED)

func pressure(p: Vector3):
	for s: int in [-1,1]:
		for i in 5:
			var tank := p+v(s*(12+i*6.34),0,-5.39)
			var h := 12.-1.42*i if s>0 else 6.+i
			cyl(tank+v(0,h*.5,0),2.61,h,TEAL,true)
			orb(tank+v(0,h,0),v(5.22,3.8,5.22),TEAL)
			cyl(tank+v(0,h+1.78,0),1.01,.46,BRASS)
			beam(tank+v(0,h+1.78,0),tank+v(0,15,0),.44,COPPER)
			for j in 4:
				cyl(tank+v(0,h*(j+.45)/4.,0),2.73,.28,PEARL)
			for k: int in [-1,1]:
				var tube := tank+v(1.71*k,0,2.28)
				beam(tube,tube+v(0,h,0),.21,INK)
				beam(tube,tube+v(0,h*.54,0),.23,SKY)
				for j in 12:
					box(tube+v(0,h*(.05+.075*j),.23),v(.52 if j%3 else .84,.065,.11),BRASS,false)
			cyl(tank+v(0,3.86,2.6),1,.34,NAVY,false,FLAT)
			cyl(tank+v(0,3.86,2.78),.88,.084,PEARL,false,FLAT)
			for n in 13:
				var a := (n-6)*.32
				box(tank+v(.73*sin(a),3.86+.73*cos(a),2.84),v(.041,.16,.024),RED if n>9 else INK,false,v(0,0,-a))
			beam(tank+v(0,3.86,2.88),tank+v(.69*sin(i),3.86+.69*cos(i),2.88),.043,RED)
			wheel(tank+v(0,1.53,2.94),.84,COPPER if i%2 else SUN)
			beam(tank+v(0,1.53,2),tank+v(0,1.53,2.94),.18,BRASS)
		beam(p+v(12*s,15,-5.39),p+v(38*s,15,-5.39),.61,COPPER)
		var bench := p+v(s*21,0,5)
		desk(bench)
		for j in 4:
			console_panel(bench+v(s*(3+j*2.27),0,0))
			chair(bench+v(s*(3+j*2.27),0,1))
		for j in 3:
			drum(p+v(s*(34+2.47*j),0,6.2),1.18)
			hoop(p+v(s*(15+j*1.6),.17,6.2),.68,.14,INK,FLAT,false,16)
		if s<0:
			cyl(bench+v(-.38,.86,0),.4,.09,INK)
			cyl(bench+v(-.38,1.19,0),.29,.62,INK)
			cyl(bench+v(-.38,1,0),.3,.14,RED)
			beam(bench+v(.31,.85,-.22),bench+v(.82,.85,.29),.041,INK)
			orb(bench+v(.82,.89,.29),Vector3.ONE*.18,RED)
		else:
			orb(bench+v(0,1.06,0),v(.61,.49,.84),SUN)
			orb(bench+v(0,1.4,.24),Vector3.ONE*.49,SUN)
			orb(bench+v(0,1.38,.47),v(.31,.12,.26),EMBER)
			for k: int in [-1,1]: orb(bench+v(k*.121,1.47,.416),Vector3.ONE*.067,INK)

func wireless(p: Vector3):
	for s: int in [-1,1]:
		var room := p+v(18*s,0,0)
		shed(room,"WIRELESS" if s<0 else "RECORDS",GUN if s<0 else TEAL)
		for i in 4:
			var q := room+v(i*2.46-3.69,0,5.46)
			console_panel(q,PI)
			chair(q-v(0,0,1),PI)
			locker(room+v(s*5.33,0,-1.92+i*.89),-s*PI/2,GUN)
		for j in 2:
			var m := room+v((j*2-1)*4,0,-7)
			var h := 14+j*6
			beam(m,m+v(0,h,0),.27,NAVY)
			for n in 6:
				var aerial := m+v(0,h-1.25*n,0)
				beam(aerial-v(1+n*.37,0,0),aerial+v(1+n*.37,0,0),.11,PEARL)
			cyl(m+v(0,h,0),.45,1,EMBER)
		for j in 6:
			var set_at := room+v((j-3 if j<3 else j-2)*1.39,1,-3)
			box(set_at+v(0,.74,0),v(1.28,1.48,1.01),OAK)
			for k: int in [-1,1]:
				cyl(set_at+v(k*.31,1,.52),.256,.15,INK,false,FLAT)
				for n in 3:
					box(set_at+v(.31*k,1,.601),v(.45,.051,.03),BRASS,false,v(0,0,PI*n/3))
				cyl(set_at+v(k*.31,.21,.54),.092,.17,BRASS,false,FLAT,8)
			for n in 9:
				box(set_at+v(n*.116-.464,.51,.52),v(.06,.08+.21*abs(sin(n+j)),.04),SKY,false)
		var relic := room+v(0,1,-3)
		if s<0:
			box(relic+v(0,.12,0),v(1.51,.24,1.24),OAK)
			cyl(relic+v(0,.55,.22),.24,.66,TAN,false,ACROSS)
			for n in 13: cyl(relic+v(n*.042-.25,.55,.22),.242,.015,OAK,false,ACROSS)
			for k: int in [-1,1]: beam(relic+v(k*.41,.24,.22),relic+v(k*.41,.57,.22),.06,BRASS)
			beam(relic+v(-.58,.24,-.44),relic+v(-.58,1.39,-.44),.085,BRASS)
			cyl(relic+v(-.58,1.39,.17),.08,1.21,BRASS,false,FLAT,16,.68)
			cyl(relic+v(-.58,1.39,.782),.59,.019,OAK,false,FLAT)
			hoop(relic+v(-.58,1.39,.79),.68,.049,SUN)
		else:
			box(relic+v(0,.81,0),v(1.42,1.62,1.02),INK)
			orb(relic+v(0,.79,.55),v(.94,.76,.11),LIME)
			for k: int in [-1,1]:
				cyl(relic+v(.29*k,1.17,.55),.21,.46,LIME,false,Vector3.ZERO,6,.012)
				orb(relic+v(.19*k,.82,.61),v(.081,.16,.05),INK)
				for n in 3: beam(relic+v(k*.26,.59,.63),relic+v(k*.61,.51+n*.081,.63),.019,SKY)


func kite_loft(p: Vector3):
	for s: int in [-1,1]:
		var loft := p+v(s*23,0,-2)
		shed(loft,"SAIL LOFT" if s<0 else "KITE REPAIR",COPPER)
		for n in 2:
			var q := p+v(s*(12+21*n),0,-5)
			for j in 7:
				var a := q+v(j*.73-2.19,0,0)
				beam(a,a+v(.32,8.4+sin(j),.64),.21,OAK)
				for k in 3:
					cyl(a+v(.03+.066*k,1+2*k,.06+.15*k),.24,.17,BRASS,false,Vector3.ZERO,8)
		for j in 4:
			drum(p+v(s*(16+j*3.3),0,6.83),1.44)
		for j in 3:
			var anchor := p+v(s*(12+j*10),0,-8)
			var kite := anchor+v(s*(5+3*j),16+9*j,-4)
			beam(anchor,kite,.074,OAK)
			beam(kite-v(0,5.5,0),kite+v(0,5.5,0),.14,OAK)
			beam(kite-v(4.91,0,0),kite+v(4.91,0,0),.15,OAK)
			var owl := s<0 and j==1
			for n in 18:
				var y := n*.58-4.93
				box(kite+v(0,y,.19),v(9.59-abs(y)*1.79,.581,.099),OAK if owl else [RED,SUN,TEAL,PEARL][(n/3+j)%4],false)
			if owl:
				for k: int in [-1,1]:
					cyl(kite+v(1.51*k,.52,.27),1.31,.22,SUN,false,FLAT)
					cyl(kite+v(1.51*k,.52,.41),.74,.17,INK,false,FLAT)
					orb(kite+v(1.51*k-.21,.77,.52),Vector3.ONE*.35,PEARL)
					beam(kite+v(1.47*k,1.74,.39),kite+v(2.66*k,2.94,.38),.38,OAK)
				cyl(kite+v(0,-.83,.48),.019,1.51,EMBER,false,Vector3.ZERO,6,.65)
			var tail := kite-v(0,5.29,0)
			for n in 9:
				var next := tail+v(s*sin(n*.61),-.88,-.77)
				beam(tail,next,.058,TAN)
				for k: int in [-1,1]: box(next+v(k*.39,0,0),v(.84,.38,.12),PEARL if n%2 else BRASS,false,v(0,0,k*.36))
				tail = next
		var bench := loft+v(0,1,-3)
		for j in 15:
			if j in [5,6,7,8,9]: continue
			var spindle := bench+v((j-7)*.65,0,0)
			cyl(spindle+v(0,.51,0),.23,1,[TEAL,TAN,SUN,RED][j%4])
			for n in 2: cyl(spindle+v(0,.067+.939*n,0),.3,.12,OAK)
		if s>0:
			var spool := bench+v(-1,0,0)
			cyl(spool+v(0,.4,0),.25,.8,RED)
			box(bench+v(.41,.035,0),v(1.61,.068,1.36),PEARL,false)
			var last := spool+v(.15,.51,.11)
			for n in 33:
				var a := n*TAU/32
				var next := bench+v(.38+.58*pow(sin(a),3),.09,-.43*cos(a)+.17*cos(a*2)+.069*cos(a*3))
				beam(last,next,.028,RED)
				last = next

func fog_station(p: Vector3):
	for s: int in [-1,1]:
		for j in 4:
			var pipe := p+v(s*(11+j*4.86),0,-6.42)
			var h := 8+j*2.36
			cyl(pipe+v(0,h*.5,0),1.27,h,COPPER,true)
			for n in 6:
				cyl(pipe+v(0,h*(.05+n*.172),0),1.38,.34,BRASS)
			var mouth := pipe+v(0,h,0)
			orb(mouth,v(2.6,2.6,2.6),COPPER)
			cyl(mouth+v(0,0,2),.97,4,BRASS,false,FLAT)
			cyl(mouth+v(0,0,5.5),.97,3,BRASS,false,FLAT,16,2.32)
			cyl(mouth+v(0,0,7.02),2.08,.13,OAK,false,FLAT)
			cyl(mouth+v(0,0,7.11),1.51,.1,INK,false,FLAT)
			hoop(mouth+v(0,0,7),2.28,.14,SUN,Vector3.ZERO,false,20)
			wheel(pipe+v(0,1.64,1.47),.91,RED)
			beam(pipe+v(0,1.64,0),pipe+v(0,1.64,1.49),.16,GUN)
			var stool := p+v(s*(11+j*4.86),0,6.61)
			desk(stool,PI)
			chair(stool-v(0,0,1),PI)
			for n in 5:
				cyl(stool+v(n*.28-.55,1.19,0),.097,.76+.11*n,BRASS)
				cyl(stool+v(n*.28-.55,1.57+.055*n,0),.13,.084,INK)
	var piano := p+v(-18,0,-2.4)
	box(piano+v(0,.75,0),v(2,1.5,.67),INK)
	box(piano+v(0,.73,.52),v(2,.17,.53),OAK)
	for n in 28:
		var key := piano+v(.067*n-.9,.84,.52)
		box(key,v(.064,.054,.49),PEARL,false)
		if n%7 in [0,1,3,4,5]: box(key+v(.033,.043,-.094),v(.045,.06,.28),INK,false)
	box(piano+v(0,1.18,.37),v(.82,.52,.055),PEARL,false)
	for n in 5: box(piano+v(0,1.34-.042*n,.41),v(.71,.014,.013),INK,false)
	for n in 9: orb(piano+v(n*.073-.31,1.26+.056*sin(n),.431),v(.036,.06,.018),INK)
	for n in 3: beam(piano+v(.23,1,.416),piano+v(.23+(n-1)*.095,1.12,.416),.016,RED)
	gull(piano+v(-.68,1.5,0))

func high_post(p: Vector3):
	shed(p-v(0,0,4),"HIGH POST",RED)
	var mail := p+v(0,1,-7)
	for s: int in [-1,1]:
		for j in 4:
			for k in 3:
				parcel(mail+v(s*(1.25+j),k*.54,0),RED if (j+k)%3==0 else TEAL)
		for j in 5:
			desk(p+v(s*(12+j*2.04),0,-5))
			chair(p+v(s*(12+j*2.04),0,-4))
			parcel(p+v(s*(12+j*2.04),.81,-5),RED)
			locker(p+v(s*(12+j),0,-8),0,TEAL)
		for j in 3:
			market_cart(p+v(s*(28+j*6),0,6),RED)
			drum(p+v(s*(28+j*6),0,-5),2.51)
		var stanchion := p+v(43*s,0,-4)
		cyl(stanchion+v(0,4,0),1.38,8,BRASS,true)
		cyl(stanchion+v(0,8,0),1.7,.74,INK)
		beam(stanchion+v(0,8,0),ray_spar(p,51*s,.32),.21,NAVY)
		beam(stanchion+v(0,8,0),ray_spar(p,21*s,.64),.21,NAVY)
	orb(mail+v(0,.51,0),v(1.13,1.16,.76),RED)
	cyl(mail+v(0,1,0),.23,.18,TAN)
	beam(mail+v(0,1,0),mail+v(.27,2.57,0),.021,SUN)
	orb(mail+v(.27,2.94,0),v(.67,.82,.67),EMBER)
	orb(mail+v(.39,3.12,.28),Vector3.ONE*.095,PEARL)
	manta(p)


# The manta's canvas is cut in tapered gores. Fit every stay, spar and
# coloured leading edge to the same chord, including the tow points.
func ray_spar(p: Vector3,x: float,t: float) -> Vector3:
	var u := absf(x)/84.
	var front := -43.+34.*pow(u,1.3)
	var rear := 35.-42.*pow(u,.76)
	return p+v(x,71+sin(PI*u)*9+22*pow(u,4),-7)+v(0,-.8,.6)*lerpf(front,rear,t)

func manta(p: Vector3):
	for s: int in [-1,1]:
		for i in 56:
			var x := (i+.5)*1.5*s
			var front := ray_spar(p,x,0)
			var edge := ray_spar(p,x,.094)
			var rear := ray_spar(p,x,1)
			var stripe := ray_spar(p,x,.71)
			plank(front,edge,1.56,.52,BRASS if i%7 else LEMON,false)
			plank(edge,stripe,1.56,.51,TEAL if i%4 else GUN,false)
			plank(stripe,rear,1.56,.51,INK if i%8 else PEARL,false)
			beam(front,ray_spar(p,x-.75*s,0),.41,COPPER)
			beam(front,ray_spar(p,x+.75*s,0),.41,COPPER)
			beam(rear,ray_spar(p,x-.75*s,1),.27,NAVY)
			beam(rear,ray_spar(p,x+.75*s,1),.27,NAVY)
			if i%4==0:
				beam(front,rear,.46,PEARL)
				for j in 3:
					orb(ray_spar(p,x,.19+.24*j)+v(0,.42,.56),Vector3.ONE*1.64,SKY if j==0 else BRASS)
			if i%8==6:
				var stay := ray_spar(p,0,.6)+v(0,-19,0)
				beam(stay,ray_spar(p,x,.51),.12,NAVY)
		var eye := ray_spar(p,12*s,.26)
		for n in 3:
			cyl(eye+v(0,.6,.8)*(.7+n*.64),[6.4,5.3,2.88][n],1.21,[INK,SUN,NAVY][n],false,v(.9273,0,0),24)
		orb(eye+v(1.08,1.94,1.91),Vector3.ONE*1.73,PEARL)
		var horn := ray_spar(p,9*s,0)
		for j in 14:
			var next := horn+v(-.81*cos(.25*j)*s,1.25,-.81)
			beam(horn,next,2.83-.147*j,BRASS if j%4 else COPPER)
			horn = next
		for n in 3:
			var ribbon := ray_spar(p,s*(n*7+4),1)
			for i in 17:
				var next := ribbon+v(1.4*s*cos(i*.48+n),-1.95,.91)
				beam(ribbon,next,.29,[RED,BRASS,TEAL][n])
				for k: int in [-1,1]:
					beam(next,next+v(1.5*k,-.78,.13),.33,PEARL if i%2 else SUN)
				ribbon = next
	beam(ray_spar(p,0,0),ray_spar(p,0,1),1.36,INK,true)
	beam(ray_spar(p,0,.6),ray_spar(p,0,.6)-v(0,19,0),.81,COPPER)
	var spine := ray_spar(p,0,1)
	for i in 34:
		var next := spine+v(sin(i*.41),-.63,2.03)
		beam(spine,next,1.11-.028*i,TEAL if i%5 else BRASS)
		spine = next

func net_rack(p: Vector3,lot: int):
	# Dry the net in shallow scallops with a weighted foot rope. Each
	# fishing crew keeps a different colour of float on the top rope.
	var paint: String = [RED,BRASS,TEAL,SUN][posmod(lot,4)]
	for s: int in [-1,1]:
		var leg := p+v(5*s,0,0)
		beam(leg,leg+v(0,4.63,0),.16,OAK)
		for k: int in [-1,1]:
			beam(leg+v(0,0,1.2*k),leg+v(0,2.4,0),.089,TAN)
		for j in 3: cyl(leg+v(0,3.87+.17*j,0),.2,.115,INK)
		if s>0:
			market_cart(leg+v(3,0,0),paint)
			herrings(leg+v(3,.96,0))
		else:
			crate(leg-v(2,0,0),1.81,paint)
			gull(leg+v(-2,1.82,0))
	var prev := p+v(-5,4,0)
	for i in 20:
		var next := p+v(-4.5+i*.5,4-.48*sin(PI*(i+1)/20.),0)
		beam(prev,next,.062,TAN)
		beam(prev-v(0,3,0),next-v(0,3,0),.052,INK)
		if i%2==0:
			orb(next,v(.4,.55,.38),paint)
			cyl(next,.207,.13,PEARL,false,Vector3.ZERO,8)
			orb(next-v(0,3,0),Vector3.ONE*.23,GUN)
		for j in 4:
			var a := prev-v(0,.75*j,0)
			var b := next-v(0,.75*j,0)
			beam(a,b-v(0,.75,0),.018,FOAM,false,5)
			beam(b,a-v(0,.75,0),.018,FOAM,false,5)
		prev = next
