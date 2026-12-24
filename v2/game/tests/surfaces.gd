extends SceneTree

const Site = preload("res://district/site.gd")
const Pilot = preload("res://pilot.gd")
const Match = preload("res://team_match.gd")
var pilot := Pilot.new()
var teams := Match.new()
var passed := 0
var failed := 0

func _initialize():
	run.call_deferred()

func check(ok: bool, label: String):
	if ok:
		passed += 1
	else:
		failed += 1
		printerr("FAIL ",label)

# Inspect the baked triangles. A ray would still hit a duplicated face.
func painted_area(site: Site, plane: Plane, paint: Color) -> float:
	var area := 0.
	for node in site.get_children():
		if not node is MeshInstance3D: continue
		var data: Array = node.mesh.surface_get_arrays(0)
		var points: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
		var indices: PackedInt32Array = data[Mesh.ARRAY_INDEX]
		var colors: PackedColorArray = data[Mesh.ARRAY_COLOR]
		for i in range(0,indices.size(),3):
			if colors[indices[i]]!=paint: continue
			var a := points[indices[i]]
			var b := points[indices[i+1]]
			var c := points[indices[i+2]]
			if plane.has_point(a) and plane.has_point(b) and plane.has_point(c):
				area += (c-a).cross(b-a).dot(plane.normal)*.5
	return area

func check_inlays():
	var site := Site.new()
	# A rotated square across a cell boundary and a four-sided cylinder
	# take 4 and 2 square metres from the 32 square metre white deck.
	site.box(Vector3(0,-.5,0),Vector3(8,1,4),"ffffff")
	site.box(Vector3(-2,-.25,0),Vector3(2,.5,2),"ff0000!",true,Vector3(0,.4,0))
	site.cyl(Vector3(2,-.25,0),1.,.5,"0000ff",true,Vector3.ZERO,4)
	# A wall inlay shares a vertical plane. The next layer is 1 mm proud.
	site.box(Vector3(20,0,0),Vector3(1,4,4),"ffffff")
	site.box(Vector3(20.25,0,0),Vector3(.5,2,2),"ff0000")
	site.box(Vector3(20.251,1.5,0),Vector3(.5,.5,1),"0000ff")
	site.assemble()
	check(is_equal_approx(painted_area(site,Plane(Vector3.UP,0),Color.WHITE),26.),"deck inlays")
	check(is_equal_approx(painted_area(site,Plane(Vector3.RIGHT,20.5),Color.WHITE),12.),"vertical inlay")
	check(is_equal_approx(painted_area(site,Plane(Vector3.DOWN,1),Color.WHITE),32.),"intact underside")
	check(site.parts==6 and site.solids==6,"inlay collision coverage")
	site.free()

# Send a full-speed hook, a rocket, a rifle trace and a standing pilot at
# the same rendered surface. Each must stop at its near face.
func probe(face: Vector3, aim: Vector3, label: String):
	var start := face-aim*3.4
	pilot.spawn = start
	pilot.reset()
	var hit := pilot.ray(start,start+aim*7.)
	check(hit and hit.position.distance_to(face)<.016,label+" ray")
	var block := pilot.move_and_collide(aim*7.)
	check(block != null and (pilot.position-face).dot(aim)<-.3,label+" body")
	pilot.reset()
	pilot.combat_role = "Operator"
	pilot.hook_position = start
	pilot.hook_velocity = aim*Pilot.Utility.HOOK_SPEED
	pilot.hook_ticks = Pilot.Utility.HOOK_TICKS
	pilot.hook_flying = true
	Pilot.Utility.advance_hook(pilot)
	check(pilot.tethered and pilot.anchor.distance_to(face)<.016,label+" grapple")
	pilot.reset()
	pilot.combat_role = "Operator"
	Pilot.Utility.launch(pilot,start,aim)
	for i in 3: Pilot.Utility.advance_pulses(pilot)
	check(pilot.rockets.is_empty() and not pilot.tool_blasts.is_empty() and pilot.tool_blasts.back().at.distance_to(face)<.07,label+" rocket")
	pilot.reset()
	var p: Dictionary = teams.players[1]
	teams.combat._hitscan(p,start,aim,teams.combat.KITS.Hacker[0],false,true)
	check(p.shot[4] and p.shot[2].distance_to(face)<.016,label+" rifle")

func run():
	check_inlays()
	root.add_child(pilot)
	teams.join(1,pilot,"")
	var site := Site.new()
	root.add_child(site)
	site.beam(Vector3(-2,0,0),Vector3(2,0,0),.04,"847c78",false,12)
	site.box(Vector3(6,0,0),Vector3(.6,1,.012),"bda280@wood",false)
	site.box(Vector3(12,0,0),Vector3(3,8,.16),"b6eaff90@Waterfall",false)
	site.hoop(Vector3(20,0,0),2.,.06,"fffaf0!",Vector3.ZERO,false)
	site.assemble()
	await physics_frame
	probe(Vector3(0,0,.04),Vector3.FORWARD,"rail")
	probe(Vector3(6,0,.006),Vector3.FORWARD,"thin panel")
	probe(Vector3(12,0,.08),Vector3.FORWARD,"waterfall")
	probe(Vector3(22,0,.06),Vector3.FORWARD,"ring edge")
	pilot.position = Vector3(20,0,3)
	check(pilot.ray(pilot.position,Vector3(20,0,-3)).is_empty(),"open ring ray")
	check(not pilot.move_and_collide(Vector3.FORWARD*6.),"open ring body")
	site.free()
	var coast := preload("res://district/worlds/undertow.gd").new()
	root.add_child(coast)
	coast.assemble(false)
	await physics_frame
	probe(Vector3(574,-5,705),Vector3.DOWN,"sea")
	coast.free()
	pilot.free()
	print("SURFACES COMPLETE ",passed," passed, ",failed," failed")
	quit(int(failed>0))
