extends Node

# Run with --fixed-fps 60 for a repeatable tick count. Wall time below
# includes the engine's work between process_frame callbacks.
const Catalog = preload("res://arena_catalog.gd")
var game
var args := OS.get_cmdline_user_args()
var frames := 180
var output := ""

@onready var root := get_tree().root

func _ready():
	run.call_deferred()

func measure(slug: String):
	var original_culling := root.use_occlusion_culling
	var start := Time.get_ticks_usec()
	game.go_home()
	var home := Time.get_ticks_usec()-start
	game.hangar.hide()
	start = Time.get_ticks_usec()
	var training := slug=="free-world"
	if training:
		var config: Dictionary = game.hangar.practice.config.duplicate(true)
		config.scored = false
		config.count = 3
		game.start_training(0,config)
	else:
		game.explore(Catalog.parse(slug))
	var enter := Time.get_ticks_usec()-start
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var site = null if training else game.arena.district.site
	if "--no-hud" in args: game.hud.hide()
	if "--no-3d" in args: root.disable_3d = true
	if "--no-shadows" in args: game.arena.sunlight.shadow_enabled = false
	await get_tree().process_frame
	var first := Time.get_ticks_usec()-start
	if "--no-post" in args: game.team_view.post.hide()
	for i in 60:
		game.yaw = TAU*i/60.
		await get_tree().process_frame
	var times := PackedInt64Array()
	var calls := 0
	var triangles := 0
	var ticks := Engine.get_physics_frames()
	var moving := "--move" in args
	if moving: Input.action_press("forward")
	var last := Time.get_ticks_usec()
	for i in frames:
		game.yaw = TAU*i/frames
		if moving and i%60==0: game.team_view.select_slot(1+(i/60+1)%3)
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		times.append(now-last)
		last = now
		calls += int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		triangles += int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
	if moving: Input.action_release("forward")
	var ordered := times.duplicate()
	ordered.sort()
	var row := {"map":slug,"home_us":home,"enter_us":enter,"first_us":first,"ticks":Engine.get_physics_frames()-ticks,
		"parts":site.parts if site else null,"solids":site.solids if site else null,"boxes":game.arena.footprints.size(),
		"bots":game.bots.size(),"position":str(game.pilot.position),
		"calls":calls/float(frames),"primitives":triangles/float(frames),
		"nodes":get_tree().get_node_count(),"vram":Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED),
		"p50_us":ordered[ceili(frames*.5)-1],"p95_us":ordered[ceili(frames*.95)-1],
		"p99_us":ordered[ceili(frames*.99)-1],"intervals_us":Array(times)}
	print("SAMPLE ",JSON.stringify(row))
	if output and DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		if root.get_texture().get_image().save_png(output.path_join(slug+".png"))!=OK: return false
		if training:
			# Inspect the distant crowd above the ramp after timing ends.
			game.set_physics_process(false)
			game.camera.position = Vector3(0,46,48)
			game.camera.look_at(Vector3(0,4,180))
			await get_tree().process_frame
			await RenderingServer.frame_post_draw
			if root.get_texture().get_image().save_png(output.path_join(slug+"-field.png"))!=OK: return false
			game.set_physics_process(true)
	if training:
		if game.team_view.suits.size()!=40: return false
		for suit in game.team_view.suits.values():
			if suit.panels.is_empty(): return false
		if game.bots.size()!=40 or not game.arena.training_world: return false
		game.go_home()
		return root.use_occlusion_culling==original_culling
	return site.parts>0 and site.solids>=site.parts and game.exploring and game.arena_id==Catalog.parse(slug)

func run():
	var maps := []
	for arg in args:
		if arg.begins_with("--frames="): frames = int(arg.trim_prefix("--frames="))
		elif arg.begins_with("--capture="): output = arg.trim_prefix("--capture=")
		elif arg in Catalog.FOLDERS or arg=="free-world": maps.append(arg)
		elif arg not in ["--move","--vsync","--no-hud","--no-3d","--no-post","--no-shadows"]:
			push_error("Unknown benchmark argument "+arg)
			get_tree().quit(2)
			return
	if maps.is_empty(): maps.assign(Catalog.FOLDERS)
	if frames<1:
		get_tree().quit(2)
		return
	seed(42)
	var start := Time.get_ticks_usec()
	game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	var ready := Time.get_ticks_usec()-start
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if DisplayServer.get_name()!="headless" and "--vsync" not in args:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	print("READY ",ready," us ",RenderingServer.get_video_adapter_name()," ",root.size,
		" scale=",root.scaling_3d_scale," preset=",game.settings.choices.preset.selected)
	for slug in maps:
		if await measure(slug)!=true:
			get_tree().quit(1)
			return
	game.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
	print("PERFORMANCE COMPLETE ",maps.size())
	get_tree().quit()
