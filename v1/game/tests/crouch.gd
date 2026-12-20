extends SceneTree

const Pilot = preload("res://pilot.gd")
var failures := 0
var game

func check(ok: bool, label: String):
	if not ok:
		failures += 1
		printerr("FAIL ",label)

func key(code: Key, down: bool, location := KEY_LOCATION_UNSPECIFIED):
	var event := InputEventKey.new()
	event.keycode = code
	event.location = location
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func tick(n := 1):
	for i in n: game._physics_process(Pilot.DT)

func _initialize():
	await physics_frame
	game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.offline("")
	game.start_practice(false)
	tick(4)
	var p: Pilot = game.pilot
	var old := ConfigFile.new()
	old.set_value("keys","walk",KEY_CAPSLOCK)
	old.set_value("keys","sprint",KEY_SHIFT)
	old.set_value("keys","jump",KEY_J)
	var migrated: Dictionary = game.bindings.keyboard_layout(old)
	check(migrated.jump == KEY_J and migrated.crouch == KEY_CTRL and not migrated.has("wings"),"old defaults migrate")
	old.set_value("keys","walk",KEY_C)
	old.erase_section_key("keys","crouch")
	check(game.bindings.keyboard_layout(old).crouch == KEY_C,"custom walk preserved")
	key(KEY_CTRL,true,KEY_LOCATION_RIGHT)
	tick()
	check(not p.crouched,"right Ctrl does not crouch")
	key(KEY_CTRL,false,KEY_LOCATION_RIGHT)
	var eye: Vector3 = game.camera.position
	key(KEY_CTRL,true,KEY_LOCATION_LEFT)
	tick(3)
	check(p.crouched and not p.deployed and p.ground,"left Ctrl crouches")
	check(is_equal_approx(eye.y-game.camera.position.y,Pilot.CROUCH_DROP),"lower camera")
	check(is_equal_approx(p.collider.position.y-p.collider.shape.height*.5,-.9),"feet stay put")
	var saved := p.snapshot()
	key(KEY_CTRL,false,KEY_LOCATION_LEFT)
	tick()
	check(not p.crouched and is_equal_approx(p.collider.shape.height,1.8),"release stands")
	p.restore(saved)
	check(p.crouched and is_equal_approx(p.collider.shape.height,1.3),"restore crouch")
	var ceiling = game.arena.box(p.position+Vector3.UP*.7,Vector3(4,.3,4),game.Arena.DARK)
	await physics_frame
	tick(3)
	check(p.crouched,"low ceiling prevents standing")
	ceiling.free()
	tick(2)
	check(not p.crouched,"stand once clear")
	key(KEY_CTRL,true,KEY_LOCATION_LEFT)
	tick(2)
	key(KEY_SPACE,true)
	tick(2)
	check(not p.crouched and p.deployed and not p.ground,"held jump clears crouch and opens wings")
	key(KEY_SPACE,false)
	tick(1)
	check(not p.deployed,"release folds wings")
	key(KEY_CTRL,false,KEY_LOCATION_LEFT)
	key(KEY_CTRL,true,KEY_LOCATION_LEFT)
	tick(2)
	check(not p.deployed and not p.crouched,"airborne Ctrl never opens wings")
	key(KEY_CTRL,false,KEY_LOCATION_LEFT)
	game.restart_practice()
	tick(3)
	var rival: Pilot = game.teams.players[2].body
	var origin := p.position+p.eye_offset
	var end := origin+Vector3.FORWARD*20
	var combat = game.teams.combat
	check(combat._trace(game.teams.players[1],origin,end).has("player"),"standing hit")
	rival.step([PI,0.,Vector2.ZERO,Pilot.CROUCH])
	check(combat._trace(game.teams.players[1],origin,end).is_empty(),"duck under hitscan")
	check(not Pilot.Utility.capsule_contact(origin,end,rival.position,rival.stance_drop).is_finite(),"duck under rockets and hooks")
	check(game.view_for(1).players[2].crouched,"other pilots receive pose")
	if DisplayServer.get_name() != "headless":
		game.pilot.crouched = true
		game.camera.position = p.position+p.eye_offset
		game.team_state = game.view_for(1)
		game.hud.queue_redraw()
		for i in 12: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://fx_crouch.png")
	game.queue_free()
	for i in 6: await process_frame
	print("CROUCH failures=",failures)
	quit(int(failures > 0))
