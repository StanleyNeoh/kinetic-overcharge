extends SceneTree

const Course = preload("res://range_lessons.gd")
const Pilot = preload("res://pilot.gd")
var game
var guide
var failures := 0

func check(ok: bool, message: String):
	if not ok:
		failures += 1
		printerr("FAIL ",message)

func capture(label: String):
	if DisplayServer.get_name() == "headless": return
	for i in 5: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://fx_range_"+label+".png")

func tick(count: int):
	for i in count: game._physics_process(1./60.)

func press(key: Key):
	for down in [true,false]:
		var event := InputEventKey.new()
		event.keycode = key
		event.pressed = down
		Input.parse_input_event(event)
		Input.flush_buffered_events()

func move(count: int, flags := 0, direction := Vector2.ZERO):
	for i in count:
		var cmd := [game.yaw,game.pitch,direction,flags]
		var commands := {2:guide.bot(2),3:guide.bot(3)}
		guide.drill.before_tick()
		game.step_roster(cmd,commands)
		game.apply_team_state(game.view_for(1))
		guide.observe(cmd)
		flags &= ~(Pilot.PRESS | Pilot.USE_TOOL)

func act(action: String, frames := 1):
	game.team_action(action)
	tick(frames)

func practice(key: String):
	match key:
		"crouch": move(6,Pilot.CROUCH,Vector2.UP)
		"run": move(20,Pilot.SPRINT,Vector2.UP)
		"hop","strafe":
			move(18,Pilot.SPRINT,Vector2.UP)
			move(1,Pilot.PRESS | Pilot.JUMP | Pilot.WING)
			if key == "hop":
				move(65)
				move(16,Pilot.PRESS | Pilot.JUMP | Pilot.WING)
			else:
				move(10,0,Vector2.RIGHT)
		"wall","kick":
			move(15,Pilot.SPRINT,Vector2.UP)
			move(18,Pilot.JUMP | Pilot.WING,Vector2.UP)
			move(1)
			move(1,Pilot.PRESS | Pilot.JUMP | Pilot.WING)
		"vault":
			for i in 50:
				if game.pilot.position.z < 29.7: break
				move(1,Pilot.SPRINT,Vector2.UP)
			move(2,Pilot.JUMP | Pilot.WING,Vector2.UP)
		"boost","stack","pulse":
			if key == "pulse": game.yaw = PI
			move(2,Pilot.BOOST | Pilot.REAR)
		"recover":
			move(1,Pilot.BOOST | Pilot.REAR)
			move(90)
		"swap":
			for slot in [2,3,1]:
				game.team_view.select_slot(slot)
				tick(2)
		"launch": move(55,Pilot.SPRINT,Vector2.UP)
		"glide","fold","look","brake","dive":
			move(19,Pilot.SPRINT,Vector2.UP)
			game.pitch = -.8
			move(25,Pilot.WING,Vector2.UP)
			game.pitch = .5
			move(25,Pilot.WING if key == "dive" else Pilot.WING | Pilot.BRAKE)
			move(1)
		"hook","pull","reel","swing":
			move(12,Pilot.UTILITY | Pilot.USE_TOOL | Pilot.REEL)
			if key == "reel":
				check(not guide.drill.complete,"reel requires the full stroke")
				move(140,Pilot.UTILITY | Pilot.REEL)
			game.pitch = .6
			move(1,Pilot.UTILITY | Pilot.BOOST)
			move(2,Pilot.UTILITY | Pilot.RELEASE_TOOL)
		"melee": act("melee")
		"jumpjet":
			game.pitch = -1.55
			move(1,Pilot.JUMP)
			act("fire",6)
		"revolver": act("fire",5)
		"charge","heavy","wave","salvo":
			act("charge",55)
			act("release_charge",45)
		"disarm":
			tick(38)
			var core: Dictionary = game.teams.combat._owned(game.teams.players[2],"Beacon")
			check(not core.is_empty(),"instructor placed beacon")
			if core.is_empty(): return
			var aim: Vector3 = core.position-game.pilot.position-game.pilot.eye_offset
			game.yaw = atan2(-aim.x,-aim.z)
			game.pitch = asin(aim.normalized().y)
			act("charge",32)
			act("release_charge",30)
			check(guide.drill.destroyed.has("Beacon"),"wave destroyed beacon")
		"core":
			tick(12)
			if not game.teams.combat.beacons.is_empty():
				var to: Vector3 = game.teams.combat.beacons[0].position-game.pilot.position-game.pilot.eye_offset
				game.yaw = atan2(-to.x,-to.z)
				game.pitch = asin(to.normalized().y)
				act("fire",10)
		"reload":
			act("fire",50)
			act("reload",115)
		"disc","bank":
			act("ability",34)
			if key == "bank":
				check(guide.drill.status() == "WAIT FOR BOUNCE","coin approaches cover")
				tick(30)
				check(guide.drill.status() == "SHOOT NOW","wall bounce opens shot")
			var disc: Dictionary = game.teams.combat._owned(game.teams.players[1],"Disc")
			if disc:
				var aim: Vector3 = disc.position-game.pilot.position-game.pilot.eye_offset
				game.yaw = atan2(-aim.x,-aim.z)
				game.pitch = asin(aim.normalized().y)
			act("fire",10)
		"beacon":
			game.pitch = -.2
			act("ability")
			act("fire")
		"smoke","dash","missile": act("ability",30)
		"minigun":
			move(22,Pilot.AUTO_FIRE)
			check(not guide.drill.complete and guide.drill.minigun_hit,"one hit still requires spin-up")
			move(54,Pilot.AUTO_FIRE)
		"rocket","sniper": act("fire",16)
		"sentry":
			act("ability")
			check(not guide.drill.complete and game.team_state.me.sentry,"deployment still requires pickup")
			game.team_view.select_slot(2)
			tick(2)
		"combo":
			game.pitch = -atan2(1.5,12.)
			act("fire",10)
			game.pitch = .25
			act("ability",32)
		"airshot":
			tick(48)
			game.pitch = .19
			act("fire",16)
		"guide":
			game.pitch = .2
			act("fire",5)
			move(2,Pilot.GUIDE)
			check(not guide.drill.complete and not guide.drill.steered,"camera alone is not steering")
			game.yaw += .15
			move(3,Pilot.GUIDE)
			check(guide.drill.steered and not guide.drill.complete,"release after steering")
			move(1)
		"scope":
			act("scope",185)
			act("fire")
		"slash":
			act("fire",22)
			act("fire")
		"guard":
			tick(112)
			act("guard",20)
		_: return
	check(guide.drill.complete,"objective "+key)

func _initialize():
	await physics_frame
	game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.go_home()
	game.hangar.select_mode("solo")
	await capture("hangar")
	game.hangar.deploy()
	for role in ["Operator","Rogue","Hacker"]:
		game.hangar.practice.classes[role].pressed.emit()
		game.hangar.practice.school()
		guide = game.tutorial
		guide.save_path = "user://range_test.cfg"
		guide.progress.clear()
		guide.choose(3)
		guide.select(1)
		check(role in guide.defense.text and guide.receive.text == "Receive attack","defense preview "+role)
		guide.receive.pressed.emit()
		tick(2)
		check(game.active_role == role and game.teams.players[1].role == role,"receive as "+role)
		check(game.teams.players[2].role == "Hacker","instructor keeps scope kit")
		check(("reflect" in guide.prompt or "reflect" in guide.defense.text) == (role == "Rogue"),"scope hint "+role)
		guide.progress.set_value("receive","scope",true)
		guide.launch(false)
		guide.pause(true)
		check(guide.receive.text == "Replay defense","replay available")
		guide.receive.pressed.emit()
		guide.restart()
		check(game.active_role == role and game.inventory.role == role,"replay and restart as "+role)
		guide.advance()
		check(game.active_role == role and guide.drill.key == "beacon","next defense as "+role)
		if role != "Hacker":
			game.training_menu()
			await process_frame
	guide.pause(true)
	guide.save_path = "user://range_test.cfg"
	guide.progress.clear()
	await physics_frame
	check(game.menu and guide.visible and game.arena.training_range,"range browser")
	guide.choose(4)
	guide.select(4)
	await capture("browser")
	guide.begin.pressed.emit()
	tick(5)
	press(KEY_F)
	tick(5)
	check(guide.drill.receiving,"swap to incoming")
	press(KEY_ESCAPE)
	tick(10)
	check(game.menu and guide.visible and guide.drill.ticks == 5,"pause stops simulation")
	press(KEY_ESCAPE)
	press(KEY_N)
	check(guide.drill.receiving and guide.drill.key == "minigun","next defense")
	press(KEY_BACKSPACE)
	check(guide.drill.ticks == 0,"restart shortcut")
	for c in Course.CHAPTERS.size():
		guide.choose(c)
		for n in Course.CHAPTERS[c][2].size():
			guide.select(n)
			var row: Array = Course.CHAPTERS[c][2][n]
			guide.launch(false)
			tick(5)
			check(game.equipped_slot == row[3] and game.active_role == Course.CHAPTERS[c][1],"role and slot "+row[0])
			if row[0] in ["glide","tap","wall","hook"]: await capture(row[0])
			practice(row[0])
			if row[0] == "heavy":
				var target: Dictionary = game.teams.players[2]
				check(guide.drill.complete and target.alive and target.body.hp == 10,"heavy cut completes without killing the target")
			if row[0] == "scope":
				var toggle: bool = game.bindings.toggle_aim
				for mode in [true,false]:
					game.bindings.toggle_aim = mode
					check(guide.explain(row[2]).begins_with("Tap " if mode else "Hold "), "scope binding mode")
				game.bindings.toggle_aim = toggle
			if row[0] == "revolver":
				check(guide.drill.complete, "single revolver hit")
				guide.restart()
				tick(5)
				act("charge",45)
				check(not guide.drill.complete and game.team_state.me.fan == 6, "queue a full cylinder")
				act("release_charge",32)
				check(guide.drill.complete, "fan fire completes revolver practice")
			if row[0] == "tap":
				game.team_action("charge")
				game.team_action("release_charge")
				tick(18)
				check(guide.drill.complete and guide.done(row),"tap complete")
				guide.restart()
				tick(3)
				check(not guide.drill.complete and game.teams.players[2].body.hp == 100,"restart")
			if row.size() > 5:
				guide.launch(true)
				var expected_slot := 2 if row[0] in ["beacon","missile"] else 1
				check(game.active_role == "Hacker" and game.equipped_slot == expected_slot,"defense loadout "+row[0])
				if row[0] == "combo":
					game.pitch = -.2
					act("ability")
					check(game.team_state.me.beacon_loaded,"defender has beacon round")
					act("fire")
					check(game.team_state.me.placed,"defender deploys beacon before the lock")
				tick(135)
				if row[0] == "disc":
					tick(1)
					check(game.teams.combat._owned(game.teams.players[2],"Disc").size() > 0,"instructor fires disc")
					var coin: Dictionary = game.teams.combat._owned(game.teams.players[2],"Disc")
					if coin:
						var aim: Vector3 = coin.position-game.pilot.position-game.pilot.eye_offset
						game.yaw = atan2(-aim.x,-aim.z)
						game.pitch = asin(aim.normalized().y)
						act("fire",2)
						check(not game.teams.combat._owned(game.teams.players[2],"Disc"),"shooting disarms disc")
				if row[0] in ["missile","minigun","beacon","sentry"]: await capture("incoming_"+row[0])
				if row[0] == "missile": check(game.team_state.me.warning == "Missile","incoming missile warning")
				if row[0] == "minigun": check(game.teams.players[2].shot_seq > 0,"incoming minigun fire")
				if row[0] == "missile":
					act("ability")
					var orbs: Array = game.teams.combat.orbs
					check(orbs.size() == 1 and not orbs[0].target,"smoke breaks guidance without deleting missile")
				if row[0] == "beacon":
					check(game.team_state.scanned,"active scan before smoke")
					act("ability")
					check(not game.team_state.scanned,"smoke hides Hacker from beacon")
				tick(355)
				var p: Dictionary = game.teams.players[1]
				print("RECEIVE ",row[0]," hp=",game.pilot.hp," deaths=",p.deaths," seen=",guide.drill.attack_seen)
				check(guide.drill.complete,"receiver "+row[0])
				if guide.drill.volleys < 2: tick(300)
				check(guide.drill.volleys >= 2,"repeat "+row[0])
			await process_frame
	var saved := ConfigFile.new()
	check(saved.load(guide.save_path) == OK and saved.get_section_keys("play").size() == 49 and saved.get_section_keys("receive").size() == 24,"all progress saved")
	guide.pause(true)
	guide.advance()
	check(guide.visible,"final drill returns to browser")
	game.go_home()
	await physics_frame
	check(game.tutorial == null and not game.arena.training_range and game.hangar.visible,"return home")
	game.offline("")
	game.start_practice(false)
	tick(4)
	check(game.practice_mode == "solo" and game.pilot.position.z == 42,"solo restored")
	game.queue_free()
	for i in 5: await process_frame
	print("TRAINING RANGE failures=",failures)
	quit(int(failures > 0))
