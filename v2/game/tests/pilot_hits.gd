extends SceneTree

const Pilot = preload("res://pilot.gd")
const Suit = preload("res://flight_suit.gd")
const Assets = preload("res://assets.gd")
const Utility = Pilot.Utility
const Match = preload("res://team_match.gd")
var passed := 0
var failed := 0

func check(ok: bool, message: String):
	if ok: passed += 1
	else:
		failed += 1
		printerr("FAIL ",message)

# Read a landmark from each live GLB instead of reusing the hitbox dimensions.
# The eyes are rigidly weighted to their respective eye bones.
func eye_vertices(suit: Suit) -> Array[Vector3]:
	var eyes: Array[Vector3] = []
	var rig := suit.actor.rig
	for part: MeshInstance3D in suit.panels:
		if part.name != "Portrait": continue
		for surface in part.mesh.get_surface_count():
			if part.get_active_material(surface).resource_name != "Portrait | iris": continue
			var arrays := part.mesh.surface_get_arrays(surface)
			var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
			for side in [-1,1]:
				var point := Vector3.ZERO
				var count := 0
				for i in vertices.size():
					if vertices[i].x*side<=0: continue
					var bind := bones[4*i]
					var bone := rig.find_bone(part.skin.get_bind_name(bind))
					if bone<0: bone = part.skin.get_bind_bone(bind)
					point += rig.global_transform*rig.get_bone_global_pose(bone)*part.skin.get_bind_pose(bind)*vertices[i]
					count += 1
				if count: eyes.append(point/count)
	return eyes

func check_pose(suit: Suit, body: Pilot, stance: String):
	body.crouched = stance == "crouched"
	body.deployed = stance == "glide"
	body.ground = stance in ["standing","crouched","run"]
	body.velocity = Vector3.RIGHT*10 if stance in ["run","wall"] else Vector3.ZERO
	body.wall_normal = Vector3.RIGHT if stance == "wall" else Vector3.ZERO
	body.axis = Vector3.FORWARD
	var row := {"yaw":.6,"position":body.position,"crouched":body.crouched,
		"freeze":0,"deployed":body.deployed,"axis":body.axis,"ground":body.ground,
		"velocity":body.velocity,"wall_normal":body.wall_normal}
	body.wing_right = Basis(Vector3.UP,row.yaw).x
	if stance=="standing":
		suit.pose(row,1.,true,false)
		check(suit.panels.all(func(part): return part.ignore_occlusion_culling and part.material_overlay==suit.outline),suit.role+" rim through cover")
	suit.pose(row,1.,false,false)
	if stance=="standing":
		check(suit.panels.all(func(part): return not part.ignore_occlusion_culling),suit.role+" resume occlusion")
	var eyes := eye_vertices(suit)
	var label := suit.role+" "+stance
	check(eyes.size()==2,label+" both iris meshes found")
	if stance=="standing" and eyes.size()==2:
		print("EYES ",suit.role," team ",suit.team," ",eyes[0].y," m")
	for eye in eyes:
		check(Utility.head_hit(eye,body.position,body),label+" iris inside head at "+str(eye))
		for dir in [suit.spine.global_basis.z,suit.spine.global_basis.x]:
			var point := Utility.pilot_contact(eye-dir*3.,eye+dir*3.,body.position,body)
			check(point.is_finite() and Utility.head_hit(point,body.position,body),label+" shot across iris")

func damage():
	var teams := Match.new()
	teams.action(1,"sandbox",{})
	for id in [1,2]:
		var pilot := Pilot.new()
		root.add_child(pilot)
		teams.join(id,pilot,"")
		pilot.position = Vector3(0,.903,12 if id==1 else 0)
		pilot.ground = true
	teams.aim(2,PI,0.)
	var p: Dictionary = teams.players[1]
	var q: Dictionary = teams.players[2]
	var combat := teams.combat
	for role in ["Hacker","Operator","Rogue","Operator"]:
		teams.action(2,"class",{"role":role})
		teams.before_tick()
		check(q.body.combat_role==role,role+" changes hitbox with kit")
		check(is_equal_approx(q.body.collider.shape.height,1.8),role+" movement height")
		var eye: Vector3 = p.start+p.body.eye_offset
		var heights: Array = {"Hacker":[1.53,1.32,1.73],"Operator":[1.90,1.66,2.09],"Rogue":[1.69,1.50,1.91]}[role]
		for low in [false,true]:
			q.body.crouched = low
			for i in 3:
				q.body.hp = 100.
				var point := Vector3(0,heights[i]-q.body.stance_drop,0)
				combat._hitscan(p,eye,eye.direction_to(point),combat.KITS.Hacker[0],false)
				check(q.body.hp==[-155.,15.,100.][i],role+" sniper at "+str(point.y)+" hp "+str(q.body.hp))
			q.body.hp = 100.
		q.body.crouched = false
		teams.after_tick()
	var jaw_side := Vector3(.136,1.82,0)
	var temple := Vector3(.136,1.95,0)
	check(not Utility.pilot_contact(jaw_side+Vector3.BACK,jaw_side+Vector3.FORWARD,q.start,q.body).is_finite(),"miss beside narrow jaw")
	var hit := Utility.pilot_contact(temple+Vector3.BACK,temple+Vector3.FORWARD,q.start,q.body)
	check(hit.is_finite() and Utility.head_hit(hit,q.start,q.body),"hit wide temple at same lateral offset")
	# Blocking the torso must not hide the Operator's exposed face.
	var wall := StaticBody3D.new()
	var collider := CollisionShape3D.new()
	collider.shape = BoxShape3D.new()
	collider.shape.size = Vector3(4,1.55,.15)
	wall.add_child(collider)
	wall.position = Vector3(0,.775,2)
	root.add_child(wall)
	await physics_frame
	var origin: Vector3 = p.start+p.body.eye_offset
	var aim := origin.direction_to(Vector3(0,1.9,0))
	check(not p.body.ray(origin,q.start).is_empty(),"cover blocks torso")
	combat._hitscan(p,origin,aim,combat.KITS.Hacker[0],false)
	check(q.body.hp==-155.,"Operator head visible above cover")
	q.body.hp = 100.
	wall.position.y += .34
	await physics_frame
	var forehead := origin.direction_to(Vector3(0,2.0,0))
	combat._hitscan(p,origin,forehead,combat.KITS.Hacker[0],false)
	check(q.body.hp==-155.,"exposed forehead hits even when eyes are behind cover")
	q.body.hp = 100.
	wall.position.y += .31
	await physics_frame
	combat._hitscan(p,origin,aim,combat.KITS.Hacker[0],false)
	check(q.body.hp==100.,"raised cover blocks headshot")
	wall.free()
	for id in [1,2]: teams.players[id].body.free()

func _initialize():
	await physics_frame
	var body := Pilot.new()
	root.add_child(body)
	body.position = Vector3(0,.903,0)
	for role in ["Hacker","Operator","Rogue"]:
		body.combat_role = role
		for team in [0,1]:
			var suit := Suit.new({"role":role,"team":team,"position":body.position,"pulse_seq":0,"redirect_seq":0})
			root.add_child(suit)
			if FileAccess.file_exists(Assets.scene_path(Assets.rig_path(role,team))):
				suit.detail(true)
				var mesh := suit.distant_mesh
				check(mesh!=null and suit.panels[0].mesh==mesh,role+" distant skin")
				if mesh:
					check(mesh.get_surface_count() in [1,2],role+" distant draw count")
					for i in mesh.get_surface_count():
						var arrays := mesh.surface_get_arrays(i)
						check(arrays[Mesh.ARRAY_BONES].size()==4*arrays[Mesh.ARRAY_VERTEX].size(),role+" weighted skin")
				suit.detail(false)
				for i in suit.panels.size():
					check(suit.panels[i].mesh==suit.originals[i],role+" restore panel")
			for stance in ["standing","crouched","run","wall","glide"]: check_pose(suit,body,stance)
			suit.free()
	body.free()
	await damage()
	print("PILOT HITS ",passed," passed, ",failed," failed")
	quit(int(failed>0))
