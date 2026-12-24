extends RefCounted

# Each leg has a mandatory approach marker, an encounter and an exit deck.
const ROUTES = [
	["Vault","Hops","Wall run","Balance","Ascent","Shuttles","Tunnel","Boost","Collapse","Tower"],
	["Skyline","Corner","Slalom","Bridge","Ascent","Dive","Hairpin","Cranes","Freeway","Tower"],
	["Lift","Canyon","Turbines","Crossfire","Tunnel","Corner","Lasers","Dive","Lift","Landing"],
	["Breach","Windows","Wall run","Ambush","Ascent","Crossfire","Chase","Shaft","Siege","Escape"],
	["Vault","Wall run","Balance","Shuttles","Corner","Bridge","Ascent","Dive","Turbines","Lasers","Hairpin","Breach","Chase","Shaft","Collapse","Tower"]
]
const UP = Vector3.UP
var legs := []
var moving := []
var channels := []
var arena
var origin: Vector3
var face: Basis
var difficulty: int
var accent: Color

func at(x: float,y: float,d: float) -> Vector3:
	return origin+face*Vector3(x,y,-d)

func block(x,y,d,w,h,l,color,solid := true):
	return arena.box(at(x,y,d),Vector3(w,h,l),color,solid,face.get_euler())

func build(a,course: int,level: int):
	arena = a
	difficulty = level
	accent = [a.BLUE,a.ICE,a.ORANGE,a.LIME,Color("be78ff")][course]
	origin = Vector3(-240,170 if course == 2 else 90,490)
	face = Basis.IDENTITY
	var route: Array = ROUTES[course]
	for i in route.size():
		var kind: String = route[i]
		var rise := 0.
		if kind in ["Ascent","Shaft","Tower","Boost"]: rise = 13.
		if kind in ["Dive","Canyon","Crossfire","Landing"]: rise = -18.
		if kind == "Lift": rise = 32.
		var leg := {"name":kind,"start":origin,"basis":face,"path":[],"end":at(0,rise,68),"hazards":[]}
		legs.append(leg)
		deck(i,kind)
		if kind in ["Corner","Hairpin"]:
			turn(leg,kind == "Hairpin")
		else:
			straight(leg,kind,rise)
		origin = leg.end
	deck(route.size(),"FINISH")
	var obstacles := []
	for tile in moving: obstacles.append(tile.node)
	for leg in legs:
		leg.path.append(leg.end+UP*3)
		for hazard in leg.hazards: obstacles.append(hazard.blade)
	arena.finish_practice(obstacles)

func deck(i: int,kind: String):
	block(0,-1,0,24,2,24,arena.DARK)
	block(0,.02,0,19.75,.04,1,arena.LIME,false)
	for side in [-1,1]:
		block(side*10,.04,0,.25,.08,24,accent,false)
		for n in 4:
			var arrow = block(side*1.1,.035,3+2.1*n,2.6,.07,.36,arena.WHITE,false)
			arrow.rotate_object_local(UP,side*-.55)
		for n in 7:
			block(side*9,.035,1+n*1.6,1,.07,.3,arena.WHITE,false)
	for side in [-1,1]:
		block(side*11,2,0,.45,4,.45,accent)
		block(side*11,4,0,.6,.4,.6,arena.LIME,false)
	arena.label(at(0,9,0),"%02d   /   %s"%[i+1,kind.to_upper()],arena.WHITE,.017,face.get_euler().y)

func tower(x: float,d: float,h: float):
	block(x,h*.5-36,d,13,h+72,16,arena.DARK)
	block(x,h,d,13.3,.55,16.3,arena.ICE)
	for y in range(-24,int(h),7):
		block(x,y,d,13.1,.36,16.1,accent,false)
		for n in 4:
			block(x,y+2,d-6+n*4,13.2,1.5,2.5,Color("365275"),false)

func turn(leg: Dictionary,hairpin: bool):
	# The inner facade is clear at both tangents of the turn.
	tower(19,22,23)
	tower(-17,35,36)
	tower(33,56,25)
	leg.path = [at(0,4,36),at(32,4,38)]
	if hairpin:
		tower(56,18,28)
		leg.path.append(at(39,4,15))
		leg.end = at(39,0,-14)
		face = face.rotated(UP,PI)
	else:
		leg.end = at(67,0,38)
		face = face.rotated(UP,-PI/2)

func straight(leg: Dictionary,k: String,rise: float):
	var width := 10.-difficulty*1.5
	leg.path = [at(0,3+rise*.5,34)]
	match k:
		"Vault","Breach","Windows","Tunnel","Ambush","Siege","Escape","Chase":
			block(0,-.5,34,18,1,44,arena.SHADE)
			var ceiling := 4. if k == "Tunnel" else 11.
			for side in [-1,1]:
				block(9*side,ceiling*.5,34,1,ceiling,44,arena.DARK)
				block(8.45*side,1,34,.14,.2,44,accent,false)
			if k != "Vault": block(0,ceiling,34,18,.5,44,arena.DARK)
			for n in 3:
				var d := 19+n*15
				if k in ["Vault","Windows","Escape"]:
					block(0,.49,d,17,.98,1,arena.BLUE)
					if k == "Windows": block(0,7,d,17,6,1,arena.DARK)
				else:
					block(4 if n%2 else -4,1.6,d,9,3.2,2,arena.BLUE)
			match k:
				"Windows":
					# Alternate openings force a lateral vault between frames.
					for n in 3:
						var x := 3. if n%2 else -3.
						block(x,2.5,19+n*15,11,3,1,arena.DARK)
					leg.path = [at(5.5,2.4,19),at(-5.5,2.4,34),at(5.5,2.4,49)]
				"Ambush","Breach","Tunnel","Chase","Siege":
					leg.path = [at(5,1.6,19),at(-5,1.6,34),at(5,1.6,49)]
					if k=="Siege":
						block(-5,4.5,20,7,1,15,arena.WHITE)
						block(5,4.5,41,7,1,18,arena.WHITE)
						leg.path[1] = at(5,6.6,40)
					if k=="Tunnel":
						for d in [26,42]: block(0,3,d,17,1.8,3,arena.BLUE)
				"Escape":
					for n in 3:
						block(0,8,19+n*15,17,5,1,arena.ORANGE)
					leg.path = [at(0,2.6,19),at(0,2.6,49)]
		"Hops","Shuttles","Collapse","Balance":
			if k == "Balance":
				block(0,-.5,34,4-difficulty,1,44,arena.WHITE)
			else:
				for n in 4:
					var tile = block(0,-.6,17.5+11*n,width,1.2,7,arena.WHITE)
					if k != "Hops":
						moving.append({"node":tile,"base":tile.position,"axis":face.x,"phase":n*PI,"fall":k=="Collapse","age":0.,"section":legs.size()-1})
		"Wall run":
			for n in 2:
				var x := 3. if n else -3.
				block(x,4,23+n*22,1,15,22,arena.WHITE)
				block(x,4,23+n*22,1.1,.7,21.8,accent,false)
			block(0,-.4,34,5,.8,4,arena.DARK)
		"Skyline","Slalom","Bridge","Cranes","Freeway","Canyon":
			for n in 3:
				var side := 1 if n%2 else -1
				tower(side*(9 if k=="Slalom" else 16),18+16*n,20+5*n)
				if k == "Cranes": block(0,18,18+16*n,27,1,2,arena.ORANGE)
			if k == "Bridge": block(0,10,34,46,3,15.8,arena.WHITE)
			if k == "Freeway":
				block(0,-4,34,14,1,44,arena.SHADE)
				for n in 8: block(0,-3.45,14+n*5,.26,.1,2,arena.WHITE,false)
			if k == "Canyon": leg.path = [at(6,0,18),at(-6,-6,34),at(6,-11,50)]
			if k == "Slalom": leg.path = [at(5,3,18),at(-5,3,34),at(5,3,50)]
		"Ascent","Shaft","Tower","Boost","Lift":
			for side in [-1,1]:
				block(12*side,10,34,2,48,43,arena.WHITE)
			block(0,rise+14,39,22,2,4,arena.ICE)
			if k == "Lift":
				channels.append(at(0,0,20))
				block(0,0,20,15,.2,16,arena.ICE)
				leg.path = [at(0,29,17)]
			else:
				for n in 3:
					block((-1 if n%2 else 1)*5,3+n*4,20+14*n,9,1,8,arena.BLUE)
				if k in ["Shaft","Tower"]:
					leg.path = [at(5,5,20),at(-5,9,34),at(5,13,48)]
		"Turbines","Lasers":
			leg.path = [at(0,4,40)]
			for n in 3:
				var hub := at(0,4,19+n*15)
				var blade = block(0,4,19+n*15,18,.45,.45,arena.ORANGE,false)
				leg.hazards.append({"hub":hub,"blade":blade,"rate":(1.+n*.35)*(-1 if n%2 else 1),"spin":k=="Turbines"})
		_:
			for side in [-1,1]:
				block(side*14,-14,34,3,55,34,arena.BLUE)
			if k == "Dive": leg.path = [at(0,-10,34)]
	# A catch beam keeps every gap traversable with the standard grapple.
	if k not in ["Tunnel","Breach","Ambush","Windows","Siege","Escape","Chase","Lift"]:
		block(0,maxf(0,rise)+19,36,22,1.5,2,arena.ICE)

func animate(section: int,t: float,p: Vector3) -> bool:
	for item in moving:
		if item.section != section: continue
		if item.fall:
			if item.age > 0 or p.distance_to(item.base)<4: item.age += 1./60
			if item.age>3: item.age = 0.
			item.node.position = item.base-UP*minf(25,12*pow(maxf(0,item.age-.55),2))
		else: item.node.position = item.base+item.axis*4*sin(t*1.8+item.phase)
	var leg: Dictionary = legs[section]
	for hazard in leg.hazards:
		var angle: float = t*hazard.rate
		hazard.blade.basis = leg.basis*Basis(Vector3.BACK,angle if hazard.spin else 0.)
		hazard.blade.position = hazard.hub+UP*(0. if hazard.spin else 3*sin(angle))
		var local: Vector3 = hazard.blade.to_local(p)
		if difficulty and absf(local.z)<1 and absf(local.x)<9 and absf(local.y)<1: return true
	return false
