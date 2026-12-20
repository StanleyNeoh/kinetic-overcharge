extends RefCounted

static func trial(id: int) -> Dictionary:
	if id == 10:
		return {"name":"Sunset Slalom","difficulty":"Medium","description":"Carve through the amber pylons.",
			"start":Vector3(0,180.903,540),"radius":13.0,"channels":[],
			"points":[Vector3(0,168,420),Vector3(58,149,280),Vector3(58,126,140),
				Vector3(-48,103,0),Vector3(-48,82,-150),Vector3(34,60,-310),Vector3(0,38,-500)]}
	return {"name":"Polar Express","difficulty":"Easy","description":"Dive into the ice tunnel.",
		"start":Vector3(0,300.903,630),"radius":17.0,"channels":[],
		"points":[Vector3(0,275,470),Vector3(0,234,300),Vector3(-40,189,120),
			Vector3(-80,140,-60),Vector3(-80,100,-220),Vector3(-40,65,-400),Vector3(0,32,-580)]}

static func build(a, id: int):
	var tint: Color = a.ORANGE if id == 10 else a.ICE
	var start: Vector3 = a.custom.start
	a.box(start+Vector3(0,-2.903,12),Vector3(36,4,40),a.WHITE)
	a.box(Vector3(0,-6,0),Vector3(1600,10,1600),a.DARK)
	var previous := start
	for point in a.custom.points:
		for side in [-1,1]:
			var top: Vector3 = point + Vector3(34*side,23,0)
			a.box(Vector3(top.x,top.y/2,top.z),Vector3(9,top.y,14),a.SHADE)
			a.box(top,Vector3(10,3,15),tint,false)
		if id == 11:
			for i in 3:
				a.ring(previous.lerp(point,(i+1)/3.0),32,3,5,tint if i == 2 else a.WHITE)
		else:
			a.box(point+Vector3.DOWN*28,Vector3(76,3,18),a.WHITE)
		previous = point
	a.box(previous+Vector3(0,-16,-74),Vector3(110,4,140),a.WHITE)
	a.label(previous+Vector3(0,24,0),"FINISH",tint,0.09)
