extends SceneTree

const Assets = preload("res://assets.gd")
const Catalog = Assets.Catalog
const Arena = preload("res://arena.gd")
# Measured at e22796e. Width and depth enclose all stops, walks,
# channel centres and race points. Terrain survey proxies are excluded.
const BASELINES = {
	"overcharge":[12044,542,346],"vertigo":[13481,251,303],"freefall":[11573,266,361],
	"velocity":[12906,420,226],"rift":[13533,249,324],"reactor":[11106,197,226],
	"undertow":[11555,351,254],"avalanche":[11023,214,342.3],
	"orbit":[11573,158,380],"neon-district":[12401,208,214]
}
var game
var passed := 0
var failed := 0

func _initialize():
	run.call_deferred()

func check(ok: bool, label: String):
	if ok: passed += 1
	else:
		failed += 1
		printerr("FAIL ",label)

# Leave at least 2% of the screen height between the reticle and the whole blade.
func blade_clear(emitter, fov: float) -> bool:
	var blade: MeshInstance3D = emitter.parts.Blade
	var to_camera: Transform3D = game.camera.global_transform.affine_inverse()*blade.global_transform
	var margin := .04*tan(deg_to_rad(.5*fov))
	for vertex in blade.mesh.get_faces():
		var point := to_camera*vertex
		if point.z>=0 or point.y>point.z*margin: return false
	return true

# Evaluate the weighted mesh even with the headless renderer.
func posed_vertices(data: Array, binds: Array[Transform3D]) -> PackedVector3Array:
	var points: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
	var bones: PackedInt32Array = data[Mesh.ARRAY_BONES]
	var weights: PackedFloat32Array = data[Mesh.ARRAY_WEIGHTS]
	var stride := weights.size()/points.size()
	for i in points.size():
		var p := Vector3.ZERO
		for j in stride:
			var k := i*stride+j
			if weights[k]>0: p += (binds[bones[k]]*points[i])*weights[k]
		points[i] = p
	return points

func legs_below_eye(rig: Skeleton3D) -> bool:
	var part: MeshInstance3D = rig.get_node("Legs")
	var binds: Array[Transform3D] = []
	for i in part.skin.get_bind_count():
		var bone := part.skin.get_bind_bone(i)
		if bone<0: bone = rig.find_bone(part.skin.get_bind_name(i))
		binds.append(rig.transform*rig.get_bone_global_pose(bone)*part.skin.get_bind_pose(i))
	for surface in part.mesh.get_surface_count():
		for point in posed_vertices(part.mesh.surface_get_arrays(surface),binds):
			if point.y >= 0.: return false
	return true

# Bone centres can clear the handle even when the finger pads cut through it.
func check_grip_mesh(emitter):
	var rig: Skeleton3D = emitter.arms
	var gloves: MeshInstance3D = rig.get_node("Gloves")
	var hilt: MeshInstance3D = emitter.model.find_child("Hilt",true,false)
	var to_hilt := hilt.global_transform.affine_inverse()*rig.global_transform
	var binds: Array[Transform3D] = []
	var digits := {}
	for i in gloves.skin.get_bind_count():
		var bone := gloves.skin.get_bind_bone(i)
		if bone<0: bone = rig.find_bone(gloves.skin.get_bind_name(i))
		var key := rig.get_bone_name(bone)
		if key.begins_with("finger"): digits[i] = key
		binds.append(to_hilt*rig.get_bone_global_pose(bone)*gloves.skin.get_bind_pose(i))
	var faces := PackedVector3Array()
	var exposed := {}
	for surface in gloves.mesh.get_surface_count():
		var data := gloves.mesh.surface_get_arrays(surface)
		var points := posed_vertices(data,binds)
		var bones: PackedInt32Array = data[Mesh.ARRAY_BONES]
		var weights: PackedFloat32Array = data[Mesh.ARRAY_WEIGHTS]
		var stride := weights.size()/points.size()
		var skin_surface := gloves.mesh.surface_get_material(surface).resource_name=="Ink | skin"
		for index in data[Mesh.ARRAY_INDEX]:
			faces.append(points[index])
			if not skin_surface: continue
			for j in stride:
				var k: int = index*stride+j
				if weights[k]>.5 and bones[k] in digits: exposed[digits[bones[k]]] = true
	check("finger1-3.L" in exposed and "finger1-3.R" in exposed,"both thumbs remain on the wrap")
	for key in exposed:
		check(key.begins_with("finger1"),"only thumbs exposed on katana grip "+key)
	var hands := TriangleMesh.new()
	hands.create_from_faces(faces)
	var handle := hilt.mesh.generate_triangle_mesh()
	check(clear_edges(faces,handle),"glove edges clear the katana hilt")
	check(clear_edges(hilt.mesh.get_faces(),hands),"katana wrap and guard clear the gloves")

func clear_edges(faces: PackedVector3Array, other: TriangleMesh) -> bool:
	for i in range(0,faces.size(),3):
		for j in 3:
			if other.intersect_segment(faces[i+j],faces[i+(j+1)%3]): return false
	return true

func check_fang_pose():
	var pose := {"role":"Rogue","team":0,"position":Vector3(0,1,-4),"pulse_seq":0,"redirect_seq":0,
		"prop":"fangs","freeze":0,"yaw":0.,"axis":Vector3.FORWARD,"ground":true,"deployed":false,"velocity":Vector3.ZERO}
	var suit := preload("res://flight_suit.gd").new(pose)
	root.add_child(suit)
	suit.pose(pose,.05,false,false)
	check(suit.grips.has("R") and suit.grips.has("L"),"Twin Fang has two grips")
	check(suit.resting,"stationary Twin Fang can reuse its pose")
	var ready: Vector3 = suit.fangs.FangR.to_global(suit.FANG_TIP)
	pose.blade = {"guard":true,"catch":true}
	suit.pose(pose,.1,false,false)
	var extended: Vector3 = suit.fangs.FangR.to_global(suit.FANG_TIP)
	check(not suit.resting and extended.x < 0 and ready.x > 0,"remote blades cross to catch an incoming shot")
	pose.blade = {"primed":true}
	suit.pose(pose,.1,false,false)
	for blade in [suit.fangs.FangR,suit.fangs.FangL]:
		check(blade.get_surface_override_material(suit.fangs.edge) == suit.fangs.gold,"caught charge lights both blade edges")
	for cut in [1,0]:
		pose.blade = {"swing":.8,"cut":cut}
		suit.pose(pose,.1,false,false)
		for side in ["R","L"]:
			var blade: Node3D = suit.fangs["Fang"+side]
			var striking: bool = side == ("R" if cut else "L")
			check(suit.grips[side] == blade.position and (blade.position.x < -.1) == striking,"remote strike grip "+side)
	pose.blade = {}
	suit.pose(pose,.1,false,false)
	check(suit.resting and suit.fangs.FangR.to_global(suit.FANG_TIP).is_equal_approx(ready),"return both swords to rest")
	pose.prop = "katana"
	pose.blade = {"guard":false,"follow":0.}
	suit.pose(pose,.1,false,false)
	var lowered := suit.gear.transform
	pose.blade.guard = true
	suit.pose(pose,.1,false,false)
	check(not suit.resting and suit.gear.transform!=lowered,"guard interrupts a resting katana")
	pose.blade.guard = false
	suit.pose(pose,.1,false,false)
	check(suit.resting and suit.gear.transform.is_equal_approx(lowered),"restore katana after guard")
	suit.free()

func check_hangar() -> bool:
	check_fang_pose()
	var home = game.hangar
	var viewer = home.archive
	check(home.pilot_name.text == Assets.PILOT_NAMES[home.kit.role].to_upper() and home.pilot_class.text == home.kit.role.to_upper(),"home pilot name and class")
	home.gallery.pressed.emit()
	check(viewer.art.visible and root.gui_get_focus_owner()==viewer.sections.Pilots,"gallery focus")
	for key in ["Pilots","Arenas","Equipment"]:
		for i in Assets.collection(key).size():
			viewer.browse(key,i)
			check(viewer.picture.texture != null and viewer.picture.texture.get_width()>0,viewer.title.text)
	viewer.enlarge()
	viewer.step(1)
	check(viewer.full.visible and viewer.index==0,"full view wraps")
	home.cancel()
	check(viewer.art.visible and root.gui_get_focus_owner()==viewer.expand,"exit full view")
	home.cancel()
	check(root.gui_get_focus_owner()==home.gallery,"restore gallery focus")
	home.showcase.pressed.emit()
	var saved: String = home.kit.role
	for role in Assets.ROLES:
		viewer.roles[role].pressed.emit()
		check(viewer.nameplate.text == Assets.PILOT_NAMES[role].to_upper() and viewer.profile.text.begins_with(role.to_upper()),"showcase name and class "+role)
		check(viewer.profile.position.y > viewer.nameplate.position.y,"showcase class beneath pilot name")
		for team in 3:
			viewer.uniform(team)
			viewer.pose(2)
			var actor = viewer.model.pilot
			check(actor.step==12 and actor.rig.get_bone_count()>60 and actor.animator.has_animation("Portrait"),role+" rig")
			viewer.pose(0)
	home.cancel()
	check(home.kit.role==saved and home.choices.visible,"showcase only previews pilots")
	check(root.gui_get_focus_owner()==home.showcase,"restore showcase focus")
	game.settings.open()
	for tab in game.settings.tabs:
		game.settings.select_page(tab)
		check(game.settings.pages[tab].is_visible_in_tree() and root.gui_get_focus_owner()!=null,tab)
	game.settings.close(true)
	for key in Assets.ITEMS:
		var item := Assets.equipment(key)
		check(not item.find_children("*","MeshInstance3D",true,false).is_empty(),key)
		item.free()
	var emitter = game.team_view.emitter
	var legs = game.team_view.legs
	for role in Assets.ROLES:
		legs.paint(role)
		legs.present(.05,game.pilot,Vector3.ZERO,0.)
		check(legs_below_eye(legs.rig),role+" first-person legs stay below eye level")
		emitter.fit_weapon("grapple",role)
		var source := Assets.model(Assets.rig_path(role,2))
		for panel in ["Legs","Sleeves","Gloves"]:
			var rig: Skeleton3D = legs.rig if panel=="Legs" else emitter.arms
			check(rig.get_node(panel).mesh==source.find_child(panel,true,false).mesh,role+" first-person "+panel)
		if role=="Rogue":
			var jacket: MeshInstance3D = emitter.arms.get_node("Sleeves")
			check(jacket.skin!=source.find_child("Sleeves",true,false).skin,"cuff fit is local to the first-person rig")
			var light := false
			for surface in jacket.mesh.get_surface_count():
				if jacket.get_surface_override_material(surface)==emitter.core: light = true
			check(light,"Rogue's cuff carries the status light")
		source.free()
	const hud = preload("res://hud.gd")
	for row in [[Vector3.FORWARD,Vector2.UP],[Vector3.BACK,Vector2.DOWN],
			[Vector3.LEFT,Vector2.LEFT],[Vector3.RIGHT,Vector2.RIGHT],
			[Vector3.UP,Vector2.UP],[Vector3.DOWN,Vector2.DOWN]]:
		check(hud.damage_direction(row[0],0.).is_equal_approx(row[1]),"damage bearing "+str(row[0]))
	check(hud.damage_direction(Vector3.RIGHT,-PI/2).is_equal_approx(Vector2.UP),"turn toward attacker")
	const Effects = preload("res://effects.gd")
	var sound := Effects.cue(Effects.read_bank().damage)
	check(sound.get_length()<.2 and sound.data.count(0)<sound.data.size(),"short audible damage cue")
	var previous_role: String = game.active_role
	game.active_role = "Rogue"
	for item in ["Power hammer","Katana","Sniper","Marksman rifle","Autocannon","Shotgun","Mirage","Twin Fang","Demolisher","Rocket launcher","Frontier","Flashpoint","Minigun","Grapple"]:
		var weapon: String = "Revolver" if item in Assets.REVOLVERS else item
		var info := {"skin":item if weapon=="Revolver" else "","weapon":weapon,"slot":0,"reload":0,"ammo":4,"capacity":4,"charge":.5,"cooldown":0.,"guard_meter":1.}
		if item=="Demolisher":
			info.capacity = preload("res://demolisher.gd").GUN.capacity
			info.ammo = info.capacity
		if item=="Flashpoint": emitter.fan_weight = 1.
		if weapon=="Katana": info.blade = {"guard":false,"swing":.6,"follow":.8,"cut":0,"dash":0.}
		for frame in 8: game.team_view.present_emitter(.05,info)
		check(emitter.weapon==Assets.weapon_key(weapon) and emitter.model.transform.is_finite(),weapon+" camera pose")
		check(emitter.hands[1].visible and emitter.hands[1].position.is_finite(),weapon+" grip")
		if item=="Demolisher":
			var lights: Array = emitter.mine_lights
			check(lights.size() == 5,"five mines have five physical indicators")
			var dark: Color = lights[0].albedo_color
			info.mine_hold = .4
			game.team_view.present_emitter(.05,info)
			check(lights[0].albedo_color == dark,"holding with no mines never suggests a detonation")
			info.mine_hold = 0.
			info.mine_count = 3
			game.team_view.present_emitter(.05,info)
			for i in lights.size():
				check((lights[i].albedo_color != dark) == (i < 3),"launcher counts mines separately from ammo")
			var cyan: Color = lights[0].albedo_color
			info.mine_hold = .4
			game.team_view.present_emitter(.05,info)
			check(lights[1].albedo_color.r > cyan.r and lights[2].albedo_color == cyan,"two lights turn orange at 40 percent hold")
		if item=="Twin Fang":
			for pose in [{"guard":true,"catch":true},{"guard":true,"primed":true},{"vault":11,"double":true},{"primed":true},{"swing":.8,"cut":1},{"swing":.8,"cut":0},{}]:
				info.blade = pose
				game.team_view.present_emitter(.05,info)
				for side in [-1,1]:
					var sword: Node3D = emitter.parts["FangR" if side == 1 else "FangL"]
					var hand: Node3D = emitter.hands[side]
					check(hand.visible and hand.position.is_equal_approx(emitter.model.transform*sword.position),"Twin Fang hand stays on sword "+str(side))
		if item=="Flashpoint": check(not emitter.hands[-1].visible and emitter.parts.has("Bolt"),"pistol clears the fan hand")
		if weapon == "Katana":
			for pose in ["swing","ready","guard","charge"]:
				info.blade.follow = .8 if pose=="swing" else 0.
				info.blade.guard = pose=="guard"
				info.charge = float(pose=="charge")
				game.team_view.present_emitter(.5,info)
				check(blade_clear(emitter,game.camera.fov),pose+" blade below reticle")
				var hilt: Vector3 = emitter.hands[1].position.direction_to(emitter.hands[-1].position)
				var gap: float = emitter.hands[1].position.distance_to(emitter.hands[-1].position)
				check(gap>.07 and gap<.085,pose+" hands close together under guard")
				for side in [-1,1]:
					var suffix := ".L" if side<0 else ".R"
					var rig: Skeleton3D = emitter.arms
					var index := rig.get_bone_global_pose(rig.find_bone("finger2-1"+suffix)).origin
					var pinky := rig.get_bone_global_pose(rig.find_bone("finger5-1"+suffix)).origin
					check((pinky-index).dot(hilt)>0,pose+" index finger toward guard")
					check(not emitter.sleeves[side].visible,pose+" no second wristband")
					var grip_at: Vector3 = emitter.hands[side].position
					var marker: Node3D = emitter.parts.GripL if side<0 else emitter.parts.GripR
					check(grip_at.is_equal_approx(emitter.model.transform*marker.position),pose+" hand stays on handle")
					var near_side: Vector3 = emitter.model.basis.y
					var thumb := rig.get_bone_global_pose(rig.find_bone("finger1-3"+suffix)).origin
					check((thumb-grip_at).dot(near_side)>.02,pose+" thumb forward of handle")
					if pose=="ready":
						var wrist := rig.get_bone_global_pose(rig.find_bone("wrist"+suffix)).origin
						var elbow := rig.get_bone_global_pose(rig.find_bone("forearm"+suffix)).origin
						var middle := rig.get_bone_global_pose(rig.find_bone("finger3-1"+suffix)).origin
						check(elbow.direction_to(wrist).dot(wrist.direction_to(middle))>.999,"straight ready wrist"+suffix)
				if pose=="ready":
					check_grip_mesh(emitter)
					var tip: Vector3 = emitter.model.transform*(Vector3.LEFT*.78)
					var grip: Vector3 = emitter.model.position
					check(is_zero_approx(tip.x) and is_zero_approx(grip.x) and tip.z<grip.z,"ready blade faces forward")
					check(tip.y>grip.y and grip.z>-.71 and grip.y/-grip.z<-.27,"low, close grip with blade tilted up")
					for side in [-1,1]:
						check(is_zero_approx(emitter.hands[side].position.x),"ready hand centered")
					var left: Vector3 = emitter.sleeves[-1].position
					var right: Vector3 = emitter.sleeves[1].position
					check(left.x<0 and is_equal_approx(-left.x,right.x) and left.y<right.y,"balanced wrists with right hand leading")
					check(-left.y/-left.z<tan(deg_to_rad(29.)),"rear wrist in frame")
			info.charge = 0.
			game.team_view.present_emitter(.5,info)
			emitter.stride = 0.
			emitter.kick = 1.
			# Check the peak of each cut at maximum upward bob and minimum FOV.
			info.blade.follow = 1.
			for cut in 8:
				info.blade.cut = cut
				for swing in [.8125,.3125]:
					info.blade.swing = swing
					emitter.present(0.,info,game.team_view.options,60.,Color.WHITE,100.,Vector3.RIGHT*10.,1,false,"Rogue")
					check(blade_clear(emitter,60.),"boosted cut %d at %s below reticle" % [cut,swing])
		elif weapon=="Sniper":
			var rig: Skeleton3D = emitter.arms
			check(rig.get_node("Gloves").mesh==emitter.full_gloves,"switching away restores the complete glove mesh")
			var thumb := rig.find_bone("finger1-1.R")
			check(rig.get_bone_pose(thumb).is_equal_approx(rig.get_bone_rest(thumb)),"switching away from katana resets thumb")
	game.active_role = previous_role
	return true

func clearance(start: Vector3, end: Vector3, label: String):
	var space: PhysicsDirectSpaceState3D = game.pilot.get_world_3d().direct_space_state
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = SphereShape3D.new()
	q.shape.radius = .42
	q.collision_mask = 1
	q.transform.origin = start
	q.motion = end-start
	var clear := space.cast_motion(q)[0]>=.999
	q.motion = Vector3.ZERO
	q.transform.origin = end
	check(clear and space.intersect_shape(q,1).is_empty(),label+" "+str(start)+" -> "+str(end))

func walk(start: Vector3, end: Vector3, label: String):
	for height in [.90,1.32]:
		clearance(start+Vector3.UP*height,end+Vector3.UP*height,label)
	var samples := ceili(start.distance_to(end)/2.)
	for i in samples+1:
		var step := start.lerp(end,float(i)/samples)
		var hit: Dictionary = game.pilot.ray(step+Vector3.UP*.24,step-Vector3.UP*.24)
		if not hit or hit.normal.y < .7:
			check(false,label+" missing footing "+str(step))
			return
	check(true,label+" footing")

func check_expansion(id: int, arena: Arena):
	var slug: String = Catalog.FOLDERS[id]
	var base: Array = BASELINES[slug]
	var world = arena.district.site
	if FileAccess.file_exists("res://project.binary"):
		check(not world._collect and not world._fine.is_empty(),slug+" loads the exported district batches")
	var area := Rect2(Vector2.ZERO,Vector2.ZERO)
	for path in arena.custom.courses+world.walks+[world.channels]:
		for point in path: area = area.expand(Vector2(point.x,point.z))
	for stop in world.stops: area = area.expand(Vector2(stop.floor.x,stop.floor.z))
	check(area.get_area()>=2.*base[1]*base[2],slug+" horizontal area")
	check(world.parts>=3*base[0],slug+" placed pieces")
	check(world.solids>=world.parts,slug+" collision coverage")
	check(arena.custom.courses.size()==Catalog.tracks(id).size(),slug+" routes match picker")
	print("EXTENT ",slug," ",area.size," top ",world.stops.map(func(s):return s.floor.y).max())

func check_arena(id: int) -> bool:
	var title: String = Catalog.NAMES[id]
	game.team_action("select_room",{"mode":"hill","map":id})
	game.team_action("launch_room")
	await physics_frame
	await physics_frame
	var a: Arena = game.arena
	check(a.arena_id==id and a.district.site!=null and a.district.map_id==id,title+" district")
	check_expansion(id,a)
	check(Assets.preview(id).resource_path=="res://previews/"+Catalog.FOLDERS[id]+".jpg",title+" in-game preview")
	check(a.spawn_cover.size()==2 and game.teams.phase=="live",title+" team launch")
	check(game.pilot.ray(Vector3(0,3,0),Vector3(0,-.1,0)).has("position"),title+" hill floor")
	for team in 2:
		var base: Vector3 = game.TeamMatch.BASES[team]
		for slot in 8:
			var pos := base+Vector3.RIGHT*(slot-3.5)*3.
			var hit: Dictionary = game.pilot.ray(pos,pos-Vector3.UP)
			check(hit and absf(hit.position.y-12.)<.01,title+" spawn "+str(pos))
			clearance(pos,pos+Vector3.UP*1.5,title+" headroom")
		check(not game.pilot.ray(base,Vector3(0,13,-base.z)).is_empty(),title+" protected spawn")
	var world = a.district.site
	check(world.stops.size()>=7 and world.walks.size()>=2,title+" routes")
	for route in world.walks:
		for i in range(1,route.size()):
			walk(route[i-1],route[i],title+" walking route")
	for stop in world.stops:
		var point: Vector3 = stop.floor
		var hit: Dictionary = game.pilot.ray(point+Vector3.UP*2,point-Vector3.UP)
		check(hit and not game.pilot.out_of_bounds(point),title+" / "+stop.name)
	for pad in a.custom.channels:
		check(Arena.in_channel(pad+Vector3.UP,pad),title+" launch channel")
	game.team_action("lobby")
	var tracks := Catalog.tracks(id)
	check(tracks.size()>=5,title+" five flight routes")
	check(game.room_action("select_room",{"mode":"trial","map":id,"course":tracks.size()})!="","reject invalid route")
	for course in tracks.size():
		game.team_action("select_room",{"mode":"trial","map":id,"course":course})
		check(game.panel.lobby_arena.item_count==10,"ten arenas for trial")
		check(game.panel.course_pick.item_count==tracks.size() and game.panel.course_pick.selected==course,title+" trial selector")
		game.team_action("launch_room")
		await physics_frame
		check(game.trial_index==course and game.pilot.spawn==a.start_point and a.spawn_cover.is_empty(),title+" race spawn")
		for tick in 10: game._physics_process(1./60.)
		check(not game.running and game.gate==0,title+" idle timer "+tracks[course].name+" "+str(game.pilot.position))
		var last := a.start_point
		var floor_hit: Dictionary = game.pilot.ray(last,last-Vector3.UP)
		check(floor_hit and not game.pilot.out_of_bounds(last),title+" race start floor")
		for i in a.points.size():
			var end: Vector3 = a.points[i]
			var direction := last.direction_to(end)
			check(not game.pilot.out_of_bounds(end) and a.crossed_gate(i,last,end+direction),title+" gate "+str(i))
			clearance(last,end,title+" race")
			last = end
		game.team_action("lobby")
	print("V2 ARENA ",title,"  ",world.stops.size()," stops  ",world.parts," pieces")
	return true

func run():
	game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.go_home()
	check(check_hangar(),"hangar completed")
	game.hangar.select_mode("explore")
	game.hangar.deploy()
	check(game.hangar.destinations.size()==10,"explore map picker")
	game.hangar.choose_destination(2)
	game.hangar.explore()
	check(game.exploring and game.solo and not game.connected and game.arena_id==2,"solo Freefall")
	check(not game.menu and not game.hangar.visible and not game.running,"no race on exploration")
	for ring in game.arena.gates: check(not ring.visible,"gates hidden in exploration")
	game.show_menu(true)
	var panel = game.panel
	check(panel.clue_button.visible and not panel.hint.visible,"clues optional")
	var titles := {}
	for slug in Catalog.FOLDERS:
		for track in Catalog.Flights.TRACKS[slug]:
			check(not titles.has(track.name),"unique personal best key "+track.name)
			titles[track.name] = true
		check(panel.Clues.BY_ARENA[slug].size()==30,slug+" thirty clues")
	for n in panel.Clues.BY_ARENA.freefall.size():
		panel.clue_button.pressed.emit()
		panel.refresh()
		check(panel.hint.visible and panel.hint.text.contains(panel.Clues.BY_ARENA.freefall[n]),"read clue "+str(n))
	panel.clue_button.pressed.emit()
	panel.refresh()
	check(not panel.hint.visible,"hide clues")
	game.show_menu(false)
	game.go_home()
	check(not game.exploring and game.arena_id==0,"exit exploration")
	check(game.arena.pending and not game.arena.district,"defer restored district at home")
	game.hangar.hide()
	game.explore(0)
	check(not game.arena.pending and game.arena.district!=null and not game.arena.footprints.is_empty(),"launch deferred Overcharge")
	game.go_home()
	game.hangar.select_mode("create")
	game.hangar.deploy()
	game.team_action("add_bot",{"team":1})
	check(game.in_lobby and game.lobby_bots==1,"room with one bot")
	check(not game.panel.clue_button.visible,"hide clues in lobby")
	check(game.room_action("select_room",{"mode":"trial","map":10})!="","reject retired tracks")
	for id in Catalog.NAMES.size():
		check(await check_arena(id),"arena completed "+str(id))
	game.queue_free()
	await process_frame
	await process_frame
	print("V2 COMPLETE ",passed," passed, ",failed," failed")
	quit(int(failed>0))
