@tool
extends "res://district/site.gd"

# Vertigo · mountain opera at sunrise. All coordinates are metres from the
# compass. The open apron above the stage and the hotel share an axis.
const VEIN := "f5ddd5@marble_01"
const CREAM := "fff2d3@marble_01"
const SMOKE := "8a799e@concrete_panels"
const WINE := "8c254a"
const RUBY := "d84155"
const SILK := "ffbb92"
const BRASS := "df9d55"
const GOLD := "ffe29c!"
const TUBE := "ffb97e!"
const SLATE := "443857@metal_plate"
const RAIL := "392e46"
const TILE := "cea7a7@marble_01"
const GLASS := "79699f"
const SKY := "ce9abe"
const SHALE := "a691a0@rock_face_03"
const TIMBER := "854238"
const IVORY := "fff0cd"
const WATER := "58cae6!"
const SOIL := "473142"

func build():
	flight_bounds(Catalog.VERTIGO,-70.)
	landscape(floor_limit,"b593ac@rock_face_03")
	_massif()
	_auditorium()
	_compass()
	_forecourt()
	_opera()
	_hotel()
	_garden()
	_rail()
	_crew_wing()
	_guest_wing()
	_promenade()
	_pipe_ascent()
	_windchest()
	flight([Vector3(-141,173.903,-138.05),Vector3(-119,138,-109),
		Vector3(-92,84,-74),Vector3(-56,59,-28),Vector3(-6,31,14),
		Vector3(44,21,33),Vector3(89,24,12),Vector3(98,34,-28),
		Vector3(58,42,-55),Vector3(5,31,-87),Vector3(0,28,-128),Vector3(0,27,-167)])
	for s in [-1,1]:
		# Check the west service return and both entrances to both secret rooms.
		walk_line([Vector3(-52,12,89*s),Vector3(-52,12,84*s),
			Vector3(-78,-9,28*s),Vector3(-78,-9,0),Vector3(-53,0,0),Vector3(-48,0,0)])
		walk_line([Vector3(16,12,112.5*s),Vector3(29.7,12,112.5*s),
			Vector3(29.7,12,122.1*s),Vector3(32.5,12,122.1*s),Vector3(32.5,12,124*s),
			Vector3(39.8,12,124*s),Vector3(39.8,12,128*s),Vector3(42.3,12,128*s),
			Vector3(42.3,12,123.1*s),Vector3(49.32,12,123.1*s),
			Vector3(49.32,12,136*s),Vector3(59,12,136*s)])
	for side in [-1,1]:
		for s in [-1,1]:
			walk_line([Vector3(0,12,96*s),Vector3(14*side,12,96*s),
				Vector3(14*side,12,84*s),Vector3(14*side,0,42*s),Vector3.ZERO])

func _massif():
	# An eroded western face, its inclined beds split by the cable cutting.
	for i in 22:
		var x := -251. + 34.*sin(i*2.2)
		var z := i*26.-290.
		var height := 382. + sin(i*4.8)*43. - i*6.
		rock(Vector3(x,height*.5-158,z),Vector3(122,height,77),SHALE,true,Vector3(.11,i*.93,.13))
		rock(Vector3(x+43,height*.36-149,z),Vector3(81,height*.76,62),"856f89@rock_face_03",true,Vector3(.08,i*.71,-.16))
		for j in 3:
			tree(Vector3(x+42,height*.5-131,z+j*3),14+j*3)
	for i in 24:
		var theta := i*.257
		var h := 187.+42.*sin(theta*5.)
		var axis := Vector3(cos(theta),0,sin(theta))
		var at := axis*87.
		at.z *= 1.69
		at.y = -h*.5-45.
		rock(at,Vector3(85,h,78),SHALE,true,Vector3(.12,theta*3,.28))
	# Valley teeth frame the open edge. Distant mountains stay below eye level.
	for i in 36:
		var angle := i*TAU/36.
		var p := Vector3(cos(angle)*409,-178,sin(angle)*382)
		var size := Vector3(133,235+sin(angle*7)*75,188)
		rock(p,size,"816f95@rock_face_03",false,Vector3(.07,angle,0))
		for j in 3:
			var r := 300.+19*j
			orb(Vector3(cos(angle)*r,-84+9*sin(5*angle+j),sin(angle)*r),Vector3(118,23+3*j,90),"d8b4cf")
	# Stone is cut away under the west loggia for the tram.
	box(Vector3(0,-35.5,0),Vector3(103,69,84),SHALE)
	for s in [-1,1]:
		box(Vector3(0,-29.5,s*128),Vector3(118,81,88),SHALE)
		box(Vector3(0,-35.25,s*63),Vector3(81,69.5,42),SHALE)
		for side in [-1,1]:
			for j in 5:
				box(Vector3(side*58,-30,s*(91+17*j)),Vector3(6,92,7),SMOKE)
				box(Vector3(side*58,-16,s*(91+17*j)),Vector3(7,1,8),BRASS,false)
	# The east falls straight into streaked clouds.
	for j in 11:
		var p := Vector3(47,-34,-79+j*15.8)
		box(p,Vector3(8,67,11),SMOKE)
		box(p+Vector3(4,0,0),Vector3(.7,64,1.3),BRASS,false)

func _auditorium():
	box(Vector3(0,-.5,0),Vector3(104,1,84),VEIN)
	for s in [-1,1]:
		var z := float(s)
		box(Vector3(0,11.5,126*z),Vector3(122,1,84),VEIN)
		plank(Vector3(0,0,42*z),Vector3(0,12,84*z),44,1.2,TILE)
		# Three carpet aisles and tiny illuminated step guides.
		for x in [-14,0,14]:
			var carpet := WINE if s>0 else GLASS
			plank(Vector3(x,.022,42*z),Vector3(x,12.022,84*z),8,.04,carpet,false)
			box(Vector3(x,11.972,94.95*z),Vector3(8,.06,22.1),carpet,false)
			box(Vector3(x,12.008,84*z),Vector3(8,.07,.42),BRASS,false)
			for edge in [-1,1]:
				var f: float = x+edge*3.92
				plank(Vector3(f,.052,42*z),Vector3(f,12.052,84*z),.15,.08,BRASS,false)
				for j in 13:
					var d := 2.+3.*j
					box(Vector3(f,.07+d/3.5,z*(42+d)),Vector3(.27,.09,.4),GOLD,false)
		for side in [-1,1]:
			var x := float(side)
			# Curved side boxes face the stage, with alternating seat banks.
			for j in 8:
				var ax := (j+.5)/8.
				var h := (j+1)*1.5
				var d := 44.625+j*5.25
				var length := 19.+12.*sin(PI*ax)
				var p := Vector3(x*(22+length*.5),h,d*z)
				box(p-Vector3.UP*(h+1.3)*.5,Vector3(length,h+.7,5.25),SMOKE)
				box(p-Vector3.UP*.15,Vector3(length,.3,5.25),CREAM)
				box(p-Vector3(0,.56,z*2.64),Vector3(length,.35,.11),BRASS,false)
				box(p-Vector3(0,.85,z*2.65),Vector3(length,.045,.09),TUBE,false)
				if s>0:
					for k in 12:
						var angle := -.36+k*.051
						var pt := Vector3(x*(26+k*1.28),h,d+.82*cos(angle*3))
						_seat(pt,x*angle)
						_seat(pt-Vector3(0,0,1.74),x*angle)
				else:
					# Cascading jardinieres descend towards the court.
					var bed := p+Vector3(0,.48,-.55)
					box(bed,Vector3(length-3,.96,2.3),TILE)
					box(bed+Vector3.UP*.5,Vector3(length-3.35,.09,1.97),SOIL,false)
					for k in 11:
						var leaf := bed+Vector3(x*(k-5)*1.46,.6,.35*sin(k*4.))
						shrub(leaf,.84+.27*cos(k*1.3))
						orb(leaf+Vector3.UP*.94,Vector3(.51,.42,.54),RUBY)
					if j%2==0: tree(bed+Vector3.UP*.5,5.2+ax,"broadleaf")
				if j%2==1:
					var cap := Vector3(x*22.48,h,d*z)
					cyl(cap+Vector3.UP*1.4,.35,2.8,BRASS,true)
					orb(cap+Vector3.UP*2.96,Vector3(.9,.9,.9),GOLD)
		# Broad side ramps leave either end of the tram street.
		plank(Vector3(-52,12,84*z),Vector3(-78,-9,28*z),13,2,SMOKE)
		for dx in [-5.,5.]:
			plank(Vector3(-52+dx,12.03,84*z),Vector3(-78+dx,-8.97,28*z),.2,.05,TUBE,false)
		for j in 4:
			var p := Vector3(-53.-j*6,9-j*4.85,z*(79.-j*13))
			box(p-Vector3.UP*22,Vector3(5,42,5),SLATE)
	stop_at("Orchestra aisle",Vector3(14,6,63))

func _seat(at: Vector3, lean: float):
	var rot := Vector3(0,lean,0)
	box(at+Vector3.UP*.43,Vector3(.91,.29,.77),WINE,false,rot)
	box(at+Vector3(0,.82,-.31),Vector3(.87,.95,.2),RUBY,false,rot)
	for side in [-1,1]:
		box(at+Vector3(side*.41,.34,0),Vector3(.09,.68,.47),RAIL,false,rot)
		box(at+Vector3(side*.41,.71,0),Vector3(.13,.08,.55),BRASS,false,rot)

func _compass():
	for r in [6.,23.8,24.3,31.]:
		hoop(Vector3(0,.016,0),r,.09,BRASS,Vector3(PI/2,0,0),false,64)
	for j in 64:
		var angle := j*TAU/64
		var p := Vector3(sin(angle),0,cos(angle))
		var width := .31 if j%8==0 else .15
		box(p*22.3+Vector3.UP*.014,Vector3(width,.025,2.6 if j%4==0 else 1.),BRASS,false,Vector3(0,angle,0))
		if j%8==0:
			plank(p*3+Vector3.UP*.021,p*18+Vector3.UP*.021,.64,.02,BRASS,false)
			for side in [-1,1]:
				plank(p.rotated(Vector3.UP,.24*side)*6+Vector3.UP*.021,p*18+Vector3.UP*.021,.23,.02,BRASS,false)
	for s in [-1,1]:
		var at := Vector3(s*39,0,0)
		channel(at)
		box(at+Vector3.UP*.02,Vector3(10,.04,12),GLASS,false)
		for edge in [-1,1]:
			box(at+Vector3(edge*5,.04,0),Vector3(.2,.08,12),WATER,false)
			for j in 5:
				plank(at+Vector3(edge*4,.08,-4+2*j),at+Vector3(0,.08,-5.7+2*j),.4,.05,WATER,false)
			var basin := Vector3(s*24,0,edge*18)
			cyl(basin+Vector3.UP*.7,4.8,1.4,CREAM,true)
			cyl(basin+Vector3.UP*1.42,4.4,.07,"6bccc3")
			cyl(basin+Vector3.UP*2.4,.84,2,BRASS,true)
			cyl(basin+Vector3.UP*3.46,.85,.64,BRASS,false,Vector3.ZERO,24,2.36)
			for j in 16:
				var axis := Vector3(cos(j*PI/8),0,sin(j*PI/8))
				beam(basin+axis*2.35+Vector3.UP*3.76,basin+axis*2.65+Vector3.UP*1.42,.045,WATER)
	stop_at("Ticket court",Vector3.ZERO)


# A Deco fan projects five sun rays over each principal entrance.
func _fan(p: Vector3, r: float, rise: float):
	for layer in [1.,.93,.67]:
		var last: Vector3 = p-Vector3.RIGHT*r*layer
		for j in range(1,25):
			var theta := j*PI/24
			var point: Vector3 = p+Vector3(-cos(theta)*r,sin(theta)*rise,0)*layer
			beam(last,point,r*.023 if layer==1. else r*.009,BRASS if layer!=.93 else GOLD)
			last = point
			if j%3==0 and layer==1.:
				beam(p,point,r*.012,BRASS)
	for j in [-2,-1,0,1,2]:
		var h := (1.-absf(j)*.14)*rise
		box(p+Vector3(j*.04*r,.4*rise,0),Vector3(.032*r,h,.078*r),GOLD if j==0 else BRASS,false)

func _pillar(p: Vector3, h: float):
	box(p+Vector3.UP*h*.5,Vector3(1.48,h,1.48),SLATE)
	for side in [-1.,1.]:
		for z in [-1.,1.]:
			cyl(p+Vector3(.76*side,h*.5,.76*z),.14,h,BRASS)
	for y in [1.,h-1.]:
		box(p+Vector3.UP*y,Vector3(2.2,1.8,2.2),TILE)
		box(p+Vector3.UP*y,Vector3(2.3,.2,2.3),GOLD,false)
	box(p+Vector3.UP*h,Vector3(3.4,.52,3.4),BRASS,false)

func _opera():
	# A real proscenium wraps the launch stage, framed by folded velour.
	cyl(Vector3(0,12.018,121),13,.03,TIMBER)
	hoop(Vector3(0,12.07,121),12.5,.11,BRASS,Vector3(PI/2,0,0),false,48)
	for side in [-1,1]:
		for j in 6:
			var p := Vector3(side*(19.+j*1.45),12,104)
			cyl(p+Vector3.UP*17,1.12,34,WINE if j%2 else RUBY,j%2==0)
			orb(p+Vector3.UP*33,Vector3(3,4,4),WINE)
			cyl(p+Vector3.UP*12,1.22,.67,BRASS)
			cyl(p+Vector3.UP*.54,1.23,.15,BRASS)
		_pillar(Vector3(side*16.6,12,104),35)
		_pillar(Vector3(side*16.6,12,138),35)
		# Side boxes and private loggias.
		if side<0: continue
		for j in 3:
			var p := Vector3(-39,13+j*8,104)
			box(p+Vector3.UP*2,Vector3(20,7,5.6),WINE)
			cyl(p,10,.6,CREAM,true,Vector3.ZERO,24)
			for k in 14:
				var angle := (k-6.5)*.18
				var pt := p+Vector3(9.8*sin(angle),1,-9.8*cos(angle))
				box(pt,Vector3(1.78,1.6,.36),BRASS,false,Vector3(0,-angle,0))
			if side==1:
				for n in 9: _seat(p+Vector3(1.42*(n-4),.3,-5),0)
				for n in 5: _seat(p+Vector3(2.25*(n-2),.3,-6.65),0)
				for k in [-1.,1.]:
					beam(p+Vector3(k*.25,1.1,-9.5),p+Vector3(k*.25,1.1,-10.2),.22,RAIL)
					beam(p+Vector3(k*.25,1.1,-10.2),p+Vector3(k*.25,1.1,-10.36),.28,BRASS)
	for j in 19:
		orb(Vector3((j-9)*1.92,43+cos(j*.69)*1.9,104),Vector3(3.8,8.5,3),WINE)
	for z in [104.,138.]:
		_fan(Vector3(0,42,z),27,21)
		box(Vector3(0,46,z),Vector3(62,2.4,2.5),SLATE)
		box(Vector3(0,45,z),Vector3(62,.24,2.65),TUBE,false)
	for x in [-16.6,16.6]:
		box(Vector3(x,46,121),Vector3(2,2,34),SLATE)
	for j in 7:
		box(Vector3(0,46,107+j*4.3),Vector3(34,.55,.55),BRASS,false)
		for x in [-8.,8.]: lamp(Vector3(x,45.33,107+j*4.3))
	sign_text(Vector3(0,43.6,101.7),"O P E R A    A L T A",2.34,GOLD,PI)
	# A painted moon, the cliff reveal, and the backdrop walk behind.
	box(Vector3(-12,29,150),Vector3(54,34,.7),GLASS)
	for i in 13:
		var p := Vector3(-37+i*4.,12,149.4)
		var h := 3.+sin(i*1.53)*2
		box(p+Vector3.UP*h*.5,Vector3(3.92,h,.5),SKY,false)
	cyl(Vector3(0,31,149),10,.6,GOLD,false,Vector3(PI/2,0,0),48)
	cyl(Vector3(-4,34,148.5),9.8,.7,GLASS,false,Vector3(PI/2,0,0),48)
	stop_at("Moon stage",Vector3(0,12,120))

func _hotel():
	# Staggered lavender curtain wall, running in a crescent behind the lobby.
	for side in [-1.,1.]:
		for j in 6:
			var t := .15+j*.257
			var p := Vector3(side*(18+54*sin(t)),12,-94-64*cos(t))
			var rot := Vector3(0,-side*t,0)
			var h := 122.-j*13.
			var bottom := 21. if side>0 and j<4 else 12.
			var at := Vector3(p.x,bottom,p.z)
			if j<4: box(Vector3(p.x,-29,p.z),Vector3(18,81,21),SMOKE,true,rot)
			if j>=4: rock(Vector3(p.x,-23,p.z),Vector3(28,65,30),SHALE)
			box(at+Vector3.UP*h*.5,Vector3(16,h,16),GLASS,true,rot)
			for n in range(-2,3):
				var v := Vector3(n*3.2,h*.5,8.25).rotated(Vector3.UP,rot.y)
				box(at+v,Vector3(.28,h,.6),BRASS,false,rot)
				if n<2:
					var q := Vector3(1.6,0,0).rotated(Vector3.UP,rot.y)
					box(at+v+q,Vector3(2.95,h*.97,.1),SKY if (n+j)%3==0 else GLASS,false,rot)
			for level in range(0,int(h),6):
				box(at+Vector3.UP*level,Vector3(16.4,.48,16.84),RAIL,false,rot)
				if level%18==0:
					box(at+Vector3.UP*level,Vector3(16.6,.2,17.1),GOLD,false,rot)
			box(at+Vector3.UP*h,Vector3(16.5,1.8,17),BRASS,false,rot)
			for n in [-1,0,1]:
				var spike := at+Vector3(n*4,h,0)
				cyl(spike+Vector3.UP*5,.53,10+6*(1-abs(n)),GOLD,false,Vector3.ZERO,8,.05)
		for z in [-105.,-123.,-141.,-159.]:
			_pillar(Vector3(16*side,12,z),32)
			beam(Vector3(side*16,27,z),Vector3(side*11,44,z),.43,BRASS)
		for n in 4:
			var x: float = side*(11.+n*1.5)
			box(Vector3(x,11.989,-128),Vector3(.18,.03,80),BRASS,false)
	for n in 6:
		var p := Vector3(-25,12,-108-7*n)
		orb(p+Vector3.UP*.41,Vector3(4.2,.83,3.4),WINE)
		cyl(p+Vector3.UP*.74,.86,1.45,TIMBER)
		shrub(p+Vector3.UP*1.48,1.04)
	box(Vector3(0,45,-132),Vector3(38,2,69),SKY)
	for z in [-104.,-132.,-159.]:
		_fan(Vector3(0,43,z),18,13)
		beam(Vector3(-18,43,z),Vector3(18,43,z),.45,GOLD)
	sign_text(Vector3(0,45,-97.25),"H Ô T E L    D U    C I E L",2.08,GOLD)
	# Taxi shell facing down the slope, with an open driver window.
	var car := Vector3(-22,12,-94)
	box(car+Vector3.UP*.76,Vector3(2.4,.96,5.36),"ff9d39")
	box(car+Vector3.UP*1.27,Vector3(2.43,.12,5.4),RAIL,false)
	box(car+Vector3(0,2.18,-.48),Vector3(2.2,.18,2.9),"ff9d39",false)
	box(car+Vector3(0,2.43,-.48),Vector3(.85,.37,.43),GOLD,false)
	sign_text(car+Vector3(0,2.44,-.25),"TAXI",.22,RAIL)
	for side in [-1.,1.]:
		for z in [-1.76,1.76]:
			var wheel := car+Vector3(1.18*side,.46,z)
			cyl(wheel,.47,.27,RAIL,false,Vector3(0,0,PI/2))
			cyl(wheel,.22,.29,BRASS,false,Vector3(0,0,PI/2))
		for z in [-1.85,.92]:
			beam(car+Vector3(side*1.04,1,z),car+Vector3(side*1.04,2.1,z),.08,RAIL)
		box(car+Vector3(.52*side,1.42,-.19),Vector3(.72,.89,.23),WINE,false)
		orb(car+Vector3(.84*side,.79,2.7),Vector3(.42,.42,.1),GOLD)
	box(car+Vector3(.54,1.94,.98),Vector3(.72,.32,.06),IVORY,false)
	sign_text(car+Vector3(.54,1.94,1.02),"PREMIERE\nBOX  07",.086,RAIL)
	stop_at("Hotel portico",Vector3(-19,12,-94))
	stop_at("Sky lobby",Vector3(0,12,-135))


func _garden():
	# Stepped conservatory hanging over the eastern precipice.
	box(Vector3(34,11.5,-70),Vector3(21,1,28),CREAM)
	box(Vector3(34,2,-69.95),Vector3(21,19,27.9),SHALE)
	box(Vector3(64,11,-65),Vector3(43,2,38),CREAM)
	for j in 5:
		var p := Vector3(46+j*8,12,-65)
		var arc := p+Vector3(0,2,-18)
		for n in range(1,19):
			var a := PI*n/18.
			var end := p+Vector3(0,2+15*sin(a),-18*cos(a))
			beam(arc,end,.25,BRASS)
			arc = end
			if n%4==1: beam(end,Vector3(78,end.y,end.z),.12,GOLD)
		for side in [-1.,1.]:
			beam(p+Vector3(0,0,18*side),p+Vector3(0,2,18*side),.25,BRASS,true)
			var bed := p+Vector3(0,0,12*side)
			box(bed+Vector3.UP*.37,Vector3(6.8,.74,4.7),TILE)
			box(bed+Vector3.UP*.79,Vector3(6.55,.14,4.45),SOIL,false)
			tree(bed+Vector3.UP*.83,5.9,"broadleaf")
			for k in 12:
				var t := TAU*k/12.
				var offset := Vector3(1.6*sin(t),4.2+.37*sin(t*6.3),1.6*cos(t))
				orb(bed+offset,Vector3(.31,.38,.31),"ffc12d")
				grass(bed+Vector3(2.5*sin(t),.83,2*cos(t)),.55+.23*sin(t*3))
			var z: float = -65.+side*9.
			box(Vector3(p.x,12.02,z),Vector3(8,.04,.24),"71bdc6",false)
		if j%2==0:
			_cafe_table(p+Vector3(0,0,-4.5))
			_cafe_table(p+Vector3(0,0,4.5))
	var can := Vector3(62,12,-55)
	cyl(can+Vector3.UP*.25,.25,.5,"259394")
	beam(can+Vector3(.18,.2,0),can+Vector3(.67,.51,0),.065,"259394")
	hoop(can+Vector3(-.05,.54,0),.26,.042,BRASS)
	beam(can+Vector3(0,4.28,1.95),can+Vector3(0,2.5,0),.068,"74773e")
	cyl(can+Vector3.UP*2.4,.28,.44,BRASS,false,Vector3.ZERO,16,.11)
	orb(can+Vector3.UP*2.17,Vector3(.19,.21,.19),GOLD)
	for n in 6:
		var x := 46.+n*7
		beam(Vector3(x,10,-51),Vector3(x-13,-23,-76),1.1,SLATE)
		beam(Vector3(x-13,-23,-76),Vector3(x,10,-79),1.,SLATE)
	box(Vector3(70,-22,-76),Vector3(24,66,9),SHALE)
	# A single brass span crosses high over the amphitheatre.
	for x in [88.,-123.]:
		for dx in [-4.,4.]:
			cyl(Vector3(x+dx,28,-77),2.4,156,SMOKE,true)
			cyl(Vector3(x+dx,28,-74.58),.21,156,GOLD)
			for y in range(-41,107,12):
				beam(Vector3(x+dx,y,-77),Vector3(x-dx,y+12,-77),.25,BRASS)
		box(Vector3(x,107,-77),Vector3(19,2,18),VEIN)
		for n in 3:
			cyl(Vector3(x+(n-1)*5,124,-84),1.6,34+8*(1-abs(n-1)),GLASS,true)
			cyl(Vector3(x+(n-1)*5,146,-84),.4,14+8*(1-abs(n-1)),GOLD)
	box(Vector3(-17.5,107,-77),Vector3(211,2,10),VEIN)
	for side in [-1.,1.]:
		var z: float = -77+side*4.9
		beam(Vector3(-123,106,z),Vector3(88,106,z),.26,GOLD)
		var prev := Vector3(-123,134,z)
		for j in range(1,31):
			var k := j/30.
			var p := Vector3(-123+211*k,134-23*sin(PI*k),z)
			beam(prev,p,.34,BRASS)
			beam(p,Vector3(p.x,108,z),.09,RAIL)
			prev = p
	stop_at("Citrus conservatory",Vector3(62,12,-65))
	stop_at("Garden crossing",Vector3(0,108,-77))

func _cafe_table(at: Vector3):
	cyl(at+Vector3.UP*.72,.81,.13,IVORY,true,Vector3.ZERO,20)
	cyl(at+Vector3.UP*.35,.1,.7,BRASS)
	cyl(at+Vector3.UP*.03,.34,.06,RAIL)
	cyl(at+Vector3.UP*.94,.095,.34,"65b4b2")
	for j in 3:
		var angle := j*TAU/3
		var offset := Vector3(sin(angle),0,cos(angle))
		chair(at+offset*1.22,angle,GLASS)
		cyl(at+offset*.48+Vector3.UP*.81,.17,.035,TILE)
		cyl(at+offset*.48+Vector3.UP*.89,.091,.126,IVORY)
		orb(at+Vector3.UP*1.17+offset*.1,Vector3(.17,.18,.17),RUBY)

func _rail():
	# The funicular zigzags west of the auditorium. At its foot, a short
	# transverse route connects the lower tram stop to the orchard ramps.
	box(Vector3(-93,-10,0),Vector3(82,2,78),TILE)
	box(Vector3(-93,-40.5,0),Vector3(81,59,77),SHALE)
	plank(Vector3(-53,0,0),Vector3(-78,-9,0),14,1.8,SMOKE)
	box(Vector3(-52, -.5,0),Vector3(3,1,14),VEIN)
	# Marble colonnade and vaulted shelter over the lower street.
	for x in [-74.,-98.]:
		for z in [-34.,-17.,0.,17.,34.]:
			if x< -90 or (absf(z)>10 and absf(z)<30):
				_pillar(Vector3(x,-9,z),13)
	box(Vector3(-86,4.8,0),Vector3(27,1.6,75),CREAM)
	for z in [-32.,-16.,0.,16.,32.]:
		lamp(Vector3(-86,3.6,z))
		_fan(Vector3(-86,5.4,z),13,6)
	for x in [-87.,-85.]:
		box(Vector3(x,-8.94,0),Vector3(.15,.12,77),RAIL,false)
	for j in 42:
		box(Vector3(-86,-8.975,-37+1.8*j),Vector3(3.8,.05,.33),TIMBER,false)
	_tram(Vector3(-86,-9,0),false)
	stop_at("Tram interchange",Vector3(-81,-9,9))
	# Great organ enclosed in the west cliff.
	box(Vector3(-120,1,16),Vector3(5,34,38),SHALE)
	for i in 20:
		var h := 15.+13*absf(i-9.5)/9.5
		var at := Vector3(-113,-9,1.72*i+1.2)
		cyl(at+Vector3.UP*h*.5,.73,h,BRASS,true)
		cyl(at+Vector3.UP*(h+.05),.61,.13,RAIL)
		for y in [1.5,3.9,h-.74]:
			cyl(at+Vector3.UP*y,.82,.38,GOLD)
		box(at+Vector3(.71,3,0),Vector3(.07,.69,.92),RAIL,false)
		if i%5==0:
			var note: String = ["D","F","A","D"][int(i/5)]
			sign_text(at+Vector3(.86,1.5,0),note,.44,RAIL,PI/2)
	for j in 2:
		console_panel(Vector3(-109,-9,18+j*2),PI/2,TIMBER)
		chair(Vector3(-107.7,-9,18+j*2),PI/2,WINE)
	stop_at("Organ grotto",Vector3(-106,-9,16))
	var base := Vector3(-126,-9,12)
	var top := Vector3(-153,173,-150)
	# A second inclined service way hugs the cliff and can be grappled.
	plank(base,top,13,3,RAIL)
	for dx in [-4.2,-1.15,1.15,4.2]:
		plank(base+Vector3(dx,.19,0),top+Vector3(dx,.19,0),.25,.25,BRASS,false)
	for j in 166:
		var p := base.lerp(top,j/166.)
		box(p+Vector3.UP*.12,Vector3(6,.26,.42),TIMBER,false,Vector3(.84,.16,0))
		box(p+Vector3.UP*.24,Vector3(.42,.25,.36),SLATE,false)
	for j in 8:
		var p := base.lerp(top,j/8.)
		box(p+Vector3(-3,-57,0),Vector3(8.2,109.8,7),SLATE)
		beam(p+Vector3(-3,-27,0),p+Vector3(1,-3,13),.84,BRASS)
		rock(p+Vector3(-43,-50,0),Vector3(76,94,61),SHALE)
	# At the summit the rack flattens, carrying a car into the stone collar.
	box(Vector3(-153,170,-151),Vector3(39,6,26),VEIN)
	rock(Vector3(-166,93,-166),Vector3(66,145,50),SHALE)
	for dx in [-1.15,1.15]:
		box(Vector3(-153+dx,173.09,-151),Vector3(.23,.18,26),RAIL,false)
	_tram(Vector3(-153,173,-151),true)
	for z in [-162.,-142.]:
		for x in [-165.,-147.]:
			_pillar(Vector3(x,173,z),9)
	box(Vector3(-156,182.5,-152),Vector3(22,1,24),SLATE)
	_fan(Vector3(-156,182,-140),11,8)
	stop_at("Funicular brake",Vector3(-141,173,-141))

func _tram(at: Vector3, summit: bool):
	var paint := RUBY if summit else "388c97"
	box(at+Vector3.UP*.55,Vector3(3.9,.66,13),paint)
	box(at+Vector3.UP*4.,Vector3(4.25,.45,13.7),RAIL)
	box(at+Vector3.UP*3.7,Vector3(4.16,.24,13.22),GOLD,false)
	for s in [-1.,1.]:
		plank(at+Vector3(1.92*s,.88,0),at+Vector3(4.99*s,0,0),2.7,.2,BRASS)
		for end in [-1.,1.]:
			box(at+Vector3(s*1.86,1.24,4*end),Vector3(.18,.93,5.1),paint)
			for j in 5:
				var z: float = end*(1.42+1.24*j)
				beam(at+Vector3(1.86*s,1.6,z),at+Vector3(1.86*s,3.71,z),.056,BRASS)
				chair(at+Vector3(s*1.41,.88,z*.83),s*PI/2,WINE)
			cyl(at+Vector3(1.75*s,.38,4*end),.39,.34,RAIL,false,Vector3(0,0,PI/2))
		box(at+Vector3(0,1.41,s*6.41),Vector3(3.9,1.12,.2),paint)
		box(at+Vector3(0,3.34,s*6.48),Vector3(3.82,.57,.19),RAIL,false)
		sign_text(at+Vector3(0,3.34,s*6.59),"SUMMIT  /  9" if summit else "OPERA  /  7",.37,GOLD,0. if s>0 else PI)
		orb(at+Vector3(0,1.38,6.57*s),Vector3(.54,.54,.18),GOLD)
	console_panel(at+Vector3(0,.88,-5.9))
	beam(at+Vector3(0,.88,3.6),at+Vector3(0,3.82,3.6),.042,BRASS)
	for j in 7: box(at+Vector3(0,.89,-4+j),Vector3(.11,.02,.51),IVORY,false)
	if summit:
		_bird(at+Vector3(0,2.01,-5.68),1.)
	else:
		box(at+Vector3(1.09,1.08,1.17),Vector3(.12,.29,1.18),IVORY,false)
		sign_text(at+Vector3(1.02,1.08,1.17),"MOON, ONE WAY",.108,RAIL,-PI/2)
	stop_at("First class" if summit else "Tram aisle",at+Vector3.UP*.88)

func _bird(at: Vector3, k: float):
	orb(at+Vector3(0,.25,0)*k,Vector3(.36,.5,.45)*k,GLASS)
	orb(at+Vector3(0,.49,.14)*k,Vector3(.29,.29,.29)*k,"679792")
	for s in [-1.,1.]:
		orb(at+Vector3(.09*s,.51,.24)*k,Vector3(.046,.046,.046)*k,RAIL)
		orb(at+Vector3(.14*s,.27,-.02)*k,Vector3(.14,.27,.35)*k,SLATE)
	cyl(at+Vector3(0,.63,.13)*k,.16*k,.05*k,RAIL)
	cyl(at+Vector3(0,.69,.11)*k,.12*k,.1*k,WINE,false,Vector3.ZERO,12,.16*k)
	cyl(at+Vector3(0,.47,.32)*k,.057*k,.14*k,"ffb527",false,Vector3(PI/2,0,0),8,0.)


func _annex(s: float):
	# Both east wings have a delivery entrance, two public entrances,
	# offset service doors and a private room inside the fire partitions.
	var wall := WINE if s>0 else GLASS
	box(Vector3(37,20,125*s),Vector3(39,1,40),TILE)
	box(Vector3(37,15.75,144*s),Vector3(38,7.5,.45),wall)
	for x in [18.,56.]:
		for row in [[106,110],[115,134],[139,144]]:
			var dz := float(row[1]-row[0])
			var p := Vector3(x,15.75,s*(row[0]+dz*.5))
			box(p,Vector3(.4,7.5,dz),TILE)
			box(p-Vector3.UP*2.95,Vector3(.47,1.5,dz),wall,false)
		for z in [112.5,136.5]:
			box(Vector3(x,18.1,z*s),Vector3(.55,2.8,5),wall)
			for dz in [-2.5,2.5]:
				beam(Vector3(x,12,(z+dz)*s),Vector3(x,18,(z+dz)*s),.14,BRASS)
			box(Vector3(x,16.67,z*s),Vector3(.6,.14,5),GOLD,false)
	for x in [24.,50.]:
		box(Vector3(x,12.67,106*s),Vector3(12,1.34,.45),wall)
		for dx in [-6.,0.,6.]:
			beam(Vector3(x+dx,13,106*s),Vector3(x+dx,19.5,106*s),.15,BRASS,true)
	box(Vector3(37,18.2,106*s),Vector3(38,2.6,.5),wall)
	# Daylight through the double-length staff aisles.
	for z in [113.,137.]:
		for x in [24.,36.,50.]:
			lamp(Vector3(x,19.2,z*s))
			box(Vector3(x,12.016,z*s),Vector3(11,.03,9),wall,false)
			for off in [-4.36,4.36]:
				box(Vector3(x,12.04,(z+off)*s),Vector3(10.9,.04,.085),BRASS,false)
		for d in [-4.5,3.7]:
			box(Vector3(37,15.75,(z+d)*s),Vector3(.4,7.5,4.3),wall)
	# Secret room entry through a screen, exit through the opposite recess.
	for z in [120.,130.]:
		box(Vector3(36,15.75,z*s),Vector3(11,7.5,.48),SMOKE)
		for x in [20.,52.]:
			box(Vector3(x,15.75,z*s),Vector3(4,7.5,.52),wall)
	for edge in [-1.,1.]:
		var x: float = 36+edge*5.
		box(Vector3(x,15.75,(125-edge*1.42)*s),Vector3(.5,7.5,7.14),SMOKE)
		box(Vector3(x+edge*2.7,15.75,(125+edge*2.9)*s),Vector3(.5,7.5,5.8),wall)
		# Brass top and bottom trim tie the wings to the lobby.
		for y in [12.28,16.3]:
			box(Vector3(36,y,(125+5.29*edge)*s),Vector3(11,.15,.12),BRASS,false)
	box(Vector3(36,15.75,125*s),Vector3(.75,.65,.75),BRASS,false)
	beam(Vector3(36,15.75,125*s),Vector3(36,19.44,125*s),.035,RAIL)
	lamp(Vector3(36,15.34,125*s))
	for j in 4:
		var x := 21.+j*10.
		box(Vector3(x,19.1,125*s),Vector3(.4,.74,38),TIMBER,false)
		box(Vector3(x,20.7,125*s),Vector3(.08,.34,38),BRASS,false)

func _crew_wing():
	_annex(1.)
	sign_text(Vector3(36,18,105.69),"C O S T U M E S    /    7",.82,GOLD,PI)
	# The four illuminated dressing mirrors each have an actor's mask.
	for j in 4:
		var x := 21.+j*2.32
		var at := Vector3(x,12,118.1)
		desk(at,PI,TIMBER)
		chair(at-Vector3.BACK*.97,PI,WINE)
		box(at+Vector3(0,1.53,.47),Vector3(1.92,1.77,.21),BRASS)
		box(at+Vector3(0,1.57,.34),Vector3(1.48,1.38,.15),"c4c1d7",false)
		for edge in [-1.,1.]:
			for n in 6: orb(at+Vector3(.81*edge,1.06+n*.2,.27),Vector3(.14,.14,.14),GOLD)
		var mask := at+Vector3(0,1.62,.18)
		orb(mask,Vector3(.57,.75,.16),IVORY)
		for edge in [-1.,1.]:
			orb(mask+Vector3(.117*edge,.087,-.08),Vector3(.14,.081,.057),WINE)
			if j==3:
				orb(mask+Vector3(edge*.108,-.09,-.094),Vector3(.261,.084,.082),RAIL,false,Vector3(0,0,edge*.41))
		cyl(at+Vector3(-.61,.93,-.14),.105,.24,BRASS)
		for k in 4:
			beam(at+Vector3(-.61,.91,-.14),at+Vector3(-.71+k*.064,1.19,-.14),.017,RAIL)
		orb(at+Vector3(.48,.94,-.1),Vector3(.18,.22,.18),RUBY)
		cyl(at+Vector3(.48,1.1,-.1),.062,.1,GOLD)
	stop_at("Dressing room",Vector3(26,12,115))
	# Scene dock. Fish in jackets play a string quartet on the reverse.
	box(Vector3(48,14.1,115),Vector3(8.4,4.1,.25),"3a7893")
	for i in 14:
		orb(Vector3(44.45+.55*i,13+.33*sin(i*1.35),114.83),Vector3(.72,.45,.13),"7ec4d2")
	for j in 4:
		var fish := Vector3(45.+j*2,14.14,115.2)
		orb(fish,Vector3(1,.67,.11),SILK)
		orb(fish+Vector3(.26,.081,.07),Vector3(.1,.1,.06),RAIL)
		box(fish+Vector3(-.49,0,0),Vector3(.44,.44,.085),BRASS,false,Vector3(0,0,.78))
		box(fish+Vector3(0,-.54,0),Vector3(.61,.55,.061),RAIL,false)
		box(fish+Vector3(0,-.32,.05),Vector3(.29,.12,.06),RUBY,false)
		orb(fish+Vector3(.43,-.4,.1),Vector3(.28,.72,.11),TIMBER)
		beam(fish+Vector3(.42,-.4,.1),fish+Vector3(.66,.37,.11),.047,RAIL)
		for n in [-.7,.7]: orb(fish+Vector3(n,-1.89,0),Vector3(.34,.36,.39),RAIL)
	for j in 5:
		crate(Vector3(45+j*2.1,12,109),1.1+.14*j)
		locker(Vector3(54.8,12,119+j*1.45),-PI/2)
	# A red tassel is the only brightly coloured object between the flats.
	beam(Vector3(29,19.3,122),Vector3(29,13.46,122),.043,RUBY)
	cyl(Vector3(29,13.37,122),.21,.38,RUBY,false,Vector3.ZERO,12,.065)
	var moon := Vector3(43.97,15.52,128)
	cyl(moon,2.51,.15,GOLD,false,Vector3(0,0,PI/2),32)
	cyl(moon+Vector3(.13,.4,-.79),2.38,.14,WINE,false,Vector3(0,0,PI/2),32)
	desk(Vector3(35,12,125),0,TIMBER)
	chair(Vector3(35,12,125.95),0,WINE)
	box(Vector3(35,12.85,125),Vector3(1.04,.041,.62),IVORY,false)
	for i in 8:
		box(Vector3(35,12.88,124.76+i*.06),Vector3(.9,.015,.013),RAIL,false)
		orb(Vector3(35+.33*sin(i),12.9,124.76+i*.06),Vector3(.075,.025,.047),RAIL)
	beam(Vector3(34.31,12.86,125),Vector3(34.31,13.4,125),.035,BRASS)
	cyl(Vector3(34.31,13.44,125),.22,.2,GOLD,false,Vector3.ZERO,12,.12)
	sign_text(Vector3(36,13.73,129.73),"PROMPT   /   BOX 07",.34,GOLD,PI)
	stop_at("Whisper box",Vector3(37.4,12,124))
	# Fly controls, counterweight rack and rehearsal seats.
	for i in 8:
		var p := Vector3(21+i*1.72,12,141.)
		beam(p+Vector3.UP,p+Vector3.UP*7.4,.062,BRASS)
		var h := 2.41+.7*cos(i*.96)
		box(p+Vector3.UP*h,Vector3(.88,1.43,.54),SLATE)
		box(p+Vector3.UP*h,Vector3(.96,.086,.58),GOLD,false)
		cyl(p+Vector3.UP*6.92,.41,.18,RAIL,false,Vector3(PI/2,0,0))
		box(p+Vector3(0,.5,-.87),Vector3(1.46,1,.77),TIMBER)
		beam(p+Vector3(0,1,-.87),p+Vector3(0,1.42,-1.25),.047,BRASS)
		orb(p+Vector3(0,1.42,-1.25),Vector3(.17,.17,.17),RUBY)
	for n in 2:
		console_panel(Vector3(44+n*2,12,133))
		chair(Vector3(44+n*2,12,134))
	for j in 5:
		_seat(Vector3(44+1.7*j,12,140),0)
		_seat(Vector3(44+1.7*j,12,142),0)
	stop_at("Fly gallery",Vector3(27,12,136))


func _guest_wing():
	_annex(-1.)
	sign_text(Vector3(36,18,-105.69),"B R E A K F A S T    /    S U I T E S",.72,GOLD)
	for i in 4:
		var x := 22.+1.83*i
		box(Vector3(x,12.54,-115),Vector3(1.82,1.08,1.05),TIMBER)
		box(Vector3(x,13.1,-115),Vector3(1.83,.12,1.19),VEIN,false)
		chair(Vector3(x,12,-116.2),PI,WINE)
		box(Vector3(x,14.05,-118),Vector3(1.82,2.89,.27),TIMBER)
		for row in 5:
			box(Vector3(x,13.24+row*.46,-117.77),Vector3(1.8,.064,.36),BRASS,false)
			for col in 4:
				var p := Vector3(x-.67+.45*col,13.43+.46*row,-117.76)
				box(p,Vector3(.382,.33,.04),SLATE,false)
				if (row+col+i)%4:
					orb(p+Vector3.BACK*.085,Vector3(.15,.21,.05),IVORY)
					beam(p+Vector3.BACK*.1,p+Vector3(0,-.16,.13),.021,BRASS)
	# Concierge telephone, brass bell and cord leading behind reception.
	cyl(Vector3(22.3,13.22,-114.8),.18,.087,RAIL)
	orb(Vector3(22.3,13.31,-114.8),Vector3(.29,.24,.29),BRASS)
	cyl(Vector3(22.3,13.45,-114.8),.044,.11,GOLD)
	box(Vector3(25.5,13.245,-115),Vector3(.61,.17,.4),RAIL,false)
	beam(Vector3(25.24,13.4,-115),Vector3(25.76,13.4,-115),.055,BRASS)
	beam(Vector3(28,14.9,-117.55),Vector3(29.6,14.9,-117.55),.035,GOLD)
	beam(Vector3(29.6,14.9,-117.55),Vector3(29.6,14.9,-122.1),.035,GOLD)
	beam(Vector3(29.6,14.9,-122.1),Vector3(31.6,14.9,-122.1),.035,GOLD)
	stop_at("Reception",Vector3(25,12,-113))
	for x in [42.,47.5,53.]:
		for z in [-109.3,-115.]: _cafe_table(Vector3(x,12,z))
	# Breakfast is served next to the service hatch.
	box(Vector3(49,12.58,-118.61),Vector3(11,1.16,1.06),TIMBER)
	for i in 6:
		var p := Vector3(44.6+1.69*i,13.18,-118.6)
		cyl(p,.56,.075,IVORY)
		orb(p+Vector3.UP*.18,Vector3(1.03,.51,.96),BRASS)
		cyl(p+Vector3.UP*.45,.072,.13,RAIL)
	stop_at("Breakfast salon",Vector3(50,12,-112))
	# Luggage room. Hatbox stacks, dropped claim checks, a postcard grid.
	for j in 5:
		var x := 32.6+j*1.65
		for i in range(2+j%3):
			var p := Vector3(x,12.36+i*.72,-129)
			cyl(p,.61,.7,RAIL,true)
			cyl(p+Vector3.UP*.24,.63,.075,BRASS)
			box(p+Vector3(0,0,.62),Vector3(.3,.15,.024),IVORY,false)
		desk(Vector3(x,12,-120.9),PI)
		for n in 2:
			var card := Vector3(x-.48+.81*n,13.96+.39*sin(j+2*n),-120.31)
			box(card,Vector3(.7,.51,.045),IVORY,false)
			box(card+Vector3.FORWARD*.04,Vector3(.61,.42,.028),SKY,false)
			orb(card+Vector3(.14,.09,-.067),Vector3(.17,.17,.025),GOLD)
			box(card+Vector3(0,-.135,-.06),Vector3(.61,.143,.017),"67a1af",false)
	lamp(Vector3(35.8,12.48,-121.1))
	stop_at("Porter's room",Vector3(36,12,-125))
	for i in 6:
		locker(Vector3(21+i*1.2,12,-143),0,IVORY)
		locker(Vector3(20,12,-127+i*1.08),PI/2,GLASS)
	for i in 4:
		var p := Vector3(24+i*2.2,12,-132.7)
		cyl(p+Vector3.UP*.6,.68,1.2,BRASS,true)
		for n in 5:
			box(p+Vector3.UP*(1.2+.14*n),Vector3(1.04,.15,.86),IVORY if n%2 else SKY,false)
	for n in 9:
		cyl(Vector3(43.35,13.75,-125-n*.54),.32,3.5,IVORY if n%2 else "cbbfc3")
	beam(Vector3(43.35,15.55,-124),Vector3(43.35,15.55,-130),.06,BRASS)
	# Guest room, including an open sketchbook and a tiny folded bird.
	box(Vector3(50,12.42,-140.5),Vector3(3.2,.84,4.65),TIMBER)
	box(Vector3(50,12.9,-140.5),Vector3(3.16,.26,4.6),IVORY,false)
	box(Vector3(50,13,-139.88),Vector3(3.22,.22,3.4),SKY,false)
	box(Vector3(50,13,-142.91),Vector3(3.72,2.06,.25),TIMBER)
	for side in [-1.,1.]:
		orb(Vector3(50+.75*side,13.16,-142.2),Vector3(1.36,.44,.79),IVORY)
		var x: float = 50+2.43*side
		cyl(Vector3(x,12.56,-142.16),.61,1.12,TIMBER,true)
		cyl(Vector3(x,13.41,-142.16),.059,.64,BRASS)
		cyl(Vector3(x,13.76,-142.16),.34,.51,GOLD,false,Vector3.ZERO,12,.19)
	desk(Vector3(41,12,-141))
	chair(Vector3(41,12,-139.87),0,WINE)
	box(Vector3(41,12.86,-141),Vector3(.84,.08,.51),IVORY,false)
	box(Vector3(41,12.905,-141),Vector3(.018,.01,.51),RAIL,false)
	for j in 6:
		box(Vector3(40.8,12.91,-141.16+j*.056),Vector3(.25,.01,.015),GLASS,false)
	_bird(Vector3(41.2,12.91,-141),.42)
	_cafe_table(Vector3(46,12,-133))
	stop_at("Suite 909",Vector3(44,12,-138))


func _forecourt():
	# Footlights frame Volt. Art Deco bell carts mark the opposite exit.
	for s in [-1.,1.]:
		var paint := WINE if s>0 else GLASS
		for side in [-1.,1.]:
			var toe := Vector3(7.25*side,12,85.5*s)
			_pillar(toe,9.)
			box(toe+Vector3(0,5,.95*s),Vector3(2.55,5.8,.22),paint,false)
			for x in [-1.17,1.17]:
				box(toe+Vector3(x,5,1.1*s),Vector3(.08,5.68,.1),GOLD,false)
			sign_text(toe+Vector3(0,5,1.19*s),"A\nL\nT\nA" if s>0 else "C\nI\nE\nL",.83,GOLD,0. if s>0 else PI)
			for j in 3:
				var post := Vector3(4.32*side,12,(85.+j*1.59)*s)
				cyl(post+Vector3.UP*.53,.075,1.06,BRASS)
				cyl(post+Vector3.UP*.068,.29,.136,RAIL)
				orb(post+Vector3.UP*1.12,Vector3.ONE*.235,GOLD)
				if j<2:
					for k in 2:
						beam(post+Vector3(0,.93,k*1.59*s),post+Vector3(0,.67,.795*s),.071,paint)
			if s>0:
				var p := toe+Vector3(2.2*side,0,1.8)
				box(p+Vector3.UP*.52,Vector3(1.64,1.04,1.2),RAIL)
				for h in [.11,.82]:
					box(p+Vector3.UP*h,Vector3(1.69,.056,1.22),BRASS,false)
				cyl(p+Vector3.UP*1.49,.49,.78,RAIL,false,Vector3(1.18,0,0))
				cyl(p+Vector3(0,1.69,.37),.43,.13,GOLD,false,Vector3(1.18,0,0))
			else:
				var p := toe+Vector3(2.38*side,0,-1.69)
				box(p+Vector3.UP*.32,Vector3(1.95,.28,1.1),WINE)
				for x in [-.83,.83]:
					beam(p+Vector3(x,.34,0),p+Vector3(x,2.26,0),.067,BRASS)
					orb(p+Vector3(x,.13,0),Vector3(.33,.34,.33),RAIL)
					beam(p+Vector3(x,2.26,0),p+Vector3(0,2.53,0),.067,BRASS)
				for j in 3:
					box(p+Vector3(0,.66+j*.4,0),Vector3(1.38-.15*j,.37,.82),TIMBER if j!=1 else IVORY)
			# Kiosks with a scalloped canopy, ticket slot and a planter.
			var booth := Vector3(35*side,0,29*s)
			cyl(booth+Vector3.UP*.85,3.1,1.7,paint,true,Vector3.ZERO,8)
			cyl(booth+Vector3.UP*1.8,3.5,.24,BRASS,true,Vector3.ZERO,8)
			cyl(booth+Vector3.UP*4.81,4.1,1.17,paint,true,Vector3.ZERO,8,2.86)
			cyl(booth+Vector3.UP*4.29,4.11,.21,GOLD,false,Vector3.ZERO,8)
			cyl(booth+Vector3.UP*6.1,2.88,1.54,BRASS,false,Vector3.ZERO,8,.1)
			orb(booth+Vector3.UP*7.08,Vector3.ONE*.78,GOLD)
			for j in 8:
				var a := j*TAU/8.
				var offset := Vector3(sin(a),0,cos(a))*2.61
				beam(booth+offset,booth+offset+Vector3.UP*4.3,.14,BRASS,true)
			console_panel(booth,0,SLATE)
			chair(booth+Vector3.BACK*1.41,0,paint)
			for f in [-1.,1.]:
				box(booth+Vector3(0,3.95,3.85*f),Vector3(4.1,.87,.09),RAIL,false)
				sign_text(booth+Vector3(0,3.95,3.93*f),"TICKETS" if s>0 else "CAFÉ",.61,GOLD,0. if f>0 else PI)
			_cafe_table(booth+Vector3(7*side,0,0))
			var bed := Vector3(17.5*side,0,8.5*s)
			cyl(bed+Vector3.UP*.62,2.4,1.24,CREAM,true)
			cyl(bed+Vector3.UP*1.17,2.49,.17,BRASS)
			tree(bed+Vector3.UP*1.24,5.72,"broadleaf")
			for j in 5:
				shrub(bed+Vector3(1.63*cos(j*TAU/5),1.25,1.63*sin(j*TAU/5)),.8)
		_fan(Vector3(0,21,85.5*s),8.4,5.2)
		box(Vector3(0,20.5,85.5*s),Vector3(14.55,1.16,.49),RAIL)
		sign_text(Vector3(0,20.5,85.91*s),"G R A N D   S T A G E" if s>0 else "S K Y   L O B B Y",.79,GOLD,0. if s>0 else PI)

# The musicians' district occupies a separate spur. Two open viaducts tie
# its continuous promenade to the original stage and conservatory.
const JADE := "227b79"
const PATINA := "479f94"
const PLUM := "563958"
const RUST := "c46947"
const PIPES := "bfcadb"
const CLOTH := [RUBY,JADE,SKY,GLASS,BRASS,SILK]

func _promenade():
	for z in [-65.,98.]:
		var start := 85.5 if z<0 else 61.
		var span := 128.-start
		box(Vector3(start+span*.5,11,z),Vector3(span,2,13),CREAM)
		var way := Vector3(start+4,17,z)
		box(way,Vector3(.34,1.65,12),PLUM)
		sign_text(way-Vector3.RIGHT*.21,"REED WALK" if z<0 else "RIBBON WALK",.93,GOLD,-PI/2)
		for edge in [-1.,1.]:
			beam(way+Vector3(0,-5,edge*5.8),way+Vector3(0,1,edge*5.8),.18,BRASS)
		for edge in [-1.,1.]:
			var near := Vector3(start,12,z+edge*6.3)
			var far := Vector3(128,12,near.z)
			beam(near-Vector3.UP,far-Vector3.UP,.34,BRASS)
			for y in [.42,1.04]:
				beam(near+Vector3.UP*y,far+Vector3.UP*y,.056,BRASS)
			for i in 13:
				var p := near.lerp(far,i/12.)
				beam(p,p+Vector3.UP*1.1,.11,SLATE)
				orb(p+Vector3.UP*1.18,Vector3.ONE*.28,GOLD)
				if i==0: continue
				var prior := near.lerp(far,(i-1)/12.)
				var low := p.lerp(prior,.5)-Vector3.UP*(3+6*sin((i-.5)*PI/12.))
				for q in [p,prior]:
					beam(q,low,.29,BRASS)
					beam(low,q-Vector3.UP*(3+6*sin((q.x-start)*PI/span)),.37,SLATE)
	# Stone fingers hold the marble quay over the cut, with deep daylight slots between.
	box(Vector3(159,10.5,0),Vector3(62,3,320),VEIN)
	for j in 15:
		var z := (j-7)*21.
		var p := Vector3(159+5*sin(j),-64,z)
		rock(p,Vector3(65,137,36),SHALE,true,Vector3(0,j,.09))
		box(Vector3(159,-15,z),Vector3(49,48,16),SMOKE)
		for s in [-1.,1.]:
			var q := Vector3(159+28*s,9,z)
			cyl(q-Vector3.UP*29,2.6,58,GLASS,true,Vector3.ZERO,8,4.)
			cyl(q-Vector3.UP*2,4.25,2,BRASS)
			cyl(q-Vector3.UP*4,4.16,.24,GOLD)
			for dz in [-9.,9.]:
				beam(q-Vector3.UP*19,q+Vector3(0,0,dz),.66,BRASS)
				beam(q-Vector3.UP*31,q+Vector3(0,0,dz),.29,BRASS)
			var x: float = 159+s*29.6
			if (s<0 and (absf(z+65)<14 or absf(z-98)<18)) or (s>0 and j==7): continue
			_rose_bed(Vector3(x,12,z),j)
	for i in 6:
		var z: float = [-138,-102,-36,36,66,129][i]
		for side in 2:
			var shop := Vector3(138+42*side,12,z)
			_arcade(shop,i*2+side)
			_rose_bed(Vector3(152+14*side,12,z),i+side)
	for s in [-1.,1.]:
		var p := Vector3(159,12,s*155)
		_fan(p+Vector3.UP*6,11,8)
		for side in [-1.,1.]:
			_pillar(p+Vector3(11*side,0,0),6)
			_cafe_table(p+Vector3(7*side,0,-3*s))
			for i in 4: _seat(p+Vector3((3+i)*side,0,1*s),PI if s<0 else 0.)
			# Tree courts face the approaches, leaving the cross streets open.
			for z in [-65.,98.]:
				var at := Vector3(159+side*12,12,z+s*9.)
				cyl(at+Vector3.UP*.45,3,.9,TILE,true)
				cyl(at+Vector3.UP*.95,2.9,.14,SOIL)
				tree(at+Vector3.UP,9,"broadleaf")
				for j in 8:
					shrub(at+Vector3(cos(j*PI/4)*2,1,sin(j*PI/4)*2),.78)
	# A gold two-pronged fork reads all the way from the ticket court.
	for side in [-1.,1.]:
		var p := Vector3(140,12,side*13)
		_pillar(p,16.)
		beam(p+Vector3.UP*16,p+Vector3.UP*35,1.15,BRASS)
		beam(p+Vector3.UP*35,p+Vector3.UP*44,.83,GOLD)
		beam(p+Vector3.UP*14,Vector3(140,23,0),1.32,BRASS)
		box(p+Vector3(-.81,8,0),Vector3(.18,13,1.6),WINE,false)
		sign_text(p+Vector3(-.94,8,0),"O\nR\nG\nA\nN",1.45,GOLD,-PI/2)
	for z in [-65.,98.]:
		box(Vector3(124,16,z+5),Vector3(7,1.4,.28),SLATE)
		for x in [121.,127.]: beam(Vector3(x,12,z+5),Vector3(x,16,z+5),.12,BRASS)
		sign_text(Vector3(124,16,z+4.82),"CITRUS" if z<0 else "STAGE",.75,GOLD,PI)
	stop_at("Reed Walk",Vector3(159,12,-155))
	stop_at("Ribbon Walk",Vector3(159,12,155))
	stop_at("Tuning fork",Vector3(140,12,0))
	walk_line([Vector3(62,12,-65),Vector3(159,12,-65),Vector3(159,12,98),Vector3(53,12,98)])
	walk_line([Vector3(159,12,-155),Vector3(159,12,155)])

func _rose_bed(at: Vector3, index: int):
	box(at+Vector3.UP*.42,Vector3(2.42,.84,11),TILE)
	box(at+Vector3.UP*.81,Vector3(2.52,.16,11.12),BRASS,false)
	box(at+Vector3.UP*.9,Vector3(2.28,.09,10.84),SOIL,false)
	for k in 8:
		var p := at+Vector3(.38*sin(k*4.),.95,k*1.33-4.65)
		shrub(p,.81)
		for s in [-1.,1.]:
			var bud := p+Vector3(.42*s,.83+.2*cos(k*2.+index*s),.2*s)
			beam(p,bud,.035,"41634c",false,6)
			var tint: String = [RUBY,SILK,IVORY][(index+k/3)%3]
			for j in 4:
				orb(bud+Vector3(.1*cos(j*PI/2),0,.1*sin(j*PI/2)),Vector3(.19,.21,.19),tint)
			orb(bud+Vector3.UP*.07,Vector3.ONE*.15,BRASS)
	for side in [-1.,1.]:
		var p := at+Vector3(0,0,5.25*side)
		cyl(p+Vector3.UP*1.72,.13,3.44,SLATE)
		cyl(p+Vector3.UP*3.45,.42,.3,BRASS,false,Vector3.ZERO,8,.31)
		orb(p+Vector3.UP*3.88,Vector3(.65,.79,.65),GOLD)
		cyl(p+Vector3.UP*4.29,.37,.43,BRASS,false,Vector3.ZERO,8,.03)

func _arcade(at: Vector3, id: int):
	var trade: String = ["LUTHIER","FLUTES","DRUMS","PIANOS","HORNS","VIOLAS","RIBBONS","SILKS","LINEN","FELT","HATS","CAKES"][id]
	var shade: String = CLOTH[id%6]
	var h := 6.+(id%3)*.82
	# Two open fronts, transoms and pleated metal sunshades.
	for side in [-1.,1.]:
		for z in [-9.,0.,9.]:
			_pillar(at+Vector3(7.5*side,0,z),h)
		for z in [-4.5,4.5]:
			var p := at+Vector3(7.5*side,h-.3,z)
			box(p,Vector3(.6,1.7,8.5),PLUM)
			sign_text(p-Vector3(.35*side,0,0),trade,.86,GOLD,-PI/2*side)
			for k in 10:
				var q := p+Vector3(-1.3*side,.88,(k-4.5)*.8)
				var tint := IVORY if k%2 else shade
				box(q,Vector3(3,.15,.8),tint,false,Vector3(0,0,.2*side))
				cyl(q-Vector3(1.44*side,.33,0),.38,.16,tint,false,Vector3(0,0,PI/2))
		var back := at+Vector3(0,0,9.1*side)
		box(back+Vector3.UP*h*.5,Vector3(14,h,.35),TIMBER)
		for i in range(-3,4):
			var q := back+Vector3(1.84*i,h*.61,-.19*side)
			box(q,Vector3(1.68,h*.62,.12),SKY if i%2 else GLASS,false)
			box(q+Vector3(0,0,-.07*side),Vector3(.051,h*.62,.1),BRASS,false)
			box(q+Vector3(0,0,-.08*side),Vector3(1.68,.048,.1),BRASS,false)
		for k in 4:
			var q := at+Vector3(0,h+(.45+k*.62),side*(8.75-2.5*k))
			box(q,Vector3(17.4,.31,2.66),shade,false,Vector3(.24*side,0,0))
			box(q+Vector3(0,-.12,side*1.23),Vector3(17.56,.19,.18),BRASS,false)
		for x in [-4.,0.,4.]:
			var q := at+Vector3(x,0,5.8*side)
			lamp(q+Vector3.UP*(h-.54))
			beam(q+Vector3.UP*(h-.5),q+Vector3.UP*(h+1.4),.058,BRASS)
			box(q+Vector3.UP*.51,Vector3(3.95,1.02,1.61),TIMBER)
			box(q+Vector3.UP*1.04,Vector3(4,.09,1.77),CREAM,false)
			for i in 4:
				var drawer := q+Vector3((i-1.5)*.96,.52,-.82*side)
				box(drawer,Vector3(.88,.79,.062),shade,false)
				beam(drawer+Vector3(-.17,.19,-.05*side),drawer+Vector3(.17,.19,-.05*side),.046,BRASS)
			_showcase(q+Vector3.UP*1.09,id,x==0 and side<0,shade,side)
		chair(at+Vector3(-4,0,7.4*side),PI if side<0 else 0.,shade)
		crate(at+Vector3(5,0,7.66*side),1.2,TIMBER)
		crate(at+Vector3(3.66,0,7.66*side),.81,shade)
	_fan(at+Vector3(0,h+.15,9.34),7,3.1)
	beam(at+Vector3(-9,h+2.74,0),at+Vector3(9,h+2.74,0),.28,BRASS)
	if id in [0,3,6,11]: stop_at(trade.capitalize()+" arcade",at)

func _showcase(at: Vector3, id: int, secret: bool, shade: String, side: float):
	if secret and id in [0,1,2,6,7,10,11]:
		match id:
			0:
				_violin(at-Vector3.RIGHT*.3,.44,RUBY)
				_bird(at+Vector3.RIGHT*.31,1.)
			1:
				box(at+Vector3.UP*.09,Vector3(2.7,.18,.82),WINE,false)
				box(at+Vector3(0,.41,-.36),Vector3(2.7,.78,.1),RAIL,false)
				_flute(at+Vector3.UP*.3,BRASS)
			2:
				_drum(at,.72,JADE)
				cyl(at+Vector3.UP*.76,.68,.03,WATER)
				orb(at+Vector3.UP*.93,Vector3(.67,.38,.39),"ffce36")
				orb(at+Vector3(.19,1.18,0),Vector3.ONE*.35,"ffce36")
				orb(at+Vector3(.36,1.14,0),Vector3(.28,.069,.19),RUST)
				for s in [-1.,1.]: orb(at+Vector3(.25,1.21,.15*s),Vector3.ONE*.054,RAIL)
			6:
				box(at+Vector3.UP*.11,Vector3(2,.22,1.1),WINE,false)
				cyl(at+Vector3.UP*.37,.42,.3,BRASS,false,Vector3.ZERO,12,.54)
				for k in 8:
					var p := at+Vector3(.47*cos(k*PI/4),.63,.47*sin(k*PI/4))
					cyl(p,.087,.48,BRASS,false,Vector3.ZERO,8,.02)
					orb(p+Vector3.UP*.25,Vector3.ONE*.16,RUBY)
			7:
				beam(at,at+Vector3(.38,1.48,0),.047,PIPES)
				hoop(at+Vector3(.41,1.55,0),.12,.032,PIPES,Vector3.ZERO,false,12)
				hoop(at+Vector3(.91,1.04,0),.69,.039,RUBY,Vector3(0,.18,0),false,20)
				beam(at+Vector3(1.58,1.01,-.13),at+Vector3(1.66,0,0),.039,RUBY)
			10:
				cyl(at+Vector3.UP*.3,.34,.6,RAIL)
				cyl(at+Vector3.UP*.49,.35,.12,RUBY)
				cyl(at+Vector3.UP*.62,.56,.05,RAIL)
				for s in [-1.,1.]:
					var ear := at+Vector3(s*.14,.98,0)
					orb(ear,Vector3(.16,.91,.15),IVORY,false,Vector3(0,0,-s*.14))
					orb(ear+Vector3.BACK*.05,Vector3(.09,.72,.09),SKY,false,Vector3(0,0,-s*.14))
			11:
				cyl(at+Vector3.UP*.08,.77,.16,BRASS)
				for i in 5: cyl(at+Vector3.UP*(.19+.068*i),.35,.068,SKY if i%2 else IVORY,false,Vector3.ZERO,3)
				cyl(at+Vector3.UP*.64,.028,.36,IVORY)
				orb(at+Vector3.UP*.86,Vector3(.086,.19,.086),GOLD)
				for i in 6:
					var ray := Vector3(cos(i*PI/3),0,sin(i*PI/3))
					var top := at+Vector3.UP*1.14
					var rim := at+ray*.73+Vector3.UP*.74
					beam(top,rim,.023,BRASS)
					beam(rim,at+ray*.73+Vector3.UP*.15,.023,BRASS)
		return
	match id:
		0,5:
			for i in 4:
				_violin(at+Vector3(i-1.5,0,.12*side),1. if id==0 else 1.13,RUST if i%2 else TIMBER)
		1:
			for i in 4: _flute(at+Vector3(0,.13,.37*i-.56),PIPES)
		2:
			for i in 3: _drum(at+Vector3((i-1)*1.24,0,0),.56-.09*i,CLOTH[i])
		3:
			box(at+Vector3(0,.67,.41*side),Vector3(3.6,1.34,.65),RAIL,false)
			box(at+Vector3(0,.8,.019*side),Vector3(3.38,.83,.11),TIMBER,false)
			_keyboard(at+Vector3(0,.19,-.34*side),.113,side,secret)
		4:
			for i in 3:
				var p := at+Vector3((i-1)*1.2,.39,0)
				for k in 3: hoop(p+Vector3(0,0,k*.094),.38,.052,BRASS,Vector3.ZERO,false,12)
				cyl(p+Vector3(.34,.54,0),.088,.67,BRASS,false,Vector3.ZERO,12,.28)
				cyl(p+Vector3(.34,.88,0),.25,.021,RAIL)
				for k in 3: cyl(p+Vector3(-.22+.13*k,.32,.12),.042,.32,PIPES)
		6,7,8:
			for i in 5:
				var q := at+Vector3((i-2)*.68,0,.46*side)
				var h := .98+.16*sin(i*2.)
				var tint: String = CLOTH[(i+id)%6]
				cyl(q+Vector3.UP*h*.5,.29,h,tint)
				cyl(q+Vector3.UP*h,.12,.12,TIMBER)
				for k in 3: cyl(q+Vector3.UP*(.12+.34*k),.297,.045,IVORY)
				for k in 3:
					var fold := q+Vector3(0,.066+.13*k,-.76*side)
					box(fold,Vector3(.61,.13,.79),shade if k==1 else tint,false)
					box(fold+Vector3(0,0,-.35*side),Vector3(.62,.14,.034),GOLD,false)
		9,10:
			for i in 4:
				var p := at+Vector3((i-1.5)*.93,0,0)
				cyl(p+Vector3.UP*.3,.057,.6,BRASS)
				cyl(p+Vector3.UP*.035,.26,.07,RAIL)
				cyl(p+Vector3.UP*.6,.44,.055,CLOTH[i])
				cyl(p+Vector3.UP*.78,.27,.35,CLOTH[i],false,Vector3.ZERO,12,.22)
				cyl(p+Vector3.UP*.69,.269,.087,BRASS)
				beam(p+Vector3(.17,.68,.16),p+Vector3(.34,1.29,.19),.034,IVORY)
				orb(p+Vector3(.32,1.18,.19),Vector3(.12,.34,.06),SILK)
		11:
			for i in 4:
				for j in 2:
					var p := at+Vector3((i-1.5)*.94,0,j*.74-.37)
					cyl(p+Vector3.UP*.031,.35,.062,IVORY)
					cyl(p+Vector3.UP*.17,.23,.24,SKY if j==0 else TIMBER)
					orb(p+Vector3.UP*.32,Vector3(.43,.15,.43),IVORY)
					orb(p+Vector3.UP*.43,Vector3.ONE*.17,RUBY)

func _violin(at: Vector3, k: float, stain: String):
	for i in 2:
		var p := at+Vector3.UP*(.32+.42*i)*k
		orb(p,Vector3(.67-.13*i,.64,.24)*k,stain)
		orb(p+Vector3.BACK*.057*k,Vector3(.63-.13*i,.62,.19)*k,BRASS)
	box(at+Vector3.UP*1.05*k,Vector3(.12,1.13,.14)*k,RAIL,false)
	orb(at+Vector3.UP*1.67*k,Vector3(.2,.25,.22)*k,TIMBER)
	for s in [-1.,1.]:
		orb(at+Vector3(.14*s,1.43+.09*s,0)*k,Vector3(.19,.064,.086)*k,RAIL)
		orb(at+Vector3(.16*s,.48,.14)*k,Vector3(.046,.18,.029)*k,RAIL)
	for i in 4:
		var p := at+Vector3(.027*(i-1.5),.3,.155)*k
		beam(p,p+Vector3(0,1.14,-.072)*k,.008*k,IVORY,false,5)
	beam(at+Vector3(.34,0,0)*k,at+Vector3(.22,1.55,0)*k,.021*k,TIMBER)

func _flute(at: Vector3, tint: String):
	beam(at-Vector3.RIGHT*1.12,at+Vector3.RIGHT*1.12,.081,tint)
	for i in 8:
		var p := at+Vector3(-.76+i*.18,.086,0)
		cyl(p,.053,.031,RAIL,false,Vector3.ZERO,8)
		cyl(p+Vector3.BACK*.071,.048,.062,tint,false,Vector3.ZERO,8)
	for x in [-1.,.81,.99]:
		cyl(at+Vector3.RIGHT*x,.097,.041,BRASS,false,Vector3(0,0,PI/2))

func _drum(at: Vector3, r: float, tint: String):
	cyl(at+Vector3.UP*.37,r,.74,tint)
	for y in [.04,.71]: cyl(at+Vector3.UP*y,r+.03,.078,BRASS)
	cyl(at+Vector3.UP*.75,r-.03,.015,IVORY)
	for k in 12:
		var p := Vector3(cos(k*PI/6),0,sin(k*PI/6))*(r+.026)
		beam(at+p+Vector3.UP*.07,at+p.rotated(Vector3.UP,PI/6)+Vector3.UP*.69,.019,IVORY,false,6)

func _keyboard(at: Vector3, pitch: float, side: float, reverse := false):
	for i in 30:
		var p := at+Vector3.RIGHT*pitch*(i-14.5)
		box(p,Vector3(.95,.55,4.6)*pitch,RAIL if reverse else IVORY,false)
		if i%7 not in [2,6] and i<29:
			box(p+Vector3(.5,.44,.86*side)*pitch,Vector3(.5,.44,2.8)*pitch,IVORY if reverse else RAIL,false)

func _launch_key(at: Vector3):
	channel(at)
	box(at-Vector3.UP*.036,Vector3(10,.084,12),SLATE,false)
	for s in [-1.,1.]:
		box(at+Vector3.RIGHT*4.89*s,Vector3(.22,.061,12),WATER,false)
		for i in 4:
			var p := at+Vector3(i*2.21-4,.043,0)
			plank(p+Vector3(0,0,4*s),p+Vector3(1.66,0,0),.51,.054,WATER,false)

func _pipe(at: Vector3, h: float, r: float, tint: String):
	cyl(at+Vector3.UP*h*.5,r,h,tint,true,Vector3.ZERO,12)
	for y in [1.,h-1.,h-4.]:
		cyl(at+Vector3.UP*y,r*1.07,.66,BRASS)
		cyl(at+Vector3.UP*(y-.35),r*1.08,.09,GOLD)
	for s in [-1.,1.]:
		box(at+Vector3(-r,h-2.6,.24*s*r),Vector3(.12,2.15,.49*r),PLUM,false)
		beam(at+Vector3(-.9*r,h-1.54,.47*s*r),at+Vector3(-.9*r,h-3.7,.47*s*r),.11,BRASS)
		beam(at+Vector3(0,0,s*r),at+Vector3(0,h,s*r),.13,BRASS)

func _pipe_ascent():
	_launch_key(Vector3(169,12,0))
	var ranks := ["Bass gauge","Taxi rank","Locksmith","Middle C","Tempo bench","Listening post","Moon rest","Wind vane"]
	for i in range(1,9):
		var at := Vector3(169+32*i,12+40*i,0)
		var shade: String = CLOTH[i%6]
		var width := 23.+i%4*1.5
		box(at-Vector3.UP*1.5,Vector3(width,3,48),CREAM)
		box(at-Vector3.UP*3,Vector3(width+.5,.66,48),BRASS)
		# Each bank belongs to the same rising wind line. Blue east, gold west.
		for k in 7:
			var p := at+Vector3(0,-at.y-65,(k-3)*6.26)
			_pipe(p,at.y+62.,3.,PIPES if k%2 else GLASS)
			for s in [-1.,1.]:
				var q := p+Vector3(6*s,0,0)
				_pipe(q,at.y+62.,2.76,PLUM if k%2 else JADE)
				beam(q+Vector3.UP*(at.y+34),at+Vector3((width*.5-1)*s,-3,p.z),.57,BRASS)
			if i>1:
				beam(at+Vector3(-6,-42,p.z),at+Vector3(-26,-49,p.z),.96,SLATE)
		_launch_key(at)
		stop_at(ranks[i-1],at-Vector3.RIGHT*8)
		# Alternate the projecting wind vanes and pipe shades along the climb.
		# Leave the centre of both race lips open all the way to the drop.
		var fin := at+Vector3(-8,0,21 if i%2 else -21)
		if i in [1,4,7]:
			cyl(fin-Vector3.UP*1.49,6.,2.9,VEIN,true,Vector3.ZERO,24)
			cyl(fin-Vector3.UP*3,6.25,.17,BRASS,false,Vector3.ZERO,24)
			_cafe_table(fin+Vector3(0,0,3.36 if i%2 else -3.36))
		elif i in [3,6]:
			for n in 5:
				var tip := fin+Vector3(n*1.6,0,2.1 if i%2 else -2.1)
				_pipe(tip,21.-n*3,.74,shade)
		else:
			var pennant := fin+Vector3(0,0,2.6 if i%2 else -2.6)
			beam(pennant,pennant+Vector3.UP*16,.13,BRASS)
			beam(pennant+Vector3.UP*15,pennant+Vector3(6,15,0),.1,GOLD)
			for j in 9:
				var length := 7.+1.6*cos(j*PI/2)
				box(pennant+Vector3(.32+.64*j,15-length*.5,0),Vector3(.65,length,.09),shade if j%2 else IVORY,false)
		for s in [-1.,1.]:
			var bay := at+Vector3(0,0,s*15.5)
			var accent := shade if s>0 else GLASS
			var h := 6.+(i%4)*1.46
			var wing := bay+Vector3(6,0,0)
			# Recessed work bay on the east half, instrument racks on the west.
			for dz in [-5.,5.]:
				_pillar(wing+Vector3(3,0,dz),h)
				beam(wing+Vector3(3,h,dz),wing+Vector3(-3,h-1.,dz),.29,BRASS)
				beam(wing+Vector3(3,h-3,dz),wing+Vector3(-3,h-1.,dz),.18,BRASS)
				for x in [-9.,-6.,-3.]:
					var base := bay+Vector3(x,0,dz)
					var rise: float = 6.+absf(x)*(.67+sin(i)*.29)+s*dz*.38
					_pipe(base,rise,1.22,BRASS if x==-6 else PIPES)
					cyl(base+Vector3.UP*rise,1.04,.024,SLATE)
			box(wing+Vector3(0,h-.4,0),Vector3(7.5,.43,11.55),accent,true,Vector3(0,0,.16))
			box(wing+Vector3(-3.71,h-.92,0),Vector3(.25,.2,11.55),GOLD,false)
			box(wing+Vector3(3,2.05,0),Vector3(.3,4.1,9.9),TIMBER)
			sign_text(wing+Vector3(2.8,3.11,0),"%s   /   %d m" % [ranks[i-1],int(at.y)],.57,GOLD,-PI/2)
			for dz in [-2.86,2.86]:
				console_panel(wing+Vector3(2.12,0,dz),-PI/2,accent)
				chair(wing+Vector3(.88,0,dz),-PI/2,WINE)
				lamp(wing+Vector3(0,h-.93,dz))
			desk(wing+Vector3.RIGHT*1.95,-PI/2,TIMBER)
			if (i%2==1 and s>0) or (i%2==0 and s<0):
				_rank_secret(wing+Vector3(1.95,.81,0),i)
			else:
				for k in 4:
					var knob := wing+Vector3(2.12,.81,.42*k-.6)
					beam(knob,knob+Vector3(-.21,.51,0),.039,BRASS)
					orb(knob+Vector3(-.21,.51,0),Vector3.ONE*.155,accent)
			# Instruments face the technician. Tubing returns below the lip.
			for x in [-9.,-6.,-3.]:
				var p := bay+Vector3(x,0,0)
				box(p+Vector3.UP*.74,Vector3(1.92,1.48,1.14),accent)
				beam(p+Vector3.UP*1.5,p+Vector3.UP*2.6,.18,BRASS)
				for side in [-1.,1.]:
					beam(p+Vector3(0,.83,.5*side),p+Vector3(0,.83,4.1*side),.25,PIPES)
					_gauge(p+Vector3(0,2.16,.18*side),side,x+.43*i)
				if x!= -3.: crate(p+Vector3(0,0,2.77),1.12,TIMBER)
			walk_line([at+Vector3(1.07,0,7*s),at+Vector3(1.07,0,23.5*s)])

func _gauge(at: Vector3, side: float, angle: float):
	cyl(at,.84,.24,BRASS,false,Vector3(PI/2,0,0))
	cyl(at+Vector3.BACK*.13*side,.74,.04,IVORY,false,Vector3(PI/2,0,0))
	var p := at+Vector3.BACK*.16*side
	for k in 13:
		var axis := Vector3(cos(k*PI/12),sin(k*PI/12),0)
		beam(p+axis*.57,p+axis*.7,.023,RUBY if k<3 else RAIL,false,6)
	beam(p,p+Vector3(.54*cos(angle),.54*absf(sin(angle)),0),.041,RUBY)
	orb(p,Vector3.ONE*.17,RAIL)

func _rank_secret(at: Vector3, i: int):
	match i:
		1:
			for k in 15:
				var a := k*2.4
				var p := at+Vector3(.3*sin(a),.056+.008*k,.3*cos(a))
				var edge := Vector3(cos(a),0,-sin(a))*.26
				beam(p-edge,p+edge,.047,TIMBER,false,6)
			for k in 3: orb(at+Vector3(.12*cos(k*2.1),.17,.12*sin(k*2.1)),Vector3(.19,.26,.19),IVORY)
		2:
			box(at+Vector3.UP*.17,Vector3(.56,.23,1.18),"ff9d39",false)
			box(at+Vector3.UP*.36,Vector3(.49,.19,.69),SLATE,false)
			box(at+Vector3.UP*.47,Vector3(.53,.05,.73),"ff9d39",false)
			box(at+Vector3.UP*.55,Vector3(.22,.11,.12),GOLD,false)
			for x in [-.27,.27]:
				for z in [-.35,.35]: cyl(at+Vector3(x,.12,z),.12,.086,RAIL,false,Vector3(0,0,PI/2))
		3:
			hoop(at+Vector3.UP*1.42,.32,.076,BRASS,Vector3(0,PI/2,0),false,16)
			beam(at,at+Vector3.UP*1.11,.086,BRASS)
			for k in 2: box(at+Vector3(0,.13+.26*k,.16),Vector3(.11,.14,.46-k*.17),BRASS,false)
		4:
			var p := at+Vector3(-.51,1.32,0)
			beam(p+Vector3.UP*.56,p+Vector3(.64,2.,0),.029,BRASS)
			beam(p+Vector3(.64,2.,0),p+Vector3(1.46,2.,0),.029,BRASS)
			for k in 12:
				var a := PI*(.25+.125*k)
				var b := a+PI*.125
				beam(p+Vector3(0,sin(a),cos(a))*.56,p+Vector3(0,sin(b),cos(b))*.56,.093,GOLD)
		5:
			cyl(at+Vector3.UP*.51,.49,1.02,RUBY,false,Vector3(0,PI/4,0),4,.14)
			beam(at+Vector3(-.34,.24,0),at+Vector3(-.34,1.09,.38),.026,BRASS)
			box(at+Vector3(-.34,.75,.23),Vector3(.13,.084,.22),GOLD,false)
		6:
			box(at+Vector3.UP*.13,Vector3(.64,.26,.9),TIMBER,false)
			cyl(at+Vector3.UP*.28,.29,.064,RAIL)
			cyl(at+Vector3.UP*.32,.096,.031,RUBY)
			beam(at+Vector3(0,.22,.35),at+Vector3(0,.81,.35),.055,BRASS)
			cyl(at+Vector3(-.2,.94,.35),.056,.62,BRASS,false,Vector3(0,0,1.09),12,.44)
		7:
			orb(at+Vector3.UP*.13,Vector3(.85,.27,1.47),WINE)
			var p := at+Vector3.UP*.62
			cyl(p,.47,.16,GOLD,false,Vector3(0,0,PI/2),24)
			cyl(p+Vector3(-.08,.1,.14),.41,.12,PLUM,false,Vector3(0,0,PI/2),24)
			for k in 2: box(p+Vector3(-.16,.2,.46),Vector3(.045,.21,.21),GOLD,false,Vector3(k*PI/4,0,0))
		8:
			cyl(at+Vector3.UP*.19,.25,.38,RUBY)
			beam(at,at+Vector3.UP, .032,TIMBER)
			for k in 4:
				var p := at+Vector3.UP+Vector3(0,.19,.09).rotated(Vector3.RIGHT,k*PI/2)
				box(p,Vector3(.054,.39,.2),CLOTH[k],false,Vector3(k*PI/2,.34,0))
			orb(at+Vector3.UP,Vector3.ONE*.14,BRASS)

func _windchest():
	# The outer pipes reach the valley. Their mouths and the bronze vanes
	# over the chancel pick up the same stepped outline as the climb.
	box(Vector3(476,369,0),Vector3(66,6,196),VEIN)
	box(Vector3(476,365,0),Vector3(65,2,195),BRASS)
	for k in range(-12,13):
		var p := Vector3(502,372,k*7.6)
		var h := 27.+(1.+cos(k*.93))*21.+50.*exp(-k*k*.18)
		_pipe(p-Vector3.UP*448,448+h,3.66,GLASS if k%2 else PIPES)
		cyl(p+Vector3.UP*h,3.25,.09,SLATE)
		beam(p+Vector3(-3.66,0,0),p+Vector3(-3.66,h-5,0),.152,GOLD)
		if k%2: continue
		_pipe(p+Vector3(-33,-448,0),440.,6.94,JADE)
		for s in [-1.,1.]:
			var q := p+Vector3(-33,-57,0)
			beam(q,q+Vector3(28*s,49,0),1.48,BRASS)
			beam(q-Vector3.UP*8,q+Vector3(28*s,49,0),.36,GOLD)
			beam(q-Vector3.UP*97,q+Vector3(30,0,s*15.2),1.14,SLATE)
	for s in [-1.,1.]:
		for i in 6:
			var p := Vector3(448,372,s*(13+14*i))
			_pillar(p,10.)
			var prev := p+Vector3.UP*10
			for k in range(1,17):
				var a := k*PI/16.
				var q := p+Vector3(25-25*cos(a),10+20*sin(a),0)
				beam(prev,q,.51,BRASS)
				beam(prev+Vector3.UP*.93,q+Vector3.UP*.93,.11,GOLD)
				if k%2==0: beam(q,q+Vector3.UP, .14,BRASS)
				prev = q
			_cafe_table(p+Vector3(0,0,s*6.4))
			_cafe_table(p+Vector3(5,0,s*6.4))
		var edge := Vector3(474,372,94*s)
		for k in 4: _rose_bed(edge+Vector3(k*6,0,0),k)
	# A playable terrace at the foot of the large keys. The console and bench
	# are real pilot scale, offset from the ornamental octave on the facade.
	box(Vector3(483,374,-7),Vector3(29,4,4),TIMBER)
	box(Vector3(483,372.9,-4),Vector3(29,1.8,4),WINE)
	_keyboard(Vector3(483,373.97,-3.9),.87,-1.)
	for i in range(-9,10):
		var q := Vector3(483+i*1.42,376,-7)
		var h := 6.+9.*(1.+cos(i*.7))
		_pipe(q,h,.68,BRASS if i%3 else PIPES)
		cyl(q+Vector3.UP*h,.56,.04,RAIL)
	for s in [-1.,1.]:
		for row in 4:
			for i in 8:
				_seat(Vector3(483+s*(2+i*1.25),372,7+row*2),s*.16)
			desk(Vector3(490+s*3,372,19+row*2.68))
			chair(Vector3(490+s*3,372,20+row*2.68))
		desk(Vector3(483+2.58*s,372,0))
		chair(Vector3(483+2.58*s,372,1.26),0,GLASS)
	desk(Vector3(483,372,0),0,TIMBER)
	_keyboard(Vector3(483,372.85,.26),.058,-1.)
	for i in range(-5,6):
		box(Vector3(483+i*.15,372.054,.69),Vector3(.124,.108,.66),BRASS,false)
	var boot := Vector3(483.3,372.108,.7)
	cyl(boot+Vector3.UP*.19,.084,.34,RUBY)
	cyl(boot+Vector3.UP*.34,.093,.063,IVORY)
	orb(boot+Vector3(0,.071,-.075),Vector3(.19,.163,.34),RUBY)
	box(boot+Vector3(0,.013,-.074),Vector3(.184,.026,.33),RAIL,false)
	_score_library()
	_carillon()
	stop_at("Windchest",Vector3(457,372,0))
	stop_at("Console",Vector3(483,372,3))
	walk_line([Vector3(457,372,-97.75),Vector3(457,372,97.75)])
	walk_line([Vector3(457,372,3),Vector3(483,372,3),Vector3(483,372,26)])

func _score_library():
	var at := Vector3(481,372,-61)
	box(at+Vector3.UP*8,Vector3(31,.78,47),TIMBER)
	for side in [-1.,1.]:
		for z in [-22.,-11.,0.,11.,22.]:
			var p := at+Vector3(14*side,0,z)
			_pillar(p,7.7)
			beam(p+Vector3.UP*5,p+Vector3(-3*side,7.7,0),.26,BRASS)
		for z in [-16.,-6.,6.,16.]:
			var p := at+Vector3(side*7.8,0,z)
			box(p+Vector3.UP*1.84,Vector3(8,3.68,.3),TIMBER)
			for j in 5:
				box(p+Vector3.UP*(.13+.67*j),Vector3(8,.12,1.32),RAIL,false)
				for k in 23:
					var h := .41+.12*sin(k*1.83+j*2.11+z)
					var q := p+Vector3((k-11)*.34,.19+.67*j+h*.5,.39)
					box(q,Vector3(.313,h,.48),CLOTH[(k+j*3)%6],false)
					box(q+Vector3(0,h*.22,.246),Vector3(.293,.041,.024),BRASS,false)
			lamp(p+Vector3.UP*7.25)
	for x in [-11.,11.]:
		for z in [-20.,-10.,10.,20.]:
			desk(at+Vector3(x,0,z))
			chair(at+Vector3(x,0,z+1),0,GLASS)
			_violin(at+Vector3(x,.81,z),.84,TIMBER)
	# The master copy is open on a large lectern. Two wire frames cross the gutter.
	var book := at+Vector3(6,1.,0)
	box(book-Vector3.UP*.5,Vector3(4,1,2.38),TIMBER)
	for side in [-1.,1.]:
		var page := book+Vector3(.82*side,.112,0)
		box(page,Vector3(1.64,.224,1.88),IVORY,false)
		for j in 15:
			box(page+Vector3(0,.115,-.79+j*.11),Vector3(1.32,.006,.014),RAIL,false)
			orb(page+Vector3(.48*sin(j),.13,-.79+j*.11),Vector3(.088,.025,.061),RAIL)
		hoop(book+Vector3(side*.28,.27,.47),.236,.024,BRASS,Vector3(PI/2,0,0),false,20)
		beam(book+Vector3(.52*side,.27,.47),book+Vector3(.53*side,.29,-.45),.025,BRASS)
	beam(book+Vector3(-.055,.27,.47),book+Vector3(.055,.27,.47),.027,BRASS)
	var train := at+Vector3(-11,.46,4)
	for i in 3: box(train+Vector3(-i,-.37+i*.18,0),Vector3(1.01,.18,4),CREAM)
	train += Vector3(-2,.08,0)
	box(train+Vector3.UP*.29,Vector3(.68,.34,1.89),RUBY,false)
	box(train+Vector3.UP*.73,Vector3(.74,.063,1.93),RAIL,false)
	for s in [-1.,1.]:
		for k in 6: beam(train+Vector3(.31*s,.42,k*.36-.9),train+Vector3(.31*s,.74,k*.36-.9),.021,BRASS)
		for z in [-.66,.66]: cyl(train+Vector3(.31*s,.127,z),.13,.1,BRASS,false,Vector3(0,0,PI/2))
	stop_at("Score library",at)
	walk_line([at-Vector3.BACK*22,at+Vector3.BACK*22])

func _carillon():
	for i in range(-2,3):
		var at := Vector3(480,372,62+i*12)
		var h := 14.-2.*i
		for s in [-1.,1.]:
			_pillar(at+Vector3(12*s,0,0),h)
			beam(at+Vector3(12*s,h-6,0),at+Vector3(6*s,h,0),.61,BRASS)
			console_panel(at+Vector3(10*s,0,2),-s*PI/2)
			chair(at+Vector3(8.8*s,0,2),-s*PI/2,WINE)
		beam(at+Vector3(-12,h,0),at+Vector3(12,h,0),.91,TIMBER)
		_fan(at+Vector3.UP*h,12,5)
		for k in range(-1,2):
			var p := at+Vector3(k*6,0,0)
			var r := 2.52-absf(k)*.64
			var bottom := 2.4 if i==2 and k==0 else h-6.-k*.79
			beam(p+Vector3.UP*bottom,p+Vector3.UP*h,.21,RAIL)
			# Bell segments leave the mouth open to see the clapper from below.
			var foot := p+Vector3.UP*bottom
			hoop(foot,r,.16,GOLD,Vector3(PI/2,0,0),false,20)
			for n in 20:
				var a := n*TAU/20
				var axis := Vector3(sin(a),0,cos(a))
				box(foot+axis*r*.78+Vector3.UP,Vector3(r*.318,2.3,.22),BRASS,false,Vector3(-.43,a,0))
			cyl(foot+Vector3.UP*2.44,r*.624,1.22,BRASS,false,Vector3.ZERO,20,r*.31)
			if i==2 and k==0: _bird(foot-Vector3.UP*1.25,2.)
			else: orb(foot-Vector3.UP*.34,Vector3.ONE*.99,PLUM)
	stop_at("Carillon",Vector3(475,372,64))
