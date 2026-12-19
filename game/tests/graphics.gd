extends SceneTree

var menu

func choose(key: String, index: int):
	menu.choices[key].select(index)
	menu.choices[key].item_selected.emit(index)

func _initialize():
	await physics_frame
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.go_home()
	menu = game.settings
	menu.open()
	menu.select_page("Graphics")
	await process_frame
	await process_frame
	assert(menu.choices.preset.has_focus())
	assert(menu.choices.preset.selected == 1 and game.camera.far == 1000.)
	assert(not game.arena.environment.fog_enabled and not menu.choices.weather.selected)
	var graphics = preload("res://graphics.gd")
	for key in ["fog","weather","clouds","shadows","reflections","glow","water","lights","smoke"]:
		assert(graphics.preset_value(key,1,true) == 0)
	assert(graphics.preset_value("distance",1,true) == 2)
	assert(graphics.preset_value("scale",1,true) == 2)
	var distant := Vector3(0,0,-600)
	assert(game.camera.is_position_in_frustum(game.camera.to_global(distant)))
	choose("distance",0)
	assert(game.camera.far == 250. and menu.choices.preset.selected == 4)
	assert(not game.camera.is_position_in_frustum(game.camera.to_global(distant)))
	assert(game.camera.is_position_in_frustum(game.camera.to_global(Vector3(0,0,-200))))
	assert(root.msaa_3d == 0 and is_equal_approx(root.scaling_3d_scale,.85))
	assert(not game.arena.sunlight.shadow_enabled and not game.arena.reflection.visible)
	assert(menu.size.y <= 720 and menu.size.x <= 1280)
	menu.choices.smoke.grab_focus()
	await process_frame
	await process_frame
	assert(menu.get_global_rect().encloses(menu.choices.smoke.get_global_rect()))
	var trim = game.arena.box(Vector3.ZERO,Vector3.ONE,Color.WHITE,false)
	assert(trim.visibility_range_end == 200.)
	var metal := StandardMaterial3D.new()
	preload("res://surfaces/finish.gd").coat(metal,1.)
	choose("fps",4)
	choose("preset",3)
	var smoke := preload("res://billow.gd").new()
	game.camera.add_child(smoke)
	smoke.position.z = -4.
	smoke.configure(Color.WHITE,26.,.08,true)
	for i in 12: await process_frame
	assert(root.msaa_3d == 3 and game.hangar.preview_viewport.msaa_3d == 3)
	assert(trim.visibility_range_end == 0. and game.arena.gates[0].visibility_range_end == 0.)
	assert(root.anisotropic_filtering_level == 4 and game.camera.far == 3300.)
	assert(game.arena.sunlight.shadow_enabled and game.arena.reflection.visible)
	assert(game.arena.environment.glow_enabled and metal.normal_enabled and metal.roughness_texture)
	choose("shadows",0)
	assert(menu.choices.preset.selected == 4 and not game.arena.sunlight.shadow_enabled)
	assert(Engine.max_fps == 30)
	choose("fps",0)
	var weather := 0
	for id in 12:
		game.load_arena(id)
		var arena = game.arena
		choose("preset",0)
		if id == 0:
			assert(arena.basic_blocks.visible and arena.basic_blocks.get_child_count() < arena.static_blocks.size())
			assert(arena.static_blocks.all(func(block): return not block.visible))
			var count := 0
			for group in arena.basic_blocks.get_children(): count += group.multimesh.instance_count
			assert(count == arena.static_blocks.size())
		assert(game.camera.far == 500.)
		assert(not metal.normal_enabled and not metal.roughness_texture)
		assert(not arena.environment.fog_enabled)
		for lamp in arena.local_lights: assert(not lamp.visible)
		for emitter in arena.particles: assert(not emitter.emitting)
		choose("preset",1)
		if id == 0:
			assert(not arena.basic_blocks.visible and arena.static_blocks.all(func(block): return block.visible))
		assert(not arena.environment.fog_enabled)
		for emitter in arena.particles: assert(not emitter.emitting)
		choose("weather",1)
		for emitter in arena.particles:
			assert(emitter.emitting and emitter.amount < arena.particles[emitter])
			weather += 1
		choose("preset",2)
		assert(arena.environment.fog_enabled == (arena.environment.fog_density > 0))
		assert(arena.sunlight.shadow_enabled and game.camera.far == 2000.)
		for emitter in arena.particles: assert(emitter.amount == arena.particles[emitter])
		for i in 3: await process_frame
	assert(weather > 0)
	choose("smoke",0)
	choose("fog",1)
	choose("distance",0)
	var cfg := ConfigFile.new()
	assert(cfg.load(menu.PATH) == OK and cfg.get_value("graphics","smoke") == 0)
	game.free()
	await process_frame
	game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	assert(game.camera.far == 250.)
	assert(game.arena.environment.fog_enabled)
	assert(game.settings.choices.preset.selected == 4 and game.settings.choices.smoke.selected == 0)
	for i in 10: await process_frame
	game.queue_free()
	for i in 8: await process_frame
	print("GRAPHICS COMPLETE")
	quit()
