@tool
extends "res://district/site.gd"

# Pan surface y=0. The two ramps meet the duct bed at x=+/-152.
const SALT := "ffe6bd@snow_02"
const ROCK := "cf8660@rock_face_03"
const CHALK := "fbecd5@concrete_panels"
const TARMAC := "828490@asphalt_02"
const STEEL := "647487@metal_plate"
const WHITE := "fff4dd"
const GOLD := "ffbb29"
const PAINT := "f35d30"
const INK := "242439"
const OIL := "394358"
const SILVER := "c4d4dc"
const GLASS := "276487"
const WATER := "46b5cc"
const ICE := "80f9ff!"
const LIME := "dfff68!"
const WARM := "ffbc50!"
const RUBBER := "211f29"
const AXLE := Vector3(0,0,PI/2)
const PIPE := Vector3(PI/2,0,0)
const WEST := Vector3(-80,0,-63)
const EAST := Vector3(74,0,63)

func build():
	flight_bounds(Catalog.OVERCHARGE,-30.)
	flight([
		Vector3(55,72.903,-193.3), Vector3(33,57,-119), Vector3(0,40,0),
		Vector3(-90,28,105), Vector3(-201,23,124), Vector3(-277,18,61),
		Vector3(-247,13,-21), Vector3(-115,-15,-21), Vector3(0,-15,-21),
		Vector3(130,-15,-21), Vector3(252,14,-21), Vector3(265,23,82),
		Vector3(160,32,114)
	])
	alternatives = [
		[Vector3(248.3,.903,21), Vector3(156,-15,21), Vector3(50,-15,21),
			Vector3(-50,-15,-21), Vector3(-148,-15,-21), Vector3(-255,14,-21),
			Vector3(-266,25,-108), Vector3(-174,31,-195), Vector3(-62,36,-222),
			Vector3(0,45,-128), Vector3(0,40,0)],
		[Vector3(60,14.903,48.3), Vector3(0,37,0), Vector3(-43,29,-66),
			Vector3(-92,32,-102), Vector3(-132,25,-44), Vector3(-76,23,33),
			Vector3(-6,47,0), Vector3(51,31,-55), Vector3(95,28,-17),
			Vector3(92,35,80)]
	]
	_pan()
	_ranges()
	_ducts()
	_turbine()
	for s in [-1,1]:
		_apron(s)
		_launcher(Vector3(41*s,0,31*s))
		_launcher(Vector3(-125*s,0,65*s))
	_crash_ramp()
	_wreck()
	_recovery()
	_brake_house()
	_laboratory()
	_cable_shop()
	_lab_equipment()
	_outer_pan()
	for s in [-1,1]:
		_incline(s)
	_rocket()
	_dart()
	_gauge()
	_stills()
	_quarry()

func _pan():
	# Salt beyond the apron. Leave the entire central east-west cut open.
	for s in [-1,1]:
		box(Vector3(0,-18,261*s),Vector3(880,36,198),SALT)
		for d in [-1,1]:
			box(Vector3(278*d,-18,102*s),Vector3(324,36,120),SALT)
		box(Vector3(344*s,-18,0),Vector3(192,36,84),SALT)
		box(Vector3(0,-18,102*s),Vector3(232,36,120),TARMAC)
		# Looping taxi marks along both hangar aprons.
		for x in [-109,-40,40,109]:
			box(Vector3(x,.019,98*s),Vector3(.22,.018,110),GOLD,false)
			for k in 10:
				box(Vector3(x+1,.027,(48+11*k)*s),Vector3(.18,.016,4),WHITE,false)
		for x in range(-90,95,12):
			box(Vector3(x,.019,147*s),Vector3(6,.018,.35),WHITE,false)
		for k in 13:
			var ax := float(k*61-366)
			var ridge := Vector3(ax,-10,s*(311+22*sin(k*3.45)))
			if s<0 and absf(ax-55)<65: continue
			rock(ridge,Vector3(120,60+35*cos(k),80),ROCK,true,Vector3(.15,k*.35,.14))
			rock(ridge+Vector3(12,6,-25*s),Vector3(84,26,50),SALT,false)
		for k in 10:
			if k in [4,5]: continue # Keep the cross-field service strip clear.
			var ridge := Vector3((397+12*sin(k))*s,-6,60*k-270)
			rock(ridge,Vector3(71,66+27*sin(k),93),ROCK,true,Vector3(.12,.34,k*.4))
			rock(ridge+Vector3(-18*s,4,9),Vector3(54,26,53),SALT,false)
		# Crust cells only on the exposed playa, clear of the tarmac.
		for i in 9:
			for j in range(2,12):
				var cx := 135+26*i
				var cz := (j-7)*34+17*(i%2)
				if abs(cz)<29 or (abs(cz)<63 and cx<277): continue
				var p := Vector3(cx*s,.01,cz)
				hoop(p,17.1,.092,"d8b98b",PIPE,false,6)
				if (i+j)%3==1:
					cyl(p,16.95,.013,"f5dcb8@snow_02",false,Vector3(0,PI/6,0),6)
		for k in 12:
			var p := Vector3(s*(138+11*k),0,s*(201+30*sin(k)))
			rock(p,Vector3(10,7,12),ROCK)
			for j in 5:
				rock(p+Vector3(j*1.8,0,4*sin(j)),Vector3(3.4,j+1,2),SALT,false,Vector3(.4,j,.24))

func _ducts():
	box(Vector3(0,-33,0),Vector3(304,6,84),STEEL)
	box(Vector3(-128,-1.5,0),Vector3(48,3,84),TARMAC)
	box(Vector3(32,-1.5,0),Vector3(152,3,84),TARMAC)
	plank(Vector3(-104,0,0),Vector3(-44,-30,0),12,1.3,STEEL)
	for side in [-1,1]:
		box(Vector3(-74,-1.5,24*side),Vector3(60,3,36),TARMAC)
		plank(Vector3(-104,.06,5*side),Vector3(-44,-29.94,5*side),.6,.05,ICE,false)
		box(Vector3(-74,.08,6.4*side),Vector3(60,.14,.64),GOLD,false)
		for j in 16:
			box(Vector3(-103+j*3.85,.09,6.4*side),Vector3(1.93,.16,.7),INK,false)
	stop_at("Maintenance incline",Vector3(-106,0,0))
	for s in [-1,1]:
		box(Vector3(130,-1.5,27*s),Vector3(44,3,30),TARMAC)
		plank(Vector3(152*s,-30,0),Vector3(248*s,0,0),84,3,TARMAC)
		for z in [-37,-6,6,37]:
			plank(Vector3(152*s,-29.96,z),Vector3(248*s,.04,z),.41,.04,LIME,false)
		box(Vector3(-128 if s<0 else 78,-16.5,0),Vector3(48 if s<0 else 60,27,2.8),CHALK)
		box(Vector3(0,-15.05,41.8*s),Vector3(304,29.9,.5),STEEL)
		for z in [-38,-34,34,38]:
			beam(Vector3(-151,-6.3,z),Vector3(151,-6.3,z),.95,SILVER)
			for i in range(-144,150,12):
				cyl(Vector3(i,-6.3,z),1.16,.5,PAINT,false,AXLE)
		for x in [-152,152]:
			box(Vector3(x,-2,21*s),Vector3(1.8,2.2,42),OIL)
			box(Vector3(x,-3.2,21*s),Vector3(1.9,.38,41),LIME,false)
			for z in [3,39]:
				box(Vector3(x,-16,z*s),Vector3(1.7,28,2),CHALK)
				box(Vector3(x,-16,(z+(1 if z==3 else -1))*s),Vector3(1.9,26,.25),LIME,false)
		for x in range(-144,150,12):
			box(Vector3(x,-16,40*s),Vector3(.9,28,1.4),OIL,false)
			box(Vector3(x,-15,39.2*s),Vector3(.7,16,.2),ICE,false)
			box(Vector3(x,-3.25,26*s),Vector3(.8,.55,29),OIL,false)
			box(Vector3(x,-3.59,19*s),Vector3(.5,.15,12),ICE,false)
			for z in [7,35]:
				box(Vector3(x,-29.97,z*s),Vector3(8,.044,.5),WATER,false)
			if x< -104 or (x>48 and x<108):
				for y in range(-25,-6,4):
					box(Vector3(x,y,1.5*s),Vector3(8,.17,.3),SILVER,false)
				box(Vector3(x,-14,1.75*s),Vector3(1,21,.65),PAINT,false)
		for x in range(-144,145,24):
			box(Vector3(x,-28,37*s),Vector3(8,4,4),CHALK)
			for j in 9:
				box(Vector3(x-3+j*.75,-28,34.92*s),Vector3(.4,2.6,.2),OIL,false,Vector3(0,0,.23))
		# Inspection curb follows the sides of each open cut.
		for z in [-42,42]:
			box(Vector3(s*200,.45,z),Vector3(94,.9,.9),GOLD)
			for j in 24:
				box(Vector3(s*(154+4*j),.48,z),Vector3(2,.94,.99),INK,false)
	stop_at("Twin intakes",Vector3(-138,-30,21))
	stop_at("Crossover",Vector3(0,-30,0))

func _apron(s: int):
	var tint := "39bfff" if s==1 else "ee473c"
	box(Vector3(0,6,101*s),Vector3(52,12,34),CHALK)
	plank(Vector3(0,0,46*s),Vector3(0,12,84*s),38,1.6,TARMAC)
	plank(Vector3(0,12,118*s),Vector3(0,0,158*s),31,2.1,STEEL)
	for d in [-1,1]:
		var x := float(13.5*d)
		walk_line([Vector3(0,12,96*s),Vector3(x,12,96*s),Vector3(x,12,84*s),
			Vector3(x,0,46*s),Vector3(x,0,19*s),Vector3.ZERO])
		plank(Vector3(d*17,.052,46*s),Vector3(d*17,12.052,84*s),1,.05,tint,false)
		box(Vector3(17*d,12.035,100*s),Vector3(1,.05,32),tint,false)
		for j in 12:
			if j!=5:
				box(Vector3(d*10,12.006,(86+2*j)*s),Vector3(2,.02,.5),GOLD,false,Vector3(0,.42*d*s,0))
			box(Vector3(18*d,12.12*j/12+.18,(46+38*j/12.)*s),Vector3(.8,.29,.6),LIME,false)
		for j in 6:
			plank(Vector3(2*d,.04+2*j,(46+j*38/6.)*s),Vector3(2*d,1.2+2*j,(49.67+j*38/6.)*s),1.4,.035,WHITE,false)
		_windsock(Vector3(24*d,12,86*s))
		_vehicle(Vector3(21*d,12,93*s),s,1.)
		_vehicle(Vector3(21*d,12,104*s),s,1.)
		_sign(Vector3(21*d,16.46,86*s),"SLED   E" if d>0 else "W   CREW",.78,0. if s>0 else PI)
		for z in [54,70,82]:
			crate(Vector3(d*22,0,z*s),2.5,OIL)
			crate(Vector3(d*25,0,z*s),2,GOLD)
		for j in 4:
			box(Vector3(d*26.1,6,(87+8*j)*s),Vector3(1,12,2),STEEL)
			box(Vector3(d*26.12,9,(87+8*j)*s),Vector3(1.1,3,2.1),tint,false)
	if s>0:
		_vehicle(Vector3(-18.8,12,92),s,.21)
		for x in [-20,20]:
			_drum(Vector3(x,12,113),1.75)
	else:
		cyl(Vector3(21,14,-113),3,4,WHITE,true)
		cyl(Vector3(21,14.25,-113),3.045,1.1,PAINT)
		orb(Vector3(21,16,-113),Vector3(6,1.5,6),SILVER)
		beam(Vector3(21,12.2,-115),Vector3(19,12.06,-116.5),.07,WATER)
		beam(Vector3(19,12.06,-116.5),Vector3(16,12.06,-115),.07,WATER)
		_vehicle(Vector3(16,12,-115),s,.21)
		_drum(Vector3(-21,12,-113),1.75)
	stop_at("Tow pens" if s>0 else "Rescue yard",Vector3(0,12,96*s))

func _launcher(p: Vector3):
	channel(p)
	cyl(p+Vector3.UP*.007,6.6,.014,INK,false,Vector3.ZERO,32)
	for r in [3,5,6]:
		hoop(p-Vector3.UP*.062,r,.095,ICE,PIPE,false,24)
	for s in [-1,1]:
		box(p+Vector3(s*7,6,0),Vector3(2,12,9),STEEL)
		for j in 3:
			box(p+Vector3(s*7,3+4*j,0),Vector3(2.14,1.4,9.15),GOLD,false)
			for z in [-1,1]:
				box(p+Vector3(s*7,3+4*j,4.65*z),Vector3(1.6,.4,.15),ICE,false,Vector3(0,0,-s*.52))
		beam(p+Vector3(s*7,12,0),p+Vector3(s*7,20,0),.16,WARM)

func _turbine():
	var hub := Vector3(0,40,0)
	# A continuous bore, scalloped outer shell and 48 bronze guide vanes.
	hoop(hub,30,3.2,CHALK,Vector3.ZERO,true,48)
	for s in [-1,1]:
		hoop(hub+Vector3(0,0,s*4),30,1.1,WHITE,Vector3.ZERO,false,64)
		hoop(hub+Vector3(0,0,s*4),26.55,.45,WARM,Vector3.ZERO,false,64)
		hoop(hub+Vector3(0,0,s*4),33.1,.56,OIL,Vector3.ZERO,false,64)
	for i in 48:
		var t := TAU*i/48.
		var n := Vector3(cos(t),sin(t),0)
		box(hub+31.25*n,Vector3(3.5,4.21,8.4),CHALK if i%6 else GOLD,false,Vector3(0,0,t))

		for s in [-1,1]:
			cyl(hub+31*n+Vector3(0,0,4.6*s),.56,.55,INK,false,PIPE,8)
			cyl(hub+31*n+Vector3(0,0,4.9*s),.29,.24,WHITE,false,PIPE,6)
			if i%6==0:
				box(hub+33*n+Vector3(0,0,4.4*s),Vector3(1.1,3.5,.4),LIME,false,Vector3(0,0,t))
	rotate_detail(hub,Vector3(0,0,.22))
	for i in 48:
		var t := TAU*i/48.
		var n := Vector3(cos(t),sin(t),0)
		box(hub+26.6*n,Vector3(6.2,1.23,6.3),PAINT if i%3==0 else GOLD,false,Vector3(0,0,t+.49))
		for d in [-1,1]:
			box(hub+24*n+Vector3(0,0,2.93*d),Vector3(.55,1.2,.6),WHITE,false,Vector3(0,0,t+.49))
	fixed_detail()
	for s in [-1,1]:
		box(Vector3(30*s,3,0),Vector3(10,6,22),CHALK)
		box(Vector3(30*s,20,0),Vector3(6,28,8),STEEL)
		cyl(Vector3(30*s,37,0),6.5,13,OIL,true,PIPE,24)
		for d in [-1,1]:
			beam(Vector3(33*s,2,12*d),Vector3(30*s,36,4*d),1.9,CHALK,true)
			beam(Vector3(30*s,8,9*d),Vector3(30*s,35,6*d),1.4,PAINT)
			beam(Vector3(27*s,3,10*d),Vector3(27*s,26,4*d),.72,SILVER)
			cyl(Vector3(30*s,37,7*d),5.1,1.2,GOLD,false,PIPE,24)
			cyl(Vector3(30*s,37,7.7*d),2.7,.5,OIL,false,PIPE)
			cyl(Vector3(30*s,37,8*d),1.6,.5,ICE,false,PIPE)
			for i in 8:
				var a := i*PI/4.
				cyl(Vector3(30*s+4*cos(a),37+4*sin(a),7.9*d),.4,.6,INK,false,PIPE,6)
			plank(Vector3(s*30,0,29*d),Vector3(s*30,6,11*d),8,1,STEEL)
			for j in 11:
				box(Vector3(24.95*s,4.3,d*(.5+j)),Vector3(.24,1.4,.55),GOLD,false,Vector3(.25,0,0))
			_drum(Vector3(16*s,0,23*d),1.42)
			crate(Vector3(20*s,0,21*d),1.7,STEEL)
			crate(Vector3(20*s,0,23*d),1.15,PAINT)
			box(Vector3(10*s,.48,35*d),Vector3(4.5,.96,1.8),CHALK)
			box(Vector3(10*s,.65,35*d),Vector3(4.55,.3,1.86),GOLD,false)
			for i in 6:
				box(Vector3((36+11*i)*s,.032,15*d),Vector3(6,.05,.28),WHITE,false)
		cyl(Vector3(s*24,.04,0),.35,.07,ICE)
	for i in 64:
		var a := i*PI/32.
		var p := Vector3(cos(a),0,sin(a))*24
		box(p+Vector3.UP*.025,Vector3(1 if i%4 else 2,.04,1.55),WHITE if i%4 else GOLD,false,Vector3(0,-a,0))
		cyl(p+Vector3.UP*.061,.32,.05,OIL,false,Vector3.ZERO,6)
	hoop(Vector3.UP*.03,22.7,.064,GOLD,PIPE,false,64)
	stop_at("Bearing pit",Vector3.ZERO)

func _windsock(p: Vector3):
	cyl(p+Vector3.UP*4,.09,8,WHITE,true)
	for i in 4:
		cyl(p+Vector3.UP*(1+i*2),.1,.8,PAINT)
	var v := p+Vector3.UP*7.8
	beam(v,v+Vector3(.85,0,0),.045,INK)
	for i in 6:
		cyl(v+Vector3(1.1+i*.62,-i*.11,0),.51-.05*i,.68,PAINT if i%2==0 else WHITE,false,Vector3(0,0,1.39))
	for i in 3:
		beam(v+Vector3(4.3,-.5,.11*i),v+Vector3(5.4,-.9-.2*i,.16*i),.042,PAINT)

func _drum(p: Vector3,r: float):
	var m := p+Vector3.UP*r
	cyl(m,r*.79,r*1.45,RUBBER,true,AXLE)
	for d in [-1,1]:
		var f := m+Vector3(d*.76*r,0,0)
		cyl(f,r,.12*r,GOLD,false,AXLE)
		cyl(f+Vector3(d*.08*r,0,0),r*.37,.14*r,OIL,false,AXLE)
		cyl(f+Vector3(d*.16*r,0,0),r*.15,.05*r,SILVER,false,AXLE)
		for i in 6:
			var a := TAU*i/6
			cyl(f+Vector3(d*.07,sin(a)*.7,cos(a)*.7)*r,.14*r,.05*r,INK,false,AXLE)
	for i in 8:
		cyl(m+Vector3((i-3.5)*r*.17,0,0),r*.813,r*.09,OIL,false,AXLE)

func _vehicle(p: Vector3,s: int,k: float):
	var rescue := s<0
	var tint := PAINT if rescue else "2f8ddb"
	var scale_v := Vector3(k,k,k*s)
	var large := k>.5
	box(p+Vector3(0,.98,0)*k,Vector3(3,1.12,5.7)*k,tint,large)
	box(p+Vector3(0,1.25,0)*k,Vector3(3.08,.22,5.8)*k,WHITE,false)
	box(p+Vector3(0,1.99,-1.22)*scale_v,Vector3(2.59,1.13,1.92)*k,GLASS,large)
	box(p+Vector3(0,2.63,-1.22)*scale_v,Vector3(2.88,.17,2.28)*k,WHITE,false)
	box(p+Vector3(0,2.81,-1.22)*scale_v,Vector3(1.75,.25,.34)*k,WARM,false)
	box(p+Vector3(0,.58,-2.96)*scale_v,Vector3(3.4,.3,.35)*k,INK,false)
	for d in [-1,1]:
		for z in [-1.9,1.75]:
			var axle := p+Vector3(1.42*d,.61,z)*scale_v
			cyl(axle,.615*k,.48*k,RUBBER,false,AXLE)
			cyl(axle+Vector3(.24*k*d,0,0),.39*k,.07*k,SILVER,false,AXLE)
			cyl(axle+Vector3(.29*k*d,0,0),.18*k,.06*k,OIL,false,AXLE,6)
		for z in [-.31,-2.13]:
			box(p+Vector3(1.27*d,2,z)*scale_v,Vector3(.16,1.18,.14)*k,tint,false)
		var mirror := p+Vector3(1.74*d,2,-1.88)*scale_v
		beam(mirror,mirror-Vector3(.45*d,0,0)*k,.04*k,OIL)
		box(mirror,Vector3(.25,.34,.13)*k,INK,false)
		box(p+Vector3(1.16*d,1,-2.88)*scale_v,Vector3(.49,.22,.15)*k,LIME,false)
		box(p+Vector3(1.16*d,1,2.88)*scale_v,Vector3(.49,.22,.15)*k,PAINT,false)
	for i in 4:
		box(p+Vector3(0,.84+.123*i,-2.87)*scale_v,Vector3(1.33,.077,.1)*k,INK,false)
	if rescue:
		box(p+Vector3(0,2,1.33)*scale_v,Vector3(2.8,1.27,2.6)*k,tint,large)
		for d in [-1,1]:
			_drum(p+Vector3(1.22*d,1.47,1.28)*scale_v,.64*k)
		cyl(p+Vector3(0,2.78,1.2)*scale_v,.37*k,.64*k,SILVER)
		beam(p+Vector3(0,3,1.2)*scale_v,p+Vector3(0,3.38,-.6)*scale_v,.15*k,INK)
	else:
		box(p+Vector3(0,1.57,1.2)*scale_v,Vector3(2.45,.28,2.27)*k,OIL,false)
		for d in [-1,1]:
			beam(p+Vector3(d*.82,.74,2.85)*scale_v,p+Vector3(0,.51,4.05)*scale_v,.09*k,GOLD)
		cyl(p+Vector3(0,.51,4.05)*scale_v,.21*k,.22*k,INK)
		sign_text(p+Vector3(0,1.48,-2.93)*scale_v,"07",.28*k,WHITE,PI)

func _crash_ramp():
	var lip := Vector3(55,72,-193)
	box(lip+Vector3(0,-2,-6),Vector3(26,4,12),CHALK)
	plank(Vector3(55,0,-342),lip+Vector3(0,0,-12),26,3.5,TARMAC)
	for d in [-1,1]:
		for x in [1.65,2.33,10.5]:
			var a := Vector3(55+x*d,.05,-342)
			var b := lip+Vector3(x*d,.05,-12)
			plank(a,b,.45,.05,RUBBER if x<10 else GOLD,false)
			plank(b,b+Vector3(0,0,12),.45,.05,RUBBER if x<10 else GOLD,false)
		for i in 7:
			var z := -205-20*i
			var h := 72.-20*i*72/137.
			var p := Vector3(55+d*10,0,z)
			box(p+Vector3.UP*(h*.48),Vector3(4,h*.96,5),CHALK)
			box(p+Vector3.UP*(h*.74),Vector3(4.1,2,5.1),PAINT,false)
			beam(p+Vector3(0,h*.8,0),p+Vector3(0,1,-20),.88,STEEL,true)
			box(p+Vector3.UP*(h+.18),Vector3(1,.35,.6),LIME,false)
		_windsock(lip+Vector3(d*11,0,-3))
		var shoe := lip+Vector3(2.5+.4*d,0,-1.65-.35*d)
		box(shoe+Vector3.UP*.151,Vector3(.19,.18,.42),PAINT,false)
		box(shoe+Vector3(0,.28,-.1),Vector3(.18,.2,.2),WHITE,false)
		for i in 4:
			cyl(shoe+Vector3(0,.055,-.152+i*.1),.049,.16,WATER,false,AXLE)
			box(shoe+Vector3(0,.244,.04+i*.044),Vector3(.15,.018,.015),WHITE,false)
	stop_at("Crash ramp",lip+Vector3(0,0,-3))

func _wreck():
	# Broken dart hangs tail high over the split. Open the cockpit on both sides.
	var tilt := Vector3(0,0,-.56)
	var axis := Vector3.UP.rotated(Vector3.BACK,-.56)
	var pivot := Vector3(130,0,0)
	cyl(pivot+axis*10,5.6,30,WHITE,true,tilt,24,3.58)
	cyl(pivot+axis*25,3.67,5,STEEL,true,tilt,24,3.9)
	cyl(pivot+axis*27.6,3.27,.08,INK,false,tilt)
	cyl(pivot+axis*27.8,1.67,.46,PAINT,false,tilt)
	for j in 18:
		var a := j*TAU/18
		var v := Vector3(cos(a),0,sin(a)).rotated(Vector3.BACK,-.56)
		beam(pivot+axis*23+v*3.65,pivot+axis*27.7+v*3.95,.19,SILVER)
		beam(pivot+axis*27.7+v*3.23,pivot+axis*27.7+v.rotated(axis,.34)*1.6,.28,OIL)
	for i in 4:
		cyl(pivot+axis*(2+i*6),5.2-i*.4,.48,PAINT,false,tilt,24)
	for d in [-1,1]:
		plank(Vector3(131,3,0),Vector3(157,7,47*d),8,1.3,WHITE)
		plank(Vector3(126,2.9,0),Vector3(154,7,47*d),4,1.1,STEEL)
		plank(Vector3(151.5,6.22,37*d),Vector3(157,7.05,47*d),8.13,1.42,PAINT,false)
		plank(Vector3(157,7,46*d),Vector3(161,12,48*d),3,.66,GOLD)
		plank(Vector3(140,18,0),Vector3(154,23,16*d),5,1.05,PAINT)
		plank(Vector3(138,13,0),Vector3(157,32,4*d),5,.9,WHITE)
		var p := Vector3(144,1,24*d)
		cyl(p,3,15,STEEL,true,AXLE)
		for r in [2.99,2.7,2.5]:
			cyl(p+Vector3(-9.3+r*.57,0,0),r,.3,PAINT if r>2.6 else INK,false,AXLE)
		for i in 12:
			var a := i*PI/6
			beam(p+Vector3(-8,0,0),p+Vector3(-8,2.3*cos(a),2.3*sin(a)),.16,SILVER)
		cyl(p+Vector3(-8.3,0,0),.78,1.2,GOLD,false,AXLE)
		for i in 10:
			rock(Vector3(110+i*4,0,12*d),Vector3(4,1.8+3*sin(i)*sin(i),2.4),CHALK,true,Vector3(.3,i,.2))
			beam(Vector3(110+i*4,0,12*d),Vector3(112+i*4,-4-(i%3),9*d),.1,OIL)
	# The lower half has a broad ledge around the pilot's seat.
	cyl(pivot-axis*18,1.1,12,WHITE,true,tilt,24,5.4)
	cyl(pivot-axis*22,2.04,1,PAINT,false,tilt)
	box(Vector3(127,-12,0),Vector3(4,15,6),STEEL,true,tilt)
	var seat := Vector3(117,-9.5,0)
	box(seat+Vector3.DOWN*.4,Vector3(11,.8,11),OIL)
	for d in [-1,1]:
		beam(seat+Vector3(-5,0,4*d),pivot-axis*4+Vector3(0,0,4*d),.24,GOLD)
		beam(seat+Vector3(-5,0,4*d),seat+Vector3(5,0,4*d),.24,SILVER)
		beam(seat+Vector3(-1,0,4*d),seat+Vector3(1,5.8,4*d),.13,INK)
	chair(seat,PI/2,PAINT)
	orb(seat+Vector3(0,.96,0),Vector3(.42,.74,.49),GOLD)
	orb(seat+Vector3(0,1.47,0),Vector3(.49,.49,.49),GOLD)
	orb(seat+Vector3(-.17,1.48,0),Vector3(.27,.2,.45),INK)
	for d in [-1,1]:
		beam(seat+Vector3(0,1.16,.25*d),seat+Vector3(-.56,.94,.32*d),.082,GOLD)
		beam(seat+Vector3(0,.67,.14*d),seat+Vector3(-.52,.53,.14*d),.1,OIL)
		beam(seat+Vector3(-.52,.53,.14*d),seat+Vector3(-.61,.11,.14*d),.09,GOLD)
	desk(seat+Vector3(-1.1,0,0),PI/2,PAINT)
	for i in 6:
		for j in 3:
			box(seat+Vector3(-1.35+j*.23,.826,(i-2.5)*.25),Vector3(.23,.02,.25),WHITE if (i+j)%2 else PAINT,false)
	for i in 3:
		box(seat+Vector3(-1,.864+i*.05,0),Vector3(.24,.05,.24),GOLD if i!=1 else "68954a",false)
	orb(seat+Vector3(-1.23,.935,.32),Vector3(.2,.21,.2),PAINT)
	beam(seat+Vector3(-1.3,0,-.8),seat+Vector3(-1.3,2.2,-.8),.026,SILVER)
	for i in 5:
		for j in 4:
			box(seat+Vector3(-1.3,2.17-j*.14,-.86-i*.14),Vector3(.018,.141,.141),WHITE if (i+j)%2 else INK,false)
	stop_at("Split cockpit",seat+Vector3(0,0,2.5))

func _recovery():
	var net := Vector3(-80,2,-152)
	for d in [-1,1]:
		var post := net+Vector3(d*35,0,0)
		box(post+Vector3.UP*10,Vector3(2,26,2),STEEL)
		box(post+Vector3.UP*21,Vector3(2.3,1.6,2.3),WARM,false)
		for s in [-1,1]:
			beam(post+Vector3.UP*18,post+Vector3(7*d,-1,17*s),.14,INK)
			box(post+Vector3(7*d,-.5,17*s),Vector3(5,3,5),CHALK)
	for i in 15:
		var a := net+Vector3(-35+i*5,0,sin(i*PI/14)*5)
		beam(a,a+Vector3.UP*20,.13,PAINT)
		if i<14:
			for j in 5:
				var h := Vector3.UP*j*5
				beam(a+h,net+h+Vector3(-30+i*5,0,sin((i+1)*PI/14)*5),.13,PAINT)
	var p := net+Vector3(-2.5,7.5,5.2)
	box(p+Vector3(-.6,.4,0),Vector3(1.51,1.51,.1),"dc202f",false,Vector3(0,0,.785))
	beam(p+Vector3(-.6,-.64,0),p+Vector3(-1,-2.64,0),.021,INK)
	box(p+Vector3(.6,.21,0),Vector3(.41,.84,.45),OIL,false)
	box(p+Vector3(.8,-.14,0),Vector3(.81,.26,.45),RUBBER,false)
	beam(p+Vector3(1.5,.46,0),p+Vector3(1.5,-.41,0),.047,SILVER)
	orb(p+Vector3(1.5,-.52,0),Vector3(.3,.42,.13),SILVER)
	for v in [Vector3(-.6,1,0),Vector3(.6,.61,0),Vector3(1.5,.46,0)]:
		beam(p+v,p+v+Vector3.UP*(2.5-v.y),.024,WHITE)
	stop_at("Catch net",net+Vector3(0,-2,8))
	for i in 3:
		var base := Vector3(-173+i*13,0,86+i*11)
		var h := 3.+3*i
		for d in [-1,1]:
			box(base+Vector3(0,h*.5-1,d*9),Vector3(4,h,3),STEEL)
			box(base+Vector3(0,h-.76,d*9),Vector3(7,1.3,4),OIL)
		plank(base+Vector3(0,h,-21),base+Vector3(0,h,21),9,1.2,WHITE)
		for d in [-1,1]:
			box(base+Vector3(0,h-.56,d*19),Vector3(9.16,1.32,4.12),PAINT,false)
			box(base+Vector3(3*d,h+.05,0),Vector3(.2,.09,34),OIL,false)
		for j in 16:
			box(base+Vector3(0,h+.03,-15+j*2),Vector3(8,.04,.06),SILVER,false)
	# Ribbed fuselage left open end to end.
	for i in 8:
		var a := i*PI/4
		box(Vector3(-123+5*cos(a),5+5*sin(a),123),Vector3(.45,4.2,40),WHITE if i%3 else STEEL,true,Vector3(0,0,a))
	for i in 8:
		hoop(Vector3(-123,5,104+i*5),4.71,.15,GOLD,Vector3.ZERO,false,16)
	var toy := Vector3(-147,5.65,108)
	beam(toy, toy+Vector3.UP*2.2,.016,INK)
	orb(toy,Vector3(.51,.57,2.44),GOLD)
	for d in [-1,1]:
		box(toy+Vector3(0,.39*d,-.21),Vector3(3.5,.084,.54),GOLD,false)
		beam(toy+Vector3(1.4*d,-.39,-.21),toy+Vector3(1.4*d,.39,-.21),.04,OIL)
		cyl(toy+Vector3(.31*d,-.63,-.2),.16,.076,RUBBER,false,AXLE)
	box(toy+Vector3(0,0,-1.25),Vector3(.12,1.22,.09),INK,false,Vector3(0,0,.46))
	box(toy+Vector3(0,.22,1),Vector3(.08,.6,.49),PAINT,false)
	stop_at("Wing graveyard",Vector3(-147,0,108))

func _partition(p: Vector3,along_x: bool,span: float,h: float,gap := 0.,opening := 0.,lintel := 2.8,skin := CHALK):
	var axis := Vector3.RIGHT if along_x else Vector3.BACK
	var depth := Vector3.BACK if along_x else Vector3.RIGHT
	var left := gap-opening*.5
	var right := gap+opening*.5
	if opening<=0:
		box(p+Vector3.UP*h*.5,axis*span+depth*.34+Vector3.UP*h,skin)
		box(p+Vector3.UP*.54,axis*span+depth*.38+Vector3.UP*.94,OIL,false)
		return
	for d in [-1,1]:
		var edge := left if d<0 else right
		var width: float = span*.5-edge*d
		var end: Vector3 = p+axis*(edge+d*width*.5)
		box(end+Vector3.UP*h*.5,axis*width+depth*.34+Vector3.UP*h,skin)
		box(end+Vector3.UP*.54,axis*width+depth*.38+Vector3.UP*.94,OIL,false)
		box(p+axis*edge+Vector3.UP*lintel*.5,axis*.16+depth*.47+Vector3.UP*lintel,GOLD,false)
	box(p+axis*gap+Vector3.UP*(h+lintel)*.5,axis*opening+depth*.34+Vector3.UP*(h-lintel),skin)
	box(p+axis*gap+Vector3.UP*lintel,axis*opening+depth*.51+Vector3.UP*.13,ICE,false)

func _sign(p: Vector3,words: String,size_m: float,yaw := 0.):
	box(p,Vector3(size_m*(words.length()*.84+1),1.64*size_m,.1),INK,false,Vector3(0,yaw,0))
	sign_text(p+Vector3.BACK.rotated(Vector3.UP,yaw)*.08,words,size_m,WHITE,yaw)

func _brake_house():
	var p := WEST
	box(p+Vector3(0,.012,0),Vector3(36,.022,30),STEEL,false)
	_partition(p+Vector3(0,0,15),true,36,8,0,8,6)
	_partition(p+Vector3(0,0,-15),true,36,4.4,-12,3)
	for d in [-1,1]:
		_partition(p+Vector3(18*d,0,-9),false,12,4.4)
		_partition(p+Vector3(18*d,0,6),false,18,8,0,8,6)
		_partition(p+Vector3(6*d,0,-9),false,12,4.4,2 if d>0 else -1,1.9 if d>0 else 3)
		_partition(p+Vector3(6*d,0,6),false,18,4.4,0,6,3.6,STEEL)
		for z in [-14,-3,15]:
			box(p+Vector3(18*d,2,z),Vector3(.55,4,.6),PAINT,false)
		_sign(p+Vector3(18.26*d,7,6),"BRAKES   /   07",.77,PI*.5*d)
	# Northern workshop, front press and split service corridor.
	box(p+Vector3(0,4.6,-9),Vector3(36.5,.4,12.5),STEEL)
	for i in 3:
		var x := (i-1)*12
		_partition(p+Vector3(x,0,-3),true,12,4.4,3.6 if i==2 else 0,1.72 if i==2 else 3)
		lamp(p+Vector3(x,4.28,-9))
		_sign(p+Vector3(x,3.54,-2.75),["LOAD","SPLICE","RACK   B"][i],.35)
	for i in 8:
		var a := PI*i/8.
		var b := PI*(i+1)/8.
		var start := p+Vector3(0,8+6*sin(a),6+9*cos(a))
		var end := p+Vector3(0,8+6*sin(b),6+9*cos(b))
		plank(start,end,36.8,.45,STEEL if i%3==0 else CHALK)
		for x in range(-18,19,6):
			var off := Vector3(x,-.61,0)
			beam(start+off,end+off,.22,PAINT)
			if absi(x)==18:
				box((start+end)*.5+Vector3(x,-2.93,0),Vector3(.38,6,absf(end.z-start.z)+.03),GLASS)
	for x in range(-18,19,6):
		beam(p+Vector3(x,7.4,-3),p+Vector3(x,7.4,15),.24,OIL)
		for j in 6:
			beam(p+Vector3(x,7.5,-3+3*j),p+Vector3(x,7.5+5*sin((j+.5)*PI/6),-1.5+3*j),.075,GOLD)
		lamp(p+Vector3(x,7.14,6))
		if abs(x)<18:
			box(p+Vector3(x,5.9,-3),Vector3(6,3.1,.34),GLASS)
	# Blast apron screens the approach from the west. Open ends lead to the ramps.
	box(p+Vector3(-25,3.6,6),Vector3(1.5,7.2,16),CHALK)
	for z in [-1,6,13]:
		box(p+Vector3(-25,3.6,z),Vector3(2.1,7.4,.66),GOLD)
	_sign(p+Vector3(0,7,15.25),"ARRESTOR",.8)
	stop_at("Brake house",p+Vector3(0,0,11))
	stop_at("Starter's hide",p+Vector3(11,0,-8))

func _laboratory():
	var p := EAST
	box(p+Vector3(0,.012,0),Vector3(36,.022,30),CHALK,false)
	for d in [-1,1]:
		_partition(p+Vector3(0,0,15*d),true,36,13.5,-5,14,10,STEEL)
		_sign(p+Vector3(-5,11.8,15.27*d),"FLIGHT   LAB",1.27,0 if d==1 else PI)
		_partition(p+Vector3(18*d,0,0),false,30,13.5,-10,4,3.6)
		for j in 12:
			box(p+Vector3(18.19*d,8.6,-13.75+2.5*j),Vector3(.16,5,2.28),GLASS,false)
			box(p+Vector3(17.81*d,8.6,-13.75+2.5*j),Vector3(.16,5,2.28),GLASS,false)
		for j in 6:
			box(p+Vector3(18.26*d,6.6,-15+6*j),Vector3(.84,13.2,.5),GOLD)
		for x in [-13,3]:
			box(p+Vector3(x,5.25,d*15),Vector3(.8,10.5,1),PAINT)
			for j in 8:
				box(p+Vector3(x,1+1.22*j,d*15),Vector3(.85,.48,1.06),WHITE,false)
	box(p+Vector3(0,13.75,0),Vector3(37,.5,31),STEEL)
	for j in 4:
		var z := -11+6*j
		plank(p+Vector3(0,14,z),p+Vector3(0,16.3,z+5),36,.3,WHITE)
		box(p+Vector3(0,15.05,z+5),Vector3(36,2.1,.28),GLASS)
		for x in range(-18,19,3):
			box(p+Vector3(x,15.13,z+5),Vector3(.17,2.3,.38),GOLD,false)
		for x in [-10,-1,9]:
			lamp(p+Vector3(x,13.33,z),ICE)
	# Four adjacent small rooms facing the full-height test cell.
	for z in [-7,0,8]:
		_partition(p+Vector3(11,0,z),true,14,4,0,3)
	for room in [[-11.,8.],[-3.5,7.],[4.,8.],[11.5,7.]]:
		_partition(p+Vector3(4,0,room[0]),false,room[1],4,0,2.9)
		lamp(p+Vector3(11,3.8,room[0]),ICE)
	box(p+Vector3(11,4.25,0),Vector3(14,.5,30),STEEL)
	_partition(p+Vector3(-12.5,0,7),true,11,4,-4.15,1.82,2.28,STEEL)
	_partition(p+Vector3(-7,0,11),false,8,4,2,1.82,2.28,STEEL)
	box(p+Vector3(-12.5,4.2,11),Vector3(11,.4,8),STEEL)
	lamp(p+Vector3(-12,3.84,11))
	stop_at("Flight test lab",p+Vector3(0,0,-11))
	stop_at("Rejected flights",p+Vector3(-12,0,11))
	stop_at("Lab roof",p+Vector3(-14,14,-14))

func _dial(p: Vector3,needle: float,rad: float):
	cyl(p,rad,.11,INK,false,PIPE,24)
	cyl(p+Vector3.BACK*.07,rad*.87,.05,WHITE,false,PIPE,24)
	for i in 11:
		var a := PI*(i*.13-.15)
		box(p+Vector3(rad*.7*cos(a),rad*.7*sin(a),.102),Vector3(rad*.14,rad*.034,.014),INK if i>=2 else PAINT,false,Vector3(0,0,a))
	beam(p+Vector3.BACK*.13,p+Vector3(cos(needle)*rad*.66,sin(needle)*rad*.66,.13),rad*.042,PAINT)
	cyl(p+Vector3.BACK*.156,rad*.09,.042,INK,false,PIPE)

func _bench(p: Vector3):
	desk(p,0,SILVER)
	for j in 4:
		cyl(p+Vector3(-.68+j*.17,.925,-.26),.067,.23,WHITE)
		cyl(p+Vector3(-.68+j*.17,.96,-.26),.071,.074,[GOLD,PAINT,WATER,OIL][j])
		cyl(p+Vector3(-.68+j*.17,1.06,-.26),.054,.05,INK)
	box(p+Vector3(.49,.823,-.02),Vector3(.57,.022,.38),WHITE,false)
	for j in 6:
		box(p+Vector3(.49,.835,.05-j*.034),Vector3(.41,.008,.009),GLASS,false)
	beam(p+Vector3(.34,.85,.11),p+Vector3(.68,.85,.147),.015,GOLD)

func _cable_shop():
	var p := WEST
	_drum(p+Vector3(-12,0,1),2.45)
	for x in [-14,-10]:
		for z in [-.95,2.95]:
			box(p+Vector3(x,.23,z),Vector3(.6,.45,1),GOLD,false,Vector3(.32,0,0))
	var cable := [Vector3(-12,.16,2),Vector3(-9,.11,3.8),Vector3(-6,.11,4),Vector3(-3,.11,3),Vector3(-1,.11,3.4)]
	for i in range(1,cable.size()):
		beam(p+cable[i-1],p+cable[i],.094,RUBBER)
	for i in 8:
		beam(p+cable[-1],p+Vector3(.43+.27*cos(i),.07+.2*absf(sin(i)),3.4+sin(i)*.29),.024,SILVER)
	for i in 3:
		crate(p+Vector3(-16+i*1.65,0,12.5),1.5,STEEL)
	crate(p+Vector3(-14.35,1.5,12.5),1.5,GOLD)
	# Recording cabinet. The little pen plotter draws a cat with closed eyes.
	box(p+Vector3(-15,1.55,-14.4),Vector3(3,3.1,.7),GLASS)
	for i in 2:
		_dial(p+Vector3(-15.65+i*1.3,2.41,-14),.88+i*1.12,.54)
		for j in 6:
			box(p+Vector3(-16.11+j*.19+i*1.3,1.66,-14),Vector3(.09,.16,.18),WARM if j%3 else ICE,false)
	desk(p+Vector3(-15,0,-13.52),0,OIL)
	chair(p+Vector3(-15.91,0,-12.45),-.38,PAINT)
	var sheet := p+Vector3(-14.84,1.18,-13.88)
	box(sheet,Vector3(1.36,.77,.025),WHITE,false)
	for i in range(-6,7):
		box(sheet+Vector3(i*.1,0,.014),Vector3(.006,.73,.005),SILVER,false)
	for i in range(-3,4):
		box(sheet+Vector3(0,i*.1,.014),Vector3(1.34,.006,.005),SILVER,false)
	var trace := [Vector2(-.66,-.19),Vector2(-.6,.02),Vector2(-.52,-.19),Vector2(-.44,.05),Vector2(-.38,-.19),Vector2(-.37,.2),Vector2(-.19,.058),Vector2(.14,.058),Vector2(.32,.22),Vector2(.37,-.16),Vector2(.25,-.23),Vector2(-.24,-.23),Vector2(-.38,-.19)]
	for i in range(1,trace.size()):
		var a: Vector2 = trace[i-1]
		var b: Vector2 = trace[i]
		beam(sheet+Vector3(a.x,a.y,.026),sheet+Vector3(b.x,b.y,.026),.012,GLASS)
	for d in [-1,1]:
		for j in [-1,1]:
			beam(sheet+Vector3(.16*d,-.074,.026),sheet+Vector3(.16*d+.073*j,-.04,.026),.012,INK)
			beam(sheet+Vector3(.23*d,-.12,.026),sheet+Vector3(.48*d,-.12+j*.044,.026),.008,INK)
		beam(sheet+Vector3(0,-.15,.026),sheet+Vector3(d*.047,-.172,.026),.01,INK)
	cyl(sheet+Vector3(0,-.327,.49),.074,1.26,WHITE,false,AXLE)
	box(sheet+Vector3(0,-.355,.26),Vector3(1.3,.014,.55),WHITE,false)
	console_panel(p+Vector3(-8,0,-13.67))
	chair(p+Vector3(-8,0,-12.43))
	for i in 3:
		locker(p+Vector3(-17.34,0,-7+i),PI/2,STEEL)
	_bench(p+Vector3(0,0,-13.8))
	var vice := p+Vector3(-.38,.88,-13.59)
	box(vice,Vector3(.47,.14,.3),GLASS,false)
	for d in [-1,1]:
		box(vice+Vector3(.09*d,.1,0),Vector3(.09,.2,.27),GLASS,false)
		box(vice+Vector3(.09*d,.192,0),Vector3(.098,.06,.29),SILVER,false)
	beam(vice+Vector3(-.31,0,0),vice+Vector3(.32,0,0),.048,SILVER)
	beam(vice+Vector3(-.3,-.13,0),vice+Vector3(-.3,.2,0),.021,INK)
	var bin := p+Vector3(1.86,.64,-13.53)
	cyl(bin,.51,1,OIL,true)
	cyl(bin+Vector3.UP*.49,.52,.08,GOLD)
	for j in 8:
		var a := PI*j/4
		var off := Vector3(.36*cos(a),.54,.36*sin(a))
		beam(bin+off,bin+off*1.5,.047,SILVER)
		cyl(bin+Vector3(off.x,-.51,off.z),.115,.093,RUBBER,false,AXLE)
	for i in 3:
		_drum(p+Vector3(-4+i*1.26,0,-5),.59)
	# Hydraulic test jig. Aisles pass on both sides, between the operator and load.
	box(p+Vector3(0,.53,1),Vector3(9,1.06,2.6),STEEL)
	for d in [-1,1]:
		cyl(p+Vector3(d*3.05,1.82,1),.81,2.67,PAINT,true,AXLE)
		cyl(p+Vector3(d*1.18,1.82,1),.37,1.24,SILVER,false,AXLE)
		for i in 4:
			cyl(p+Vector3(d*(2+i*.71),1.82,1),.85,.14,INK,false,AXLE)
		box(p+Vector3(.46*d,1.83,1),Vector3(.24,1.25,1.3),GOLD,false)
		for i in 16:
			box(p+Vector3(-4.15+.55*i,.68,1+d*1.33),Vector3(.26,.68,.05),GOLD,false,Vector3(0,0,.38))
		# Perforated guard along the rear aisle.
		beam(p+Vector3(d*4.55,0,-.67),p+Vector3(d*4.55,3,-.67),.08,GOLD)
	for i in 22:
		beam(p+Vector3(-4.47+i*.42,.32,-.67),p+Vector3(-4.47+i*.42,2.9,-.67),.017,INK)
	for i in 9:
		beam(p+Vector3(-4.55,.44+i*.32,-.67),p+Vector3(4.55,.44+i*.32,-.67),.017,INK)
	cyl(p+Vector3(0,1.85,1),.22,1.4,INK)
	# Release storage leaves a narrow return between the leaning rack and den.
	var rack := p+Vector3(14.9,0,-.62)
	for d in [-1,1]:
		box(rack+Vector3(2.1*d,1.47,0),Vector3(.2,2.94,.5),STEEL)
	for i in 2:
		box(rack+Vector3(0,1.3+1.25*i,0),Vector3(4.4,.15,.3),GOLD,false)
		for j in 7:
			var hook := rack+Vector3(1.8-j*.6,.91+1.25*i,.16)
			hoop(hook,.23,.045,SILVER,Vector3.ZERO,false,12)
			beam(hook+Vector3(0,.18,0),hook+Vector3(0,.42,0),.04,INK)
	for i in 4:
		locker(p+Vector3(9+i*.9,0,14.41),PI,OIL)
	_drum(p+Vector3(15,0,12),1.65)
	# The race official kept an old optical instrument and a portable radio.
	var den := p+Vector3(12,0,-13.5)
	desk(den,0,GLASS)
	chair(den+Vector3(.32,0,1.14),.29,GOLD)
	_dial(den+Vector3(0,1.97,-1.22),PI*.5,.51)
	box(den+Vector3(-.47,1.05,0),Vector3(.71,.48,.31),PAINT,false)
	for i in 9:
		box(den+Vector3(-.77+i*.043,1.05,.17),Vector3(.02,.34,.02),INK,false)
	for i in 2:
		cyl(den+Vector3(-.25,.97+i*.18,.18),.066,.05,WHITE,false,PIPE)
	beam(den+Vector3(-.28,1.28,0),den+Vector3(.27,1.95,0),.017,INK)
	cyl(den+Vector3(.51,3.6,0),.115,4.75,OIL)
	cyl(den+Vector3(.51,1.31,.23),.12,.55,GOLD,false,PIPE)
	cyl(den+Vector3(.51,5.96,-.28),.14,.71,PAINT,false,PIPE)
	crate(p+Vector3(8,0,-13),1.51,OIL)
	crate(p+Vector3(9.4,0,-13),1,GOLD)
	stop_at("Load booth",p+Vector3(-12,0,-10))
	stop_at("Splice room",p+Vector3(0,0,-8))
	stop_at("Release store",p+Vector3(11,0,6))

func _lab_equipment():
	var p := EAST
	# Wash grate and looping hose in the dust lock.
	for i in 4:
		locker(p+Vector3(6+i*.9,0,-14.43),0,GLASS)
		box(p+Vector3(6+i*.9,.12,-13.48),Vector3(.66,.23,.64),INK,false)
		for j in 7:
			box(p+Vector3(5.74+i*.9+j*.085,.29,-13.48),Vector3(.04,.17,.61),GOLD,false)
	for j in 18:
		box(p+Vector3(12+j*.29,.045,-10.5),Vector3(.16,.035,3),OIL,false)
	for i in 5:
		hoop(p+Vector3(14.5,1.45,-14.61+i*.087),.67,.048,WATER,Vector3.ZERO,false,16)
	beam(p+Vector3(15.15,1.45,-14.27),p+Vector3(15.12,.15,-12.9),.05,WATER)
	cyl(p+Vector3(15,.13,-12.65),.093,.61,SILVER,false,PIPE)
	# Sensor rig and circular magnifying glass.
	for x in [7,14.5]:
		_bench(p+Vector3(x,0,-6.19))
		chair(p+Vector3(x+.28,0,-5.07),-.14,WATER)
	var rig := p+Vector3(7,1.11,-6.09)
	for d in [-1,1]:
		box(rig+Vector3(.38*d,-.18,0),Vector3(.06,.29,.19),INK,false)
	cyl(rig,.089,.81,PAINT,false,AXLE)
	cyl(rig+Vector3(-.57,0,0),.039,.53,SILVER,false,AXLE)
	var lens := rig+Vector3(.42,.28,.21)
	beam(lens+Vector3(.18,-.12,0),lens+Vector3(.29,-.57,0),.035,OIL)
	hoop(lens,.23,.027,GOLD,Vector3.ZERO,false,20)
	cyl(p+Vector3(17,1,-3.72),.49,2,SILVER,true)
	_dial(p+Vector3(17,1.34,-3.19),1.35,.25)
	for i in 4:
		var room_z: float = [-11.,-3.5,4.,11.5][i]
		_sign(p+Vector3(3.75,3.43,room_z),["CLEAN","PITOT","DATA","MESS"][i],.43,-PI/2)
	for i in 3:
		var bay := p+Vector3(17,0,1.8+i*1.89)
		console_panel(bay,-PI/2,OIL)
		chair(bay+Vector3(-1.29,0,0),-PI/2+i*.14,GLASS)
		console_panel(p+Vector3(6,0,1.81+i*1.89),PI/2,STEEL)
		chair(p+Vector3(7.08,0,1.81+i*1.89),PI/2,GOLD)
	# Crew canteen with three different chairs, an enamel kettle and the butter diorama.
	var meal := p+Vector3(12.7,0,11.63)
	desk(meal,0,"ce8355")
	chair(meal+Vector3(-.34,0,1),.2,GLASS)
	chair(meal+Vector3(.41,0,-.96),PI-.21,PAINT)
	chair(meal+Vector3(1.41,0,.13),PI*.5,GOLD)
	for d in [-1,1]:
		var cup := meal+Vector3(.61*d,.94,.18*d)
		cyl(cup,.105,.25,WHITE)
		cyl(cup+Vector3.UP*.128,.085,.01,RUBBER)
		hoop(cup+Vector3(.116*d,0,0),.071,.016,WHITE,Vector3.ZERO,false,12)
	var pan := meal+Vector3.UP*.842
	box(pan,Vector3(.88,.055,.59),OIL,false)
	box(pan+Vector3(0,.076,0),Vector3(.78,.09,.22),"ffdd64",false)
	for i in 6:
		box(pan+Vector3(-.31+i*.125,.125,0),Vector3(.073,.015,.024),WHITE,false)
	hoop(pan+Vector3(0,.331,0),.22,.054,"ae6227",Vector3(0,PI/2,0),false,20)
	hoop(pan+Vector3(.032,.331,0),.22,.036,"f4bc64",Vector3(0,PI/2,0),false,20)
	var range_top := p+Vector3(7,0,13.91)
	desk(range_top,PI,STEEL)
	orb(range_top+Vector3(0,1.05,0),Vector3(.48,.44,.48),PAINT)
	cyl(range_top+Vector3(0,1.26,0),.15,.055,INK)
	hoop(range_top+Vector3(0,1.29,0),.23,.038,INK,Vector3.ZERO,false,16)
	beam(range_top+Vector3(.16,1.03,0),range_top+Vector3(.39,1.27,0),.066,SILVER)
	for i in 2:
		locker(p+Vector3(17.37,0,13-i*.93),-PI/2,OIL)
	# Isolated shaker, spare nose and overhead rail crane.
	var bed := p+Vector3(-7,0,-2)
	for d in [-1,1]:
		box(bed+Vector3(2.75*d,.52,0),Vector3(1.46,1.04,12),STEEL)
		for j in 5:
			var pad := bed+Vector3(2.75*d,1.34,-5+j*2.5)
			cyl(pad,.6,.61,RUBBER)
			for k in 4:
				cyl(pad+Vector3.UP*(.16*k-.23),.63,.08,SILVER)
		box(bed+Vector3(4.72*d,.05,0),Vector3(.24,.028,15),GOLD,false)
		beam(bed+Vector3(2.7*d,12,-12),bed+Vector3(2.7*d,12,16),.25,OIL)
	box(bed+Vector3.UP*1.88,Vector3(7,.5,12),GOLD)
	cyl(bed+Vector3.UP*4.8,2.66,10,WHITE,true,PIPE,24,.18)
	cyl(bed+Vector3(0,4.8,-4.42),2.57,1.02,PAINT,false,PIPE,24,2.29)
	cyl(bed+Vector3(0,4.8,4),.46,1.31,INK,false,PIPE,24,.15)
	for i in 5:
		cyl(bed+Vector3(0,4.8,-3.22+i*1.12),2.27-i*.276,.081,SILVER,false,PIPE,24)
	box(bed+Vector3(0,11.72,3),Vector3(7.5,.6,2),GOLD)
	for d in [-1,1]:
		beam(bed+Vector3(.5*d,11.55,3),bed+Vector3(.19*d,8.34,3),.046,INK)
	cyl(bed+Vector3(0,8.33,3),.47,.48,PAINT,false,PIPE)
	hoop(bed+Vector3(0,7.46,3),.48,.099,OIL,Vector3.ZERO,false,14)
	for i in 4:
		crate(p+Vector3(-16,0,-4+i*1.74),1.52,STEEL if i%2 else GOLD)
	# The service fan faces the bay. A gap at either end of the racks remains clear.
	var fan := p+Vector3(-10.4,2.25,6.72)
	cyl(fan,1.42,.21,INK,false,PIPE,24)
	rotate_detail(fan,Vector3(0,0,-1.55))
	for i in 10:
		var a := TAU*i/10.
		box(fan+Vector3(.78*cos(a),.78*sin(a),-.12),Vector3(1.1,.28,.07),SILVER,false,Vector3(0,0,a+.45))
	fixed_detail()
	cyl(fan+Vector3(0,0,-.18),.38,.16,GOLD,false,PIPE)
	for r in [1.05,1.39]:
		hoop(fan+Vector3(0,0,-.25),r,.035,STEEL,Vector3.ZERO,false,24)
	for d in [-1,1]:
		var rack := p+Vector3(-12.5,0,11+d*2.76)
		box(rack+Vector3.UP*1.47,Vector3(6.66,2.94,.67),OIL)
		for i in 4:
			box(rack+Vector3(0,.11+.69*i,0),Vector3(6.7,.07,.76),WHITE,false)
			for j in 10:
				var reel := rack+Vector3(-2.88+.64*j,.48+.69*i,-.4*d)
				cyl(reel,.29,.22,PAINT if (i+j)%7==0 else SILVER,false,PIPE,12)
				cyl(reel+Vector3(0,0,-.12*d),.125,.04,INK,false,PIPE)
				box(reel+Vector3(0,.18,-.13*d),Vector3(.26,.066,.05),GOLD,false)
	_sign(p+Vector3(-12.5,3.38,14.72),"NO   RELEASE",.39,PI)
	stop_at("Sensor bench",p+Vector3(10,0,-3.5))
	stop_at("Shaker bed",p+Vector3(-1,0,-2))
	stop_at("Night mess",p+Vector3(10,0,12))

func _ground_crew(s: int):
	# Wheel chocks, parking bays, service air, work stands and a braided air hose.
	for d in [-1,1]:
		for z in [93,104]:
			var p := Vector3(d*21,12,s*z)
			for j in [-1,1]:
				box(p+Vector3(j*2.61,.025,0),Vector3(.16,.04,9.5),WHITE,false)
				for k in [-1,1]:
					box(p+Vector3(j*1.47,.11,k*2.27),Vector3(.5,.24,.28),GOLD,false,Vector3(k*.41,0,0))
			for j in 8:
				box(p+Vector3(3.32*d,.022,j-3.5),Vector3(1.14,.036,.33),PAINT,false,Vector3(0,.58,0))
		var post := Vector3(d*16,12,87*s)
		box(post+Vector3.UP*.68,Vector3(.93,1.36,.95),OIL)
		for j in 4:
			box(post+Vector3.UP*(.23+.3*j),Vector3(.98,.095,.98),GOLD,false)
		_dial(post+Vector3(0,1.02,.48),.88,.25)
		for i in 3:
			cyl(post+Vector3(.25*i-.25,1.46,0),.09,.18,PAINT)
		var old := post+Vector3(.35*d,.88,0)
		for j in 14:
			var v := post+Vector3((.65+j*.18)*d,.069+.81*exp(-j),s*(j*.23+.45*sin(j*.8)))
			beam(old,v,.05,WATER)
			old = v
		for j in 5:
			var cone := Vector3(d*14.9,12,(101+2*j)*s)
			box(cone+Vector3.UP*.04,Vector3(.43,.08,.43),RUBBER,false)
			cyl(cone+Vector3.UP*.38,.19,.62,PAINT,false,Vector3.ZERO,8,.047)
			cyl(cone+Vector3.UP*.44,.123,.16,WHITE,false,Vector3.ZERO,8,.082)
		# Redundant aerial gantry makes the launch deck legible from behind.
		box(Vector3(23*d,17.8,s*111),Vector3(1,11.6,1),STEEL)
		for j in 8:
			box(Vector3(23*d,13+1.4*j,s*111),Vector3(1.07,.6,1.07),PAINT,false)
		for j in 3:
			box(Vector3((20+j*1.8)*d,23.52,s*111),Vector3(1.6,1.1,.88),OIL,false)
			box(Vector3((20+j*1.8)*d,23.52,s*110.5),Vector3(1.31,.86,.22),WARM,false)
		box(Vector3(21.75*d,22.82,s*111),Vector3(6,.41,.62),STEEL,false)
		for j in 9:
			var dz := 48+4*j
			var h := (dz-46)*12./38
			box(Vector3(18*d,h*.5,dz*s),Vector3(2,h,1.3),STEEL,false)
			box(Vector3(18*d,h-.72,dz*s),Vector3(2.2,.56,1.45),GOLD,false)
		for j in 6:
			box(Vector3(18*d,.042,s*(4+7*j)),Vector3(.17,.063,4.8),WHITE,false)

func _radar(p: Vector3,k: float):
	# Fixed concrete pintle, rotating truss reflector and receiver.
	cyl(p+Vector3.UP*6*k,6*k,12*k,CHALK,true,Vector3.ZERO,10,3.6*k)
	for i in 4:
		cyl(p+Vector3.UP*(1.5+i*3)*k,(5.83-.6*i)*k,.81*k,PAINT)
	cyl(p+Vector3.UP*12*k,3.93*k,2.6*k,STEEL)
	var centre := p+Vector3.UP*17*k
	rotate_detail(centre,Vector3(0,.19/k,0))
	box(centre-Vector3.UP*2*k,Vector3(6,5,3)*k,OIL,false)
	var tilt := Vector3(.87,0,0)
	var n := Vector3.UP.rotated(Vector3.RIGHT,.87)
	var focus := centre+13*k*n
	cyl(centre,3*k,1.22*k,GOLD,false,tilt)
	for i in 18:
		var a := i*TAU/18
		var u := Vector3(cos(a),0,sin(a)).rotated(Vector3.RIGHT,.87)
		var bend := centre+(u*7+n*.9)*k
		var rim := centre+(u*12+n*3.8)*k
		var ang := n.cross(u)
		var frame := Basis(u,n,-ang)
		box((bend+rim)*.5,Vector3(5.94,.41,3.42)*k,WHITE,false,(frame*Basis(Vector3.BACK,.526)).get_euler())
		box((bend+centre)*.5,Vector3(7.28,.43,2.42)*k,SILVER,false,(frame*Basis(Vector3.BACK,.13)).get_euler())
		beam(centre-n*k,rim,.122*k,OIL)
		if i%3==0:
			beam(rim,focus,.13*k,STEEL)
	hoop(centre+3.8*k*n,12*k,.33*k,GOLD,Vector3(.87+PI/2,0,0),false,18)
	cyl(focus,1.13*k,2.7*k,PAINT,false,tilt)
	orb(focus+n*1.5*k,Vector3.ONE*1.55*k,WARM)
	fixed_detail()

func _ranges():
	for s in [-1,1]:
		_ground_crew(s)
		for j in 5:
			_radar(Vector3((124+37*j)*s,0,(-164-35*sin(j*1.47))*s),1.37-.096*j)
		for j in 4:
			_radar(Vector3((312+14*sin(j))*s,0,(j*57-86)*s),.84+.12*j)
		# Crystalline fans weathered out of the playa, with a second sawtooth ridge.
		for j in 30:
			var a := TAU*j/30.
			var p := Vector3(311*cos(a),.1,255*sin(a))
			if s<0: p = Vector3(363*cos(a+.07),-.3,290*sin(a+.07))
			if p.z < -180 and p.x>20 and p.x<96: continue
			if absf(p.z)<49: continue
			if p.x< -195 and p.x> -295 and absf(p.z)<136: continue
			for i in 7:
				var h := (8.+5*cos(i*2.8+j*1.3)+i)*(1. if s>0 else 2.24)
				var start := p+Vector3(13*cos(i),0,16*sin(i*2))
				var axis := Vector3(.55*cos(i+j),1,.42*sin(i+j)).normalized()
				var pose := Basis(Quaternion(Vector3.UP,axis)).get_euler()
				cyl(start+axis*h*.28,h*.41,h,SALT if i%3 else ROCK,i==4,pose,5,.94)
				cyl(start+axis*h*.63,h*.19,h*.39,WHITE,false,pose,5,.42)
		for x in [-15,15]:
			for i in 22:
				var p := Vector3(x,.1,(159+5*i)*s)
				box(p,Vector3(.86,.2,1.56),INK,false)
				box(p+Vector3.UP*.13,Vector3(.6,.13,1.2),LIME,false)
		for i in 10:
			box(Vector3(0,.14,(167+10*i)*s),Vector3(.72,.08,6),WHITE,false)
			box(Vector3(-11+i*2.44,.14,170*s),Vector3(1.6,.085,12),WHITE,false)
		box(Vector3(0,.05,213*s),Vector3(32,.1,106),TARMAC,false)
		for d in [-1,1]:
			for i in 4:
				var tank := Vector3((52+14*i)*d,0,106*s)
				cyl(tank+Vector3.UP*5.5,5.55,11,WHITE,true,Vector3.ZERO,24)
				orb(tank+Vector3.UP*11,Vector3(11.1,3.8,11.1),SILVER)
				for y in [1,7,10]:
					cyl(tank+Vector3.UP*y,5.66,.86,PAINT if y==7 else OIL,false,Vector3.ZERO,24)
				for k in 12:
					box(tank+Vector3(0,.46+.83*k,5.65),Vector3(1.55,.1,.21),STEEL,false)
				for u in [-1,1]:
					box(tank+Vector3(.74*u,6,5.65),Vector3(.12,12,.18),GOLD,false)
				if i<3:
					beam(tank+Vector3.UP*3,tank+Vector3(14*d,3,0),.6,PAINT)

# The cross-field road runs out of the two ducts. Salt on both sides of
# the old perimeter lets a pilot descend anywhere between the work sites.
func _outer_pan():
	for s in [-1,1]:
		box(Vector3((HORIZON+440)*.5*s,-18,0),Vector3(HORIZON-440,36,2*HORIZON),SALT)
		box(Vector3(0,-18,(HORIZON+360)*.5*s),Vector3(880,36,HORIZON-360),SALT)
		var a := Vector3(248*s,0,0)
		var b := Vector3(610*s,0,0)
		var c := Vector3(s*500,0,-s*420)
		walk_line([Vector3(0,-30,21*s),Vector3(152*s,-30,21*s),Vector3(248*s,0,21*s),
			Vector3(258*s,0,21*s),Vector3(258*s,0,0)])
		walk_line([a,b])
		walk_line([Vector3(500*s,0,0),c])
		stop_at("East test line" if s>0 else "West fuel train",Vector3(500*s,0,0))
		# Flush road markings around the collector and quarry approaches.
		for route in [[a,b],[Vector3(500*s,0,0),c],[Vector3(500*s,0,0),Vector3(500*s,0,420*s)]]:
			var u: Vector3 = route[0]
			var v: Vector3 = route[1]
			var across := u.direction_to(v).cross(Vector3.UP)
			# Seat each finish in the one beneath so its footprint can be
			# removed from the backing without leaving a gap at the edges.
			plank(u+.007*Vector3.UP,v+.007*Vector3.UP,18,.007,TARMAC,false)
			for d in [-1,1]:
				var off: Vector3 = across*8*d + .014*Vector3.UP
				plank(u+off,v+off,.27,.007,GOLD,false)
				var n := int(u.distance_to(v)/12)
				for i in n:
					var p: Vector3 = u.lerp(v,(i+.5)/n)+off+across*1.75*d
					box(p+Vector3.UP*.14,Vector3(1.08,.28,1.08),OIL,false)
					box(p+Vector3.UP*.345,Vector3(.84,.14,.84),LIME if i%5==0 else WHITE,false)
					if d==1:
						var mid := u.lerp(v,(i+.5)/n)+.016*Vector3.UP
						plank(mid,mid+u.direction_to(v)*5,.29,.009,WHITE,false)
		for i in 31:
			var p := Vector3(-600+i*40,-4,493*s)
			rock(p,Vector3(57,32+27*sin(i*1.4),47),ROCK,false,Vector3(.14,i,.16))
			for j in 6:
				var h := 5.+4.*cos(i+j)+j*1.7
				var q := p+Vector3(-18+j*7,h*.45,(-13-8*sin(j))*s)
				cyl(q,h*.55,h*1.6,SALT,false,Vector3(.15,j,.23),6,h*.1)
				cyl(q+Vector3(0,h*.47,0),h*.27,h*.8,WHITE,false,Vector3(.15,j,.23),6,.44)
		for i in range(-10,11):
			if abs(i)<2: continue
			var p := Vector3(624*s,0,i*43)
			rock(p,Vector3(44,17+15*sin(i*2.5),54),ROCK,false)
			for j in 7:
				rock(p+Vector3(s*(-9-j*2),1,12*sin(j)),Vector3(10,5+j,9),SALT,false,Vector3(.3,i,.63))
		# Signal boards at the cut in the old ridge face the runway.
		for d in [-1,1]:
			var p := Vector3(404*s,0,d*23)
			for i in [-1,1]:
				box(p+Vector3(0,4.5,i*7),Vector3(1,9,1),OIL)
			_sign(p+Vector3(0,8,0),"SLED  /  08" if s>0 else "CREW  /  05",1.6,-s*PI*.5)
			_windsock(p+Vector3(2*s,0,5*d))
	# The two trains sit outside the approach to the channel.
	for i in 4:
		var p := Vector3(-555,0,47+i*29)
		_carriage(p,false)
		_carriage(Vector3(555,0,-47-i*29),true)
		for d in [-1,1]:
			var rail := Vector3(555*d,0,-90*d)
			if i==0:
				for j in range(-22,23):
					box(rail+Vector3(0,.11,3*j),Vector3(8,.22,.52),OIL,false)
					for x in [-1,1]:
						box(rail+Vector3(2.4*x,.26,3*j),Vector3(.71,.16,.69),GOLD,false)
				for x in [-1,1]:
					box(rail+Vector3(2.4*x,.4,0),Vector3(.34,.25,134),SILVER,false)
			_vehicle(Vector3(530*d,0,-(42+i*29)*d),d,1.)
			_drum(Vector3(538*d,0,-(48+i*29)*d),2.4)

func _carriage(p: Vector3, bogie: bool):
	box(p+Vector3(0,3,0),Vector3(7,1,26),STEEL)
	for s in [-1,1]:
		box(p+Vector3(3.57*s,3,0),Vector3(.17,.58,26),GOLD,false)
		for z in [-10,-7,7,10]:
			var a := p+Vector3(s*2.4,1.57,z)
			cyl(a,1.05,.58,RUBBER,false,AXLE)
			cyl(a+Vector3.RIGHT*s*.33,.76,.22,SILVER,false,AXLE)
			cyl(a+Vector3.RIGHT*s*.49,.36,.2,INK,false,AXLE)
			for j in 8:
				var t := TAU*j/8.
				cyl(a+Vector3(s*.47,.55*sin(t),.55*cos(t)),.08,.08,OIL,false,AXLE,6)
		if bogie:
			for z in [-8,8]:
				box(p+Vector3(2.4*s,5,z),Vector3(1.25,3.3,5),PAINT)
				box(p+Vector3(2.4*s,6.6,z),Vector3(1.53,.44,5.2),RUBBER)
				for j in 7:
					cyl(p+Vector3(3.08*s,5,z-2+j*.67),.22,.24,SILVER,false,AXLE,8)
	if bogie:
		for j in 4:
			_drum(p+Vector3(0,5.5,-9+j*6),2.)
	else:
		cyl(p+Vector3.UP*7,3.5,19,WHITE,true,PIPE,24)
		for s in [-1,1]:
			orb(p+Vector3(0,7,s*9.5),Vector3(7,7,5),SILVER)
			for z in [4,8]:
				cyl(p+Vector3(0,7,s*z),3.6,.74,WATER,false,PIPE,24)
			for i in 14:
				box(p+Vector3(s*3.54,3.8+i*.47,0),Vector3(.27,.1,1.54),OIL,false)
			for z in [-.8,.8]:
				box(p+Vector3(3.54*s,7,z),Vector3(.18,7,.18),GOLD,false)
		cyl(p+Vector3.UP*10.7,1.5,.64,INK)
		cyl(p+Vector3.UP*11.05,1.62,.21,PAINT)

const EAST_LINE := ["Inspection","Brake shoes","Wheel lathe","Pressure rack","Cable loft","Wing jig","Recorder shop","Weather perch","Aircraft cradle"]
const WEST_LINE := ["Pump shelter","Valve shop","Suit dock","Guidance room","Optical bench","Crew arm"]

func _incline(s: int):
	var east := s>0
	var names: Array = EAST_LINE if east else WEST_LINE
	var tint := PAINT if east else WATER
	var last := Vector3(500*s,0,0)
	for k in names.size():
		var p := Vector3(500*s,k*38,k*40*s)
		var top := k==names.size()-1
		var bay := p+Vector3(17*s,0,0)
		if k==0:
			bay = p+Vector3(36*s,0,22*s)
			_launcher(p+Vector3(0,0,17*s))
		else:
			# A continuous pair of steep rails supports the flying test benches.
			_incline_span(last,p,s,k)
			var w := 23.+(k%3)*2.
			box(p+Vector3((w-20)*s,-1.5,0),Vector3(w*2,3,28),CHALK)
			for d in [-1,1]:
				box(p+Vector3((w-20)*s,-1.9,d*14),Vector3(w*2,.78,.48),tint,false)
				for j in 13:
					box(p+Vector3((w-20)*s+(j-6)*3,-.66,14.2*d),Vector3(1.7,.57,.24),WARM if j%3==0 else OIL,false)
			if not top: _launcher(p+Vector3(0,0,5*s))
			for i in 6:
				for d in [-1,1]:
					var a := p+Vector3(d*3,.018,(-12+i*1.86)*s)
					plank(a,a+Vector3(-d*2,0,1.1*s),.46,.012,GOLD,false)
			stop_at(names[k],p+Vector3(0,0,-8*s))
			# The inbound face doubles as a distance board for the climb.
			_sign(p+Vector3(0,-1.47,-14.56*s),"%02d   /   %03d M" % [k,38*k],1.14,PI if east else 0.)
		var tag := k+17 if east else k+11
		if top:
			bay += Vector3(0,0,7)
			plank(p+Vector3(20*s,.012,0),p+Vector3(49*s,.012,0),8,1.2,STEEL)
			for d in [-1,1]:
				plank(p+Vector3(20*s,.023,d*3.6),p+Vector3(49*s,.023,d*3.6),.38,.018,GOLD,false)
				beam(p+Vector3(39*s,-1,d*3),p+Vector3(22*s,-17,d*3),.8,STEEL)
			_windsock(p+Vector3(-14*s,0,-9))
		_bay(bay,tag,names[k],tint)
		_hardware(p+Vector3(-13*s,0,7*s if k>0 else 19*s),tag)
		last = p


func _incline_span(a: Vector3, b: Vector3, s: int, k: int):
	var tint := PAINT if s>0 else WATER
	# One inclined lattice on each side of the jump. The centre is always open.
	for d in [-1,1]:
		var v := Vector3(26*d,-4,0)
		var low := Vector3(0,-14,0)
		var base := b+v
		beam(a+v,base,1.4,STEEL,false,8)
		beam(a+v+low,base+low,1.15,OIL,false,8)
		beam(a+v+Vector3(2*d,0,0),base+Vector3(2*d,0,0),.36,tint)
		for j in 10:
			var q := a.lerp(b,j*.1)+v
			var next := q+(b-a)*.1
			beam(q,next+low,.47,SILVER,false,8)
			beam(q+low,next,.39,STEEL,false,8)
			beam(q,q+low,.33,INK,false,8)
			for r in [q,q+low]:
				cyl(r,1.23,3.2,tint,false,AXLE,8)
				for u in [-1,1]:
					cyl(r+Vector3(1.68*u,0,0),.67,.28,INK,false,AXLE,8)
					cyl(r+Vector3(1.84*u,0,0),.37,.17,WHITE,false,AXLE,6)
		if k%2==1 or k==8:
			var foot := Vector3(524*s,0,b.z+9*d)
			box(foot+Vector3.UP*3,Vector3(10,6,10),CHALK)
			cyl(foot+Vector3.UP*(b.y*.5),3.3,b.y-5,STEEL,true,Vector3.ZERO,8,2.1)
			for j in int(b.y/13):
				cyl(foot+Vector3.UP*(8+j*13),3.45,1.36,tint,false,Vector3.ZERO,8)
				cyl(foot+Vector3.UP*(9+j*13),3.51,.43,WHITE,false,Vector3.ZERO,8)
				beam(foot+Vector3.UP*j*13,foot+Vector3(0,13+j*13,-18*d),.62,OIL,false,8)
			beam(foot+Vector3.UP*(b.y-28),b+Vector3(-16*s,-4,9*d),1.14,CHALK)
	# Tie rods and cable saddles under the landing.
	for j in 6:
		var start := b+Vector3(-26,-3.6,-11+j*4.4)
		beam(start,start+Vector3.RIGHT*52,.82,STEEL,false,8)
		for i in 10:
			box(start+Vector3(2+5*i,.1,0),Vector3(.38,2.35,1.92),tint,false)

func _bay(p: Vector3, tag: int, title: String, tint: String):
	# Open-front booth with a through door. Tall rear windows look down the incline.
	var h := 4.6 if tag%2==0 else 5.3
	var rear := p+Vector3(0,0,-4.5)
	for d in [-1,1]:
		_partition(p+Vector3(d*5,0,0),false,9,h,1.3,3.6,3.4,STEEL)
		for z in [-4.5,4.5]:
			box(p+Vector3(d*5,h*.5,z),Vector3(.48,h,.48),tint)
		for j in 3:
			var a := p+Vector3(d*4.18,0,-3.5+j*.88)
			locker(a,-d*PI*.5,OIL if j!=1 else tint)
		box(rear+Vector3(2.5*d,1.32,0),Vector3(4.94,2.64,.35),CHALK)
		box(rear+Vector3(2.5*d,3.5,0),Vector3(4.94,1.78,.18),GLASS)
		for j in 4:
			box(rear+Vector3(d*(j+1.02),3.5,0),Vector3(.08,1.8,.27),SILVER,false)
		box(rear+Vector3(2.5*d,h-.18,0),Vector3(5,.38,.45),tint,false)
		box(p+Vector3(d*3,h-.21,0),Vector3(.18,.27,9.4),OIL,false)
		for z in [-2,2]:
			lamp(p+Vector3(d*3,h-.43,z))
	box(p+Vector3(0,h+.16,0),Vector3(11.4,.36,10.5),CHALK)
	box(p+Vector3(0,h+.44,0),Vector3(11.68,.24,10.79),tint,false)
	var roof := p+Vector3.UP*(h+.56)
	match tag:
		11,12,20,28:
			# Relief stacks above the pressure booths.
			for i in 3:
				var stack := roof+Vector3(i*2.4-2.4,0,-2)
				cyl(stack+Vector3.UP*1.6,.64,3.2,SILVER,false,Vector3.ZERO,10)
				for j in 4:
					cyl(stack+Vector3.UP*(.46+j*.67),.71,.23,tint,false,Vector3.ZERO,10)
				cyl(stack+Vector3.UP*3.46,1.03,.65,OIL,false,Vector3.ZERO,10,.26)
		14,15,23,24,26:
			var mast := roof+Vector3(0,0,-2)
			beam(mast,mast+Vector3.UP*8,.14,STEEL)
			for j in 6:
				var arm := mast+Vector3.UP*(2+j*.95)
				var end := Vector3(2.5-.29*j,0,0)
				beam(arm-end,arm+end,.077,WHITE)
				for d in [-1,1]:
					orb(arm+end*d,Vector3.ONE*.29,WARM)
			for d in [-1,1]:
				beam(mast+Vector3.UP*5,roof+Vector3(d*4,0,-2),.051,INK)
		_:
			# Raised skylights over the loading benches.
			for j in 4:
				var pane := roof+Vector3(-3.36+j*2.24,0,0)
				plank(pane,pane+Vector3(0,1.25,-3.4),2.03,.14,GLASS,false)
				box(pane+Vector3(0,.62,-3.4),Vector3(2,.24+1.,.21),OIL,false)
				for d in [-1,1]:
					var edge := pane+Vector3(1.05*d,0,0)
					beam(edge,edge+Vector3(0,1.25,-3.4),.116,SILVER)
	_sign(p+Vector3(0,h-.29,4.85),title.to_upper(),.65)
	if tag in [14,15,23,24,25]:
		for d in [-1,1]:
			console_panel(p+Vector3(d*2.12,0,-3.55),0,OIL)
			chair(p+Vector3(d*2.12,0,-2.39),-.18*d,tint)
	else:
		for d in [-1,1]:
			_bench(p+Vector3(d*2.08,0,-3.64))
			var board := rear+Vector3(d*2.08,1.69,.25)
			box(board,Vector3(1.84,1.43,.1),OIL,false)
			for j in 6:
				var tool := board+Vector3(-.72+j*.28,.24,.11)
				beam(tool,tool-Vector3.UP*(.48+.07*(j%3)),.042,SILVER)
				cyl(tool,.092,.097,WHITE,false,PIPE,8)
				cyl(tool+Vector3.BACK*.052,.051,.034,OIL,false,PIPE,6)
				box(tool-Vector3.UP*(.41+.07*(j%3)),Vector3(.094,.24,.12),tint,false)
	var table := p+Vector3(0,0,-3.5)
	desk(table,0,tint)
	_memento(table+Vector3.UP*.81,tag)
	if tag in [11,17]: stop_at(title,p+Vector3(0,0,1))
	for j in 3:
		crate(p+Vector3(-3.8+j*1.21,0,3.4),1.03,[OIL,tint,SILVER][j])

func _hardware(p: Vector3, tag: int):
	match tag:
		11,12,20:
			for i in 5:
				var a := p+Vector3(i*1.53-3,0,0)
				cyl(a+Vector3.UP*2.15,.68,4.3,OIL,true,Vector3.ZERO,12)
				orb(a+Vector3.UP*4.3,Vector3(1.36,1,1.36),SILVER)
				for h in [.4,2.8,3.9]:
					cyl(a+Vector3.UP*h,.72,.36,PAINT if i%2 else WATER,false,Vector3.ZERO,12)
				_dial(a+Vector3(0,1.5,.73),.45+.5*i,.42)
				beam(a+Vector3.UP*4.5,a+Vector3.UP*5.4,.14,GOLD)
				hoop(a+Vector3.UP*5.16,.37,.063,PAINT,PIPE,false,8)
			beam(p+Vector3(-3.1,5.4,0),p+Vector3(3.1,5.4,0),.23,STEEL)
		13,16:
			for i in 4:
				var a := p+Vector3(i*1.8-2.7,0,0)
				box(a+Vector3(0,1.21,-.5),Vector3(1.7,2.42,.32),STEEL)
				box(a+Vector3(0,.13,0),Vector3(1.7,.26,1.37),SILVER)
				box(a+Vector3.UP*1.27,Vector3(.55,.71,.4),WHITE,false)
				orb(a+Vector3.UP*1.93,Vector3(.64,.63,.62),WHITE)
				orb(a+Vector3(0,1.94,.22),Vector3(.56,.4,.29),GLASS)
				for d in [-1,1]:
					box(a+Vector3(d*.165,.63,0),Vector3(.28,.71,.32),WHITE,false)
					box(a+Vector3(d*.165,.37,.06),Vector3(.31,.22,.59),OIL,false)
					beam(a+Vector3(d*.31,1.52,0),a+Vector3(d*.54,.85,0),.146,PAINT)
					orb(a+Vector3(.55*d,.79,0),Vector3(.33,.36,.31),WHITE)
		14,15,24:
			_radar(p,.32 if tag!=24 else .48)
		17,25:
			_vehicle(p,1,1.)
			_drum(p+Vector3(3,0,0),1.35)
		18,19,21:
			box(p+Vector3.UP*.38,Vector3(8,.76,4),STEEL)
			beam(p+Vector3(-4.4,2.79,0),p+Vector3(4.4,2.79,0),.46,SILVER)
			for d in [-1,1]:
				var a := p+Vector3(d*2.1,.76,0)
				_drum(a,2.)
				box(a+Vector3(d*1.61,1,0),Vector3(.62,2.4,1.3),PAINT)
				if tag==18:
					for i in 5:
						box(a+Vector3(0,1.3+i*.31,1.88),Vector3(2.8,.22,.52),GOLD,false)
				if tag==19:
					for i in 9:
						cyl(a+Vector3(1.7*d,2+1.53*sin(i*.698),1.53*cos(i*.698)),.3,.64,STEEL,false,AXLE,6)
		22:
			for d in [-1,1]:
				box(p+Vector3(d*2.5,1,0),Vector3(.66,2,3),GOLD)
			for j in 14:
				var q := p+Vector3((j-6.5)*.55,2.5,0)
				orb(q,Vector3(.21,1,4),SILVER)
			for z in [-1,1]:
				beam(p+Vector3(-4,2.5,z),p+Vector3(4,2.5,z),.12,STEEL)
		23:
			for i in 6:
				var a := p+Vector3(i*1.34-3.35,0,0)
				box(a+Vector3.UP*1.6,Vector3(1.32,3.2,1.2),INK)
				for j in 4:
					box(a+Vector3(0,.48+j*.74,.61),Vector3(1.24,.68,.14),PAINT,false)
					for d in [-1,1]:
						cyl(a+Vector3(.31*d,.48+j*.74,.72),.256,.12,WHITE,false,PIPE,12)
						cyl(a+Vector3(.31*d,.48+j*.74,.79),.097,.04,INK,false,PIPE,6)


# Each find has its own silhouette and is physically supported by a work surface.
func _memento(p: Vector3, tag: int):
	var up := Vector3.UP
	match tag:
		11:
			cyl(p+up*.31,.3,.62,ICE,false,Vector3.ZERO,12)
			cyl(p+up*.625,.32,.055,SILVER)
			var bend := p+Vector3(.15,.94,0)
			beam(p+up*.63,bend,.032,WHITE)
			for i in 3:
				var q := bend-Vector3(.04,.08,0)*i
				beam(q,q-Vector3(.02,.04,0),.034,PAINT)
			beam(bend,bend+Vector3(.23,.04,0),.034,PAINT)
		12:
			for i in 3:
				hoop(p+up*(.044+i*.065),.32,.044,GOLD,PIPE,false,12)
				orb(p+Vector3(.15*sin(i*2.1),.14,.15*cos(i*2.1)),Vector3(.19,.28,.19),WATER)
			orb(p+Vector3(.31,.29,0),Vector3(.29,.35,.24),PAINT)
			orb(p+Vector3(.27,.5,0),Vector3.ONE*.25,GOLD)
			cyl(p+Vector3(.104,.5,0),.072,.14,PAINT,false,AXLE,6,.001)
			orb(p+Vector3(.23,.52,.1),Vector3.ONE*.044,INK)
		13:
			box(p+up*.19,Vector3(.39,.38,.2),WHITE,false)
			box(p+up*.067,Vector3(.5,.14,.24),PAINT,false)
			for j in 6:
				beam(p+Vector3(-.17+.068*j,.34,0),p+Vector3(-.3+.12*j,.58+.11*sin(j*.62),0),.044,GOLD)
		14:
			cyl(p+up*.04,.38,.08,GOLD)
			for j in 12:
				var v := Vector3(cos(j*PI/6),0,sin(j*PI/6))
				beam(p+v*.25+up*.084,p+v*.34+up*.084,.012,INK)
			cyl(p+up*.25,.13,.35,OIL,false,Vector3(0,0,.43),3,.008)
		15:
			cyl(p+up*.041,.27,.082,GOLD)
			beam(p,p+up*.51,.034,GOLD)
			orb(p+up*.56,Vector3.ONE*.53,PAINT)
			for r in [.39,.45]:
				hoop(p+up*.56,r,.019,WHITE,Vector3(1.34,0,.42),false,16)
		16:
			orb(p+up*.29,Vector3(.46,.53,.37),GLASS)
			orb(p+up*.64,Vector3(.42,.4,.4),WHITE)
			for d in [-1,1]:
				orb(p+Vector3(d*.12,.93,0),Vector3(.14,.43,.14),WHITE)
				orb(p+Vector3(d*.12,.93,.053),Vector3(.078,.31,.05),PAINT)
				orb(p+Vector3(d*.09,.68,.17),Vector3.ONE*.05,INK)
				orb(p+Vector3(d*.144,.061,.08),Vector3(.2,.12,.24),WHITE)
				beam(p+Vector3(d*.18,.4,0),p+Vector3(d*.25,.24,.1),.07,WHITE)
			orb(p+Vector3(0,.6,.2),Vector3.ONE*.06,PAINT)
		17:
			box(p+up*.11,Vector3(.81,.22,.5),RUBBER,false)
			for j in 10:
				box(p+Vector3(.08*j-.36,.24,0),Vector3(.04,.04,.5),GOLD,false)
			for d in [-1,1]:
				orb(p+Vector3(0,.35,d*.097),Vector3(.59,.21,.16),"edbb6c")
			beam(p+Vector3(-.35,.39,0),p+Vector3(.35,.39,0),.085,PAINT)
		18:
			cyl(p+up*.14,.39,.28,GOLD,false,Vector3.ZERO,3)
			for j in 4:
				cyl(p+Vector3(.089*sin(j*1.57),.281,.104*cos(j*1.57)),.042,.007,"c2742c",false,Vector3.ZERO,8)
		19:
			for d in [-1,1]:
				box(p+Vector3(0,.019,d*.14),Vector3(1.1,.04,.046),SILVER,false)
				for i in 3:
					cyl(p+Vector3(i*.27-.27,.14,.14*d),.102,.04,INK,false,PIPE,10)
			cyl(p+Vector3(-.16,.32,0),.146,.51,PAINT,false,AXLE,10)
			box(p+Vector3(.25,.36,0),Vector3(.32,.48,.33),PAINT,false)
			box(p+Vector3(.25,.47,0),Vector3(.24,.17,.35),GLASS,false)
			box(p+Vector3(.25,.62,0),Vector3(.46,.04,.41),INK,false)
			cyl(p+Vector3(-.33,.55,0),.05,.22,INK,false,Vector3.ZERO,8,.11)
		20:
			cyl(p+up*.14,.36,.28,"ad603a")
			cyl(p+up*.29,.37,.06,WHITE)
			for j in 7:
				cyl(p+up*(.34+.04*j),.049,.04,PAINT if j%2 else WHITE)
			orb(p+up*.68,Vector3(.08,.16,.08),WARM)
		21:
			cyl(p+up*.11,.42,.22,OIL)
			cyl(p+up*.23,.46,.04,SILVER)
			orb(p+up*.38,Vector3(.69,.29,.49),GOLD)
			orb(p+Vector3(-.18,.44,.15),Vector3(.33,.29,.28),PAINT)
			for d in [-1,1]:
				cyl(p+Vector3(-.18+.1*d,.58,.15),.075,.16,PAINT,false,Vector3.ZERO,4,.004)
				box(p+Vector3(-.18+.063*d,.45,.279),Vector3(.063,.012,.01),INK,false)
			beam(p+Vector3(.28,.38,.11),p+Vector3(-.07,.31,.29),.059,PAINT)
		22:
			for d in [-1,1]:
				var nose := p+Vector3(0,.13,.38)
				for j in 5:
					plank(nose,p+Vector3(d*(.04+.082*j),.13+.017*j,-.33),.086,.021,WHITE,false)
				plank(p+Vector3(.023*d,.03,.31),p+Vector3(.023*d,.05,-.31),.036,.09,GOLD,false)
		23:
			box(p+up*.072,Vector3(.98,.14,.76),PAINT,false)
			cyl(p+up*.16,.36,.05,INK,false,Vector3.ZERO,24)
			cyl(p+up*.19,.126,.02,GOLD)
			cyl(p+Vector3(.4,.21,-.24),.045,.14,SILVER)
			beam(p+Vector3(.4,.277,-.24),p+Vector3(.16,.213,.14),.019,SILVER)
		24:
			for h in [.035,.84]:
				cyl(p+up*h,.37,.062,OIL)
			for i in 6:
				var a := p+Vector3(.34*cos(i*PI/3),0,.34*sin(i*PI/3))
				beam(a,a+up*.84,.012,ICE)
				orb(p+Vector3(.17*cos(i),.66,.12*sin(i)),Vector3(.33,.28,.28),STEEL)
			var a := p+Vector3(.11,.66,0)
			for i in 4:
				var b := a+Vector3(.15 if i==2 else -.13,-.13,0)
				beam(a,b,.036,WARM)
				a = b
		25:
			box(p+up*.05,Vector3(.87,.1,.65),INK,false)
			box(p+up*.15,Vector3(.6,.1,.4),PAINT,false)
			hoop(p+up*.55,.267,.092,GOLD,Vector3.ZERO,false,16)
		26:
			for i in 5:
				cyl(p+Vector3(0,.38,i*.017),.38-.07*i,.033,WHITE if i%2 else PAINT,false,PIPE,20)
			beam(p+Vector3(0,.38,.09),p+Vector3(.24,.56,.7),.018,PAINT)
			box(p+Vector3(.22,.56,.66),Vector3(.04,.11,.15),PAINT,false)
		27:
			for d in [-1,1]:
				cyl(p+up*(.41+.376*d),.31,.07,GOLD)
				beam(p+Vector3(d*.26,0,0),p+Vector3(d*.26,.81,0),.028,OIL)
			cyl(p+up*.238,.23,.34,WHITE,false,Vector3.ZERO,12,.013)
			cyl(p+up*.55,.013,.29,WHITE,false,Vector3.ZERO,12,.19)
		28:
			cyl(p+up*.14,.19,.28,PAINT,false,Vector3.ZERO,10,.28)
			cyl(p+up*.28,.261,.025,OIL)
			beam(p+up*.28,p+up*.89,.112,"589559")
			for d in [-1,1]:
				beam(p+up*.49,p+Vector3(.25*d,.49,0),.065,"589559")
				beam(p+Vector3(.25*d,.49,0),p+Vector3(.25*d,.71,0),.065,"589559")
			for i in 5:
				orb(p+Vector3(.079*cos(i*1.26),.926,.079*sin(i*1.26)),Vector3.ONE*.114,"ff62a0")
		29:
			cyl(p+up*.07,.24,.16,WHITE,false,Vector3.ZERO,6,.39)
			beam(p,p+up*.88,.024,OIL)
			for i in 6:
				box(p+Vector3(.19-.03*i,.25+.108*i,0),Vector3(.36-.06*i,.106,.04),PAINT if i%2 else WHITE,false)
		30:
			cyl(p+up*.12,.32,.24,GOLD,false,Vector3.ZERO,10,.37)
			for i in 3:
				var a := p+Vector3(.32*sin(i*2.094),.24,.32*cos(i*2.094))
				cyl(a+up*.14,.17,.28,GOLD,false,Vector3.ZERO,5,.03)
				orb(a+up*.28,Vector3.ONE*.13,PAINT)


func _rocket():
	var p := Vector3(-557,0,-200)
	cyl(p+Vector3.UP*4,31,8,CHALK,true,Vector3.ZERO,12,28)
	cyl(p+Vector3.UP*91,14,130,PAINT,true,Vector3.ZERO,32)
	cyl(p+Vector3.UP*164,14,16,WHITE,true,Vector3.ZERO,32,10)
	cyl(p+Vector3.UP*183,10,22,SILVER,true,Vector3.ZERO,32)
	cyl(p+Vector3.UP*202,10,16,WHITE,true,Vector3.ZERO,32,3)
	cyl(p+Vector3.UP*217,2.9,14,PAINT,true,Vector3.ZERO,16,.54)
	beam(p+Vector3.UP*224,p+Vector3.UP*245,.29,OIL)
	orb(p+Vector3.UP*245,Vector3.ONE*1.6,WARM)
	for i in 32:
		var ang := i*TAU/32
		var vec := Vector3(cos(ang),0,sin(ang))
		beam(p+vec*13.98+Vector3.UP*27,p+vec*13.98+Vector3.UP*155,.21,GOLD)
		if i%2==1:
			orb(p+vec*9.92+Vector3.UP*192,Vector3.ONE*2.6,GLASS)
		for h in [29,42,91,143,154]:
			var lug: Vector3 = p+vec*14.39+Vector3.UP*h
			box(lug,Vector3(.73,2.1,1.4),OIL,false,Vector3(0,-ang,0))
			for d in [-1,1]:
				orb(lug+Vector3.UP*.66*d+vec*.36,Vector3.ONE*.42,SILVER)
	for h in [29,42,91,143,154]:
		cyl(p+Vector3.UP*h,14.34,3,WHITE,false,Vector3.ZERO,32)
	for i in 8:
		var a := p+Vector3(10*cos(i*PI/4),0,10*sin(i*PI/4))
		cyl(a+Vector3.UP*19,4.2,14,STEEL,false,Vector3.ZERO,12,2.)
		for j in 8:
			cyl(a+Vector3.UP*(12+j),4.46-.15*j,.41,GOLD,false,Vector3.ZERO,12)
	for s in [-1,1]:
		var a := p+Vector3(0,0,20*s)
		cyl(a+Vector3.UP*64,6,101,WHITE,true,Vector3.ZERO,16)
		cyl(a+Vector3.UP*125,6,21,PAINT,true,Vector3.ZERO,16,.63)
		cyl(a+Vector3.UP*11,5.8,6,OIL,false,Vector3.ZERO,16,4.)
		for j in 9:
			var b := a+Vector3.UP*(18+j*11)
			cyl(b,6.25,1.4,INK,false,Vector3.ZERO,16)
			beam(b,b+Vector3(0,0,-10*s),.81,GOLD)
		for d in [-1,1]:
			var q := p+Vector3(d*14,0,14*s)
			box(q+Vector3.UP*17,Vector3(6,19,6),STEEL)
			for j in 6:
				box(q+Vector3.UP*(9+j*3),Vector3(6.2,1,6.2),GOLD,false)
			beam(q+Vector3.UP*26,p+Vector3(9*d,30,9*s),2.2,OIL)
	# The handover deck stops at the capsule skin.
	stop_at("Capsule hatch",p+Vector3(13,190,0))
	for d in [-1,1]:
		for j in 7:
			var a := p+Vector3(11+j*2.2,190,3.77*d)
			beam(a,a+Vector3.UP*1.26,.085,OIL)
			beam(a+Vector3.UP*1.2,a+Vector3(2.2,1.2,0),.07,GOLD)
	_sign(p+Vector3(10.02,193,0),"02",1.27,PI/2)

func _dart():
	# Silver delta airframe carried by the tall bogie at the end of the rail.
	var p := Vector3(555,304,320)
	box(p-Vector3.UP*2,Vector3(27,4,78),STEEL)
	for d in [-1,1]:
		for z in [-28,28]:
			var base := Vector3(555+d*9,0,320+z)
			box(base+Vector3.UP*150,Vector3(4.5,300,4.5),CHALK)
			for i in 15:
				var a := base+Vector3.UP*20*i
				box(a+Vector3.UP*2,Vector3(4.9,3,4.9),PAINT,false)
				beam(a,a+Vector3(-18*d,20,0),.94,STEEL)
				beam(a,a+Vector3(0,20,-2*z),.63,STEEL)
			var pad := p+Vector3(d*3.2,0,z*.59)
			box(pad+Vector3.UP*3,Vector3(2.8,6,4.5),PAINT)
			box(pad+Vector3.UP*6,Vector3(3.3,1,5),RUBBER)
		for j in 18:
			box(p+Vector3(d*12,.055,-34+j*4),Vector3(1.5,.1,2.2),GOLD,false)
	stop_at("Sled saddle",p+Vector3(-9,0,0))
	var hub := p+Vector3.UP*11
	cyl(hub,6,48,WHITE,true,PIPE,24,4.6)
	cyl(hub+Vector3(0,0,-34),.2,20,SILVER,true,PIPE,24,6)
	orb(hub+Vector3(0,4,-16),Vector3(8,8,21),GLASS)
	for j in 4:
		hoop(hub+Vector3(0,4,-20+j*3),3.97,.22,INK,Vector3.ZERO,false,16)
	for d in [-1,1]:
		# Each rib spans nose to trailing edge, shortening outboard.
		for j in 32:
			var length_m := 38.-j*1.06
			var a := hub+Vector3(d*(j+5),-1+j*.063,19-length_m*.5)
			box(a,Vector3(1.08,1.1,length_m),WHITE if j<27 else PAINT)
			box(a+Vector3(0,.59,1-length_m*.5),Vector3(1.05,.16,1.86),OIL,false)
			box(a+Vector3(0,.6,length_m*.5-2.),Vector3(1,.21,2.9),SILVER,false)
			if j%4==0:
				box(a+Vector3(0,.79,length_m*.5-2.),Vector3(.39,.31,4.4),GOLD,false)
		var jet := hub+Vector3(8*d,-4,10)
		cyl(jet,3.2,28,STEEL,true,PIPE,20,2.9)
		for z in [-14,14]:
			cyl(jet+Vector3(0,0,z),3.32,1.7,PAINT,false,PIPE,20)
			cyl(jet+Vector3(0,0,z*1.063),2.85,.1,INK,false,PIPE,20)
			for i in 18:
				var t := i*TAU/18
				beam(jet+Vector3(.88*cos(t),.88*sin(t),z*1.078),jet+Vector3(2.69*cos(t+.29),2.69*sin(t+.29),z*1.078),.27,SILVER)
		for j in 12:
			box(hub+Vector3((6+j*.36)*d,j+.2,17+j*.62),Vector3(.98,1.1,15-j*.84),PAINT if j>8 else WHITE,false,Vector3(0,0,-.34*d))
		orb(hub+Vector3(36*d,1.2,17),Vector3(1,1,2.8),LIME if d>0 else WARM)


func _gauge():
	var centre := Vector3(0,145,420)
	var side := Vector3(0,PI*.5,0)
	for x in [-6,0,6]:
		hoop(centre+Vector3.RIGHT*x,33,2.5 if x==0 else 1.34,CHALK,side,true,48)
		hoop(centre+Vector3.RIGHT*x,29.6,.36,LIME,side,false,48)
	for i in 48:
		var t := TAU*i/48.
		var ray := Vector3(0,sin(t),cos(t))
		var q := centre+ray*33
		beam(q+Vector3(-6,0,0),q+Vector3(6,0,0),.98,STEEL,false,8)
		box(q+ray*2.24,Vector3(12,4.06,1.45),OIL if i%4 else PAINT,false,Vector3(-t,0,0))
		for d in [-1,1]:
			var face := q+Vector3(d*7.36,0,0)
			box(face,Vector3(.41,1.56,5.5 if i%4==0 else 2.65),GOLD,false,Vector3(-t,0,0))
			cyl(face+Vector3(d*.36,0,0),.41,.42,INK,false,AXLE,6)
			cyl(face+Vector3(d*.61,0,0),.23,.12,ICE,false,AXLE,6)
	for k in 4:
		var p := Vector3(-120+40*k,36*k,420)
		if k<3: _launcher(p)
		if k==0:
			stop_at("South gauge",p+Vector3(0,0,-11))
			_bay(p+Vector3(0,0,19),26,"Range zero",GOLD)
			continue
		box(p+Vector3(0,-1.5,0),Vector3(28,3,48 if k==3 else 34),CHALK)
		for d in [-1,1]:
			var base := Vector3(p.x,0,420+13*d)
			for j in k*3:
				var a := base+Vector3.UP*12*j
				var height := 9. if j==k*3-1 else 12.
				box(a+Vector3.UP*height*.5,Vector3(5,height,4),STEEL)
				box(a+Vector3.UP*1.3,Vector3(5.3,2,4.3),GOLD,false)
				beam(a,a+Vector3(0,12,-26*d),.72,SILVER)
				beam(a+Vector3(0,0,2.4*d),a+Vector3(0,12,2.4*d),.31,ICE)
			for j in 10:
				box(p+Vector3(-12+j*2.68,-1.64,d*(24 if k==3 else 17)),Vector3(1.46,1.4,.37),PAINT,false)
			if k==3:
				beam(p+Vector3(0,0,18*d),centre+Vector3(0,-20,26*d),2.21,STEEL)
			else:
				_drum(p+Vector3(0,0,12*d),2.73)
				for j in [-1,1]:
					crate(p+Vector3(j*5,0,12*d),2.4,GOLD)
		if k==3:
			stop_at("Gauge rim",p+Vector3(-10,0,0))
			desk(p+Vector3(0,0,-11),0,PAINT)
			_memento(p+Vector3(0,.81,-11),27)
			for d in [-1,1]:
				console_panel(p+Vector3(2.2*d,0,-11))
				chair(p+Vector3(2.2*d,0,-9.6))
				_windsock(p+Vector3(10*d,0,19))
		elif k==2: stop_at("Winch landing",p+Vector3(0,0,-9))

func _stills():
	var p := Vector3(-500,0,420)
	stop_at("Solar stills",p)
	for d in [-1,1]:
		var a := p+Vector3(17*d,0,-38)
		beam(a+Vector3(0,1.2,-51),a+Vector3(0,1.2,46),.89,SILVER)
		for j in 16:
			cyl(a+Vector3(0,1.2,j*6-48),1.07,.42,WATER,false,PIPE,10)
		for j in 7:
			for i in 6:
				var q := a+Vector3((13+i*13)*d,0,j*13-46)
				var tilt := Vector3(0,0,d*.39)
				var pivot := q+Vector3.UP*5
				box(q+Vector3.UP*2.5,Vector3(1.2,5,1.2),STEEL)
				beam(q+Vector3.UP*1.27,q+Vector3(-13*d,1.27,0),.33,WATER)
				box(pivot,Vector3(12,.61,10),OIL,true,tilt)
				for u in 5:
					for v in 4:
						var tile := Vector3(-4.78+2.39*u,.37,-3.72+2.48*v)
						box(pivot+tile.rotated(Vector3.BACK,d*.39),Vector3(2.27,.16,2.35),GLASS if (u+v+i)%4 else WATER,false,tilt)
				for z in [-4,4]:
					beam(q+Vector3.UP*3,pivot+Vector3(3*d,1,z),.21,SILVER)
					beam(q+Vector3.UP*3,pivot+Vector3(-3*d,-1.5,z),.21,SILVER)
	_bay(p+Vector3(0,0,17),28,"Condensers",WATER)
	stop_at("Condenser house",p+Vector3(0,0,17))
	for d in [-1,1]:
		for i in 6:
			var a := p+Vector3(d*(23+i*13),0,27)
			cyl(a+Vector3.UP*4,5,8,WHITE,true,Vector3.ZERO,16)
			orb(a+Vector3.UP*8,Vector3(10,3,10),SILVER)
			for y in [1,4,7]:
				cyl(a+Vector3.UP*y,5.14,.52,WATER,false,Vector3.ZERO,16)
			for j in 11:
				box(a+Vector3(0,.44+j*.68,-5.22),Vector3(1.9,.13,.24),OIL,false)
			for x in [-1,1]:
				beam(a+Vector3(x,0,-5.2),a+Vector3(x,8,-5.2),.1,GOLD)
			beam(a+Vector3.UP*3,a+Vector3(-13*d,3,0),.43,STEEL)
		var trough := p+Vector3(d*13,0,15)
		box(trough+Vector3.UP*.39,Vector3(6,.78,2.7),CHALK)
		box(trough+Vector3.UP*.83,Vector3(5.7,.1,2.4),WATER)
		if d<0: _memento(trough+Vector3.UP*.88,29)

func _quarry():
	var p := Vector3(500,0,-420)
	stop_at("Salt quarry",p)
	_bay(p+Vector3(0,0,-17),30,"Weigh station",GOLD)
	stop_at("Weigh station",p+Vector3(0,0,-17))
	for d in [-1,1]:
		for k in 3:
			var a := p+Vector3((59+k*11)*d,0,7+k*39)
			var hub := a+Vector3(18*d,14,0)
			box(a+Vector3.UP*4,Vector3(18,5,12),STEEL)
			box(a+Vector3.UP*8,Vector3(9,3,7),GOLD)
			box(a+Vector3.UP*11.3,Vector3(6,4,6),GLASS)
			box(a+Vector3.UP*13.5,Vector3(7,.46,7),WHITE,false)
			for u in [-1,1]:
				for j in 8:
					var q := a+Vector3(j*2-7,1.34,6*u)
					cyl(q,1.34,1.8,RUBBER,false,PIPE,10)
					cyl(q+Vector3(0,0,u),.89,.28,GOLD,false,PIPE,10)
					cyl(q+Vector3(0,0,u*1.2),.39,.18,OIL,false,PIPE,6)
				var off := Vector3(0,0,3.6*u)
				beam(a+Vector3.UP*5+off,hub+off,1.05,PAINT)
				beam(a+Vector3.UP*11+off,hub+off,.67,OIL)
				hoop(hub+off,10,.65,GOLD,Vector3.ZERO,false,24)
			cyl(hub,2.9,9,INK,false,PIPE)
			for j in 12:
				var t := j*TAU/12
				var n := Vector3(cos(t),sin(t),0)
				for u in [-1,1]:
					var off := Vector3(0,0,3.6*u)
					beam(hub+off,hub+off+n*10,.47,STEEL)
					box(hub+off+n*11.55,Vector3(3.9,3.1,.6),GOLD,false,Vector3(0,0,t))
				box(hub+n*11.68,Vector3(4,.55,7.6),STEEL,false,Vector3(0,0,t+.3))
				for i in 5:
					box(hub+n*13.22+Vector3(0,0,-2.8+1.4*i),Vector3(1.52,.75,.65),WHITE,false,Vector3(0,0,t))
			for j in 14:
				rock(a+Vector3(-21*d,0,j-7),Vector3(10+4*cos(j),5+sin(j)*4,8),SALT,false,Vector3(.33,j,.52))
