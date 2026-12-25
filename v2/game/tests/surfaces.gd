extends SceneTree

const Site = preload("res://district/site.gd")
const Arena = preload("res://arena.gd")
const Courses = preload("res://combat_courses.gd")
const Training = preload("res://training_run.gd")
const Pilot = preload("res://pilot.gd")
const Match = preload("res://team_match.gd")
var pilot := Pilot.new()
var teams := Match.new()
var passed := 0
var failed := 0

class Fixture extends Site:
	func build():
		box(Vector3(0,-.5,0),Vector3(8,1,4),"ffffff")
		box(Vector3(-2,-.25,0),Vector3(2,.5,2),"ff0000!",true,Vector3(0,.4,0))
		box(Vector3(20,0,0),Vector3(3,8,.16),"b6eaff90@Waterfall",false)
		rotate_detail(Vector3(30,10,0),Vector3.UP)
		box(Vector3(31,12,3),Vector3(1,.5,2),"ff0000",false)
		fixed_detail()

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
			if plane.has_point(a,.0001) and plane.has_point(b,.0001) and plane.has_point(c,.0001):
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
	# A detached plate has an air gap. Neither it nor a detail that is
	# culled at distance may leave a hole in the permanent wall.
	site.box(Vector3(20.52,-1.5,0),Vector3(.02,.5,1),"00ff00")
	site.box(Vector3(20.26,0,1.5),Vector3(.5,1,.5),"00ff00",false)
	# The cap crosses a depth bin. At y=3.12 its radius is .75, halfway
	# from the lower rim to the smaller upper rim.
	site.box(Vector3(10,2.62,0),Vector3(4,1,4),"ffffff")
	site.cyl(Vector3(10,3.12,0),1.,.1,"ff0000",true,Vector3.ZERO,4,.5)
	# Avalanche's telescope has a long barrel and a short collar. Both
	# start at the same point but their computed axes differ slightly.
	var start := Vector3(378,204.45,-53.16)
	var end := Vector3(378,215.5,-72.4)
	site.beam(start,end,1.23,"ffffff",true)
	site.beam(start,start.lerp(end,.025),1.38,"ff0000")
	site.assemble()
	check(is_equal_approx(painted_area(site,Plane(Vector3.UP,0),Color.WHITE),26.),"deck inlays")
	check(is_equal_approx(painted_area(site,Plane(Vector3.RIGHT,20.5),Color.WHITE),11.5),"flush and raised wall finishes")
	check(is_equal_approx(painted_area(site,Plane(Vector3.UP,3.12),Color.WHITE),14.875),"taper footprint at deck height")
	check(is_equal_approx(painted_area(site,Plane(Vector3.DOWN,1),Color.WHITE),32.),"intact underside")
	var rim := painted_area(site,Plane(end.direction_to(start),start),Color.RED)
	check(absf(rim-5.*sin(TAU/10.)*(1.38*1.38-1.23*1.23))<.001,"tilted collar retains only the rim")
	check(site.parts==12 and site.solids==12,"inlay collision coverage")
	site.free()

func check_exported_batches():
	var source := Fixture.new()
	var compiled := source.assemble()
	var path := "user://test-batches-%d.res"%OS.get_process_id()
	var saved := ResourceSaver.save(compiled,path,ResourceSaver.FLAG_COMPRESS)
	source.free()
	check(saved==OK,"save district batches")
	if saved!=OK: return
	var loaded := ResourceLoader.load(path,"",ResourceLoader.CACHE_MODE_IGNORE) as Site.Batches
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	check(loaded!=null,"reload district batches")
	if not loaded: return
	var site := Fixture.new()
	var used := site.assemble(true,loaded)
	check(used==loaded and not site._collect,"use saved geometry without collecting or cutting faces")
	check(site.parts==4 and site.solids==4 and site.footprints.size()==1,"independent collision and minimap")
	check(is_equal_approx(painted_area(site,Plane(Vector3.UP,0),Color.WHITE),28.),"saved deck cut")
	check(site._fluids.size()==1 and site._fine.size()==1,"retain quality groups")
	check(site._rotors.has(site._fine[0].get_parent()),"attach rotating detail to the new rotor")
	var rotor := loaded.groups.filter(func(batch): return batch.rotor==0)
	check(rotor.size()==1 and rotor[0].instances==PackedFloat32Array([
		1,0,0,1, 0,.5,0,2, 0,0,2,3, 1,0,0,1]),"local transform rows and tint")
	site.free()

# Count independently by shell dimensions and type, even for meshes shared
# by reference. Each distinct group needs at least one rendering instance.
func check_detailed_blocks(arena: Arena):
	var expected := {}
	for block in arena.static_blocks:
		var key := [(block.position/arena.BLOCK_CELL).round(),block.mesh.get_class(),
			block.mesh.get_aabb().size,block.material_override]
		expected.get_or_add(key,[]).append(block)
	var count := expected.size()
	print("FREE WORLD BLOCKS ",arena.static_blocks.size()," groups=",arena.detailed_blocks.size()," minimum=",count)
	check(count>0 and count<arena.static_blocks.size() and arena.detailed_blocks.size()==count,"one instance per distinct block group")
	if count!=arena.detailed_blocks.size(): return
	var i := 0
	for key in expected:
		var blocks: Array = expected[key]
		var item := arena.detailed_blocks[i]
		i += 1
		if blocks.size()==1:
			check(item==blocks[0],"retain unique block")
			continue
		var mm: MultiMesh = item.multimesh
		check(item.material_override==key[3] and mm.mesh==blocks[0].mesh and mm.instance_count==blocks.size(),"shared shell and material")
		check(blocks.all(func(b): return not b.visible and b.get_child(0) is StaticBody3D),"keep collision without duplicate draws")
		# The dummy renderer discards transforms.
		if DisplayServer.get_name()!="headless":
			for j in blocks.size():
				check(mm.get_instance_transform(j)==blocks[j].transform,"preserve instance placement")

# Count actual front-facing triangles at a point inside the paint. Physics
# still includes the complete backing and cannot detect a duplicate layer.
func one_finish(arena: Arena, point: Vector3, note: String):
	var start := point+Vector3.UP*.12
	var end := point-Vector3.UP*.12
	var hits := 0
	for node in arena.get_children():
		if not node is MeshInstance3D or not node.visible or not node.mesh: continue
		if (node.transform*node.mesh.get_aabb()).intersects_segment(start,end)==null: continue
		var faces: PackedVector3Array = node.transform*node.mesh.get_faces()
		for i in range(0,faces.size(),3):
			var a := faces[i]
			var b := faces[i+1]
			var c := faces[i+2]
			if (c-a).cross(b-a).y<=0.: continue
			if Geometry3D.segment_intersects_triangle(start,end,a,b,c)!=null:
				hits += 1
				check(node.visibility_range_end==0.,note+" covering face stays visible")
	check(hits==1,note+" expected one finish, got "+str(hits))

func practice_finishes():
	var arena := Arena.new()
	arena.training_world = true
	root.add_child(arena)
	check_detailed_blocks(arena)
	for basic in [false,true,false]:
		arena.show_basic(basic)
		check(arena.detailed_blocks.all(func(b): return b.visible!=basic),"switch detailed batches")
		one_finish(arena,Vector3(60.32,0,126.12),"Free World insignia")
		one_finish(arena,Vector3(3.01,12.05,95.02),"Free World runway arrow")
		one_finish(arena,Vector3(42.3,32.5,.1),"Free World roof")
	arena.free()
	arena = Arena.new()
	arena.training_range = true
	root.add_child(arena)
	one_finish(arena,Vector3(6.94,.035,-37.97),"School tick over lane")
	arena.free()
	for room in range(1,4):
		arena = Arena.new()
		var run := Training.new()
		run.map = room
		run.build_room(arena)
		one_finish(arena,Vector3(.023,0,-36.13),"drill room "+str(room))
		arena.free()
	for route in Courses.ROUTES.size():
		for difficulty in 3:
			arena = Arena.new()
			var course := Courses.new()
			course.build(arena,route,difficulty)
			for leg in course.legs:
				var mark: Vector3 = leg.start+leg.basis*Vector3(.03,.07,-3.62)
				one_finish(arena,mark,"course %d/%d %s" % [route,difficulty,leg.name])
			arena.free()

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
	check_exported_batches()
	practice_finishes()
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
