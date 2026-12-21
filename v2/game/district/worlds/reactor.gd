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
	floor_limit = -60.
	cyl(-UP*22,140,4,PANEL,true,Vector3.ZERO,64)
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
		box(Vector3(15.9*d,12.025,97*s),Vector3(.5,.05,25.5),tint,false)
		for i in 9:
			box(Vector3(17*d,12.04,(85+i*2.9)*s),Vector3(.9,.08,1.32),WHITE,false,Vector3(0,.35*d*s,0))
		for i in 6:
			box(Vector3(4.5*d,12.03,(94+i*2.4)*s),Vector3(7,.06,.32),tint,false,Vector3(0,-d*s*.38,0))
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
	cyl(p+UP*.025,5.65,.05,INK,false,Vector3.ZERO,32)
	for j in range(-5,6):
		box(p+Vector3(j,.065,0),Vector3(.55,.06,2*sqrt(29-j*j)),TEAL,false)
	hoop(p+UP*.08,5.58,.11,ICE,FLAT)
	for j in 4:
		var a := (j+.5)*TAU/4.
		var v := p+radial(a)*9.32
		cyl(v+UP*1.2,.57,2.4,HULL,true)
		for i in 3:
			for d in [-1.,1.]:
				beam(v+UP*(.95+i*.67),v+UP*(.48+i*.67)+radial(a+PI/2)*d*.45,.09,ICE)

func spiral():
	# Eight metres of level deck between each pair of slopes.
	for i in 33:
		var a := i*TAU/32.
		var p := radial(a)*125+UP*(i*4-20)
		box(p-UP*.6,Vector3(9.35,1.2,13.5),DECK,true,Vector3(0,a,0))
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
	cyl(UP*145,141,4,HULL,true,Vector3.ZERO,64)
	for i in 32:
		var a := i*TAU/32.
		var u := radial(a)
		var t := u.cross(UP)
		var rot := Vector3(0,a,0)
		box(u*139+UP*61,Vector3(28,166,4),HULL if i%2 else PANEL,true,rot)
		box(u*136+t*13.2+UP*61,Vector3(1.45,162,2),INK,false,rot)
		for y in [-8,27,61,94,136]:
			var q: Vector3 = u*136+UP*y
			box(q,Vector3(27,2,.9),IRON,false,rot)
			for d in [-1.,1.]:
				box(q+t*d*8-u*.6,Vector3(5.6,.39,.42),LAMP,false,rot)
				box(q+t*d*3-u*.64,Vector3(2.3,.33,.43),INK,false,rot)
		beam(u*136+UP*141,u*16+UP*141,2.16,IRON)
		beam(u*133+UP*139,u*23+UP*139,.35,SUN if i%4==0 else BRASS)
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
	# Bright streamers turn inside the fixed cage. Only the central discharge is solid.
	cyl(UP*74,3.2,132,BLUE,true,Vector3.ZERO,32)
	cyl(UP*7,9,1.6,HULL,true,Vector3.ZERO,32)
	cyl(UP*6.16,7,.12,ICE)
	cyl(UP*.02,7,.04,INK,false,Vector3.ZERO,40)
	for r in [3.6,5.4,6.7,23.85,34.8]:
		hoop(UP*.06,r,.07,BLUE if r<7 else LAMP,FLAT,false,48)
	for j in 40:
		var a := TAU*j/40.
		var u := radial(a)
		box(u*33+UP*.045,Vector3(1.65,.07,.57),WHITE,false,Vector3(0,a+.35,0))
		box(u*22.8+UP*.03,Vector3(.26,.05,1.1),GOLD,false,Vector3(0,a,0))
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
			beam(end,end-UP*(6+i*2.5),1.18,IRON,true)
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
