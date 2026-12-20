extends SceneTree
# Exercise the actual settings controls. Never load or write a player's config.
const Preview = preload("preview.gd")
const Options = preload("graphics.gd")
var failed := 0
var passed := 0
var scene: Preview
var dest: String
var device := false

func check(valid: bool, message: String):
	if valid: passed+=1
	else:
		failed+=1
		push_error(message)

func backgrounds(on: bool) -> bool:
	var count := 0
	for part in scene.arena.find_children("*","MeshInstance3D",true,false):
		if part.name.begins_with("Surroundings") or part.name.begins_with("Detail skyline"):
			if part.visible!=on: return false
			count+=1
	return count>0 or (scene.id in [7,8] and not scene.arena.detail)

func verify_flags(target: Dictionary):
	var arena := scene.arena
	var name: String = arena.flight.name
	check(scene.graphics.options==target and arena.options==target,name+" flags")
	check(is_instance_valid(arena.detail)==target.detail,name+" detail")
	check(backgrounds(target.background),name+" horizon props")
	check(arena.env.fog_enabled==target.haze,name+" distance haze")
	check(arena.sun.shadow_enabled==target.shadows,name+" directional shadows")
	check(is_instance_valid(arena.lamps)==target.lights,name+" local lights")
	check(is_instance_valid(arena.vapour)==target.volumes,name+" vapour")
	check(is_instance_valid(arena.env.sky)==target.sky,name+" sky material")
	check(is_instance_valid(arena.weather)==(target.weather and scene.id in [6,7,9]),name+" particles")
	check(scene.pass_mesh.visible==(target.bloom or target.ink or target.occlusion or target.reflections),name+" post processing")
	for key in ["bloom","ink","occlusion","reflections"]:
		check(scene.ink.get_shader_parameter("use_"+key)==target[key],name+" "+key)
	check((root.msaa_3d==Viewport.MSAA_4X)==target.msaa,name+" MSAA")
	var mat: ShaderMaterial=arena.finishes.values()[0]
	check(mat.shader== (preload("finish.gdshader") if target.surfaces else preload("simple.gdshader")),name+" material variant")
	check(mat.get_shader_parameter("motion")==target.motion,name+" animation")

func capture(tag: String):
	if not device: return
	for i in 7: await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(dest.path_join(tag+".png"))==OK,tag+" image")

func sweep(tag: String):
	var start := scene.camera.transform
	for i in 14: await RenderingServer.frame_post_draw
	var last := Time.get_ticks_usec()
	var times := []
	for i in 44:
		scene.camera.transform=start
		scene.camera.rotate_y(sin(float(i)/43.*PI*2.)*.32)
		await RenderingServer.frame_post_draw
		var now := Time.get_ticks_usec()
		times.append((now-last)/1000.)
		last=now
		if i in [9,22,33]:
			check(root.get_texture().get_image().save_png(dest.path_join(tag+"-"+str(i)+".png"))==OK,tag+" pan")
			last=Time.get_ticks_usec()
	times.sort()
	print("PAN ",tag," median_ms=",times[22]," p95_ms=",times[41]," draws=",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	scene.camera.transform=start

func _initialize():
	await process_frame
	var args := OS.get_cmdline_user_args()
	if not args.has("--audit") or args.find("--audit")+1>=args.size():
		push_error("Pass --audit followed by a scratch directory")
		quit(1)
		return
	dest=args[args.find("--audit")+1]
	DirAccess.make_dir_recursive_absolute(dest)
	device=DisplayServer.get_name()!="headless"
	scene=Preview.new()
	root.add_child(scene)
	var panel := scene.graphics
	panel.show()
	panel.open_menu()
	check(panel.curtain.visible,"menu opens")
	await capture("graphics")
	panel.close_menu()
	panel.hide()
	scene.overlay.hide()
	scene.set_physics_process(false)
	scene.set_process_unhandled_input(false)
	var low := Options.preset("Low")
	var high := Options.preset("High")
	for i in Preview.Arena.NAMES.size():
		if i: scene.select(i)
		verify_flags(high)
		var bodies := scene.arena.find_children("*","CollisionShape3D",true,false)
		var name: String=Preview.Arena.NAMES[i]
		await capture(name+"-high")
		if device and i in [2,5,9]: await sweep(name+"-high")
		panel.preset_buttons.Low.pressed.emit()
		verify_flags(low)
		check(scene.arena.scans.is_empty(),name+" scans released")
		check(bodies==scene.arena.find_children("*","CollisionShape3D",true,false),name+" unchanged collision")
		await capture(name+"-low")
		if device and i in [2,5,9]: await sweep(name+"-low")
		panel.preset_buttons.Medium.pressed.emit()
		verify_flags(Options.preset("Medium"))
		panel.preset_buttons.High.pressed.emit()
		if i in [2,6,9]:
			for key in Options.FEATURES:
				var one_off := high.duplicate()
				one_off[key]=false
				panel.buttons[key].button_pressed=false
				verify_flags(one_off)
				if device:
					await process_frame
					if i==6: await capture("solo-off-"+key)
				panel.buttons[key].button_pressed=true
			verify_flags(high)
		print("OPTIONS ",name," tested")
	panel.path=dest.path_join("settings-test.cfg")
	panel.persistent=true
	panel.buttons.volumes.button_pressed=false
	var latest := panel.options.duplicate()
	panel.options.clear()
	panel.load_options()
	check(panel.options==latest and not panel.options.volumes,"custom profile round trip")
	scene.free()
	await process_frame
	print("Graphics ",passed," passed, ",failed," failed")
	quit(1 if failed else 0)
