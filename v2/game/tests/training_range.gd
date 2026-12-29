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

func use_ability(frames: int):
	var event := InputEventAction.new()
	event.action = "ability"
	event.pressed = true
	game.team_view._input(event)
	tick(frames)
	event.pressed = false
	game.team_view._input(event)

func mouse(button: MouseButton, down: bool):
	var event := InputEventMouseButton.new()
	event.button_index = button
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()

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
		"hook":
			Input.action_press("jump")
			tick(2)
			mouse(MOUSE_BUTTON_LEFT,true)
			tick(6)
			check(game.pilot.deployed and game.pilot.tethered,"fire Grapple during a glide")
			var seen: Dictionary = game.view_for(2).players[1]
			check(seen.deployed and seen.prop == "grapple" and seen.get("anchor") == game.pilot.anchor,"other pilots see the wings, Grapple and cable")
			Input.action_release("jump")
			tick(1)
			check(not game.pilot.deployed and game.pilot.tethered,"folding wings keeps the line attached")
			var length: float = game.pilot.rope_length
			Input.action_press("jump")
			mouse(MOUSE_BUTTON_RIGHT,true)
			tick(6)
			check(game.pilot.deployed and game.pilot.rope_length < length,"reopen wings and reel while gliding")
			mouse(MOUSE_BUTTON_RIGHT,false)
			mouse(MOUSE_BUTTON_LEFT,false)
			tick(1)
			check(game.pilot.deployed and not game.pilot.tethered,"releasing Grapple keeps wings open")
			Input.action_release("jump")
		"pull","reel","swing":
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
		"flash","afterimage":
			press(KEY_E)
			tick(1)
			check(game.teams.players[2].flash>0 and not game.team_state.me.flash and not game.pilot.evade_ticks,"E flashes only the facing opponent without moving")
			Input.action_press("left")
			for down in [true,false]:
				var click := InputEventMouseButton.new()
				click.button_index = MOUSE_BUTTON_RIGHT
				click.pressed = down
				Input.parse_input_event(click)
				Input.flush_buffered_events()
			Input.action_release("left")
			tick(2)
			check(game.pilot.evade_velocity.x < 0 and game.teams.players[2].imprint.get("active",false),"right-click uses the held direction and leaves an Afterimage")
			game.team_view.refresh(1./60.)
		"vault_cut":
			Input.action_press("right")
			use_ability(15)
			Input.action_release("right")
			check(game.pilot.position.x > game.teams.players[2].body.position.x+2.9 and not game.pilot.hook_flying,"held strafe selects the side of the vault")
			check(game.teams.players[2].body.hp == 40 and game.team_state.me.charges == 2 and game.team_state.me.recharge > 0,"vault cuts at the apex and starts recharging one use")
		"fang_catch","vault_combo":
			tick(40)
			check(guide.drill.status() != "CATCH NOW","the shorter retry timer cannot prompt a catch before the first shot")
			tick(50)
			check(guide.drill.status() == "CATCH NOW","catch prompt just before the shot")
			mouse(MOUSE_BUTTON_RIGHT,true)
			tick(28)
			check(game.team_state.me.blade.primed and game.pilot.hp == 100 and game.team_state.me.blade.guard,"holding Aim catches the instructor's round")
			var charge: float = game.team_state.me.guard_meter
			game.team_view.refresh(1./60.)
			mouse(MOUSE_BUTTON_RIGHT,false)
			tick(1)
			check(not game.team_state.me.blade.guard and game.team_state.me.guard_meter > charge,"Aim release lowers both blades and refills the meter")
			if key == "vault_combo":
				use_ability(16)
				check(not game.teams.players[2].alive and not game.team_state.me.blade.primed,"full-health bot falls to the charged double cut")
		"fang_strikes":
			mouse(MOUSE_BUTTON_LEFT,true)
			tick(10)
			check(game.teams.players[2].body.hp == 55 and not guide.drill.complete,"first strike starts the drill")
			tick(1)
			check(game.teams.players[2].body.hp == 10 and guide.drill.complete,"holding Fire strikes again after ten ticks")
			mouse(MOUSE_BUTTON_LEFT,false)
			tick(12)
			check(game.teams.players[2].body.hp == 10,"releasing Fire stops the attack")
		"pistol":
			act("fire",14)
			act("fire",2)
		"coin_fan":
			check(guide.drill.status() == "QUEUE 2 OR MORE","fan drill starts with a queue prompt")
			mouse(MOUSE_BUTTON_RIGHT,true)
			tick(12)
			check(guide.drill.status() == "TOSS A COIN","queue before the toss")
			act("ability",18)
			var coin: Dictionary = game.teams.combat._owned(game.teams.players[1],"Disc")
			check(guide.drill.status() == "RELEASE AND TRACK","fan waits for an eligible coin")
			for i in 6:
				var aim: Vector3 = (game.pilot.position+game.pilot.eye_offset).direction_to(coin.position)
				game.yaw = atan2(-aim.x,-aim.z)
				game.pitch = asin(aim.y)
				if i == 0: mouse(MOUSE_BUTTON_RIGHT,false)
				tick(1)
				if i == 0: check(not guide.drill.complete and guide.drill.hits == 1,"one redirect is insufficient")
			check(guide.drill.complete and game.teams.players[2].body.hp == 30 and not coin.kick,"two fan redirects leave the bot at 30 HP")
		"disc","bank","coin_hit":
			act("ability",2)
			tick(34)
			if key == "bank":
				check(guide.drill.status() == "WAIT FOR BOUNCE","coin approaches cover")
				tick(30)
				check(guide.drill.status() == "SHOOT NOW","the rebound is shootable even on the throw line")
				tick(18)
				check(guide.drill.status() == "SHOOT NOW","the coin stays ready after the bounce")
			var disc: Dictionary = game.teams.combat._owned(game.teams.players[1],"Disc")
			if disc:
				var aim: Vector3 = disc.position-game.pilot.position-game.pilot.eye_offset
				game.yaw = atan2(-aim.x,-aim.z)
				game.pitch = asin(aim.normalized().y)
			act("fire",10)
			if key == "coin_hit":
				check(guide.drill.complete and game.teams.players[2].body.hp == 10 and game.team_state.me.ammo == 6,"quick ricochet crits for 90 and refunds the shot")
		"beacon":
			game.pitch = -.2
			act("ability")
			act("fire")
		"smoke","dash","missile": act("ability",30)
		"marksman":
			act("fire",24)
			check(not guide.drill.complete and game.teams.players[2].body.hp == 30,"one torso hit needs a follow-up")
			act("fire")
		"mark":
			use_ability(29)
			check(not guide.drill.complete and not game.team_state.me.cd1,"keep tracking until lock")
			tick(1)
		"cannon": move(30,Pilot.AUTO_FIRE)
		"barrier":
			use_ability(125)
			check(game.team_state.me.barrier_hp == 165 and game.pilot.hp == 100,"dome took the sniper round")
			game.team_view.refresh(1./60.)
			var mesh: SphereMesh = game.team_view.dome_mesh
			check(game.team_view.domes.size() == 1 and mesh.is_hemisphere and mesh.radius == 5. and mesh.height == mesh.radius,"dome matches the combat radius")
			check(not guide.drill.complete,"recall required after blocking")
			use_ability(1)
			check(game.team_state.me.barrier_count == 1 and guide.drill.status().begins_with("RECALL IN"),"an early recall shows the remaining wait")
			tick(475)
			check(guide.drill.status() == "RECALL DOME" and game.team_state.me.barrier_hp == 165,"the practice dome survives until recall is ready")
			use_ability(2)
			check(not game.team_state.me.barrier_count and game.team_state.me.barrier_hp == 165,"recover damaged dome")
		"mirage":
			move(10,Pilot.AUTO_FIRE)
			check(game.team_state.me.ammo == 28,"holding Fire sustains Mirage fire at 720 RPM")
			use_ability(26)
			check(game.team_state.me.weapon == "Mirage" and not game.team_state.me.clone.is_empty(),"deploy with the borrowed Mirage")
			game.team_view.refresh(1./60.)
			check(game.team_view.decoys.has(1),"owner sees the clone")
			var event := InputEventAction.new()
			event.action = "aim"
			event.pressed = true
			game.team_view._input(event)
			tick(2)
			check(game.team_state.me.clone.get("b",false),"aim switches control to body B")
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
		"pill": act("fire",20)
		"mine":
			use_ability(1)
			tick(1)
			check(game.team_state.me.mine_count == 1 and game.team_state.me.ammo == 5,"tap launches the mine without a grenade")
			tick(65)
			game.team_view.refresh(1./60.)
			check(game.teams.players[2].last_damage_kind == "Proximity Mine","range target triggers the mine")
		"guard":
			tick(46)
			var aim := InputEventAction.new()
			aim.action = "aim"
			aim.pressed = true
			game.team_view._input(aim)
			tick(90)
			aim.pressed = false
			game.team_view._input(aim)
			check(game.pilot.hp == 57.5 and game.teams.players[2].body.hp == 100,"katana guards without a reflected hit")
		_: return
	check(guide.drill.complete,"objective "+key)

func check_retired_drills():
	var saved := ConfigFile.new()
	for key in ["sweep","lash","whip_combo","grab"]: saved.set_value("play",key,true)
	saved.set_value("receive","scope",true)
	saved.set_value("receive","fang_hook",true)
	check(saved.save(guide.save_path) == OK,"write old School progress")
	guide.load_progress()
	for key in ["fang_strikes","vault_cut","vault_combo","fang_catch"]:
		check(guide.done([key]),"keep progress for "+key)
	check(guide.done(["scope"],true) and guide.done(["vault_cut"],true) and guide.progress.get_section_keys("play").size() == 4,"migrate once without duplicating progress")
	guide.progress.clear()

func check_movement_defense():
	guide.choose(0)
	guide.begin.pressed.emit()
	press(KEY_F)
	check(guide.drill.receiving and guide.drill.key == "crouch","swap on a movement drill")
	move(119,Pilot.CROUCH)
	check(not guide.drill.attack_seen and not guide.done(["crouch"],true),"countdown earns no credit")
	move(110,Pilot.CROUCH)
	check(guide.drill.attack_seen and game.pilot.hp == 100,"duck the standing shot")
	check(guide.done(["crouch"],true) and not guide.done(["crouch"]),"dodging earns only defense progress")
	press(KEY_ESCAPE)
	check(guide.receive.text == "Replay defense" and guide.begin.text == "Start drill","separate replay labels")
	guide.receive.pressed.emit()
	check(guide.drill.ticks == 0 and not guide.drill.complete,"fresh defense replay")
	press(KEY_N)
	tick(100)
	move(30,Pilot.SPRINT,Vector2.RIGHT)
	check(guide.drill.key == "run" and guide.drill.attack_seen and game.pilot.hp == 100,"sprint across the firing line")
	press(KEY_F)
	check(not guide.drill.receiving and guide.drill.key == "run","swap back to practice")
	guide.choose(0)
	guide.select(7)
	guide.receive.pressed.emit()
	press(KEY_N)
	check(guide.drill.receiving and guide.drill.key == "boost","advance into Flight school on defense")
	guide.pause(true)

func check_instructor(key: String):
	# Inspect the first volley before a repeat or respawn can mask a wrong kit.
	var p: Dictionary = game.teams.players[1]
	var bot: Dictionary = game.teams.players[2]
	var combat = game.teams.combat
	match key:
		"crouch": check(not p.alive,"standing in the crouch lane takes a headshot")
		"run","hop","vault","strafe","wall","kick","recover","boost","stack","launch","glide","look","brake","dive","fold":
			check(game.pilot.hp == 15 and p.last_damage_kind == "Sniper","clear firing line "+key)
		"hook","reel","swing":
			check(game.pilot.hp == 55 and p.last_damage_kind == "Direct rocket","incoming rocket "+key)
		"swap":
			check(game.pilot.hp == 55,"open with a rocket")
			tick(50)
			check(bot.slot == 1 and bot.ammo[1] < 120,"switch to minigun fire")
		"jumpjet":
			check(bot.body.velocity.y > 0 and not bot.body.ground,"instructor rocket jumps")
			tick(55)
			check(game.pilot.hp < 100 and bot.ammo[0] == 4,"fire from above")
		"reload":
			tick(40)
			check(bot.reload > 0 and game.pilot.hp == 15,"reload after one sniper round")
		"core": check(game.team_state.scanned,"scan the defender")
		"mirage":
			tick(40)
			check(bot.mirage and bot.mirage.side_b and p.last_damage_kind == "Mirage","switch bodies and shoot")
		"marksman":
			check(game.pilot.hp == 30,"first marksman shot")
			tick(15)
			check(not p.alive and p.last_damage_kind == "Marksman rifle","marksman follow-up")
		"mark":
			check(bot.lock_ticks > 0,"mark acquisition")
			tick(20)
			check(p.marked > 0,"mark the defender")
		"pill": check(game.pilot.hp == 45 and p.last_damage_kind == "Direct grenade","direct Demolisher hit")
		"mine":
			tick(60)
			check(game.pilot.hp == 30 and p.last_damage_kind == "Proximity Mine","instructor plants a mine at the defender’s feet")
		"barrier","cannon":
			tick(50)
			check(game.pilot.hp == 52 and p.last_damage_kind == "Autocannon","two incoming shells "+key)
			if key == "barrier": check(not combat._owned(bot,"Barrier").is_empty(),"fire through a dome")
		"coin_fan":
			tick(30)
			check(bot.disc_used and bot.refund_fan and game.pilot.hp == 30,"instructor lands two 35 damage redirects")
		"bank","coin_hit":
			tick(80 if key == "bank" else 60)
			check(bot.disc_used and game.pilot.hp == 10 and bot.disc_bank_hit == (key == "bank"),"instructor ricochet "+key)
		"disarm":
			check(not guide.drill.attack_seen,"defender's beacon is not an incoming attack")
			tick(70)
			check(p.beacon_cd > 0 and combat._owned(p,"Beacon").is_empty(),"instructor wave destroys the beacon")
		"fang_strikes": check(game.pilot.hp == 10 and p.last_damage_kind == "Twin Fang","two blade strikes")
		"vault_cut":
			tick(2)
			check(game.pilot.hp == 40 and bot.body.vault_ticks,"instructor vault cuts on crossing")
		"fang_catch","vault_combo":
			check(bot.catching and bot.guard_held and not bot.primed,"instructor holds a powered guard")
			tick(40)
			check(not bot.guard_held and game.pilot.hp == (55 if key == "fang_catch" else 40),"instructor lowers guard to attack "+key)
		"afterimage": check(p.flash > 0 and p.imprint.get("active",false),"flash and sidestep")
		"pistol": check(game.pilot.hp == 50 and p.last_damage_kind == "Flashpoint","two Flashpoint shots")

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
		game.hangar.practice.select_role(role)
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
		check(guide.drill.receiving and game.active_role == role and guide.drill.key == "reload","next defense as "+role)
		guide.choose(0)
		guide.receive.pressed.emit()
		move(125,Pilot.CROUCH)
		check(game.active_role == role and guide.drill.attack_seen and game.pilot.hp == 100,"duck the shot as "+role)
		if role != "Hacker":
			game.training_menu()
			await process_frame
	guide.pause(true)
	guide.save_path = "user://range_test.cfg"
	guide.progress.clear()
	check_retired_drills()
	await physics_frame
	check(game.menu and guide.visible and game.arena.training_range,"range browser")
	guide.first_flight()
	press(KEY_F)
	check(guide.flight_step == 0 and not guide.drill.receiving,"First flight stays a guided takeoff")
	guide.open_school()
	check_movement_defense()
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
	guide.character_select.pressed.emit()
	var picker = game.panel.selector
	check(picker.is_visible_in_tree() and "drill" in picker.hint.text,"open Character select from School")
	picker.tabs.Rogue.pressed.emit()
	press(KEY_ESCAPE)
	check(guide.character_select.has_focus() and game.menu and not picker.visible,"cancel selection and keep drill paused")
	guide.character_select.pressed.emit()
	picker.tabs.Hacker.pressed.emit()
	picker.confirm.pressed.emit()
	check(game.active_role == "Hacker" and guide.drill.ticks == 5,"change equipment without restarting drill")
	press(KEY_ESCAPE)
	press(KEY_N)
	check(guide.drill.receiving and guide.drill.key == "minigun","next defense")
	press(KEY_BACKSPACE)
	check(guide.drill.ticks == 0,"restart shortcut")
	game.inventory.loadout.revolver = "Flashpoint"
	game.inventory.loadout.shotgun = "Mirage"
	game.inventory.loadout.launcher = "Demolisher"
	game.inventory.loadout.sniper = "Marksman rifle"
	game.inventory.loadout.minigun = "Autocannon"
	game.inventory.loadout.katana = "Twin Fang"
	for c in Course.CHAPTERS.size():
		guide.choose(c)
		for n in Course.CHAPTERS[c][2].size():
			var row: Array = Course.CHAPTERS[c][2][n]
			if row[0] == "flash": game.inventory.loadout.revolver = "Frontier"
			if row[0] == "mirage": game.inventory.loadout.shotgun = "Pump shotgun"
			guide.select(n)
			guide.launch(false)
			tick(5)
			check(game.equipped_slot == row[3] and game.active_role == Course.CHAPTERS[c][1],"role and slot "+row[0])
			if row[0] in ["disc","bank","flash","coin_fan"]:
				check(game.team_state.me.skin == ("Flashpoint" if row[0] == "flash" else "Frontier"),"drill lends correct sidearm")
			check(game.inventory.revolver() == ("Frontier" if row[0]=="flash" else "Flashpoint"),"lesson preserves saved secondary")
			if row[0] == "flash": game.inventory.loadout.revolver = "Flashpoint"
			if row[0] == "mirage":
				check(game.inventory.loadout.shotgun == "Pump shotgun","Mirage loan preserves shotgun preference")
				game.inventory.loadout.shotgun = "Mirage"
			if row[0] in ["glide","tap","wall","hook","vault_cut","pistol","disc","mine"]: await capture(row[0])
			practice(row[0])
			if row[0] == "marksman":
				guide.restart()
				tick(5)
				game.pitch = 0.
				act("fire")
				check(guide.drill.complete and game.teams.players[2].loss == 210,"one marksman headshot clears the drill")
			if row[0] in ["vault_combo","afterimage","barrier"]: await capture(row[0])
			if row[0] == "heavy":
				var target: Dictionary = game.teams.players[2]
				check(guide.drill.complete and not target.alive and target.loss == 110,"one heavy cut defeats the target")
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
			# Reopen the briefing and let the last practice inputs expire.
			guide.pause(true)
			await process_frame
			check(guide.receive.is_visible_in_tree() and "DEFEND" in guide.defense.text,"defense available "+row[0])
			check(guide.defense.position.y+guide.defense.size.y <= guide.receive.position.y,"defense briefing fits "+row[0])
			guide.receive.pressed.emit()
			var expected_slot := 2 if row[0] in ["beacon","missile"] else 1
			if row[0] in ["hook","reel","swing"]: expected_slot = 3
			check(game.active_role == "Hacker" and game.equipped_slot == expected_slot,"defense loadout "+row[0])
			if row[0] in ["combo","disarm"]:
				game.pitch = -.2
				act("ability")
				check(game.team_state.me.beacon_loaded,"defender has beacon round")
				act("fire")
				check(game.team_state.me.placed,"defender deploys beacon "+row[0])
			tick(135)
			check_instructor(row[0])
			if row[0] == "flash":
				check(game.team_state.me.flash > 0 and game.pilot.hp==100,"instructor flashes without damage")
				var flash = game.team_view.flash
				game.team_view.refresh(1./60.)
				check(flash.visible and not game.team_view.haze.visible and flash.material.get_shader_parameter("opacity") == 1.,"Flash Pulse fully blocks the view without smoke")
				var dim: bool = game.team_view.options.dim
				game.team_view.options.dim = true
				game.team_view.refresh(1./60.)
				check(flash.material.get_shader_parameter("dim") and flash.material.get_shader_parameter("opacity") == 1.,"dim flashes block the same view")
				game.team_view.options.dim = dim
				tick(game.teams.players[1].flash - 21)
				game.team_view.refresh(1./60.)
				check(flash.material.get_shader_parameter("opacity") == 1.,"the view stays fully blocked through 0.8 seconds")
				tick(10)
				game.team_view.refresh(1./60.)
				var opacity: float = flash.material.get_shader_parameter("opacity")
				check(opacity > 0. and opacity < 1.,"vision returns gradually")
				tick(11)
				game.team_view.refresh(1./60.)
				check(not flash.visible,"flash clears")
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
			check(guide.drill.attack_seen and guide.drill.complete and guide.done(row,true),"receiver "+row[0])
			if guide.drill.volleys < 2: tick(300)
			check(guide.drill.volleys >= 2,"repeat "+row[0])
			await process_frame
	var saved := ConfigFile.new()
	check(saved.load(guide.save_path) == OK and saved.get_section_keys("play").size() == 65 and saved.get_section_keys("receive").size() == 65,"all progress saved")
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
