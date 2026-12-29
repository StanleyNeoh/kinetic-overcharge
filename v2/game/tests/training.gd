extends SceneTree

var game
var failures := 0

func check(ok: bool,reason: String):
	if not ok:
		failures += 1
		printerr("FAIL ",reason)

func step(n := 1):
	for i in n: game._physics_process(1./60)

func capture(page: String):
	if DisplayServer.get_name()=="headless": return
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://training-"+page+".png")

func check_return_fire(ui, index: int):
	var toggle: Button = ui.options[ui.fields().find("return_fire")]
	check(toggle.visible and not ui.config.return_fire,"return fire defaults off on "+str(index))
	var passive = ui.Record.new(index,ui.config,game.practice_tuning)
	toggle.pressed.emit()
	check(ui.config.return_fire and toggle.text.ends_with("On"),"course toggle enables return fire")
	ui.start()
	await physics_frame
	var run = game.training
	check(run.options.return_fire and run.record.key != passive.key,"armed course has separate best")
	var gunslinger: Dictionary = game.teams.players[4]
	run.targets.place(4,0,game.pilot.position+Vector3.FORWARD*10)
	run.targets.age = 113
	step(50)
	check(gunslinger.shot_seq and gunslinger.shot[game.teams.combat.Shot.KIND] == "Revolver","armed course revolver shot "+str(index))
	game.training_menu()
	ui.options[ui.fields().find("return_fire")].pressed.emit()
	check(not ui.config.return_fire,"switch back to passive")

func check_swing(run):
	var corner: Dictionary = run.course.legs[1]
	var pilot = game.pilot
	pilot.position = corner.start+Vector3.UP*4
	var anchor: Vector3 = corner.start+Vector3(13,19,-22)
	var aim: Vector3 = (pilot.position+pilot.eye_offset).direction_to(anchor)
	for i in 6:
		var flags: int = pilot.UTILITY | (pilot.USE_TOOL if i==0 else 0)
		pilot.step([atan2(-aim.x,-aim.z),asin(aim.y),Vector2.ZERO,flags])
	check(pilot.tethered and pilot.anchor_id==0,"corner facade catches a real hook")
	pilot.velocity = Vector3.FORWARD*24
	for i in 24: pilot.step([0.,0.,Vector2.ZERO,pilot.UTILITY | pilot.REEL])
	check(pilot.velocity.x>0,"swing redirects velocity around tower")
	pilot.step([0.,0.,Vector2.ZERO,pilot.UTILITY | pilot.RELEASE_TOOL])
	check(not pilot.tethered and pilot.velocity.length()>10,"release carries speed")
	pilot.reset()

func check_pause_loadout():
	var current = game.training
	var start: Vector3 = game.pilot.position
	var previous: Dictionary = game.inventory.loadout.duplicate()
	var role: String = game.inventory.role
	game.show_menu(true)
	var entry: Button = game.panel.change_class
	var picker = game.panel.selector
	check(entry.is_visible_in_tree(),"Free World pause has Character select")
	entry.pressed.emit()
	picker.tabs.Hacker.pressed.emit()
	picker.weapons[0].button.pressed.emit()
	picker.variants[1].button.pressed.emit()
	picker.weapons[1].button.pressed.emit()
	picker.variants[1].button.pressed.emit()
	step(10)
	picker.confirm.pressed.emit()
	check(game.menu and entry.has_focus() and game.training == current and game.pilot.position == start,"Free World selection preserves the paused session")
	check(game.team_state.me.weapon == "Marksman rifle" and game.equipped_slot == 1,"equip new primary immediately")
	game.show_menu(false)
	game.team_view.select_slot(2)
	step()
	check(game.team_state.me.weapon == "Mirage","Free World secondary change")
	game.show_menu(true)
	entry.pressed.emit()
	picker.weapons[0].button.pressed.emit()
	picker.variants[0].button.pressed.emit()
	picker.confirm.pressed.emit()
	check(game.active_role == "Hacker" and game.team_state.me.weapon == "Sniper" and game.equipped_slot == 1,"same pilot swaps weapons without desync")
	var saved = preload("res://inventory.gd").new()
	saved.restore()
	check(saved.loadout.sniper == "Sniper" and saved.loadout.shotgun == "Mirage","weapon edits save without changing class")
	game.inventory.loadout = previous
	game.inventory.choose(game,role)
	game.show_menu(false)

func check_loadouts():
	var original: String = game.active_role
	for role in game.inventory.ROLES:
		if role == "Rogue":
			game.team_action("class",{"role":role,"katana":"Twin Fang"})
			game.team_view.select_slot(1)
			step()
			check(game.team_state.me.weapon == "Twin Fang" and game.pilot.fang_drawn,"Twin Fang available on this course")
			if game.training.map == 0:
				var instant: bool = game.training.options.instant
				game.training.options.instant = true
				var p: Dictionary = game.teams.players[1]
				p.charges = 0
				p.recharge = 120
				p.guard_meter = 0
				step()
				check(p.charges == 3 and not p.recharge and game.team_state.me.guard_meter == 1.,"Free World instant recharge fills vaults and guard")
				game.training.options.instant = instant
		game.team_action("class",{"role":role,"katana":"Katana"})
		step()
		for slot in [1,2,3]:
			game.team_view.select_slot(slot)
			step()
			var expected: String = game.inventory.equipment_name(slot,role) if slot==1 or role!="Rogue" else game.inventory.equipment(slot,role)
			check(game.active_role == role and game.equipped_slot == slot,"class and slot "+role+" "+expected)
			if role == "Rogue" and slot == 1: expected = "Katana"
			if slot < 3: check(game.team_state.me.weapon == expected,"equipped "+expected)
			else: check(game.pilot.tool_equipped,"grapple available for "+role)
	game.team_action("class",{"role":original})
	game.team_view.select_slot(1)
	step()

func check_marker_accuracy():
	var stats: Dictionary = game.training.stats
	game.team_action("class",{"role":"Hacker"})
	game.pitch = -.35
	step(50)
	game.team_action("ability")
	game.team_action("fire")
	step()
	check(game.team_state.me.placed and not stats.shots,"beacon excluded from accuracy")
	game.team_action("class",{"role":"Rogue","revolver":"Frontier"})
	game.team_view.select_slot(2)
	step(50)
	game.team_action("ability")
	step(18)
	check(game.team_state.me.disc_active and not stats.shots,"Disc toss excluded from accuracy")
	step(5)
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	game.team_view._input(click)
	step()
	check(stats.shots == 1 and game.team_state.me.ammo == 5,"precision shot fires on press")
	click.pressed = false
	game.team_view._input(click)
	step()
	check(stats.shots == 1 and game.team_state.me.ammo == 5,"left click fires one precision shot")
	click.button_index = MOUSE_BUTTON_RIGHT
	click.pressed = true
	game.team_view._input(click)
	step(17)
	check(game.team_state.me.disc_active and game.team_state.me.fan == 3 and stats.shots == 1,"held Aim queues while the coin is airborne")
	step(55)
	check(not game.team_state.me.disc_active and game.team_state.me.fan == 5 and stats.shots == 1,"holding right-click through landing spends no rounds")
	click.pressed = false
	game.team_view._input(click)
	step(21)
	check(stats.shots == 6 and game.team_state.me.ammo == 0,"releasing right-click fires the five queued rounds")

func check_lineup():
	var roles_by_kind := {}
	var lineup := []
	for id in game.training.targets.paths:
		var path: Dictionary = game.training.targets.paths[id]
		var p: Dictionary = game.teams.players[id]
		if not roles_by_kind.has(path.kind): roles_by_kind[path.kind] = {}
		roles_by_kind[path.kind][p.role] = true
		if not path.get("lineup",false): continue
		lineup.append(p.role)
		var eyes: Vector3 = game.Pilot.Utility.head_center(p.body.position,p.body)
		check(game.camera.is_position_in_frustum(eyes),"visible at spawn "+p.role)
		check(game.pilot.ray(game.camera.position,eyes).is_empty(),"clear firing lane "+p.role)
		check(p.look.dot(p.body.position.direction_to(game.pilot.spawn))>.99,"faces spawn "+p.role)
	check(lineup==["Operator","Hacker","Rogue"],"three distinct pilots at spawn")
	check(roles_by_kind.size()==9,"all Free World patterns")
	for kind in roles_by_kind:
		check(roles_by_kind[kind].size()==3,"all three pilots in pattern "+str(kind))

func _initialize():
	await physics_frame
	game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.go_home()
	game.inventory.role = "Hacker"
	game.inventory.loadout.launcher = "Rocket launcher"
	game.inventory.loadout.sniper = "Sniper"
	var h = game.hangar
	h.select_mode("solo")
	h.deploy()
	var ui = h.practice
	await capture("menu")
	ui.config.scored = false
	for role in ["Operator","Rogue","Hacker"]:
		ui.select_role(role)
		var secondary: String = game.inventory.equipment_name(2)
		check(game.inventory.role == role and ui.note.text.contains(secondary),"practice loadout "+role)
	ui.start()
	await physics_frame
	step(4)
	check(game.bots.size()==32 and game.teams.players[2].alive,"target population")
	check_lineup()
	# Check the full capsule sweep, including the apex and both ends of each jump.
	var space = game.pilot.get_world_3d().direct_space_state
	var query := PhysicsShapeQueryParameters3D.new()
	query.collision_mask = 1
	var sweep := BoxShape3D.new()
	query.shape = sweep
	for path in game.training.targets.paths.values():
		if path.kind != 3: continue
		sweep.size = Vector3(path.span*2.+.8,4.3,.8)
		query.transform = Transform3D(Basis.IDENTITY,path.base+Vector3.UP*1.25)
		check(space.intersect_shape(query,1).is_empty(),"clear Free World jumper lane "+str(path.base))
	var swing = game.training.targets.paths[11]
	game.camera.position = swing.base+Vector3(0,5,28)
	game.camera.rotation = Vector3.ZERO
	game.tool_view.draw_tools(game,0.)
	check(game.tool_view.used==6,"three Free World grapplers each draw a cable and hook")
	var cable = game.tool_view.get_child(0)
	check(cable.visible and (cable.position+cable.basis.z*.5).distance_to(swing.pivot)<.01,"cable ends at the swing mount")
	await capture("grapple")
	game.teams.combat._push(game.teams.players[1],game.teams.players[11],Vector3.RIGHT*8.)
	step()
	game.tool_view.draw_tools(game,0.)
	check(game.tool_view.used==4 and not game.team_state.players[11].has("anchor"),"knockback detaches the training line")
	game.team_action("fire")
	step()
	check(game.roster[2].hp==15,"first dummy takes sniper shot")
	game.roster[2].hp = 100.
	var flyer = game.training.targets.paths[8]
	flyer.time = 2.4
	step()
	check(not game.teams.players[8].alive,"flyby exits")
	step(26)
	check(game.teams.players[8].alive,"flyby returns")
	game.team_action("class",{"role":"Operator"})
	game.pitch = -atan2(1.5,12.)
	# Switching class preserves the sniper’s recovery timer.
	step(24)
	game.team_action("charge")
	game.team_action("release_charge")
	step(10)
	var dummy = game.roster[2]
	check(not dummy.ground and dummy.velocity.y>15 and dummy.position.y>1.2,"foot rocket launches Free World dummy")
	step(12)
	check(dummy.position.y>4 and not dummy.ground,"dummy stays airborne for follow-up")
	for tick in 300:
		step()
		if dummy.ground and dummy.position.distance_to(dummy.spawn)<.1: break
	check(dummy.ground and dummy.position.distance_to(dummy.spawn)<.1,"dummy returns after landing")
	# Use the open field so the starting pillars cannot block the shove.
	var runner = game.roster[14]
	var lane: float = runner.position.z
	game.teams.combat._push(game.teams.players[1],game.teams.players[14],Vector3.FORWARD*20)
	step(12)
	check(runner.position.z<lane-1,"runner moves off its lane under knockback")
	step(150)
	var before: Vector3 = runner.position
	step(8)
	check(absf(runner.position.z-lane)<.1 and before.distance_to(runner.position)>.1,"runner resumes its route")
	var path: Dictionary = game.training.targets.paths[14]
	var route_time: float = path.time
	var combat = game.teams.combat
	combat.Demolisher.detonate(combat,game.teams.players[1],{"position":runner.position+Vector3.DOWN*.7,"hp":20})
	step(8)
	check(runner.hp < 100 and path.physics and path.time == route_time,"mine knockback interrupts a Free World runner")
	step(240)
	check(not path.physics and path.time > route_time,"Free World runner returns after mine knockback")
	game.restart_practice()
	check(not game.pilot.safe,"impact on by default")
	step(2)
	check_lineup()
	game.training_menu()
	ui.config.count = 1
	ui.config.disabled = [0,2,3,4,5,6,7,8]
	ui.start()
	step(2)
	check(game.bots.size()==16,"population with Dummy disabled")
	var runners := {}
	for id in game.training.targets.paths:
		check(game.training.targets.paths[id].kind==1,"only runners enabled")
		runners[game.teams.players[id].role] = true
	check(runners.size()==3,"single pattern still uses all pilots")
	game.training_menu()
	ui.config.count = 3
	ui.config.disabled = []
	ui.start()
	step(2)
	check(game.bots.size()==40,"maximum population includes the lineup")
	check_lineup()
	game.training_menu()
	ui.config.count = 0
	game.inventory.loadout.revolver = "Flashpoint"
	ui.modifiers.toggle_rule(game.Pilot.Modifier.NO_IMPACT)
	ui.modifiers.toggle_rule(game.Pilot.Modifier.UNLIMITED_BOOST)
	ui.start()
	check(game.pilot.safe and game.pilot.boost_cost == 0.,"combined Free World modifiers")
	game.restart_practice()
	check(game.pilot.safe and game.pilot.boost_cost == 0.,"restart preserves Free World modifiers")
	step()
	check(game.bots.is_empty(),"clear field")
	check_pause_loadout()
	check_loadouts()
	check_marker_accuracy()
	game.training_menu()
	game.inventory.loadout.revolver = "Frontier"
	ui.start()
	game.team_action("class",{"role":"Rogue","revolver":"Frontier"})
	game.team_view.select_slot(2)
	step(10)
	game.team_action("ability")
	step(18)
	check(game.team_state.me.skin == "Frontier" and game.team_state.orbs.size() == 1 and not game.training.stats.shots,"Free World coin excluded from accuracy")
	game.training_menu()
	game.inventory.loadout.sniper = "Marksman rifle"
	game.inventory.loadout.minigun = "Autocannon"
	for index in range(1,9):
		ui.choose(index)
		var role: String = game.inventory.ROLES[index%3]
		ui.select_role(role)
		ui.config.scored = index==4
		if index >= 4: await check_return_fire(ui,index)
		ui.start()
		await physics_frame
		var run = game.training
		step(4)
		check(game.active_role == role and game.team_state.me.weapon == game.inventory.equipment_name(1),"course loadout "+str(index))
		await capture(str(index))
		check_loadouts()
		if index<4:
			step(150)
			run.ticks = run.limit-1
			step()
		else:
			check(run.course.legs.size()==(16 if index==8 else 10),"route length")
			check(game.teams.players[2].role == "Hacker" and game.teams.players[3].role == "Operator" and game.teams.players[4].role == "Rogue" and game.teams.players[4].slot == 1,"course has sniper, rocket and revolver defenders")
			var gunslinger: Dictionary = game.teams.players[4]
			run.targets.place(4,0,game.pilot.position+Vector3.FORWARD*10)
			run.targets.age = 113
			step(50)
			check(not gunslinger.charging and not gunslinger.shot_ticks,"passive gunslinger holds fire "+str(index))
			if index==5: check_swing(run)
			for leg in run.course.legs:
				for pos in leg.path:
					check(game.pilot.ray(pos-Vector3.UP*.8,pos+Vector3.UP*.8).is_empty(),"clear marker "+leg.name)
			game.pilot.position.y -= 45
			step()
			check(run.retries==1,"fall resets")
			for leg in run.course.legs:
				for pos in leg.path:
					game.pilot.position = pos
					game.pilot.velocity = Vector3.ZERO
					step()
				check(run.recalled and not run.finished,"exit denied with enemies")
				for id in game.bots:
					var p = game.teams.players[id]
					game.teams.combat._damage(game.teams.players[1],p,200.)
				step()
			check(run.kills==run.course.legs.size()*3,"all kills counted")
		check(run.finished,"finish map %d"%index)
		await process_frame
		await process_frame
		check(game.training==null and ui.visible,"results and cleanup")
		if index >= 4: check(ui.result.text.contains("Passive targets"),"course result identifies return fire")
		if index==4:
			ui.start()
			check(game.training.best>0 and game.training.previous.size()==10,"saved record and splits")
			game.training_menu()
		if index==8: await capture("results")
		print("Checked map ",index)
	game.queue_free()
	await create_timer(.3).timeout
	print("TRAINING failures=",failures)
	quit(int(failures>0))
