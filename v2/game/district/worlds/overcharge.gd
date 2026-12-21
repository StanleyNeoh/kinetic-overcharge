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
	floor_limit = -72.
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
			var ridge := Vector3((397+12*sin(k))*s,-6,60*k-270)
			rock(ridge,Vector3(71,66+27*sin(k),93),ROCK,true,Vector3(.12,.34,k*.4))
			rock(ridge+Vector3(-18*s,4,9),Vector3(54,26,53),SALT,false)
		# Crust cells only on the exposed playa, clear of the tarmac.
		for i in 9:
			for j in range(2,12):
				var cx := 135+26*i
				var cz := (j-7)*34+17*(i%2)
				if abs(cz)<63 and cx<277: continue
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
		box(Vector3(0,-15,41.8*s),Vector3(304,30,.5),STEEL)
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
			box(Vector3(d*10,12.02,(86+2*j)*s),Vector3(2,.036,.5),GOLD,false,Vector3(0,.42*d*s,0))
			box(Vector3(18*d,12.12*j/12+.18,(46+38*j/12.)*s),Vector3(.8,.29,.6),LIME,false)
		for j in 6:
			plank(Vector3(2*d,.04+2*j,(46+j*38/6.)*s),Vector3(2*d,1.2+2*j,(49.67+j*38/6.)*s),1.4,.035,WHITE,false)
		_windsock(Vector3(24*d,12,86*s))
		_vehicle(Vector3(21*d,12,93*s),s,1.)
		_vehicle(Vector3(21*d,12,104*s),s,1.)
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
	cyl(p+Vector3.UP*.02,6.6,.04,INK,false,Vector3.ZERO,32)
	for r in [3,5,6]:
		hoop(p+Vector3.UP*.08,r,.095,ICE,PIPE,false,24)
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
			box(seat+Vector3(-1.35+j*.23,.826,(i-2.5)*.25),Vector3(.231,.02,.251),WHITE if (i+j)%2 else PAINT,false)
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
			box(base+Vector3(0,h-.56,d*19),Vector3(9.16,1.32,4),PAINT,false)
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
	box(p+axis*gap+Vector3.UP*lintel,axis*opening+depth*.47+Vector3.UP*.13,ICE,false)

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
			beam(start+off,end+off,.2,PAINT)
			if absi(x)==18:
				box((start+end)*.5+Vector3(x,-2.93,0),Vector3(.38,6,absf(end.z-start.z)+.03),GLASS)
	for x in range(-18,19,6):
		beam(p+Vector3(x,7.4,-3),p+Vector3(x,7.4,15),.2,OIL)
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
