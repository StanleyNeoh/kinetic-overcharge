@tool
extends "res://district/site.gd"

# Reactor. All approach and return paths are integrated into the pressure shell.
const UP := Vector3.UP
const X := Vector3.RIGHT
const Z := Vector3.BACK
const FLAT := Vector3(PI/2,0,0)
const END := Vector3(0,0,PI/2)
const BLUE := "338cff!"
const ICE := "98edff!"
const PEARL := "f2feff!"
const LAMP := "ffb348!"
const SUN := "ffe694!"
const GOLD := "ffba38"
const BRASS := "db8c40"
const WHITE := "fff2cc"
const RED := "ff5436"
const INK := "1b2338"
const IRON := "44516a"
const NICKEL := "adbed3"
const TEAL := "399da3"
const DECK := "a2b2c9@metal_plate"
const PANEL := "8797b5@concrete_panels"
const HULL := "566885@metal_plate"
const TILE := "f2efdf@concrete_panels"
const BAND := "ffac31@metal_plate"
const RUST := "cc5939@metal_plate"
const MINT := "6dffba!"

func build():
	flight_bounds(Catalog.REACTOR,-20.)
	# The pressure shell and both freight yards meet at the same grade.
	# Use one continuous surface through the sidings and out to the horizon.
	landscape(-20.,PANEL)
	cyl(-UP*1.5,36,3,DECK,true,Vector3.ZERO,64)
	stop_at("Core jacket",Vector3.ZERO)
	for s in [-1.,1.]:
		approach(s)
		incline(Vector3(35.45*s,0,0),Vector3(75.45*s,-20,0),10,ICE)
		launch_vent(Vector3(25*s,0,-15*s))
		habitat(s)
	spiral()
	containment()
	casing()
	dispatch()
	galley()
	radio()
	botany()
	for s in [-1.,1.]:
		service(s)
		loaders(s)
		pumps(s)
		unloading(s)
	crane()
	turbine()
	telescope()
	flight([Vector3(-100.3,76.903,0),Vector3(-73,63,-27),Vector3(-47,54,-53),
		Vector3(-9,48,-66),Vector3(27,40,-64),Vector3(60,30,-49),Vector3(80,19,-17),
		Vector3(78,15,16),Vector3(58,19,46),Vector3(21,24,63),Vector3(-19,23,63),
		Vector3(-55,18,44),Vector3(-65,12,11),Vector3(-59,11,-23)])
	for s: float in [-1.,1.]:
		freight_yard(s)
		switch_stack(s)
		collectors(s)
	open_roof()
	discharge_mast()
	storm_crown()

func radial(a: float) -> Vector3:
	return Vector3(sin(a),0,cos(a))

func incline(a: Vector3,b: Vector3,width: float,light: String):
	plank(a,b,width,1.25,DECK)
	var lateral := a.direction_to(b).cross(UP).normalized()
	for s in [-1.,1.]:
		var edge: Vector3 = lateral*s*(width*.5-.42)
		plank(a+edge+UP*.035,b+edge+UP*.035,.36,.05,WHITE,false)
		plank(a+edge-UP*.8,b+edge-UP*.8,1.,1.,INK,false)
		for i in 10:
			var p := a.lerp(b,.035+i*.1)+edge
			beam(p,p+UP*.68,.12,IRON)
			beam(p+UP*.53,p+UP*.8,.108,light)
			beam(p+UP*.41,p+a.direction_to(b)*1.72+UP*.41,.075,GOLD)
		for i in 20:
			var p := a.lerp(b,.02+i*.049)+edge*.79+UP*.04
			plank(p,p+a.direction_to(b)*.7,.25,.055,WHITE,false)

func approach(s: float):
	var tint := "ff6246!" if s<0 else "42caff!"
	box(Vector3(0,10.8,97*s),Vector3(86,2.4,26),DECK)
	box(Vector3(0,-1,29*s),Vector3(42,1.95,6),HULL)
	# Shallow top plate overlaps the cylinder. The two inclines run outside the cut.
	for d in [-1.,1.]:
		var x: float = d*13.5
		walk_line([Vector3(0,12,96*s),Vector3(x,12,96*s),Vector3(x,12,84*s),Vector3(x,0,32*s),Vector3.ZERO])
		incline(Vector3(x,0,32*s),Vector3(x,12,84*s),13,tint)
		for i in 4:
			var p := Vector3(19*d,-20,s*(39+13*i))
			var h := 20.+(absf(p.z)-32.)*12./52.-1.4
			cyl(p+UP*h*.5,1.3,h,HULL,true)
			for dy in [1,h-1]:
				cyl(p+dy*UP,1.48,1.55,BAND)
				cyl(p+(dy+.52)*UP,1.5,.1,LAMP)
			beam(p+UP*(h-4),p+UP*h-X*8*d,.65,IRON)
		for u in [12,37]:
			var v := Vector3(u*d,-5.2,98*s)
			cyl(v,3,29.6,HULL,true)
			for dy in [-12,-3,3,12]: cyl(v+UP*dy,3.22,.84,BRASS)
		box(Vector3(15.9*d,12.003,97*s),Vector3(.5,.006,25.5),tint,false)
		for i in 9:
			box(Vector3(17*d,12.04,(85+i*2.9)*s),Vector3(.9,.08,1.32),WHITE,false,Vector3(0,.35*d*s,0))
		for i in 6:
			box(Vector3(4.5*d,12.001,(94+i*2.4)*s),Vector3(7,.004,.32),tint,false,Vector3(0,-d*s*.38,0))
		# Pipe truss at the plant end of each belt.
		for j in [0,1]:
			var port := Vector3((18.8+j*1.8)*d,12,86*s)
			beam(port-UP*15,port+UP*(5-j),.75,IRON,true)
			beam(port+UP*(5-j),port+UP*(5-j)+X*d*19,.75,BAND)
			for k in 4:
				cyl(port+UP*(k*1.3),.86,.26,tint if k==2 else NICKEL)
		box(Vector3(31*d,13.2,85*s),Vector3(6,2.4,1.8),HULL)
		box(Vector3(31*d,14.27,85*s),Vector3(6.14,.35,1.9),tint,false)
	stop_at("Dispatch apron" if s<0 else "Mess apron",Vector3(0,12,105*s))

func launch_vent(p: Vector3):
	channel(p)
	cyl(p-UP*.52,9.8,1,HULL,true,Vector3.ZERO,32)
	cyl(p+UP*.004,5.65,.024,INK,false,Vector3.ZERO,32)
	for j in range(-5,6):
		box(p+Vector3(j,.012,0),Vector3(.55,.03,2*sqrt(29-j*j)),TEAL,false)
	hoop(p-UP*.078,5.58,.11,ICE,FLAT)
	for j in 4:
		var a := (j+.5)*TAU/4.
		var v := p+radial(a)*9.65
		cyl(v+UP*1.2,.57,2.4,HULL,true)
		for i in 3:
			for d in [-1.,1.]:
				beam(v+UP*(.95+i*.67),v+UP*(.48+i*.67)+radial(a+PI/2)*d*.45,.09,ICE)

func spiral():
	# Eight metres of level deck between each pair of slopes.
	for i in 33:
		var a := i*TAU/32.
		var p := radial(a)*125+UP*(i*4-20)
		box(p-UP*.6,Vector3(9.35,1.2,13.5),PANEL if i==0 else DECK,true,Vector3(0,a,0))
		if i==32: break
		var q := radial(a+TAU/32.)*125+UP*((i+1)*4-20)
		var along := (q-p-4*UP).normalized()
		var across := along.cross(UP)
		var lo := p+along*4
		var hi := q-along*4
		# Overrun the high lip by a few centimetres so a pilot meets the top
		# of the slope instead of the end face of the flat landing.
		plank(lo,hi+along*.32+UP*.078,11,1.1,DECK)
		for j in [-1.,1.]:
			var edge: Vector3 = across*5.2*j
			beam(lo+edge-UP*.94,hi+edge-UP*.94,.62,IRON)
			beam(lo+edge-UP*.63,hi+edge-UP*.63,.14,LAMP)
			for k in 4:
				var foot := lo.lerp(hi,k/3.)+edge
				beam(foot,foot+UP*1.2,.067,GOLD)
				beam(foot+UP*.98,foot+UP*1.22,.092,SUN)
			beam(lo+edge+UP,hi+edge+UP,.064,GOLD)
			beam(lo+edge+UP*.43,hi+edge+UP*.43,.055,GOLD)
		beam(p-UP*1.44,p+radial(a)*13-UP*1.44,1,IRON)
		beam(p-UP*1.44,p+radial(a)*13-UP*9,.55,IRON)
	box(Vector3(-111,75,0),Vector3(22,2,13),DECK)
	stop_at("Turbine lip",Vector3(-105,76,0))
	stop_at("Spiral foot",Vector3(0,-20,121))
	stop_at("Upper landing",Vector3(0,108,121))

func casing():
	# Clear slots between the radial beams give access to the roof.
	cyl(UP*145,23,4,HULL,true,Vector3.ZERO,48)
	for i in 32:
		var a := i*TAU/32.
		var u := radial(a)
		var t := u.cross(UP)
		var rot := Vector3(0,a,0)
		var doorway := i==8 or i==24
		if doorway:
			box(u*139+UP*73,Vector3(28,142,4),PANEL,true,rot)
			for d: float in [-1.,1.]:
				box(u*139+t*d*11.5-UP*9,Vector3(5,22,4),HULL,true,rot)
				box(u*139+t*d*8.8-UP*9,Vector3(.52,22,4.6),ICE,false,rot)
			box(u*139-UP,Vector3(18,6,4.6),BAND,true,rot)
			sign_text(u*136.65-UP,"YARD  /  SKY",1.81,INK,a+PI)
		else:
			box(u*139+UP*61,Vector3(28,166,4),HULL if i%2 else PANEL,true,rot)
		box(u*136+t*13.2+UP*61,Vector3(1.45,162,2),INK,false,rot)
		for y in [-8,27,61,94,136]:
			if doorway and y==-8: continue
			var q: Vector3 = u*136+UP*y
			box(q,Vector3(27,2,.9),IRON,false,rot)
			for d in [-1.,1.]:
				box(q+t*d*8-u*.6,Vector3(5.6,.39,.42),LAMP,false,rot)
				box(q+t*d*3-u*.64,Vector3(2.3,.33,.43),INK,false,rot)
		box(u*129+UP*145,Vector3(28.1,4,25),HULL,true,rot)
		var reach := 76. if i==0 else 136.
		beam(u*reach+UP*141,u*16+UP*141,2.16,IRON)
		beam(u*reach+UP*139,u*23+UP*139,.35,SUN if i%4==0 else BRASS)
		if i%2==0:
			var y := 46. if i>17 else 108.
			fan(u*134+UP*y,a)
		else:
			for d in range(-1,2):
				var q := u*134+t*d*5.3
				cyl(q+UP*61,1.85,162,BAND if d==0 else IRON,true)
				for j in 8:
					cyl(q+UP*(j*19-12),2.07,1.4,NICKEL)
					cyl(q+UP*(j*19-11.62),2.13,.19,LAMP if d==0 else INK)
		if i%4==0:
			var p := u*136+UP*(i*4-12)
			box(p,Vector3(10,6,.5),INK,false,rot)
			sign_text(p-u*.35,"%02d" % i,3.8,SUN,a+PI)

func fan(p: Vector3,a: float):
	var u := radial(a)
	var t := radial(a+PI/2)
	var rot := Vector3(PI/2,a,0)
	beam(p,p+u*3,11,INK,false,32)
	hoop(p,11,.6,IRON,rot,false,20)
	hoop(p-u*.5,10.7,.18,LAMP,rot,false,20)
	beam(p-u,p+u,2.25,NICKEL)
	rotate_detail(p,u*(.5+sin(3*a)*.16))
	for j in 8:
		var ang := TAU*j/8.
		var r := t*cos(ang)+UP*sin(ang)
		var w := t*cos(ang+.24)+UP*sin(ang+.24)
		beam(p+r,p+w*9.1,1.47,BRASS,false,6)
		beam(p+w*7.7-u*1.45,p+w*9.35-u*1.45,.23,SUN)
	fixed_detail()
	for j in range(-4,5):
		var half_chord := sqrt(111-4*j*j)
		beam(p+t*j*2-u*1.7-UP*half_chord,p+t*j*2-u*1.7+UP*half_chord,.16,IRON)

func containment():
	# Bright streamers turn inside the fixed cage.
	cyl(UP*74,3.2,132,BLUE,true,Vector3.ZERO,32)
	cyl(UP*7,9,1.6,HULL,true,Vector3.ZERO,32)
	cyl(UP*6.16,7,.12,ICE)
	cyl(UP*.02,7,.04,INK,false,Vector3.ZERO,40)
	for r in [3.6,5.4,6.7,23.85,34.8]:
		# Recess the illuminated tubes. Their curved edges cross the walking routes.
		hoop(-UP*.069,r,.08,BLUE if r<7 else LAMP,FLAT,false,48)
	for j in 40:
		var a := TAU*j/40.
		var u := radial(a)
		box(u*33+UP*.003,Vector3(1.65,.012,.57),WHITE,false,Vector3(0,a+.35,0))
		box(u*22.8+UP*.003,Vector3(.26,.012,1.1),GOLD,false,Vector3(0,a,0))
		if j%5==0:
			cyl(u*7.55+UP*74,.32,132,IRON)
			cyl(u*7.18+UP*74,.11,132,ICE)
	for j in 4:
		var p := radial(j*PI/2+PI/4)*5.
		rotate_detail(UP*8,UP*(.67 if j%2 else -.46))
		for k in 100:
			var a := j*PI/2+k*.21
			var q := radial(a+.18*sin(7.*k))*(5.+1.4*cos(k*2.+j))+UP*(1.32*k+8)
			if k>0: beam(p,q,.17 if j%2 else .27,ICE if j%2 else PEARL,false,6)
			p = q
		fixed_detail()
	for y in [32,70,110,139]:
		var p: Vector3 = UP*y
		cyl(p,14,7,HULL,true,Vector3.ZERO,32)
		for d in [-1.,1.]:
			cyl(p+UP*3.4*d,15,1.2,NICKEL,true,Vector3.ZERO,32)
			cyl(p+UP*4.16*d,11,.38,ICE)
			cyl(p+UP*4.38*d,9,.64,BLUE)
		for k in 24:
			var a := TAU*k/24.
			var u := radial(a)
			var rot := Vector3(0,a,0)
			box(p+u*14,Vector3(3.45,4.45,1.27),TILE if k%3 else BAND,false,rot)
			box(p+u*14.67,Vector3(2.68,.72,.19),INK,false,rot)
			box(p+u*14.82,Vector3(2.15,.29,.15),LAMP if k%3 else ICE,false,rot)
			if k%3==0:
				cyl(p+u*13,1.25,10,IRON)
				cyl(p+u*13,1.32,3,BAND)
	for x in [-18.5,18.5]:
		for z in [-6.5,6.5]:
			var v := Vector3(x,0,z)
			cyl(v+UP*2,2,4,HULL,true)
			cyl(v+UP*14,1,28,BAND,true)
			beam(v+UP*26,v*.56+UP*32,1.18,IRON,true)
			for y in [1,3,6,12,18,24]:
				cyl(v+UP*y,2.11 if y<4 else 1.26,.5,INK)
				cyl(v+UP*(y+.14),2.13 if y<4 else 1.28,.13,LAMP)
	for d in [-1.,1.]:
		for i in 2:
			var v := Vector3((16.5+i*3)*d,0,18*d)
			box(v+UP*.59,Vector3(2.99,1.18,1.52),HULL)
			box(v+UP*1.14,Vector3(3.01,.12,1.6),GOLD,false)
			for j in 5:
				box(v+Vector3(j*.51-1,.54,0),Vector3(.28,.44,1.55),IRON,false,Vector3(0,0,-.48))
	cyl(-UP*11.5,11,17,HULL,true,Vector3.ZERO,32)
	for j in 6:
		cyl(-UP*(4+j*2.8),11.6,.69,BLUE if j%2 else NICKEL)
	for j in 16:
		cyl(radial(j*PI/8)*11.5-UP*11.5,.43,17,IRON)
	stop_at("Lower vessel",Vector3(0,-20,15))


func habitat(s: float):
	# In both annexes a personnel hatch and a second, low cable duct
	# reach the same back room. Both are tall enough to walk upright.
	var c := Vector3(-s*30,12,s*98)
	box(c+UP*5.4,Vector3(24.8,.8,20.7),PANEL)
	for d: float in [-1.,1.]:
		var w := c+Z*d*10.
		box(w+UP*2.5,Vector3(24.5,5,.44),TILE)
		for k in [1,4]:
			box(w+UP*k,Vector3(24.5,.18,.5),TEAL,false)
		# Pass-through duct from service aisle to back room.
		var opening := c+Z*d*5-X*s*3
		box(opening+UP*3.82,Vector3(4.5,2.4,3.3),HULL)
		for i in 5:
			var rib := opening+X*(i-2)*1.02
			box(rib+UP*2.56,Vector3(.13,.14,3.26),IRON,false)
			for u in [-1.,1.]:
				box(rib+UP*1.3+Z*u*1.51,Vector3(.13,2.6,.17),IRON,false)
				box(rib+UP*.35+Z*u*1.415,Vector3(.087,.2,.042),MINT,false)
		var front := c+X*12*s+Z*d*5
		box(front+UP*3.95,Vector3(.52,2.1,4.1),HULL)
		box(front+UP*3,Vector3(.6,.16,3.7),SUN,false)
		for u in [-1.,1.]:
			box(front+UP*1.47+Z*u*1.93,Vector3(.64,3,.21),BAND,false)
			box(front+UP*1.47+Z*u*1.93,Vector3(.66,1.4,.09),LAMP,false)
		for x in [24,38]:
			var f: Vector3 = c+X*(30-x)*s+Z*d*4.7
			for i in 3:
				lamp(f+UP*4.9+X*(i-1)*1.4)
			box(f+UP*.012,Vector3(5,.024,.14),GOLD,false)
	for j in range(-1,2):
		var width := 6.8 if j==0 else 3.4
		box(c-X*s*3+Z*j*8.3+UP*2.5,Vector3(4.3,5,width),PANEL)
		box(c+X*s*12+Z*j*8.5+UP*2.5,Vector3(.45,5,6. if j==0 else 3.),TILE)
	box(c-X*12*s+UP*2.5,Vector3(.4,5,20),TILE)
	var plaque := c+X*s*12.36+UP*2.45
	box(plaque,Vector3(.27,3,5.8),INK,false)
	sign_text(plaque+X*s*.155,"DISPATCH" if s<0 else "MESS",.7,SUN,s*PI/2)
	sign_text(plaque+X*s*.155-UP*.91,"N  •  01" if s<0 else "S  •  02",.45,ICE,s*PI/2)
	for j in 6:
		box(c+X*(j-2.5)*4+UP*5.84,Vector3(.17,.12,20),IRON,false)
	stop_at("Dispatch" if s<0 else "Night mess",c+X*s*6)
	stop_at("Radio hide" if s<0 else "Seed bank",c-X*s*8)

func mug(p: Vector3,paint: String):
	cyl(p+UP*.086,.09,.17,paint)
	cyl(p+UP*.173,.079,.011,"552c29")
	hoop(p+X*.101+UP*.095,.054,.013,paint,Vector3.ZERO,false,10)

func headphones(p: Vector3):
	hoop(p+UP*.18,.23,.026,INK,Vector3.ZERO,false,16)
	for s in [-1.,1.]:
		cyl(p+X*.21*s,.15,.104,GOLD,false,END)
		cyl(p+X*.165*s,.13,.076,INK,false,END)

func clock_face(p: Vector3,r: float):
	cyl(p,r,.13,INK,false,FLAT,24)
	cyl(p+Z*.074,.89*r,.045,WHITE,false,FLAT,24)
	for j in 12:
		var a := j*PI/6
		box(p+Vector3(sin(a),cos(a),0)*r*.74+Z*.098,Vector3(.045,.103,.02)*r,INK,false,Vector3(0,0,-a))
	beam(p+Z*.12,p+Z*.12+UP*.65*r,.045*r,RED)
	beam(p+Z*.12,p+Z*.12+X*.46*r,.06*r,INK)

func dispatch():
	var c := Vector3(24,12,-98)
	var north := c-Z*9.6
	# The panel traces three coolant loops and the five ceramic couplers.
	box(north+UP*2.63,Vector3(8.3,3.95,.26),INK,false)
	for d in [-1.,1.]:
		for i in 3:
			var x: float = d*(1.52+i*.84)
			var y := 2.8+.32*i
			var p := north+X*x+Z*.16
			var col := ICE if d<0 else LAMP
			box(p+UP*2.5,Vector3(.055,1.68+.64*i,.029),col,false)
			for j in [-1.,1.]:
				box(p-X*.5*x+UP*(2.5+j*(y-1.96)),Vector3(absf(x),.05,.035),col,false)
			cyl(p+UP*2.5,.21,.09,RED if i==1 else MINT,false,FLAT)
	for i in 5: box(north+UP*(1.15+i*.68)+Z*.21,Vector3(.8,.42,.12),NICKEL,false)
	for j in 4:
		var p := c+Vector3((j-1.5)*2.05,0,-7.2)
		console_panel(p,0,TEAL)
		chair(p+Z*1.1,-.12+j*.086,IRON)
		if j==1: mug(p+Vector3(.67,1.07,.12),GOLD)
	for j in 5:
		locker(c+Vector3(6.22,0,(j-2)*.92),-PI/2,TEAL if j%2 else IRON)
		var p := c+Vector3(-5.41,0,(j-2)*.99)
		box(p+UP*1.53,Vector3(.62,3,.95),HULL)
		for k in 7:
			box(p+UP*(k*.36+.48)+X*.32,Vector3(.06,.21,.78),INK,false)
			box(p+UP*(k*.36+.48)+X*.36-Z*.24,Vector3(.04,.065,.19),MINT if k!=2 else LAMP,false)
	for j in range(-1,2):
		var p := c+Vector3(j*1.94,0,7.7)
		desk(p,PI,TEAL)
		chair(p-Z*.86,PI,BRASS)
		box(p+UP*.817,Vector3(.34,.01,.28),WHITE,false,Vector3(0,.25,0))
		for k in 4:
			box(p+Vector3(-.04,.825,k*.045-.06),Vector3(.15,.006,.007),INK,false)
		if j==1: headphones(p+UP*.94+X*.54)
	clock_face(north+Vector3(4.85,2.27,.21),.59)
	var mouse := north+Vector3(4.85,1.21,.66)
	box(mouse-UP*.29,Vector3(1.16,.23,1.49),IRON)
	orb(mouse,Vector3(.42,.37,.6),BRASS)
	orb(mouse+Z*.26,Vector3(.29,.25,.28),GOLD)
	for d in [-1.,1.]:
		orb(mouse+Vector3(.14*d,.17,.2),Vector3(.16,.18,.055),BRASS)
		orb(mouse+Vector3(.073*d,.04,.38),Vector3.ONE*.054,INK)
	beam(mouse,mouse+UP*.37,.018,GOLD)
	hoop(mouse+UP*.42,.075,.018,GOLD,Vector3.ZERO,false,8)

func radio():
	var c := Vector3(38,12,-98)
	for d in [-1.,1.]:
		var p := c+Vector3(d*1.35,0,-7.35)
		box(p+UP*1.24,Vector3(2.47,2.48,1.3),TEAL)
		box(p+UP*1.54+Z*.68,Vector3(2.31,1.58,.11),INK,false)
		for j in [-1.,1.]:
			var reel := p+Vector3(j*.57,1.63,.84)
			cyl(reel,.51,.15,BRASS,false,FLAT,24)
			cyl(reel+Z*.092,.41,.04,IRON,false,FLAT,24)
			rotate_detail(reel,Z*j*.8)
			for k in 5:
				var a := k*TAU/5
				beam(reel+Z*.14,reel+Vector3(.437*sin(a),.437*cos(a),.14),.046,NICKEL)
			fixed_detail()
			cyl(reel+Z*.19,.1,.1,GOLD,false,FLAT)
			for k in 5:
				box(p+Vector3(j*(.25+k*.166),.47,.66),Vector3(.095,.12,.067),LAMP if k==1 else MINT,false)
	var table := c+Vector3(0,0,6.69)
	desk(table,PI,BRASS)
	chair(table-Z*.91,PI)
	mug(table+UP*.82-X*.53,TEAL)
	var head := table+UP*1.05
	orb(head,Vector3(.38,.42,.37),WHITE)
	box(head+Vector3(0,-.148,-.04),Vector3(.24,.15,.22),WHITE,false)
	for d in [-1.,1.]:
		orb(head+Vector3(d*.071,0,-.159),Vector3(.082,.101,.052),INK)
		box(head+Vector3(.047*d,-.17,-.15),Vector3(.016,.07,.02),IRON,false)
	headphones(head)
	for j in 4:
		crate(c+Vector3(2.33,0,-2+j*1.48),1.28,BRASS)
	sign_text(c+Vector3(0,2.96,-9.74),"AIR  /  86.2",.67,SUN)


func galley():
	var c := Vector3(-24,12,98)
	for i in range(-1,2):
		var p := c+Vector3(2.74*i,0,-7.4)
		box(p+UP*.45,Vector3(2.67,.9,1.43),TEAL)
		box(p+UP*.94,Vector3(2.73,.1,1.5),TILE,false)
		box(p+UP*.47+Z*.73,Vector3(2.45,.71,.045),IRON,false)
		box(p+UP*.76+Z*.79,Vector3(1.82,.043,.046),NICKEL,false)
		cyl(p+UP*1,.43,.068,INK)
		cyl(p+UP*1.05,.35,.041,RED)
		if i==0:
			cyl(p+UP*1.31,.36,.52,NICKEL)
			cyl(p+UP*1.6,.39,.065,INK)
			cyl(p+UP*1.68,.094,.15,IRON)
		else:
			for k in 5:
				mug(p+Vector3(i*.98,.99,.25*k-.5),GOLD if k%2 else RED)
		box(p+UP*3.2,Vector3(2.73,.46,1.6),HULL,false)
		box(p+UP*4,Vector3(.69,2,.81),NICKEL,false)
		lamp(p+UP*2.95)
	var bar := c-4*Z
	box(bar+UP*.56,Vector3(7,1.12,.94),RUST)
	box(bar+UP*1.15,Vector3(7.3,.083,1.14),WHITE,false)
	for i in range(-2,3):
		var stool := bar+Vector3(i*1.25,0,1.04)
		cyl(stool+UP*.31,.075,.62,NICKEL)
		cyl(stool+UP*.067,.3,.134,IRON)
		cyl(stool+UP*.69,.28,.14,RED)
		if i!=0: mug(stool+UP*1.2-Z,TEAL)
	cyl(bar+UP*1.21,.46,.034,INK)
	mug(bar+UP*1.24,BLUE)
	for i in 7:
		var p := bar+radial(TAU*i/7)*.312
		orb(p+UP*1.25,Vector3(.23,.036,.24),WHITE)
		orb(p+UP*1.28,Vector3(.087,.053,.087),GOLD)
	for x in [-3,2]:
		var p := c+Vector3(x,0,2.6)
		desk(p,0,BRASS)
		for j in [-1.,1.]:
			chair(p+Z*.98*j,0 if j>0 else PI,RED)
			mug(p+Vector3(.48*j,.81,.29*j),TEAL)
	for j in 4:
		locker(c+Vector3(-6.28,0,j*.94-1.4),PI/2,TEAL)
		locker(c+Vector3(5.36,0,j*.94-1.4),-PI/2,BRASS)
	for j in 2:
		var p := c+Vector3(-2.6+j*4.34,0,8.27)
		for y in [.46,1.93]:
			box(p+UP*y,Vector3(3,.22,1.36),IRON)
			box(p+UP*(y+.22),Vector3(2.9,.23,1.32),WHITE,false)
			box(p+UP*(y+.29)+X*.51,Vector3(1.85,.14,1.37),TEAL,false)
			orb(p+UP*(y+.44)-X,Vector3(.59,.25,1.1),WHITE)
		for x in [-1.,1.]:
			for z in [-1.,1.]:
				cyl(p+Vector3(x*1.44,1.18,.63*z),.041,2.36,NICKEL)
	box(c+Vector3(0,2.26,-9.68),Vector3(7,2.9,.13),INK,false)
	sign_text(c+Vector3(0,2.28,-9.59),"00 – 08   •   NIGHT SHIFT\nEGGS   /   DOUBLE COFFEE",.32,SUN)

func botany():
	var c := Vector3(-38,12,98)
	for d in [-1.,1.]:
		var row: Vector3 = c+Z*6.94*d
		box(row+UP*.51,Vector3(4.79,1.02,1.52),TILE)
		box(row+UP*1.05,Vector3(4.6,.1,1.35),"49382f",false)
		box(row+UP*2.61,Vector3(5,.13,1.89),TEAL,false)
		beam(row+UP*2.47-X*2.17,row+UP*2.47+X*2.17,.1,MINT)
		for j in 5:
			var p := row+X*(j-2)*.86
			beam(p+UP*2.68,p+UP*5,.064,IRON)
			grass(p+UP*1.09,1.1,"69b752")
			shrub(p+UP*1.46,.44,"5eb675")
			box(p+UP*.76-Z*.78*d,Vector3(.51,.22,.08),INK,false)
			sign_text(p+UP*.76-Z*.83*d,"S %02d" % (19-j),.14,WHITE,PI if d>0 else 0.)
			if j==2 and d<0:
				orb(p+UP*1.95,Vector3.ONE*.54,BLUE)
				cyl(p+UP*2.18,.128,.14,GOLD,false,Vector3.ZERO,9,.21)
				for k in 5: cyl(p+UP*2.29+radial(TAU*k/5)*.18,.05,.14,GOLD)
			else:
				orb(p+UP*1.84,Vector3.ONE*.24,RED)
		var pipe := c+Vector3(-3.38,0,d*6.9)
		cyl(pipe+UP*2.49,.17,5,TEAL)
		beam(pipe+UP*2.6,row+UP*2.6,.12,NICKEL)
	beam(c+Vector3(-3.38,.86,-6.9),c+Vector3(-3.38,.86,6.9),.15,TEAL)
	desk(c+Vector3(-2.26,0,0),PI/2)
	for i in 4:
		var pot := c+Vector3(-2.26,1.01,-.63+i*.42)
		cyl(pot,.116,.39,BRASS,false,Vector3.ZERO,12,.18)
		cyl(pot+UP*.19,.16,.025,INK)
		grass(pot+UP*.21,.46)
	for i in 4:
		hoop(c+Vector3(-3.58+i*.09,2.3,0),.65,.058,GOLD,Vector3(0,PI/2,0),false,16)


# West heat exchanger and east transfer lock share a clear cross aisle at
# the foot of the side inclines. The two service lanes run north to south.
func service(s: float):
	var c := Vector3(92*s,-20,0)
	var hot := s>0
	var col := RUST if hot else TEAL
	box(c+UP*12,Vector3(25,1.4,65),PANEL)
	for d: float in [-1.,1.]:
		for x: float in [-1.,1.]:
			var wall := c+Vector3(x*11.8,5.7,19*d)
			box(wall,Vector3(.8,11.5,26),HULL)
			for j in 5:
				var q := wall+Z*(j-2)*5-X*x*.52
				box(q,Vector3(.43,11.5,.48),NICKEL,false)
				box(q+UP*3.3,Vector3(.46,2.1,.49),SUN,false)
			box(wall+UP*1.3,Vector3(1.06,1.37,26),col,false)
		var end_wall := c+Z*d*32
		box(end_wall+UP*9,Vector3(24,4.7,.86),HULL)
		box(end_wall+UP*6.8,Vector3(21,.27,1),LAMP,false)
		sign_text(end_wall+UP*8.96+Z*d*.49,"TRANSFER  /  E" if hot else "COOLING  /  W",1.47,WHITE,0 if d>0 else PI)
		var outer := c+X*11.8*d
		box(outer+UP*9,Vector3(.8,5,12),HULL)
		box(outer+UP*6.65,Vector3(.98,.3,11),LAMP,false)
		sign_text(outer+UP*9+X*d*.47,"LOCK" if hot else "HX",1.72,SUN,d*PI/2)
		box(c+X*3*d+UP*.028,Vector3(.22,.05,65),GOLD,false)
		for j in range(-4,5):
			var q := c+Vector3(d*7,10,j*7)
			beam(q-Z*3.5,q+Z*3.5,.69,col)
			cyl(q,.79,1.17,IRON,false,FLAT)
			lamp(q-X*d*4)
			box(q-X*d*3.54-UP*9.96,Vector3(.46,.07,3.3),WHITE,false)
		for j in 3:
			var module := c+Z*(10+j*8)*d
			if hot:
				fuel(module+X*7,1.)
				if j>0:
					crate(module-X*7,2.7,BRASS)
					crate(module-X*7+Z*2.67,2.25,IRON)
				else:
					console_panel(module-X*8,PI/2)
					chair(module-X*6.85,PI/2)
					locker(module-X*9.5-Z*d*2.43,PI/2)
			else:
				for x: float in [-1.,1.]:
					var p := module+X*8*x
					if j==0 and x>0: continue
					box(p+UP*3.42,Vector3(4.2,6.84,6.91),IRON)
					for k in 13:
						box(p+UP*3.42+Z*(k-6)*.49,Vector3(5.4,7.1,.21),NICKEL,false)
					for k in 3:
						var q := p+UP*(1.+k*2.41)-X*x*2.84
						beam(q-Z*4,q+Z*4,.34,BRASS if x<0 else TEAL)
						cyl(q,.48,.55,INK,false,FLAT)
					clock_face(p+Vector3(0,2.24,3.55),.62)
	if hot:
		var bot := c+Vector3(6.12,1.,14)
		box(bot,Vector3(1.52,.77,1.72),GOLD)
		for d in [-1.,1.]:
			for j in range(-1,2):
				var joint: Vector3 = bot+X*d*1.33+Z*j*.82
				beam(bot+Z*.51*j,joint,.099,NICKEL)
				beam(joint,joint+X*d*.36-UP*.93,.116,INK)
				orb(joint,Vector3.ONE*.37,TEAL)
			orb(bot+Vector3(-.78,.06,.27*d),Vector3.ONE*.36,ICE)
		beam(bot,bot+UP, .044,IRON)
		orb(bot+UP,Vector3.ONE*.22,LAMP)
	else:
		var table := c+Vector3(7,0,-10)
		desk(table,0,BRASS)
		console_panel(c+Vector3(7,0,10),PI)
		chair(c+Vector3(7,0,9),PI)
		var jar := table+UP*1.25
		for d in [-1.,1.]:
			cyl(jar+UP*.4*d,.53,.067,TEAL)
		for i in 6:
			hoop(jar+UP*(.13*i-.32),.486,.012,ICE,FLAT,false,12)
		orb(jar,Vector3(.54,.32,.27),GOLD)
		orb(jar-X*.31,Vector3(.16,.39,.13),RED,false,Vector3(0,0,.23))
		for d in [-1.,1.]: orb(jar+Vector3(.136,.047,.107*d),Vector3.ONE*.073,INK)
		for j in 3: orb(jar+Vector3(.31+.038*j,.069+j*.094,0),Vector3.ONE*.053,ICE)
	stop_at("Transfer lock" if hot else "Heat exchanger",c)

func fuel(p: Vector3,scale_m: float):
	cyl(p+UP*3*scale_m,1.96*scale_m,6*scale_m,TILE,true)
	for j in 5:
		var v := p+UP*(.37+1.33*j)*scale_m
		cyl(v,2.15*scale_m,.59*scale_m,HULL)
		cyl(v,2.18*scale_m,.22*scale_m,LAMP if j!=2 else RUST)
	cyl(p+UP*6.05*scale_m,1.51*scale_m,.36*scale_m,BAND)
	for j in 8:
		beam(p+radial(j*PI/4)*2*scale_m,p+(radial(j*PI/4)*2+UP*6)*scale_m,.11*scale_m,BRASS)

func crane():
	# Rail and travelling load over the transfer lock. The beam stands high
	# enough for the racing line to pass underneath the outer end.
	var c := Vector3(83,39,-13)
	box(c-UP*.77,Vector3(98,1.54,8),HULL)
	for d: float in [-1.,1.]:
		var edge := c+Z*d*3.8
		for y in [0,6]:
			box(edge+UP*y,Vector3(98,.85,.91),BAND)
		for j in 16:
			var p := edge+X*(j*6.-48)
			beam(p,p+UP*6+X*6,.31,GOLD)
			beam(p+UP*6,p+X*6,.22,BRASS)
			beam(p-UP*.83,p-UP*.83+X*3.42,.12,SUN)
		var pier := edge+X*15
		box(pier-UP*23.18,Vector3(3.4,43.45,2),RUST)
		beam(pier-UP*20,pier-X*16,.96,GOLD,true)
		for k in 7:
			box(pier-UP*(k*5+6),Vector3(3.69,.82,2.35),IRON,false)
	var hoist := Vector3(48,36,-13)
	box(hoist,Vector3(10,3.1,10),BAND)
	var flask := Vector3(48,3,-13)
	fuel(flask,2.)
	for d in [-1.,1.]:
		var drum: Vector3 = hoist+Z*d*4.6
		beam(drum-X*4,drum+X*4,1.28,IRON)
		for j in range(-6,7):
			cyl(drum+X*j*.48,1.33,.24,NICKEL,false,END)
		for x in [-1.,1.]:
			beam(drum+X*x*3,flask+Vector3(x*2.4,12,d*2.4),.155,INK)
	box(c+Vector3(-37,0,0),Vector3(4,.18,6),BAND,false)
	console_panel(c-X*42,PI/2,BRASS)
	chair(c-X*41,PI/2)
	stop_at("Fuel crane",c-X*25)

func turbine():
	var p := Vector3(-77,-7,-56)
	beam(p-X*21,p+X*16,4.92,IRON,true)
	for j in range(-3,3):
		var q := p+X*j*6
		cyl(q,10,1.4,HULL,true,END,24)
		cyl(q,10.11,.33,LAMP,false,END,24)
		for k in 14:
			var a := k*TAU/14.
			var u := Vector3(0,sin(a),cos(a))
			if j<0 or k>5: beam(q+u*9.1-X*2.92,q+u*9.1+X*2.92,.79,TEAL)
		if j>=0:
			for k in 8:
				cyl(q+X*(.94+.54*k),7.32,.41,BRASS,false,END,24)
	for d in [-1.,1.]:
		var foot: Vector3 = p+X*13*d-UP*9
		box(foot,Vector3(5,8,20),PANEL)
		box(foot+UP*2,Vector3(5.2,1.2,20.2),BAND,false)
	var axle := p+X*16
	rotate_detail(axle,X*.8)
	for j in 12:
		var a := j*PI/6.
		beam(axle+Vector3(0,4*sin(a),4*cos(a)),axle+Vector3(0,8*sin(a+.25),8*cos(a+.25)),.89,NICKEL)
	fixed_detail()
	beam(axle,axle+X,4.65,HULL)
	cyl(axle+X,3.4,1,BRASS,false,END)
	var key := p-X*9+UP*12
	beam(key-UP*4,key+UP*1.54,.53,GOLD,true)
	for d in [-1.,1.]: hoop(key+Vector3(d*1.62,1.74,0),1.59,.39,GOLD)
	stop_at("Turbine hall",Vector3(-77,-20,-41))


func valve(p: Vector3,r: float):
	hoop(p,r,r*.089,RED,Vector3.ZERO,false,14)
	cyl(p,r*.25,r*.68,GOLD,false,FLAT)
	for j in 5:
		var a := j*TAU/5
		beam(p,p+Vector3(r*sin(a),r*cos(a),0),r*.062,RED)

func pumps(s: float):
	var p := Vector3(52*s,-20,55)
	for d: float in [-1.,1.]:
		var tank := p+X*d*10
		cyl(tank+UP*8,6.2,16,HULL,true,Vector3.ZERO,24)
		cyl(tank+UP*16.8,5,1.6,TEAL,true)
		cyl(tank+UP*17.6,4.72,.17,INK)
		for i in 5:
			var rim := tank+UP*(1.4+i*3.2)
			cyl(rim,6.39,.81,TEAL)
			cyl(rim+UP*.25,6.42,.16,ICE)
		for j in 8:
			cyl(tank+radial(j*PI/4)*5.12+UP*16.9,.34,1.8,NICKEL)
		valve(tank+Vector3(0,4.34,6.72),1.62)
		beam(tank+UP*4.34,tank+Vector3(0,4.34,6.77),.58,IRON)
		for i in 3:
			var v := tank+Vector3(i*2.6-2.6,5.2+i*2.5,-4.1)
			var end := v-Z*22
			beam(v,end,1.18,TEAL,true)
			orb(end,Vector3.ONE*2.52,NICKEL)
			beam(end,end-UP*(6+i*2.5),1.14,IRON,true)
			for j in 4:
				cyl(v-Z*(j*5+4),1.36,.68,NICKEL,false,FLAT)
	stop_at("East pumps" if s>0 else "West pumps",p)
	# Jacket drains and pressure instruments on the upper deck.
	var top := Vector3(28*s,0,7*s)
	cyl(top+UP*1.55,2.46,3.1,HULL,true)
	for i in 3:
		cyl(top+UP*(i*1.09+.39),2.53,.46,TEAL)
	cyl(top+UP*3.15,2.22,.12,GOLD)
	clock_face(top+Vector3(0,1.91,2.56),.74)
	valve(top+Vector3(0,.72,2.8),.52)
	var pipe := Vector3(10*s,-17,8*s)
	beam(pipe,pipe+X*38*s,1.05,TEAL,true)
	beam(pipe+X*38*s,pipe+X*38*s-UP*3,1.05,TEAL)
	for i in 7:
		cyl(pipe+X*(i*5+2)*s,1.24,.49,NICKEL,false,END)
	if s>0:
		var duck := top+UP*3.52
		orb(duck,Vector3(1.04,.68,1.46),GOLD)
		orb(duck+Vector3(0,.48,.52),Vector3.ONE*.82,GOLD)
		orb(duck+Vector3(0,.42,.91),Vector3(.49,.16,.38),RED)
		orb(duck+Vector3(0,.85,.52),Vector3(.89,.52,.87),WHITE)
		cyl(duck+Vector3(0,.83,.61),.51,.079,WHITE)
		for d in [-1.,1.]:
			orb(duck+Vector3(.2*d,.57,.86),Vector3.ONE*.106,INK)
			orb(duck+Vector3(.47*d,0,-.07),Vector3(.22,.51,.71),BRASS)
	else:
		var boat := pipe-X*19+UP*1.3
		box(boat,Vector3(1.87,.49,.76),NICKEL,false)
		for d in [-1.,1.]:
			box(boat+X*.97*d+UP*.127,Vector3(.67,.38,.75),NICKEL,false,Vector3(0,0,.63*d))
		beam(boat,boat+UP*2.19,.046,BRASS)
		for i in 10:
			var w := (10-i)*.079
			box(boat+UP*(.51+i*.152)+X*(w*.5+.09),Vector3(w,.16,.08),WHITE,false)

func loaders(s: float):
	# Portable hose drums frame the exits from both team floors.
	var o := Vector3(29*s,12,97*s)
	for d: float in [-1.,1.]:
		var p := o+Z*4.59*d
		box(p+UP*.41,Vector3(9.36,.82,6.01),BAND)
		var shaft := p+UP*3.88
		for i in [-1.,1.]:
			cyl(shaft+X*i*3,3.06,.44,HULL,true,END,24)
			cyl(shaft+X*i*3.26,1.26,.31,BRASS,false,END,24)
			cyl(shaft+X*i*3.49,.92,.28,INK,false,END)
			box(p+X*i*3.96+UP*2.16,Vector3(.5,4.32,1.76),TEAL)
		cyl(shaft,2.14,6,IRON,true,END)
		for k in range(-6,7):
			cyl(shaft+X*k*.43,2.34,.32,BRASS if d>0 else TEAL,false,END,24)
		var pylon := p+X*s*10
		cyl(pylon+UP*5,2.5,10,IRON,true)
		cyl(pylon+UP*10,1.93,1.36,TEAL)
		for j in 6:
			cyl(pylon+UP*(.91+j*1.72),2.6,.33,LAMP if j==5 else NICKEL)
		beam(pylon+UP*9,pylon+UP*9-Z*4.59*d,1.42,TEAL)
	for j in 3:
		crate(Vector3(20*s,12,(103+j*1.72)*s),1.68,BRASS)
	console_panel(o-X*7*s,-PI*s/2)
	chair(o-X*8*s,-PI*s/2)

func telescope():
	var c := Vector3(3,108,122)
	var barrel := c+UP*1.49
	for j in 3: beam(c+radial(j*TAU/3)*.61,barrel,.037,NICKEL)
	var aim := Vector3(-.04,-.3,-1).normalized()
	beam(barrel-aim*.63,barrel+aim*.74,.13,BRASS)
	beam(barrel-aim*.88,barrel-aim*.54,.08,INK)
	beam(barrel+aim*.54,barrel+aim*1.06,.21,GOLD)
	beam(barrel+aim*1.062,barrel+aim*1.08,.16,ICE)
	crate(c-X*1.84,.86,TEAL)
	mug(c-X*1.84+UP*.86,RED)


func unloading(s: float):
	# Two clear routes leave the pump alley. Keep the space west and east
	# of each marked transfer lane free for a return from the outer wall.
	for d: float in [-1.,1.]:
		var aisle := Vector3(52*s,-19.975,d*67)
		for x in [-3.,3.]:
			box(aisle+X*x,Vector3(.24,.05,72),GOLD,false)
		for i in range(-5,6):
			var mark := aisle+Z*i*6.
			for x in [-1.,1.]:
				box(mark+X*x*.71,Vector3(1.82,.052,.28),WHITE,false,Vector3(0,d*x*.53,0))
		var pallet := Vector3(s*68,-20,d*79)
		for j in range(-1,2):
			var p := pallet+X*j*5.46
			box(p+UP*.23,Vector3(4.6,.46,5.36),IRON)
			for k in range(-4,5):
				box(p+UP*.46+Z*k*.61,Vector3(4.63,.14,.48),BRASS,false)
			for row in 3:
				for col in 2:
					var v := p+Vector3(col*1.87-.935,.54,row*1.73-1.73)
					cyl(v+UP*1.13,.76,2.26,RUST if j==0 else TEAL,true)
					for y in [.18,1.14,2.13]:
						cyl(v+UP*y,.798,.11,NICKEL)
					cyl(v+UP*2.3-X*.33,.14,.14,INK)
					box(v+UP*1.47,Vector3(.48,.37,1.54),WHITE,false)
		var spool := Vector3(41*s,-20,78*d)
		for j in range(-1,2):
			var reel := spool+Z*j*4.8
			box(reel+UP*.24,Vector3(5,.48,4.56),HULL)
			cyl(reel+UP*2.52,1.72,3.4,TEAL,true,END)
			for x in [-1.,1.]:
				cyl(reel+UP*2.52+X*x*1.68,2.03,.32,BAND,false,END)
				cyl(reel+UP*2.52+X*x*1.92,.53,.47,INK,false,END)
			for i in range(-4,5):
				cyl(reel+UP*2.52+X*i*.314,1.79,.17,BRASS,false,END)
		for x in range(-4,5):
			box(spool+Z*x*2.3+X*4*s+UP*.034,Vector3(1.64,.065,.69),GOLD,false,Vector3(0,.49,0))
		var depot := Vector3(73*s,-20,d*69)
		for j in 3:
			crate(depot+X*j*s*3,2.62,TEAL if j==1 else BRASS)
		crate(depot+UP*2.62+X*s*2.31,2.52,IRON)
	var truck := Vector3(84*s,-20,57)
	box(truck+UP*.9,Vector3(3.22,1.27,5),BAND)
	box(truck+UP*1.91+Z,Vector3(3,1.18,2.74),BAND)
	box(truck+UP*3.82-Z,Vector3(3.32,.24,3.27),IRON)
	chair(truck+UP*1.53-Z)
	for d in [-1.,1.]:
		for k in [-1.,1.]:
			var wheel := truck+Vector3(d*1.57,.76,k*1.62)
			cyl(wheel,.76,.69,INK,false,END)
			cyl(wheel+X*d*.34,.39,.076,NICKEL,false,END)
			cyl(truck+Vector3(d*1.42,2.58,k*1.44-1),.12,2.52,IRON)
		box(truck+Vector3(.86*d,2.36,-2.73),Vector3(.21,4.56,.31),IRON)
		box(truck+Vector3(.86*d,.16,-4.08),Vector3(.24,.14,2.87),IRON,false)
		box(truck+Vector3(d,1.49,2.52),Vector3(.62,.28,.09),LAMP,false)
	cyl(truck+UP*4.22-Z,.27,.58,SUN)

# The two sidings share a loading gauge. The wagons on them reflect the
# different jobs at each end of the line.
func freight_yard(s: float):
	var side := X*s
	var hot := s>0
	var paint := RUST if hot else TEAL
	var depot := Vector3(195*s,-20,0)
	var crossroad := Vector3(210*s,-20,0)
	stop_at("Rescue siding" if hot else "Porcelain siding",crossroad)
	walk_line([Vector3(92*s,-20,0),crossroad])
	walk_line([crossroad-Z*78,crossroad+Z*78])
	for d: float in [-1.,1.]:
		var shop := Vector3(233*s,-20,55*d)
		var job := (2 if hot else 0)+(1 if d>0 else 0)
		workshop(shop,job)
		walk_line([crossroad+Z*55*d,shop])
		var track := Vector3(152*s,-20,56*d)
		box(track+UP*.045,Vector3(9,.09,74),HULL)
		for i in range(-18,19):
			box(track+Z*i*2+UP*.16,Vector3(7.8,.18,.47),BRASS,false)
			for k: float in [-1.,1.]:
				box(track+Z*i*2+UP*.27+X*k*2.85,Vector3(.29,.16,.28),INK,false)
		for k: float in [-1.,1.]:
			box(track+X*2.35*k+UP*.34,Vector3(.35,.23,74),NICKEL,false)
		for i in range(-1,2):
			freight_car(track+Z*i*22.,job,i)
		var rim := depot+Z*d*93
		for i in range(-4,5):
			var anchor := rim+X*13*i
			cyl(anchor+UP*1.46,.78,2.92,BAND)
			cyl(anchor+UP*3,.64,.52,SUN)
			for j in 3:
				beam(anchor+UP*(.6+j*.82),anchor+UP*(.6+j*.82)+X*13,.08,NICKEL)
		for x in [205,214]:
			box(Vector3(x*s,-19.996,45*d),Vector3(.45,.01,88),WHITE,false)
		for j in 9:
			var p := Vector3(203*s,-19.99,(j*9+10)*d)
			box(p,Vector3(2.45,.02,.83),GOLD,false,Vector3(0,s*d*.62,0))
		# Bank the yard with transformer oil tanks, away from the ascent.
		for i in 3:
			var tank := Vector3((164+13*i)*s,-20,d*76)
			accumulator(tank,5,18+5*i,paint)
			var pipe := tank+UP*5+Z*d*7
			beam(tank+UP*5,pipe,.98,TEAL)
			beam(pipe,pipe+side*13,.92,NICKEL)
			valve(pipe+Z*d*1.1,1.28)
		for i in 3:
			var load_at := Vector3((226+9*i)*s,-20,d*19)
			for j in 2:
				crate(load_at+Z*j*3.1*d,3.,paint)
				if i==1: crate(load_at+Z*j*3.1*d+UP*3,2.4,BRASS)
			fuel(load_at+Z*d*9,1.26)
	# Two arrows visible from the loading floors point to the lower doors.
	var arrow := side*109+UP*2
	for d: float in [-1.,1.]:
		var p := arrow+Z*d*8
		box(p,Vector3(14,4,.66),INK,false)
		sign_text(p+Z*d*.36,"SKY  /  −20",1.68,ICE,0. if d>0 else PI)
		for k: float in [-1.,1.]:
			beam(p+side*k*6-UP*2,p+side*k*6-UP*22,.22,BRASS)

func accumulator(p: Vector3,r: float,h: float,col: String):
	cyl(p+UP*h*.5,r,h,col,true,Vector3.ZERO,24)
	cyl(p+UP*(h+.63),r,1.3,NICKEL,false,Vector3.ZERO,24,r*.78)
	cyl(p+UP*(h+1.52),r*.75,.58,INK)
	for j in 6:
		var band := p+UP*(.6+(h-1.2)*j/5.)
		cyl(band,r+.21,.82,IRON)
		cyl(band+UP*.18,r+.24,.15,ICE if j==5 else GOLD)
	for i in 12:
		var u := radial(i*PI/6.)
		var base := p+u*r
		beam(base,base+UP*h,.14,NICKEL,false,8)
		for j in 6:
			beam(base+UP*(.6+(h-1.2)*j/5.),base+u*.39+UP*(.6+(h-1.2)*j/5.),.137,BRASS,false,6)
		cyl(base-u*r*.26+UP*(h+1.83),.16,.41,BRASS,false,Vector3.ZERO,6)
	clock_face(p+Z*(r+.43)+UP*3,1.32)

func freight_car(p: Vector3,job: int,n: int):
	var tint: String = [BAND,TEAL,RUST,TILE][job]
	box(p+UP*1.96,Vector3(6.6,.86,20),HULL)
	box(p+UP*2.42,Vector3(6.9,.14,20),tint)
	for d: float in [-1.,1.]:
		if n*d<1:
			box(p+Z*d*10.47+UP*1.89,Vector3(.82,.7,1.15),IRON)
		for k in 2:
			var axle := p+Z*d*(5.9+2.58*k)+UP*1.28
			beam(axle-X*3,axle+X*3,.34,IRON)
			for x: float in [-1.,1.]:
				var hub := axle+X*2.35*x
				cyl(hub,.85,.66,INK,false,END)
				cyl(hub+X*x*.36,.64,.13,NICKEL,false,END)
				cyl(hub+X*x*.47,.27,.19,BRASS,false,END)
				for k2 in 5:
					var r := radial(TAU*k2/5.).rotated(Z,PI/2)
					beam(hub+X*x*.45,hub+X*x*.45+r*.56,.051,IRON,false,6)
		for k in 10:
			var stripe := p+Vector3(3.32*d,1.91,k*2-9)
			box(stripe,Vector3(.06,.49,1.1),GOLD,false,Vector3(.32,0,0))
		if n==0:
			var gate := p+Z*d*7.93
			beam(gate+X*2.8+UP*2.45,gate+X*2.8+UP*5.3,.14,BRASS)
			for y in range(3,6): beam(gate+X*2.8+UP*y,gate-X*2.8+UP*y,.076,IRON)
	for i in range(-1,2):
		var load_at := p+UP*2.49+Z*i*5.74
		match job:
			0:
				cyl(load_at+UP*2,1.39,4,NICKEL)
				for j in 8:
					cyl(load_at+UP*(j*.47+.32),2.5,.33,TILE,false,Vector3.ZERO,16,1.72)
			1:
				box(load_at+UP*.67,Vector3(5.75,1.34,5.56),TEAL)
				for x in range(-1,2):
					for z in range(-1,2):
						var root := load_at+Vector3(x*1.72,1.36,z*1.76)
						shrub(root+UP*.55,.88,"70af68")
						grass(root,1.8)
			2:
				cyl(load_at+UP*2.52,1.53,4.6,IRON,false,END)
				for d: float in [-1.,1.]:
					cyl(load_at+UP*2.52+X*2.35*d,2.52,.34,BAND,false,END)
				for j in range(-5,6):
					cyl(load_at+UP*2.52+X*j*.38,1.96,.31,BRASS,false,END)
			3:
				for d: float in [-1.,1.]:
					crate(load_at+X*d*1.31,2.51,WHITE)
					crate(load_at+X*d*1.31+UP*2.51,2.11,RED)

func workshop(c: Vector3,job: int):
	var title: String = ["Porcelain kiln","Roof nursery","Cable room","Rescue bay"][job]
	var col: String = [BAND,TEAL,RUST,TILE][job]
	var accent: String = [SUN,MINT,LAMP,ICE][job]
	stop_at(title,c)
	var h := 10.+job%2*2.
	# Long roof monitors admit light down the centre aisle. Cross-aisles
	# line up with the two end doors, even on a train loading day.
	for d: float in [-1.,1.]:
		var face := c+X*16*d
		var sill := c+Z*16*d
		for k: float in [-1.,1.]:
			var leaf := face+Z*10.5*k
			box(leaf+UP*(h*.5),Vector3(.66,h,11),PANEL)
			box(leaf+UP*2,Vector3(.85,1.4,11),col,false)
			box(leaf+UP*(h-.9),Vector3(.89,.32,11),accent,false)
			var window := sill+X*10.35*k
			box(window+UP*2.,Vector3(11.32,4,.62),HULL)
			box(window+UP*(h-1.),Vector3(11.32,2,.66),TILE)
			for i in range(-2,3):
				box(window+X*2.31*i+UP*(h*.5),Vector3(.23,h,.9),col,false)
			for i in 3:
				var louvre := window+UP*(h-2.12+i*.41)
				box(louvre,Vector3(11.34,.18,1.35),NICKEL,false,Vector3(.26*d,0,0))
		for wall in [face,sill]:
			var rot := Vector3(0,0 if wall==sill else PI/2,0)
			box(wall+UP*(h-1.6),Vector3(10,3.2,.86),col,true,rot)
			box(wall+UP*(h-3.21),Vector3(10,.19,1.),accent,false,rot)
		var badge := face+X*d*.5+UP*(h-1.56)
		box(badge,Vector3(.16,2.55,9.35),INK,false)
		sign_text(badge+X*.11*d,title.to_upper(),.83,accent,d*PI/2)
		var edge := c+X*d*17+UP*h
		var ridge := c+X*d*3+UP*(h+3.2)
		plank(edge,ridge,34,.67,col)
		for j in range(-3,4):
			var a := edge+Z*5.25*j
			var b := ridge+Z*5.25*j
			beam(a,b,.14,NICKEL)
			beam(a-UP*.87,b-UP*.87,.27,IRON)
			beam(a-UP*.87,c+Z*j*5.25+UP*(h-.87),.16,NICKEL)
			for k in 5:
				var joint := b.lerp(a,k*.2)
				beam(joint-UP*.87,c+Z*j*5.25+UP*(h-.87)+X*d*(4.38+k*2.8),.08,GOLD)
			beam(b,b-X*3*d,.19,IRON)
			lamp(a-X*d*8-UP*1.1,accent)
		for k in 3:
			var p := c+X*13*d+Z*(6.+k*3.67)
			locker(p,-PI/2*d,TEAL if k%2 else BRASS)
			for j in [-1.,1.]: locker(p+Z*j*.95,-PI/2*d,IRON)
		console_panel(c+X*7*d-Z*13.18,0,col)
		chair(c+X*7*d-Z*12,0,TEAL)
		for j in 4:
			var leg := c+X*d*(4.4+j*2.97)-Z*15.16
			cyl(leg+UP*(h*.5),.28,h,BRASS)
			for k in 5:
				cyl(leg+UP*(1.22+k*1.87),.35,.23,NICKEL)
			if j<2: valve(leg+UP*1.52+Z*.45,.52)
		for j in 3:
			work_bay(c+X*d*(6.12+3.61*j)-Z*7,job)
			work_bay(c+X*d*(6.12+3.61*j)+Z*7,job)
	for k in range(-3,4):
		box(c+UP*(h+3.2)+Z*5.24*k,Vector3(6.33,.61,2.89),TILE)
	var station := c-Z*5.
	box(station+UP*.55,Vector3(6,1.1,1.61),col)
	box(station+UP*1.14,Vector3(6.18,.08,1.75),WHITE,false)
	for i in range(-2,3):
		var drawer := station+Vector3(i*1.16,.56,.82)
		box(drawer,Vector3(1.01,.85,.07),IRON,false)
		box(drawer+UP*.13,Vector3(.58,.07,.15),NICKEL,false)
	workshop_find(station+UP*1.18,job)
	mug(station+UP*1.18,GOLD)
	clock_face(c-Z*15.4+UP*(h-1.64),1.3)

func work_bay(p: Vector3,job: int):
	match job:
		0:
			cyl(p+UP*1.72,1.46,3.44,HULL,true)
			for i in 6:
				var q := p+UP*(.24+.53*i)
				cyl(q,1.51,.33,BRASS)
				cyl(q+UP*.24,1.48,.08,LAMP)
			var hatch := p+UP*1.62+Z*1.53
			cyl(hatch,.94,.24,IRON,false,FLAT)
			cyl(hatch+Z*.14,.78,.065,INK,false,FLAT)
			cyl(hatch+Z*.19,.59,.06,"ff6e25!",false,FLAT)
			for i in 7: box(hatch+Vector3((i-3)*.173,0,.23),Vector3(.06,1.33,.06),IRON,false)
			for j in 4:
				var q := p+UP*(3.67+j*.47)
				cyl(q,1.42-.26*j,.47,TILE)
				cyl(q+UP*.23,1.47-.26*j,.12,RUST)
			cyl(p+UP*8,.47,6.,INK)
			cyl(p+UP*11.2,.62,.45,RUST)
		1:
			box(p+UP*.51,Vector3(3.44,1.02,3.55),TILE)
			box(p+UP*1.02,Vector3(3.31,.16,3.41),"49382f",false)
			for k in [-1.,1.]:
				for j in [-1.,1.]:
					var plant := p+Vector3(k*.79,1.08,j*.83)
					grass(plant,1.89,"7ab56b")
					shrub(plant+UP*.56,.77,"599c52")
					for i in 3: orb(plant+UP*1.08+radial(2.12*i)*.39,Vector3.ONE*.22,RED)
				cyl(p+X*1.55*k+UP*1.91,.07,3.82,IRON)
				beam(p+X*k+UP*3.61-Z*1.61,p+X*k+UP*3.61+Z*1.61,.088,MINT)
			box(p+UP*3.81,Vector3(3.5,.19,3.49),TEAL,false)
		2:
			box(p+UP*.46,Vector3(3.37,.92,4.1),HULL)
			for d: float in [-1.,1.]:
				var q := p+X*1.42*d
				box(q+UP*1.53,Vector3(.23,3.06,2.13),RUST)
				cyl(q+UP*2.5,.42,.54,IRON,false,END)
				cyl(q+UP*2.5-X*.29*d,1.54,.16,BAND,false,END)
				for i in 7:
					var pin := q+Vector3(0,1.72+sin(TAU*i/7)*.51,cos(TAU*i/7)*.72)
					beam(pin,pin+X*d*.22,.093,BRASS,false,6)
			cyl(p+UP*2.5,.86,2.18,IRON,false,END)
			for k in range(-7,8): cyl(p+UP*2.5+X*k*.134,1.25,.117,BRASS,false,END)
			for k in range(-2,3):
				box(p+Vector3(k*.41,.96,1.71),Vector3(.27,.14,.26),MINT if k else RED,false)
		3:
			box(p+UP*.81,Vector3(1.6,.22,3.42),IRON)
			box(p+UP*.99,Vector3(1.47,.23,3.32),TILE,false)
			box(p+UP*1.11+Z*.53,Vector3(1.53,.12,2.16),TEAL,false)
			orb(p+UP*1.19-Z*1.09,Vector3(1.16,.28,.79),WHITE)
			for d: float in [-1.,1.]:
				for k: float in [-1.,1.]:
					var leg := p+Vector3(d*.63,0,k*1.39)
					cyl(leg+UP*.46,.076,.73,NICKEL)
					cyl(leg+UP*.16,.16,.12,INK,false,END)
					beam(leg+UP*.86,leg+UP*1.29,.043,IRON)
				beam(p+X*d*.63+UP*1.29-Z*1.39,p+X*d*.63+UP*1.29+Z*1.39,.04,IRON)
				var bottle := p+X*d*1.22-Z*.99
				cyl(bottle+UP*.91,.28,1.82,TEAL)
				cyl(bottle+UP*1.81,.24,.24,NICKEL)
				cyl(bottle+UP*1.98,.09,.28,IRON)
				clock_face(bottle+UP*1.96+Z*.16,.19)
			box(p+Vector3(0,1.18,1),Vector3(.44,.03,.137),RED,false)
			box(p+Vector3(0,1.18,1),Vector3(.137,.03,.44),RED,false)

func workshop_find(c: Vector3,job: int):
	var p := c-X*1.52
	var q := c+X*1.52
	match job:
		0:
			orb(p+UP*.42,Vector3(.92,.84,.88),WHITE)
			hoop(p-X*.45+UP*.42,.27,.05,WHITE,Vector3.ZERO,false,12)
			beam(p+UP*.34,p+X*.74+UP*.62,.12,WHITE)
			cyl(p+UP*.8,.3,.12,TEAL)
			for d: float in [-1.,1.]:
				orb(p+Vector3(.17*d,1.11,0),Vector3(.18,.61,.16),WHITE,false,Vector3(0,0,-d*.23))
				orb(p+Vector3(.14*d,.52,.405),Vector3.ONE*.09,INK)
			cyl(q+UP*.53,.56,.12,INK,false,FLAT,24)
			box(q+UP*.14-Z*.09,Vector3(.76,.28,.28),IRON,false)
			var tip := q+Z*.069
			for i in 5:
				var end := q+Vector3(.17 if i%2 else -.09,.205*(i+1),.069)
				beam(tip,end,.024,GOLD)
				tip = end
		1:
			orb(p+UP*.13,Vector3(1.23,.26,.43),BRASS)
			orb(p+Vector3(.46,.31,0),Vector3.ONE*.4,BRASS)
			for d: float in [-1.,1.]:
				var eye := p+Vector3(.58,.69,.14*d)
				beam(p+X*.46+UP*.34,eye,.029,BRASS)
				orb(eye,Vector3.ONE*.09,INK)
			var centre := p+UP*.48-X*.12
			orb(centre,Vector3(.81,.74,.39),TEAL)
			for i in 24:
				var a := i*.45
				var b := a+.45
				beam(centre+Vector3(cos(a)*i*.015,sin(a)*i*.015,.2),centre+Vector3(cos(b)*(i+1)*.015,sin(b)*(i+1)*.015,.2),.031,BLUE)
			cyl(q+UP*.21,.28,.42,RUST,false,Vector3.ZERO,12,.37)
			grass(q+UP*.42,.68)
			beam(q+UP*.35,q+UP*1.5,.026,TEAL)
			beam(q+UP*1.5,q+Vector3(.45,1.32,0),.026,TEAL)
			orb(q+Vector3(.45,1.17,0),Vector3.ONE*.38,BLUE)
			hoop(q+Vector3(.45,1.17,0),.3,.024,GOLD,Vector3(1.2,.2,.25),false,16)
		2:
			beam(p-X*.52,p-X*.32+UP*1.25,.067,BRASS)
			beam(p-X*.32+UP*1.25,p+X*.57+UP*.85,.067,BRASS)
			beam(p+X*.57+UP*.85,p-X*.52,.09,BRASS)
			for i in 8:
				var x := i*.094-.31
				beam(p+X*x+UP*(1.12-.45*x),p+X*x+UP*(.4+.78*x),.01,ICE)
			for i in 5: hoop(q+UP*(i*.048+.03),.44+.044*i,.044,BRASS,FLAT,false,12)
			for i in 3: orb(q+UP*.19+radial(i*TAU/3)*.23,Vector3(.22,.36,.22),WHITE)
			orb(q+UP*.44-X*.45,Vector3(.57,.44,.43),BRASS)
			orb(q+UP*.69-X*.35,Vector3.ONE*.39,BRASS)
			orb(q+Vector3(-.27,.73,.16),Vector3.ONE*.063,INK)
			beam(q+UP*.65-X*.37,q+UP*.68-X*.03,.068,GOLD)
		3:
			cyl(p+UP*.12,.53,.24,RED)
			cyl(p+UP*.25,.43,.04,INK)
			for d: float in [-1.,1.]:
				var mid := p+UP*(.37+d*.052)
				var half := Vector3(.32,0,.18*d)
				beam(mid-half,mid+half,.054,WHITE)
				for k: float in [-1.,1.]:
					for j: float in [-1.,1.]: orb(mid+half*k+Z*j*.052,Vector3.ONE*.13,WHITE)
			orb(q+UP*.38,Vector3(.58,.72,.49),BRASS)
			orb(q+UP*.89,Vector3.ONE*.61,BRASS)
			orb(q+UP*.82+Z*.28,Vector3(.29,.2,.14),WHITE)
			orb(q+UP*.9+Z*.35,Vector3.ONE*.092,INK)
			for d: float in [-1.,1.]:
				orb(q+Vector3(.23*d,1.14,0),Vector3.ONE*.23,BRASS)
				orb(q+Vector3(.123*d,.97,.26),Vector3.ONE*.064,INK)
				orb(q+Vector3(.24*d,.14,.18),Vector3.ONE*.27,BRASS)
				beam(q+Vector3(.2*d,.61,0),q+Vector3(.34*d,.34,.27),.12,BRASS)
			beam(q+Vector3(.29,.44,.13),q+Vector3(.37,.31,.31),.14,WHITE)

# A double busway climbs each side of the drum. The landing balconies
# alternate fore and aft, leaving the full ascent above each grille open.
func switch_stack(s: float):
	var side := X*s
	var tint := RUST if s>0 else TEAL
	var base := side*186-UP*20
	var zone := "East " if s>0 else "West "
	for x: float in [-1.,1.]:
		var trunk := base+X*x*18.
		for z: float in [-1.,1.]:
			var pole := trunk+Z*(12+23*z)*s
			beam(pole,pole+UP*167,2,HULL,true)
			beam(pole-X*x*2.12,pole-X*x*2.12+UP*167,.42,BRASS)
			for j in 16:
				var band := pole+UP*j*10.42
				cyl(band+UP*1.21,2.23,1.17,tint)
				cyl(band+UP*1.48,2.28,.17,ICE if j%4==0 else LAMP)
				cyl(band+UP*3.7,2.16,.4,NICKEL)
				for i in 6:
					var dir := radial(i*PI/3)
					beam(band+UP*1.06+dir*2.,band+UP*1.06+dir*2.43,.15,IRON,false,6)
				var a := band-X*x*3.3
				beam(a,a+UP*10.52,.44,TEAL)
				for k in 5: cyl(a+UP*(2.07*k+.48),.7,.36,WHITE,false,Vector3.ZERO,8)
		for j in 8:
			var v := trunk-Z*11*s+UP*j*20.625
			beam(v,v+Z*46*s+UP*20.625,.38,GOLD)
			beam(v+UP*20.625,v+Z*46*s,.28,BRASS)
			beam(v+UP*20.625,v+UP*20.625+Z*46*s,.55,NICKEL)
			var lock := v+Z*23*s+UP*10.3125
			cyl(lock,1.6,1.45,tint,false,END)
			cyl(lock+X*x*.78,1.13,.24,INK,false,END)
			cyl(lock+X*x*.96,.82,.18,ICE,false,END)
	# Deck four meets the roof on a maintenance spur.
	var top := base+UP*167
	box(top-side*22-UP*1.02,Vector3(62,1.96,17),DECK)
	box(top-UP,Vector3(38,2,19),DECK)
	walk_line([top,side*136+UP*147])
	stop_at(zone+"busway",top)
	for k: float in [-1.,1.]:
		var beam_end := top+Z*k*8-UP*1.6
		beam(beam_end,beam_end-side*52,.83,IRON)
		beam(beam_end-UP*1.2,beam_end-side*52-UP*1.2,.12,SUN)
		beam(beam_end-side*15-UP*25,beam_end-side*48,.94,NICKEL)
		for j in 12:
			var v := beam_end-side*j*4.1
			beam(v,v+UP*2.81,.077,IRON)
			beam(v+UP*2.66,v+UP*2.66-side*4.1,.073,GOLD)
			beam(v+UP*2.71,v+UP*3.04,.094,SUN)
	for level in 4:
		var p := base+UP*42*level+Z*24*s*(level%2)
		launch_vent(p)
		var travel := Z*s*(1. if level%2==0 else -1.)
		for i in 2:
			for k: float in [-1.,1.]:
				var tip := p+travel*(7.4+i*1.23)+UP*.018
				plank(tip,tip-travel*.97+X*k*1.56,.25,.04,SUN,false)
		if level==0: continue
		var bench := p+side*12.
		var title: String = ["","relay","fuse deck","meter loft"][level]
		stop_at(zone+title,bench)
		box(p-UP,Vector3(36,2,17),DECK)
		if level==1:
			cyl(p-side*11-UP*1.56,8.52,3.11,tint,true,Vector3.ZERO,16)
			hoop(p-side*11-UP*.5,8.56,.11,ICE,FLAT,false,16)
		elif level==2:
			for d: float in [-1.,1.]:
				box(p+X*11*d-UP*2.2,Vector3(12,3.7,20),BAND)
				fan(p+X*13*d-UP*13,-d*PI/2)
		else:
			box(p-side*12+UP*6,Vector3(9,1,15),TILE)
			for d: float in [-1.,1.]: cyl(p-side*15+Z*6.5*d+UP*3,.36,6,IRON)
		for d: float in [-1.,1.]:
			var corner := p+side*d*16.-travel*8.
			beam(corner,corner-side*d*32,.69,IRON)
			beam(corner-UP*.66,corner-side*d*32-UP*.66,.15,SUN)
			var ledge := p+side*d*12.
			box(ledge-travel*6+UP*2.6,Vector3(7.7,5.2,.5),tint)
			var plate := ledge-travel*5.69+UP*4.2
			box(plate,Vector3(7.5,1.4,.17),INK,false)
			sign_text(plate+travel*.12,"%s  /  %03d"%[zone.to_upper(),int(p.y)],.78,ICE,0. if travel.z>0 else PI)
			for k in range(-1,2):
				var v := ledge+X*k*2.41-travel*5.47
				if travel.z>0:
					clock_face(v+UP*2.57,.81)
				else:
					cyl(v+UP*2.57,.81,.22,WHITE,false,FLAT)
					beam(v+UP*2.57-Z*.15,v+UP*3.12+X*(k*.38)-Z*.15,.061,RED)
				box(v+UP*1.24,Vector3(1.65,.68,.36),IRON,false)
				for j in 6: box(v+UP*1.25+X*(.22*j-.55)+travel*.22,Vector3(.14,.22,.08),MINT if j<level+2 else INK,false)
			if d<0:
				for k in [-1.,1.]:
					var operator_at: Vector3 = ledge+X*1.3*k-travel*3.93
					var yaw := 0. if travel.z>0 else PI
					console_panel(operator_at,yaw,tint)
					chair(operator_at+travel,yaw,BRASS)
			else:
				var table := ledge+Z*2.7
				desk(table,0,BRASS)
				stack_find(table+UP*.82,level,s)
				mug(table+UP*.82-X*.7,TEAL)
				for k in 3: locker(ledge+side*3+Z*(k*1.06-.8),-s*PI/2,tint)

func stack_find(p: Vector3,level: int,s: float):
	if s<0:
		match level:
			1:
				cyl(p+UP*.31,.27,.62,IRON,false,Vector3.ZERO,10,.33)
				cyl(p+UP*.63,.33,.06,BRASS)
				cyl(p+UP*.71,.092,.12,INK)
				for d: float in [-1.,1.]:
					beam(p+UP*.21,p+X*d*.5+UP*.56,.094,BRASS)
					beam(p+X*d*.5+UP*.56,p+X*d*.5+UP*.72,.087,NICKEL)
				hoop(p+UP*.59,.41,.042,TEAL,Vector3(0,PI/2,0),false,12)
			2:
				cyl(p+UP*.39,.14,.78,INK)
				for d: float in [-1.,1.]:
					cyl(p+UP*(.39+d*.31),.17,.16,BRASS)
					for i in 4:
						beam(p+UP*(.46-i*.043),p+X*d*(.65-.09*i)+UP*(.89-i*.15),.063,RED)
			3:
				box(p+UP*.56,Vector3(1.,1.12,.15),INK,false)
				for i in 3:
					for d: float in [-1.,1.]:
						var stud := p+Vector3(.18*d,.22+i*.33,.076)
						cyl(stud,.118,.04,IRON,false,FLAT)
						if i>0: cyl(stud+Z*.082,.099,.14,BRASS,false,FLAT)
	else:
		match level:
			1:
				var centre := p+UP*.32
				for d: float in [-1.,1.]:
					cyl(centre+X*.43*d,.32,.09,BRASS,false,END)
					beam(centre,centre+X*d*.11,.055,ICE)
					cyl(centre+X*.225*d,.24,.36,BLUE,false,Vector3(0,0,d*PI/2),12,.038)
				for j in 3:
					var r := radial(j*TAU/3).rotated(Z,PI/2)
					beam(centre-X*.42+r*.273,centre+X*.42+r*.273,.03,GOLD)
			2:
				box(p+UP*.1-X*.24,Vector3(.56,.2,.57),INK,false)
				box(p+UP*.52-X*.24,Vector3(.13,.91,.14),GOLD,false)
				box(p+UP*.94,Vector3(1.1,.1,.16),GOLD,false)
				beam(p+UP*.91+X*.46,p+UP*.42+X*.46,.016,INK)
				orb(p+UP*.38+X*.46,Vector3.ONE*.19,RED)
			3:
				var centre := p+UP*.37
				for i in 12:
					var a := i*PI/12.
					var b := a+PI/12.
					beam(centre+Vector3(cos(a),-sin(a),0)*.29,centre+Vector3(cos(b),-sin(b),0)*.29,.091,RED)
				for d: float in [-1.,1.]:
					beam(centre+X*d*.29,centre+X*d*.29+UP*.28,.094,RED)
					beam(centre+X*d*.29+UP*.28,centre+X*d*.29+UP*.38,.094,WHITE)
				cyl(centre+UP*.34,.21,.086,GOLD,false,FLAT)

# The last landing of the old spiral has a direct route to the crown.
func open_roof():
	var spur := Vector3(0,108,104)
	box(spur+Z*8-UP*.8,Vector3(9,1.6,19),DECK)
	for d: float in [-1.,1.]:
		beam(spur+X*4*d-UP*2,spur+X*4*d+Z*26-UP*2,.53,BRASS)
		beam(spur+X*4*d-UP*2,spur+X*4*d+Z*32-UP*14,.47,IRON)
	launch_vent(spur)
	stop_at("Telescope spur",spur+Z*8)
	stop_at("Roof rail",Vector3(0,147,129))
	for i in 32:
		var a := TAU*i/32
		var u := radial(a)
		var t := radial(a+PI/2)
		var rot := Vector3(0,a,0)
		var p := u*129+UP*147
		for d: float in [-1.,1.]:
			var edge := p+u*12*d
			box(edge-UP*1.82,Vector3(28.5,3.52,1.19),IRON,false,rot)
			box(edge-UP*.38,Vector3(28.6,.29,1.23),ICE if d<0 else LAMP,false,rot)
			if i%8==0: continue
			for j in range(-2,3):
				var v := edge+t*4.45*j
				box(v+UP*.76,Vector3(.26,1.52,.29),NICKEL,false,rot)
				box(v+UP*1.44,Vector3(.32,.22,.35),SUN,false,rot)
				box(v+UP*1.14,Vector3(4.51,.08,.11),GOLD,false,rot)
		if i%8==0: continue
		var fan_at := p+u*4.92
		cyl(fan_at+UP*1.42,5.16,2.84,HULL,true)
		cyl(fan_at+UP*2.91,5.37,.24,NICKEL)
		cyl(fan_at+UP*3.07,4.76,.15,INK)
		cyl(fan_at+UP*3.44,.93,.81,BRASS)
		for j in 8:
			var ang := j*PI/4
			beam(fan_at+UP*3.28+radial(ang)*.73,fan_at+UP*3.28+radial(ang+.35)*4.39,.42,TEAL,false,6)
		for j in range(-4,5):
			var h := sqrt(23.-j*j)
			beam(fan_at+UP*3.87+u*j-t*h,fan_at+UP*3.87+u*j+t*h,.064,NICKEL,false,6)
		if i%4==0:
			var tip := p+u*8+UP*31
			beam(p+UP*2,tip,.52,IRON)
			beam(tip,tip+UP*7,.25,BRASS)
			for k in 4:
				var mast := tip-UP*k*4.
				beam(mast-t*(k+1),mast+t*(k+1),.15,NICKEL)
				for d: float in [-1.,1.]:
					cyl(mast+t*(k+1)*d+UP*.45,.33,.93,SUN)
		for k in range(-2,3):
			box(p-u*7.5+t*k*3.43+UP*.003,Vector3(2.21,.008,.38),WHITE,false,Vector3(0,a+.37,0))

func collectors(s: float):
	var out := X*s
	var zone := "East " if s>0 else "West "
	var roof := out*126+UP*147
	launch_vent(roof)
	for i in range(1,4):
		var p := roof+UP*42*i-out*24*i
		var title: String = ["","switches","charge meter","weather deck"][i]
		stop_at(zone+title,p+Z*12)
		launch_vent(p)
		# Widen the two arms at the machine ends only. The nearest lip
		# on the centreline is over fourteen metres from the last launch.
		box(p-UP*1.14,Vector3(18.5,2.28,48),DECK)
		for d: float in [-1.,1.]:
			var arm := p+Z*18*d
			var rivet := arm-UP*3.16
			var inner := UP*(p.y-3.16)+Z*11*d
			var paint: String = [INK,TILE,BAND,TEAL][i]
			beam(rivet,inner,1.32,HULL,true)
			beam(rivet-UP*1.14,inner-UP*1.14,.33,ICE)
			beam(rivet,inner-UP*25,.65,BRASS)
			beam(rivet,inner+UP*21,.48,IRON)
			for j in 9:
				var point := inner.lerp(rivet,j/9.)
				var gap := (1.-j/9.)*25.
				beam(point,point-UP*gap,.19,NICKEL,false,8)
				beam(point+UP*.11,point+UP*.11+Z*d*1.54,.32,GOLD)
				beam(point-UP*gap,point-UP*gap+Z*d*1.54,.28,IRON)
				beam(point-UP*gap+Z*d*1.49,point+Z*d*1.49,.088,LAMP)
			for k: float in [-1.,1.]:
				var edge := p+X*k*8.77+Z*d*11
				beam(edge-UP*1.2,edge-UP*1.2+Z*d*13,.71,paint)
				for j in 5:
					var anchor := edge+Z*d*j*2.5
					beam(anchor,anchor+UP*1.23,.068,GOLD)
					beam(anchor+UP,anchor+UP+Z*d*2.51,.06,IRON)
					beam(anchor+UP*1.1,anchor+UP*1.34,.085,ICE)
				var desk_at := arm+X*k*5.52
				if i==1:
					cyl(desk_at-UP*1.78,4.14,3.55,TILE,true)
					for j in 2:
						insulator(desk_at+Z*d*(j*5-1),7.+3*j)
				elif i==2:
					box(desk_at-UP*2.03,Vector3(10.32,3.94,11.88),RUST)
					var gauge := desk_at+UP*3.47
					box(gauge,Vector3(5.57,6.94,2.14),HULL)
					clock_face(gauge+Z*1.19+UP,2.31)
					for j in range(-4,5):
						var lamp_at := gauge+Vector3(.54*j,-2.43,1.17)
						box(lamp_at,Vector3(.32,.83,.19),MINT if j<3 else RED,false)
						box(lamp_at-Z*2.33,Vector3(.32,4.31+.29*j,.15),TEAL,false)
				else:
					var mast := desk_at+Z*d*3
					box(mast-UP*1.44,Vector3(7,2.8,13),TEAL)
					var wind := mast+UP*(14.+k*3.)
					beam(mast,wind,.26,NICKEL)
					for j in 3:
						var v := radial(j*TAU/3)*2.26
						beam(wind,wind+v,.094,GOLD)
						orb(wind+v,Vector3(1.21,.86,1.21),RED)
					for j in 6:
						var q := mast+UP*(j*1.45+.55)
						cyl(q,.43,.26,BRASS)
						cyl(q+UP*.33,.36,.21,PEARL)
					beam(mast-X*2,wind-UP*3.,.082,IRON)
					beam(mast+X*2,wind-UP*3.,.082,IRON)
			var seat := arm+Z*d*2.68
			if d<0.:
				console_panel(seat,0,paint)
				chair(seat+Z,0,TEAL)
				crate(seat+X*1.85,1.24,IRON)
				crate(seat-X*1.85,1.24,TEAL)
			else:
				desk(seat,0,TEAL)
				chair(seat+Z,0,BRASS)
				mug(seat+UP*.82-X*.66,WHITE)
				var find := seat+UP*.82
				if i==1 and s<0:
					cyl(find+UP*.16,.21,.32,TEAL,false,Vector3.ZERO,10,.29)
					for j in 6: orb(find+UP*.34+radial(j*PI/3)*.18,Vector3.ONE*.26,WHITE)
					orb(find+UP*.44,Vector3.ONE*.36,WHITE)
					orb(find+UP*.65,Vector3.ONE*.17,RED)
					beam(find+UP*.67,find+UP*.82+X*.083,.014,TEAL)
				elif i==3 and s>0:
					cyl(find+UP*.38,.29,.76,BRASS,false,Vector3.ZERO,12,.14)
					cyl(find+UP*.77,.27,.08,INK)
					cyl(find+UP*.93,.14,.25,SUN)
					cyl(find+UP*1.11,.23,.18,RUST,false,Vector3.ZERO,12,0.)
					for j in 4:
						cyl(find+UP*.91+radial(j*PI/2)*.18,.023,.32,BRASS)
				else:
					headphones(find+UP*.07)

func insulator(p: Vector3,h: float):
	cyl(p+UP*h*.5,.68,h,IRON,true)
	cyl(p+UP*h,1.17,1.42,BRASS)
	cyl(p+UP*(h+.72),.92,.27,ICE)
	for j in 10:
		var q := p+UP*(.55+(h-1.68)*j/9.)
		cyl(q,1.55,.46,TILE,false,Vector3.ZERO,12,.97)
		cyl(q-UP*.18,1.62,.12,NICKEL,false,Vector3.ZERO,12)
	cyl(p+UP*.34,1.87,.68,HULL)
	for j in 10: cyl(p+UP*.73+radial(TAU*j/10)*1.67,.119,.24,BRASS,false,Vector3.ZERO,6)

func discharge_mast():
	# Four armoured joints echo the underground vessel. The split white
	# porcelain plates leave openings for the live conductors.
	cyl(UP*231,4.5,167,BLUE,true,Vector3.ZERO,32)
	for j in 8:
		var a := TAU*j/8
		var u := radial(a)
		var last := u*6.4+UP*147
		for i in range(1,65):
			var end := radial(a+.096*i+.13*sin(3.71*i+j))*(6.5+.72*cos(i*1.92))+UP*(147+i*2.625)
			beam(last,end,.24 if j%2 else .34,PEARL if j%2 else ICE,false,6)
			last = end
		for r in [8.7,10.4]:
			var q: Vector3 = u*r
			beam(q+UP*147,q+UP*315,.43,BRASS if r>9 else NICKEL)
		for i in 12:
			var node := u*9.56+UP*(150+i*13.72)
			beam(node-u*1.4,node+u*1.4,.65,IRON)
			cyl(node,.96,2.43,TILE)
			cyl(node,1.01,.33,LAMP)
	for level in 4:
		var ring := UP*(151+level*42)
		cyl(ring,14,8,HULL,true,Vector3.ZERO,32)
		for k: float in [-1.,1.]:
			cyl(ring+UP*k*4.1,15.66,1.44,IRON,false,Vector3.ZERO,32)
			cyl(ring+UP*k*4.89,14.36,.41,ICE,false,Vector3.ZERO,32)
			cyl(ring+UP*k*5.57,11.52,.92,NICKEL,false,Vector3.ZERO,32)
		for j in 24:
			var a := TAU*j/24
			var u := radial(a)
			var t := radial(a+PI/2)
			var rot := Vector3(0,a,0)
			var slab := ring+u*14.45
			box(slab,Vector3(3.52,6.64,1.56),TILE if j%3 else BAND,false,rot)
			box(slab+u*.81,Vector3(2.86,3.1,.19),INK,false,rot)
			for k in range(-2,3):
				var grille := slab+u*.96+UP*.58*k
				box(grille,Vector3(2.54,.32,.14),ICE if j%3 else LAMP,false,rot)
			for k: float in [-1.,1.]:
				for d: float in [-1.,1.]:
					var bolt := slab+u*.76+t*d*1.19+UP*k*2.66
					beam(bolt,bolt+u*.47,.22,IRON,false,6)
				var foot := slab+UP*k*5
				beam(foot,foot-u*4+UP*k*7,.21,BRASS)
				beam(foot+UP*k*.66,foot+UP*k*2.36,.47,GOLD)
				beam(foot,foot+UP*k*.75,.64,IRON)
			if j%3==0:
				insulator(ring+u*13.51+UP*5.,8.5)

func storm_crown():
	var cap := UP*315
	cyl(cap-UP*2,39,4,DECK,true,Vector3.ZERO,48)
	cyl(cap-UP*5.5,26,3,IRON,true,Vector3.ZERO,32,36)
	cyl(cap-UP*7.6,24,1.2,ICE,false,Vector3.ZERO,32)
	cyl(cap-UP*10,15,4,HULL,true,Vector3.ZERO,32,23)
	for j in 16:
		var a := j*PI/8
		var u := radial(a)
		var t := radial(a+PI/2)
		var rot := Vector3(0,a,0)
		var outer := cap+u*38.
		box(outer-UP*2,Vector3(13.2,2.76,2.2),TILE if j%2 else BAND,false,rot)
		box(outer-UP*2+u*1.13,Vector3(10.82,.74,.13),INK,false,rot)
		box(outer-UP*2+u*1.24,Vector3(8.78,.36,.16),LAMP,false,rot)
		for d: float in [-1.,1.]:
			var joint := outer+t*d*5.52-UP*3
			beam(joint,cap+u*11-UP*25,.68,BRASS)
			beam(joint-UP*.7,cap+u*11-UP*27,.17,ICE)
			box(outer+t*d*5.76+UP*.004,Vector3(.24,.01,2.61),GOLD,false,rot)
		if j%4==0: continue
		var unit := cap+u*(30.5 if j%2 else 24.)
		var height := 13. if j%2 else 25.
		insulator(unit,height)
		var tip := unit+UP*height
		beam(tip,tip+UP*5,.31,GOLD)
		orb(tip+UP*5,Vector3.ONE*1.59,PEARL)
		beam(tip+UP*5,cap+UP*39,.25,BLUE)
		beam(tip+UP*5,cap+UP*39+u*6,.097,PEARL)
		for k in 5:
			var p := unit+UP*(height*.45+k)
			beam(p-u*2.16,p-u*1.61,.25,BRASS)
	# The hollow torus at the top ties the wires to the lightning rod.
	cyl(cap+UP*4,9,8,HULL,true,Vector3.ZERO,32)
	cyl(cap+UP*22,3.75,30,BLUE,true,Vector3.ZERO,24)
	for i in 6:
		var ring := cap+UP*(6+i*5.67)
		cyl(ring,7.31,1.41,TILE,false,Vector3.ZERO,24)
		cyl(ring+UP*.57,7.52,.26,BRASS,false,Vector3.ZERO,24)
	for i in 8:
		var u := radial(i*PI/4)
		beam(cap+u*5.45,cap+u*5.45+UP*39,.41,NICKEL)
		beam(cap+u*5.45+UP*39,cap+UP*39,.42,IRON)
	hoop(cap+UP*39,6.,1.5,ICE,FLAT)
	cyl(cap+UP*44,1.3,21,NICKEL,false,Vector3.ZERO,12,.08)
	orb(cap+UP*55,Vector3.ONE*1.89,SUN)
	stop_at("Storm crown",cap+X*30)
	stop_at("Storm watch",cap-Z*29)
	for d: float in [-1.,1.]:
		for k: float in [-1.,1.]:
			var post := cap+X*k*4.+Z*d*15.
			console_panel(post,0. if d>0 else PI,TEAL)
			chair(post+Z*d,0. if d>0 else PI,BRASS)
		# Offset the personal instruments from the four arrival lines.
		var north := cap+Z*d*23+X*4.
		var east := cap+X*d*19+Z*5.
		for table in [north,east]:
			desk(table,0,BRASS)
			mug(table+UP*.82-X*.72,WHITE)
		var p := north+UP*.82
		var q := east+UP*.82
		if d<0:
			cyl(p+UP*.27,.037,.54,NICKEL)
			cyl(p+UP*.66,.34,.12,GOLD,false,FLAT)
			for i in 8:
				var r := Vector3(cos(i*PI/4),sin(i*PI/4),0)
				beam(p+UP*.66+r*.37,p+UP*.66+r*.59,.045,BRASS)
			cyl(q+UP*.067,.4,.13,BRASS,false,Vector3.ZERO,24)
			cyl(q+UP*.14,.35,.024,INK,false,Vector3.ZERO,24)
			for i in 12:
				var r := radial(i*PI/6)
				beam(q+UP*.16+r*.27,q+UP*.16+r*.33,.009,WHITE)
			beam(q+UP*.18,q+UP*.18-X*.26,.042,WHITE)
			cyl(q+UP*.18+X*.15,.082,.3,RED,false,Vector3(0,0,-PI/2),8,0.)
		else:
			orb(p+UP*.23,Vector3(.95,.46,.54),TEAL)
			for k: float in [-1.,1.]:
				orb(p+Vector3(-.35,.292,.17*k),Vector3.ONE*.072,INK)
				orb(p+Vector3(.49,.34,.12*k),Vector3(.29,.095,.32),BLUE,false,Vector3(0,.66*k,.36))
				beam(p+UP*.45,p+UP*.72+X*k*.12,.02,ICE)
				orb(p+UP*.77+X*k*.16,Vector3.ONE*.09,ICE)
			cyl(q+UP*.47,.17,.71,TILE)
			for j in 3:
				var r := radial(j*TAU/3.)
				beam(q+UP*.31+r*.11,q+UP*.02+r*.3,.054,RED)
			cyl(q+UP*1.05,.18,.46,RED,false,Vector3.ZERO,12,0.)
			cyl(q+UP*.91,.154,.075,WHITE)
			cyl(q+UP*.54+Z*.17,.081,.041,BLUE,false,FLAT)
