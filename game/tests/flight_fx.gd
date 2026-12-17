extends SceneTree

const Combat = preload("res://team_combat.gd")
const Shot = Combat.Shot

class ShotProbe extends "res://flight_fx.gd":
	var particle_color: Color
	var traces := 0
	func tracer(_start: Vector3, _end: Vector3, _tint: Color, _alpha: float, _width: float):
		traces += 1
	func quad(_at: Vector3, _x: Vector3, _y: Vector3, _tint: Color, _alpha: float):
		particle_color = _tint
		used += 1

func check_flame_particles():
	var fx := ShotProbe.new()
	fx.camera = Camera3D.new()
	fx.rays.resize(32)
	var end := Vector3.FORWARD*12.
	var event := {"shot":[1,Vector3.ZERO,end,"Flamethrower",false,false],
		"at":end,"muzzle":Vector3.ZERO,"age":.1,"tint":Color.ORANGE}
	for own in [true,false]:
		event.own = own
		for reduced in [true,false]:
			fx.reduced = reduced
			for blue in [false,true]:
				event.shot[Shot.CHARGED] = blue
				fx.used = 0
				fx.discharge(event)
				assert(fx.used > 0 and fx.traces == 0)
				assert(fx.used == (5 if reduced else (50 if blue else 26)))
				assert((fx.particle_color.b > fx.particle_color.r) == blue)
	event.shot[Shot.KIND] = "Laser gun"
	fx.discharge(event)
	assert(fx.traces > 0)
	fx.camera.free()
	fx.free()

func capture(label: String):
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://fx_"+label+".png")

func check_beacon_markers(game):
	var wall := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(6,5,.3)
	wall.mesh = box
	game.camera.add_child(wall)
	wall.position = Vector3(4,1,-10)
	var team: int = game.team_state.players[1].team
	var sources: Array = game.team_state.beacons
	# One exposed core and two behind the same wall at different distances.
	for sample in [[-10,3,-25,team],[8,3,-25,1-team],[68,15,-120,team]]:
		var at: Vector3 = game.camera.to_global(Vector3(sample[0],sample[1],sample[2]))
		sources.append({"position":at,"team":sample[3],"hp":45,"time":20.,"radius":90.,"revealed":false,"own":false})
	game.team_view.options.reduced = true
	await process_frame
	await process_frame
	var views: Array = game.team_view.beacons
	assert(views.size() == 3)
	assert(not views[0].lines.visible and not views[1].outline.visible)
	for source in sources: source.revealed = true
	await process_frame
	await process_frame
	assert(views[0].lines.visible and views[1].outline.visible)
	assert(views[0].marker.get_shader_parameter("tint") != views[1].marker.get_shader_parameter("tint"))
	await capture("beacon_cover")
	sources.clear()
	wall.queue_free()
	game.team_view.options.reduced = false
	await process_frame
	await process_frame
	assert(views.is_empty())

func check_edge_roll():
	const Suit = preload("res://flight_suit.gd")
	var pilot := {"role":"Rogue","team":0,"position":Vector3.ZERO,"velocity":Vector3.ZERO,
		"axis":Vector3.FORWARD,"yaw":0.,"deployed":false,"ground":true,"freeze":0.,
		"pulse_seq":0,"redirect_seq":0,"armor":0.,"shield":0.,"recovery":0.}
	var model := Suit.new(pilot)
	for cut in 8:
		var finish := Suit.blade_motion({"swing":0.,"dash":0.,"cut":cut,"follow":1.})
		var start := Suit.blade_motion({"swing":1.,"dash":0.,"cut":(cut+1)%8,"link":1.,"follow":1.})
		assert(finish.orbit.distance_to(start.orbit) < .001)
		assert(finish.across.distance_to(start.across) < .001)
		for tick in range(3,11):
			pilot.blade = {"swing":1.-tick/16.,"dash":0.,"cut":cut,"guard":false,"parry":0.}
			model.pose(pilot,1./60.,false,false)
			assert(model.sword.visible and model.sword.transform.is_finite())
			assert(model.spine.rotation.length() > .1 or tick in [6,7])
			var motion := Suit.blade_motion({"swing":1.-tick/16.,"dash":0.,"cut":cut})
			for lift in [0.,.36]:
				var direction: Vector3 = (motion.across+Vector3(0,lift,-motion.forward)).normalized()
				var roll := Suit.edge_roll(direction,motion)
				var edge := Quaternion(Vector3.UP,direction)*Vector3.LEFT.rotated(Vector3.UP,roll)
				assert(edge.dot(motion.tangent) > .9)
		pilot.blade.swing = 0.
		model.pose(pilot,1./60.,false,false)
		assert(model.spine.rotation.is_zero_approx())

	model.free()

func _initialize():
	check_flame_particles()
	check_edge_roll()
	await physics_frame
	preload("res://billow.gdshader").get_shader_uniform_list()
	var blast = preload("res://pulse_burst.gd").new(Color.WHITE,false,false)
	assert(blast.fireball.get_width() == 192)
	blast.free()
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	var model = game.team_view.emitter
	model.fit_weapon("Rocket launcher")
	assert(model.casing[0].material_override.albedo_texture != null)
	model.fit_weapon("Flamethrower")
	assert(model.casing[0].material_override.albedo_texture == null)
	game.team_view.scoped = true
	assert(is_equal_approx(game.team_view.look_scale()*game.team_view.options.scope,.75))
	game.team_view.scoped = false
	assert(game.team_view.look_scale() == 1.)
	game.set_physics_process(false)
	var rocket = game.team_view.missile_model()
	assert(rocket.get_child_count() == 4)
	rocket.free()
	assert(game.sounds.synth("pulse").get_length() > 1.7)
	game.sounds.random.seed = 13
	var pilot := preload("res://pilot.gd").new()
	pilot.frozen = true
	pilot.armored = true
	for i in 60:
		var before := pilot.hp
		pilot.step([0.,0.,Vector2.ZERO,0])
		assert(not pilot.took_damage(before))
	assert(is_equal_approx(pilot.hp,100.))
	pilot.hp -= 1.
	assert(pilot.took_damage(100.))
	pilot.free()
	for key in ["Flamethrower","Laser gun","fire"]:
		var sample: AudioStreamWAV = game.sounds.synth(key)
		var pcm := sample.data
		var peak := 0.
		var energy := 0.
		# Sum repeated shots at the fastest cadence, before the safety limiter.
		for i in 22050:
			var mixed := 0.
			var j := i%1470
			while j <= i and 2*j < pcm.size():
				mixed += pcm.decode_s16(2*j)/32768.
				j += 1470
			peak = maxf(peak,absf(mixed))
			energy += mixed*mixed
		print("MIX ",key," peak=",peak," rms=",sqrt(energy/22050.))
		assert(peak > .025 and peak < (.5 if key != "fire" else 1.))
	await physics_frame
	game.inventory.role = "Hacker"
	game.offline("")
	game.start_practice(false)
	for i in 10: game._physics_process(1./60.)
	for i in 15: await process_frame
	game.yaw = 0.
	game.pitch = -.05
	var trigger := InputEventMouseButton.new()
	trigger.button_index = MOUSE_BUTTON_MIDDLE
	trigger.pressed = true
	game.team_view._input(trigger)
	assert(not game.team_view.charging)
	trigger.button_index = MOUSE_BUTTON_LEFT
	game.team_view._input(trigger)
	assert(game.team_view.charging)
	for i in 24: game._physics_process(1./60.)
	trigger.pressed = false
	game.team_view._input(trigger)
	game._physics_process(1./60.)
	var shot: Array = game.team_state.players[1].shot
	assert(shot[Shot.HIT] and shot[Shot.END].distance_to(game.teams.players[2].body.position)<.9)
	for i in 3: await process_frame
	await capture("fire")
	for i in 30: game._physics_process(1./60.)
	assert(not game.team_state.players[1].has("shot"))
	game.team_view.pulse(Vector3(2,1,33),Color("79eafa"))
	for i in 8: await process_frame
	await capture("boost")
	game.teams.combat.clouds.append({"position":Vector3(4,1,22),"radius":10,"team":1,"time":240})
	game._physics_process(1./60.)
	assert(2 in game.team_state.me.obscured and 3 in game.team_state.me.obscured)
	for i in 46:
		game._physics_process(1./60.)
		await process_frame
	await capture("smoke")
	game.team_view.options.reduced = true
	game.team_view.options.dim = true
	game.teams.combat.clouds[0].position = game.pilot.position
	game._physics_process(1./60.)
	assert(game.team_state.me.blind > 0)
	await process_frame
	await capture("inside")
	var smoke_start: Vector3 = game.pilot.position
	game.pilot.position.x += .8
	game._physics_process(1./60.)
	await process_frame
	await capture("inside_strafe")
	game.pilot.position = smoke_start
	game.teams.combat.clouds[0].team = 0
	game.teams.combat.clouds[0].position = Vector3(4,1,22)
	for i in 62: game._physics_process(1./60.)
	assert(2 in game.team_state.me.obscured and 3 in game.team_state.me.obscured)
	await process_frame
	await capture("friendly")
	game.team_action("class",{"role":"Rogue"})
	game.team_view.select_slot(1)
	game.teams.combat.clouds[0].owner = 1
	game._physics_process(1./60.)
	assert(game.team_state.me.smoked.is_empty() and game.team_state.clouds[0].own)
	await process_frame
	await capture("own_smoke")
	game.teams.combat.clouds[0].position = game.pilot.position
	game._physics_process(1./60.)
	await process_frame
	assert(not game.team_state.me.blind and game.team_state.me.smoked.is_empty())
	if game.team_view.fx.active:
		assert(game.team_view.clouds[0].material_override.get_shader_parameter("own_smoke"))
	await capture("own_inside")
	game.teams.combat.clouds.clear()
	game.team_action("class",{"role":"Hacker"})
	game.team_view.select_slot(1)
	assert(game.team_state.me.ammo == 5)
	game.yaw = .25
	trigger.pressed = true
	game.team_view._input(trigger)
	for i in 49: game._physics_process(1./60.)
	assert(game.team_state.me.charge == 1 and game.team_state.me.ammo == 5)
	trigger.pressed = false
	game.team_view._input(trigger)
	game._physics_process(1./60.)
	assert(game.team_state.players[1].shot[Shot.CHARGED] and game.team_state.me.ammo == 4)
	if not check_bursts(game):
		quit(1)
		return
	check_packet_size(game)
	if DisplayServer.get_name() != "headless":
		game.team_view.options.reduced = false
		game.team_view.options.dim = false
		game.team_view.options.numbers = true
		game.restart_practice()
		game.yaw = 0.0
		game.pitch = -.05
		game.team_action("class",{"role":"Hacker"})
		game.team_view.select_slot(1)
		for i in 18:
			game._physics_process(1./60.)
			await process_frame
		await capture("ready")
		await check_beacon_markers(game)
		# Preview each victim warning without advancing the practice match.
		game.team_state.scanned = true
		for factor in [1.5,2.,3.]:
			game.team_state.beacon_multiplier = factor
			game.hud.queue_redraw()
			await process_frame
			await capture("scan_%s"%factor)
		game.team_state.scanned = false
		game.team_state.erase("beacon_multiplier")
		game.team_view.select_slot(2)
		for i in 18:
			game._physics_process(1./60.)
			await process_frame
		game.team_action("fire")
		game._physics_process(1./60.)
		await process_frame
		await capture("laser")
		game.team_view.select_slot(1)
		game.team_action("ability")
		for i in 30:
			game._physics_process(1./60.)
			await process_frame
		assert(game.team_state.contacts.size() == 2)
		assert(game.team_view.beacons.size() == 1)
		game.yaw = .25
		game.team_action("charge")
		for i in 48: game._physics_process(1./60.)
		game.team_action("release_charge")
		for i in 5:
			game._physics_process(1./60.)
			await process_frame
		await capture("beacon")
		game.yaw = 0.
		game.team_view.select_slot(2)
		game.yaw = .4
		for i in 38:
			game._physics_process(1./60.)
			await process_frame
		var state: Dictionary = game.team_state
		assert(not game.hud.stall_hint(state,game.team_view,state.players[1]))
		game.yaw = 0.
		game.pitch = -.085
		for i in 4:
			game._physics_process(1./60.)
			await process_frame
		state = game.team_state
		assert(not state.me.ready_target and game.hud.stall_hint(state,game.team_view,state.players[1]) == 2)
		await capture("stall_hint")
		game.pitch = -.035
		for i in 4:
			game._physics_process(1./60.)
			await process_frame
		assert(game.team_state.me.ready_target == 2)
		await capture("stall_ready")
		var camera: Camera3D = game.camera
		var near_size: Vector2 = game.hud.stall_bounds(camera.to_global(Vector3.FORWARD*12.)).size
		assert(near_size.y > near_size.x)
		for distance in [12.,24.,48.,72.]:
			var extent: Vector2 = game.hud.stall_bounds(camera.to_global(Vector3.FORWARD*distance)).size
			assert(extent.distance_to(near_size*12./distance) < .02)
			print("Stall box at ",distance," m: ",extent," px")
		for i in 90:
			if i == 0: game.team_action("ability")
			game._physics_process(1./60.)
			await process_frame
		await capture("stall")
		game.team_action("class",{"role":"Operator"})
		game.team_view.select_slot(1)
		game.pitch = .013
		for i in 18:
			game._physics_process(1./60.)
			await process_frame
		game.team_action("fire")
		for i in 10:
			game._physics_process(1./60.)
			await process_frame
		await capture("critical")
		game.team_view.select_slot(2)
		for i in 32: game._physics_process(1./60.)
		game.team_action("fire")
		game._physics_process(1./60.)
		game.team_action("reload")
		for i in 44:
			game._physics_process(1./60.)
			await process_frame
		await capture("reload")
		game.show_menu(true)
		game.hud.queue_redraw()
		for i in 2: await process_frame
		await capture("tools")
		game.show_menu(false)
		game.restart_practice()
		game.yaw = 0.0
		game.pitch = -.05
		game.team_action("class",{"role":"Rogue"})
		game.team_view.select_slot(1)
		game._physics_process(1./60.)
		game.team_view.aim_latched = true
		for i in 16:
			game._physics_process(1./60.)
			await process_frame
		await capture("scope")
		for i in 168:
			game._physics_process(1./60.)
			await process_frame
		assert(game.team_state.me.charge == 1)
		await capture("fullscope")
		game.team_view.select_slot(2)
		for i in 24:
			game._physics_process(1./60.)
			await process_frame
		await capture("katana")
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_RIGHT
		click.pressed = true
		game.team_view._input(click)
		for i in 6:
			game._physics_process(1./60.)
			await process_frame
		assert(game.team_state.me.blade.guard and not game.team_view.scoped)
		assert(game.team_view.emitter.position.x < 0 and game.team_view.emitter.rotation.z < 0)
		await capture("block")
		click.pressed = false
		game.team_view._input(click)
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = true
		game.team_view._input(click)
		for i in 42:
			game._physics_process(1./60.)
			await process_frame
		assert(game.team_state.me.charge == 1)
		await capture("charged")
		click.pressed = false
		game.team_view._input(click)
		for i in 6:
			game._physics_process(1./60.)
			await process_frame
		assert(game.team_state.me.blade.swing > 0)
		await capture("slash")
		var emitter = game.team_view.emitter
		var start: Vector3 = emitter.position
		assert(emitter.support.global_position.distance_to(emitter.global_position) > .05)
		for i in 4:
			game._physics_process(1./60.)
			await process_frame
		await capture("wave")
		assert(emitter.position.distance_to(start) > .1)
		for cut in [2,3,4]:
			while game.team_state.me.cooldown > .05:
				game._physics_process(1./60.)
				await process_frame
			game.team_action("fire")
			for i in 2:
				game._physics_process(1./60.)
				await process_frame
			await capture("link"+str(cut))
			for i in 6:
				game._physics_process(1./60.)
				await process_frame
			assert(game.team_state.me.blade.cut == cut and game.team_state.me.blade.link > 0.)
			await capture("slash"+str(cut))
		for i in 42:
			game._physics_process(1./60.)
			await process_frame
		assert(emitter.support.position.is_equal_approx(Vector3(0,-30,0)))
		assert(absf(emitter.position.x) < .002)
		game.restart_practice()
		for i in 4:
			game._physics_process(1./60.)
			await process_frame
		game.yaw = 0.
		game.pitch = -.05
		game.team_action("class",{"role":"Operator"})
		game._physics_process(1./60.)
		game.team_view.select_slot(1)
		for i in 14:
			game._physics_process(1./60.)
			await process_frame
		game.team_action("ability")
		for i in 6:
			game._physics_process(1./60.)
			await process_frame
		assert(game.team_state.players[1].casting == "Lock")
		await capture("lock")
		game.team_view.select_slot(2)
		for i in 14: game._physics_process(1./60.)
		game.team_action("fire")
		for i in 4:
			game._physics_process(1./60.)
			await process_frame
		await capture("flame_base")
		game.team_action("ability")
		for i in 19:
			game._physics_process(1./60.)
			await process_frame
		for i in 11:
			if i%5 == 0: game.team_action("fire")
			game._physics_process(1./60.)
			await process_frame
		await capture("flame")
		game.team_view.select_slot(2)
		game.pitch = .09
		for i in 18:
			game._physics_process(1./60.)
			await process_frame
		var secondary := InputEventMouseButton.new()
		secondary.button_index = MOUSE_BUTTON_RIGHT
		secondary.pressed = true
		game.team_view._input(secondary)
		game._physics_process(1./60.)
		assert(game.teams.combat.orbs.is_empty())
		assert(not game.team_view.aim_latched and game.sounds.hums.has(1))
		var off := InputEventAction.new()
		off.action = "ability"
		off.pressed = true
		game.team_view._input(off)
		game._physics_process(1./60.)
		assert(not game.pilot.armored)
		# The audio fade uses elapsed seconds, independent of rendering FPS.
		await create_timer(.5).timeout
		assert(not game.sounds.hums.has(1))
		game.restart_practice()
		game.team_action("class",{"role":"Operator"})
		game.team_view.select_slot(1)
		game.yaw = 0.
		game.pitch = -atan2(1.5,12.)
		for i in 16: game._physics_process(1./60.)
		game.team_action("charge")
		game.team_action("release_charge")
		for i in 10: game._physics_process(1./60.)
		game.pitch = .25
		game.team_action("ability")
		for i in 6:
			game._physics_process(1./60.)
			await process_frame
		assert(game.teams.players[1].casting == "Lock")
		await capture("airshot_lock")
		for i in 24:
			game._physics_process(1./60.)
			await process_frame
			if game.teams.players[2].body.hp == 10: break
		assert(game.teams.players[2].body.hp == 10 and not game.team_state.me.airshot_hit)
		game.hud.queue_redraw()
		await process_frame
		await capture("airshot_hit")
		game.offline("")
		game.begin_host()
		game.team_action("lobby")
		game.hud.queue_redraw()
		for i in 3: await process_frame
		await capture("lobby")
	game.go_home()
	game.queue_free()
	for i in 12: await process_frame
	print("FLIGHT FX COMPLETE")
	quit()

func check_bursts(game) -> bool:
	game.team_action("class",{"role":"Operator"})
	game.team_view.select_slot(2)
	game.team_action("ability")
	game._physics_process(1./60.)
	var armored: Dictionary = game.team_state.players[1]
	game.team_action("ability")
	game._physics_process(1./60.)
	var first: Dictionary = game.team_state.players[1]
	for i in 12: game._physics_process(1./60.)
	var next: Dictionary = game.team_state.players[1]
	var fx = preload("res://flight_fx.gd").new()
	fx.active = true
	# One guest snapshot spans activation and vent. Replay it and the older one.
	fx.combat(1,armored,true,false)
	var cues := []
	fx.ability_cue.connect(func(kind,at,own): cues.append([kind,at,own]))
	var shots := []
	fx.gunshot.connect(func(kind,at,own): shots.append([kind,at,own]))
	var remote := armored.duplicate()
	remote.shot = [42,Vector3.ONE,Vector3.ZERO,"Laser gun",true]
	for i in 2: fx.combat(2,remote,false,true)
	remote.shot = [41,Vector3.ZERO,Vector3.ONE,"Laser gun",true]
	fx.combat(2,remote,false,true)
	assert(shots == [["Laser gun",Vector3.ONE,false]])
	assert(cues.size() == 1 and cues[0][0] == "Armor")
	for cue in game.sounds.ABILITY_CUES:
		var clip = game.sounds.synth(cue)
		assert(clip.data.count(0) < clip.data.size()*.95)
	var before: int = fx.events.size()
	fx.combat(1,next,true,false)
	fx.combat(1,next,true,false)
	fx.combat(1,first,true,false)
	var observed: int = fx.events.size() - before
	fx.free()
	if observed != 1:
		printerr("Expected one vent burst, saw ",observed)
		return false
	for i in 12: game._physics_process(1./60.)
	var delayed = preload("res://flight_fx.gd").new()
	delayed.active = true
	var received := []
	delayed.ability_cue.connect(func(kind,at,own): received.append(kind))
	for repeat in 2: delayed.combat(1,next,true,false)
	assert(received == ["Armor","Vent"])
	delayed.free()
	for i in Combat.BURST_TICKS: game._physics_process(1./60.)
	if game.team_state.players[1].has("bursts"):
		printerr("Expired bursts remained in snapshot")
		return false
	return true

func check_packet_size(game):
	game.teams.settings.size = 4
	for id in range(4,9):
		var body = preload("res://pilot.gd").new()
		game.add_child(body)
		game.roster[id] = body
		game.teams.join(id,body,str(id))
	var state: Dictionary = game.view_for(1)
	assert(state.players.size() == 8)
	var before := var_to_bytes(state).compress(game.CODEC).size()
	for id in state.players:
		var p: Dictionary = state.players[id]
		var end: Vector3 = p.position+Vector3.FORWARD.rotated(Vector3.UP,id*.5)*75
		var beams := PackedVector3Array([end,end+Vector3.UP,end+Vector3.DOWN,end+Vector3.LEFT,end+Vector3.RIGHT])
		p.shot = [id,p.position,end,"Autocannon",true,true,beams,31]
		p.bursts = []
		for i in Combat.MAX_BURSTS:
			p.bursts.append([id+i,end+Vector3.UP*i,"Rocket"])
	var after := var_to_bytes(state).compress(game.CODEC).size()
	print("8 pilots, compressed bytes before/after simultaneous effects ",before," / ",after)
	assert(after < game.PART_BYTES*game.MAX_PARTS)
