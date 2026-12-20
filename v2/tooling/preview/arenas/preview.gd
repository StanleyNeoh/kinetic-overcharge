extends Node3D

const Arena = preload("arena.gd")
var camera := Camera3D.new()
var arena: Arena
var id := 0
var walker := CharacterBody3D.new()
var walking := false
var rogue: Node3D
var title := Label.new()
var keys := Label.new()
var overlay := CanvasLayer.new()
var waypoint := -1
var chart := preload("map.gd").new()
var flying_body := false
var graphics := preload("graphics.gd").new()
var pass_mesh := MeshInstance3D.new()
var ink := ShaderMaterial.new()
var capture_run := false

func _ready():
	var args := OS.get_cmdline_user_args()
	capture_run = args.has("--capture")
	graphics.persistent = not capture_run and not args.has("--audit") and DisplayServer.get_name()!="headless"
	add_child(graphics)
	graphics.changed.connect(apply_graphics)
	if capture_run or args.has("--audit"):
		graphics.hide()
		if "low" in args: graphics.apply(graphics.preset("Low"))
		elif "medium" in args: graphics.apply(graphics.preset("Medium"))
	camera.fov = 62
	camera.near = .12
	camera.far = 7900
	add_child(camera)
	var quad := QuadMesh.new()
	quad.size = Vector2(2,2)
	pass_mesh.mesh = quad
	pass_mesh.extra_cull_margin = 10
	pass_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ink.render_priority = -120
	ink.shader = preload("ink.gdshader")
	pass_mesh.material_override = ink
	camera.add_child(pass_mesh)
	var capsule := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.height = 1.8
	shape.radius = .39
	capsule.shape = shape
	walker.add_child(capsule)
	walker.floor_snap_length = .45
	add_child(walker)
	add_child(overlay)
	overlay.add_child(title)
	overlay.add_child(keys)
	overlay.add_child(chart)
	chart.camera = camera
	chart.selected.connect(visit)
	chart.hide()
	apply_graphics(graphics.options)
	if capture_run:
		overlay.hide()
		set_physics_process(false)
		set_process_unhandled_input(false)
		var folder := args[args.find("--capture")+1]
		DirAccess.make_dir_recursive_absolute(folder)
		if "pilot" in args: show_pilot()
		for n in Arena.NAMES.size():
			if "one" in args and n != 0: continue
			if "only" in args and Arena.NAMES[n] not in args: continue
			select(n)
			if rogue: rogue.hide()
			await capture(folder,Arena.NAMES[n])
			overview()
			await capture(folder,Arena.NAMES[n]+"-districts")
			reset_view()
			if "angles" in args:
				var path: Array = arena.flight.route
				var pos := Arena.xyz(path[0])
				camera.look_at_from_position(pos,Arena.xyz(path[1]))
				await capture(folder,Arena.NAMES[n]+"-approach")
				var last := Arena.xyz(path.back())
				look_back(last,Arena.xyz(path[path.size()-2]))
				await capture(folder,Arena.NAMES[n]+"-return")
				var street: Dictionary = arena.flight.stops[1]
				visit(street.sector)
				await capture(folder,Arena.NAMES[n]+"-street")
				reset_view()
			if rogue:
				rogue.show()
				await capture(folder,Arena.NAMES[n]+"-pilot")
				rogue.hide()
				spawn()
				await capture(folder,Arena.NAMES[n]+"-start")
		get_tree().quit()
		return
	for label in [title,keys]:
		label.add_theme_color_override("font_outline_color",Color("10162bec"))
		label.add_theme_constant_override("outline_size",6)
	title.add_theme_font_size_override("font_size",22)
	title.position = Vector2(24,18)
	keys.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	keys.position = Vector2(24,get_viewport().get_visible_rect().size.y-66)
	select(Arena.NAMES.find(args[0]) if args.size() and args[0] in Arena.NAMES else 0)

func apply_graphics(options: Dictionary):
	get_viewport().msaa_3d = Viewport.MSAA_4X if options.msaa else Viewport.MSAA_DISABLED
	pass_mesh.visible = options.occlusion or options.ink or options.bloom or options.reflections
	for option in ["occlusion","ink","bloom","reflections"]:
		ink.set_shader_parameter("use_"+option,options[option])
	if arena: arena.apply_graphics(options)

func select(index: int):
	if arena: arena.free()
	id = posmod(index,Arena.NAMES.size())
	arena = Arena.new()
	add_child(arena)
	arena.assemble(id,graphics.options)
	ink.set_shader_parameter("ink_strength",.21 if id==6 else .53)
	ink.set_shader_parameter("reflectivity",[.16,.54,.0,.15,.0,.046,.33,.0,.28,.71][id])
	chart.plan = arena.flight
	reset_view()

func set_mode(ground: bool, solid := false):
	walking = ground
	flying_body = solid
	walker.position = camera.position - Vector3.UP*.74
	walker.velocity = Vector3.ZERO
	if walking and rogue: rogue.hide()
	update_labels()

# On the steepest climbs, pull the gaze up from the previous gate toward
# the span that contains it so pilots see the exit of the dive.
func look_back(last: Vector3, prior: Vector3):
	var aim := prior
	match id:
		1: aim=Vector3(-159,208,-44)
		2: aim=Vector3(-27,78,-9)
		4: aim=Vector3(-163,-30,56)
		6: aim=Vector3(-48,-48,-96)
		8: aim=Vector3(-5,57,-157)
	camera.look_at_from_position(last,aim)

func overview():
	var extent := maxf(arena.flight.size[0],arena.flight.size[1])
	if id==5:
		camera.look_at_from_position(Vector3(87,401,287),Vector3(0,37,-47))
	else:
		camera.look_at_from_position(Vector3(.22,.88,.48)*extent,Vector3.ZERO)
	set_mode(false)

func visit(index: int):
	chart.active = posmod(index,arena.flight.sectors.size())
	var p := Arena.xyz(arena.flight.sectors[chart.active].at)
	camera.position = p+Vector3.UP*1.643
	face_exit(chart.active)
	set_mode(true)

# Face the approach to the next landmark from each of the three stops.
# Player starts, chart visits and captures all share the same directions.
const EXITS := [
	[[-.58,.07,1],[-1,.19,-.37],[-1,.02,-.35]],
	[[.87,.14,.72],[-1,.22,-.17],[.54,.24,-1]],
	[[-1,.14,.16],[-.5,.36,-1],[-1,.21,-.45]],
	[[.45,.12,1],[-.88,.19,-.38],[-1,.03,-.27]],
	[[1,.12,-.74],[-.41,.06,1],[-1,.05,.22]],
	[[1,-.05,.34],[-1,.18,.26],[-1,.06,.62]],
	[[-1,.06,-.19],[-.63,.42,-1],[-.88,.05,-.42]],
	[[-1,.14,-.15],[-1,.07,-.13],[-1,.09,.46]],
	[[-1,.08,-.02],[-1,.11,-.34],[-1,.05,.46]],
	[[-1,.14,-.29],[-.81,.22,-1],[-1,.09,.28]]
]

func face_exit(site: int):
	var toward := Vector3(-1.,.08,-.24)
	for i in arena.flight.stops.size():
		if arena.flight.stops[i].sector==site:
			toward=Arena.xyz(EXITS[id][i])
			break
	camera.look_at(camera.position+toward)

func change_level(direction: int):
	var nearest := INF
	var best := -1
	for i in arena.flight.sectors.size():
		var p := Arena.xyz(arena.flight.sectors[i].at)
		var distance := Vector2(camera.position.x-p.x,camera.position.z-p.z).length_squared()
		if distance < nearest:
			best = i
			nearest = distance
	var levels: Array = arena.flight.sectors[best].levels
	var chosen: int = levels.front() if direction>0 else levels.back()
	var difference := INF
	for k in levels:
		var dy: float = (arena.flight.decks[k].at[1]+1.643-camera.position.y)*direction
		if dy>1. and dy<difference:
			chosen = k
			difference = dy
	chart.active = best
	camera.position = Arena.xyz(arena.flight.decks[chosen].at)+Vector3.UP*1.643
	face_exit(best)
	set_mode(true)

func reset_view():
	chart.active = -1
	waypoint = -1
	camera.look_at_from_position(Arena.xyz(arena.flight.view[0]),Arena.xyz(arena.flight.view[1]))
	set_mode(false)

func spawn():
	chart.active = -1
	visit(arena.flight.stops[0].sector)

func update_labels():
	var mode := "WALK" if walking else ("FLIGHT" if flying_body else "FREE CAMERA")
	title.text = "%02d   /   %s     ·     %s" % [id+1,arena.flight.name.to_upper(),mode]
	if chart.active>=0:
		title.text += "    /    "+arena.flight.sectors[chart.active].name
	keys.text = "1–0  Arenas    M  Map    B  Overview    [ ]  District    PgUp / PgDn  Levels    R  Landmark    Tab  Route    V  Start    P  Rogue    H  Hide\n"
	keys.text += "Click  Look    Esc  Release    WASD  Move    Shift  Fast    F  Flight    G  Walk / Free    "
	keys.text += "Space  Jump" if walking else "Q / E  Down / Up"

func show_pilot():
	if rogue == null:
		rogue = Arena.read_model(Arena.MAPS+"/../characters/rogue/ink-02/rogue.glb")
		camera.add_child(rogue)
		var animator: AnimationPlayer = rogue.find_children("*","AnimationPlayer",true,false)[0]
		animator.play("Deploy wings")
		animator.seek(1.,true)
		animator.pause()
		rogue.position = Vector3(-2.9,-2.19,-6.25)
		rogue.rotation_degrees = Vector3(69,178,-10)
	else:
		rogue.visible = not rogue.visible

func _unhandled_input(event: InputEvent):
	if graphics.curtain.visible: return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		camera.rotation.y -= event.relative.x*.002
		camera.rotation.x = clampf(camera.rotation.x-event.relative.y*.002,-1.54,1.54)
	if not event is InputEventKey or not event.pressed or event.echo: return
	if event.keycode >= KEY_1 and event.keycode <= KEY_9:
		select(event.keycode-KEY_1)
	match event.keycode:
		KEY_0: select(9)
		KEY_LEFT: select(id-1)
		KEY_RIGHT: select(id+1)
		KEY_R: reset_view()
		KEY_M:
			overlay.show()
			chart.visible = not chart.visible
			if chart.visible: Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		KEY_BRACKETLEFT: visit(chart.active-1 if chart.active>=0 else -1)
		KEY_BRACKETRIGHT: visit(chart.active+1)
		KEY_PAGEUP: change_level(1)
		KEY_PAGEDOWN: change_level(-1)
		KEY_V: spawn()
		KEY_B: overview()
		KEY_F: set_mode(false,not flying_body)
		KEY_ESCAPE: Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		KEY_P: show_pilot()
		KEY_H:
			overlay.visible = not overlay.visible
			graphics.toggle.visible = overlay.visible
		KEY_G: set_mode(not walking)
		KEY_TAB:
			var route: Array = arena.flight.route
			waypoint = (waypoint+1)%route.size()
			var previous: Array = route[waypoint]
			chart.active = -1
			var eye := Arena.xyz(previous)
			var aim := Arena.xyz(route[waypoint+1]) if waypoint+1<route.size() else eye*2.-Arena.xyz(route[waypoint-1])
			var up := Vector3.FORWARD if absf(eye.direction_to(aim).y)>.999 else Vector3.UP
			camera.look_at_from_position(eye,aim,up)
			set_mode(false)
		KEY_SPACE:
			if walking and walker.is_on_floor(): walker.velocity.y = 18.

func axis(positive: Key, negative: Key) -> float:
	return float(Input.is_physical_key_pressed(positive))-float(Input.is_physical_key_pressed(negative))

func _physics_process(delta: float):
	if graphics.curtain.visible: return
	var motion := Vector3(axis(KEY_D,KEY_A),0,axis(KEY_S,KEY_W))
	var fast := Input.is_key_pressed(KEY_SHIFT)
	if walking:
		var pace := motion.normalized().rotated(Vector3.UP,camera.rotation.y)*(22. if fast else 8.)
		walker.velocity = pace + Vector3.UP*(walker.velocity.y-(15. if id==8 else 30.)*delta)
		walker.move_and_slide()
		camera.position = walker.position+Vector3.UP*.74
		if walker.position.y < -520.: spawn()
	else:
		motion.y = axis(KEY_E,KEY_Q)
		var travel := camera.basis*motion.normalized()*(300. if fast else 54.)
		if flying_body:
			walker.velocity = travel
			walker.move_and_slide()
			camera.position = walker.position+Vector3.UP*.74
		else:
			camera.position += travel*delta

func capture(folder: String, slug: String):
	for frame in 8: await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	if image.save_png(folder.path_join(slug+".png")) != OK:
		get_tree().quit(1)
	print(slug," draws ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
