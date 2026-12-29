extends SceneTree

const Combat = preload("res://team_combat.gd")

var game
var checks := 0
var failures := 0

func check(ok: bool, label: String):
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ",label)

func advance(count: int):
	for i in count:
		game._physics_process(1.0/60)

func shotgun_visuals() -> bool:
	var view = game.team_view
	var fx = view.fx
	var active: bool = fx.active
	if not active: fx.setup()
	var mine: Array = game.team_state.orbs
	check(mine.size() == 10,"all ten pellets reach the view")
	var other := mine.duplicate(true)
	for pellet in other:
		pellet.team = 1 - pellet.team
		pellet.position += Vector3.RIGHT
	# A persistent projectile must keep its model as pellets appear and expire.
	var bullet := {"kind":"Sentry","team":0,"position":Vector3(0,2,-8),
		"velocity":Vector3.FORWARD,"trail":PackedVector3Array([Vector3(0,2,-7)])}
	fx.begin(view)
	view.volumes(view.orbs,[bullet],0,false)
	var model = view.orbs[0]
	var nodes := get_node_count()
	for volley in [mine,[],other,mine+other,[]]:
		fx.begin(view)
		view.volumes(view.orbs,volley+[bullet],0,false)
		fx.finish(1./60.)
		check(get_node_count() == nodes,"shotgun volleys reuse existing render nodes")
		check(fx.pellets.visible_instance_count == volley.size(),"show only current pellets")
		check(view.orbs == [model] and model.position == bullet.position,"pellets leave sentry rounds intact")
	view.volumes(view.orbs,[],0,false)
	fx.active = active
	return true

func beacon_visuals() -> bool:
	var view = game.team_view
	var sources: Array = game.team_state.beacons
	view.present_beacons(sources,0)
	var beacon = view.beacons[0]
	view.present_beacons([],0)
	check(not beacon.visible,"recalled beacon disappears immediately")
	view.present_beacons(sources,0)
	check(view.beacons[0] == beacon and beacon.visible,"replanting reuses the beacon model")
	return true

func coin_visuals() -> bool:
	var view = game.team_view
	game.team_action("class",{"role":"Rogue","revolver":"Frontier"})
	view.select_slot(2)
	advance(15)
	for i in 3:
		game.team_action("ability")
		advance(8)
	var coins: Array = game.team_state.orbs
	var others: Array = game.view_for(2).orbs
	if coins.size() != 3 or others.size() != 3: return false
	var active: bool = view.fx.active
	var eye: Vector3 = game.camera.position
	var center := root.get_visible_rect().size.x*.5
	view.fx.active = true
	for coin in coins:
		check(absf(game.camera.unproject_position(view.coin_position(coin)).x-center) < .01,"all three tosses start centered")
	# The camera can move several metres between network updates.
	for shift in [Vector3(3,-1,1),Vector3(-2,1,-2)]:
		game.camera.position = eye+shift
		view.volumes(view.orbs,coins,0,false)
		for i in 3:
			var marker: Vector3 = view.coin_position(coins[i])
			check(view.orbs[i].position == marker and marker == coins[i].position,"camera movement leaves coin and marker in the world")
		view.volumes(view.orbs,others,1,false)
		for i in 3:
			check(view.orbs[i].position == coins[i].position,"other pilot's coin remains in world space")
	game.camera.position = eye
	game.view_fraction = .5
	var coin: Dictionary = coins[0]
	check(view.coin_position(coin).is_equal_approx(coin.previous.lerp(coin.position,.5)),"coin interpolates between world positions at the camera's render time")
	# Only the owner can keep the ring when a tracked coin crosses the
	# throw line. An overhead live position still closes it between frames.
	var tracked: Dictionary = coin.duplicate()
	tracked.previous = eye+Vector3.FORWARD*3.
	tracked.position = tracked.previous
	tracked.line = Vector3.FORWARD
	check(not view.gold_ring(tracked,view.coin_position(tracked)),"the throw line is closed before the first hit")
	tracked.fan_hit = true
	check(view.gold_ring(tracked,view.coin_position(tracked)) and not view.gold_ring(others[0],tracked.position),"only the owner sees the ring on a returning fan")
	tracked.position = eye+Vector3.UP*3.
	check(not view.gold_ring(tracked,view.coin_position(tracked)),"a turn overhead closes the ring even halfway between frames")
	# Simulate a guest three ticks ahead of the last host update, including
	# a tick the host already simulated while waiting for input.
	game.inbox[1] = game.Stream.new(100)
	game.inbox[1].missing = 1
	var guest: Dictionary = game.view_for(1).orbs[0]
	game.inbox.erase(1)
	var old_tick: int = game.prediction.tick
	game.prediction.tick = 104
	var projected: Vector3 = view.coin_position(guest)
	game.prediction.tick = old_tick
	game.view_fraction = 1.
	advance(3)
	var actual: Dictionary = game.team_state.orbs[0]
	check(projected.distance_to(actual.previous.lerp(actual.position,.5)) < .001,"guest coin follows the simulated arc between snapshots")
	view.volumes(view.orbs,[],0,false)
	view.fx.active = active
	return true

func _initialize():
	await physics_frame
	game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	await physics_frame
	game.inventory.role = "Hacker"
	game.inventory.loadout.shotgun = "Pump shotgun"
	game.inventory.loadout.sniper = "Sniper"
	game.inventory.loadout.minigun = "Minigun"
	game.inventory.loadout.launcher = "Rocket launcher"
	game.inventory.loadout.katana = "Katana"
	game.offline("")
	game.start_practice(false)
	advance(10)
	await process_frame
	await process_frame
	check(game.solo and not game.connected and game.team_view.suits.size() == 2,"two offline targets")
	check(not game.arena.gates[0].visible,"gates hidden")
	var target = game.teams.players[2]
	var trigger := InputEventMouseButton.new()
	trigger.button_index = MOUSE_BUTTON_LEFT
	trigger.pressed = true
	game.team_view._input(trigger)
	trigger.pressed = false
	game.team_view._input(trigger)
	advance(1)
	check(target.body.hp < 100 and game.team_state.me.ammo == 3,"quick mouse tap fires one sniper round")
	check(game.team_view.death_feed.is_empty(),"nonlethal hit stays out of the death feed")
	game.team_view.select_slot(2)
	advance(15)
	game.team_action("charge")
	advance(48)
	game.team_action("release_charge")
	advance(1)
	check(game.teams.combat.orbs.size() == 10,"charged shotgun launches ten pellets")
	check(shotgun_visuals(),"shotgun presentation completed")
	game.start_practice(false)
	advance(10)
	target = game.teams.players[2]
	target.body.hp = 20
	var ability := InputEventAction.new()
	ability.action = "ability"
	ability.pressed = true
	game.team_view._input(ability)
	ability.pressed = false
	game.team_view._input(ability)
	advance(1)
	check(game.team_state.me.beacon_loaded,"tap loads a beacon round")
	var pitch: float = game.pitch
	game.pitch = -.5
	game.team_action("fire")
	advance(2)
	check(game.teams.combat.beacons.size() == 1 and 2 in game.team_state.contacts,"ground beacon scans target")
	check(beacon_visuals(),"beacon presentation completed")
	game.pitch = pitch
	advance(48)
	game.assign_name(1,"Kite")
	game.assign_name(2,"Nova")
	game.team_action("fire")
	advance(1)
	check(not target.alive and target.respawn > 0,"elimination")
	var feed: Array = game.team_view.death_feed
	check(feed.size() == 1 and feed[0].killer == "Kite" and feed[0].victim == "Nova"
		and feed[0].cause == "Sniper" and feed[0].killer_team == 0 and feed[0].victim_team == 1,
		"death feed credits the fatal hit with both callsigns and teams")
	game.assign_name(1,"New name")
	advance(180)
	check(target.alive and target.body.hp == 100 and game.pilot.hp == 100,"passive respawn")
	check(feed.size() == 1 and feed[0].killer == "Kite","respawn and rename do not repeat or rewrite a kill")
	var wide := {"victim":"W".repeat(16),"killer":"M".repeat(16),"cause":"Rocket launcher","self_hit":false}
	game.hud.layout_death(wide)
	check(wide.width <= 337 and wide.killer_label.ends_with("…") and wide.victim_label.ends_with("…"),
		"both long callsigns fit below the score")
	game.team_view.refresh(game.team_view.DEATH_FEED_SECONDS)
	check(feed.is_empty(),"death feed expires")
	game.team_action("class",{"role":"Operator"})
	advance(13)
	check(game.team_state.me.slot == 0 and game.equipped_slot == 1,"primary on class change")
	game.team_action("ability")
	advance(13)
	check(game.teams.combat.orbs.size() == 1 and game.team_state.me.ammo == 5,"missile uses one rocket")
	game.team_view.select_slot(2)
	advance(13)
	game.team_action("ability")
	advance(2)
	check(game.team_state.me.sentry and game.team_state.me.weapon == "Rocket launcher","sentry takes the minigun")
	game.teams.combat.sentries[0].ammo = 0
	advance(1)
	check(game.message == "Sentry out of ammo" and game.team_state.me.pickup,"owner gets empty alert near sentry")
	game.team_action("ability")
	advance(1)
	check(game.team_state.me.sentry,"E does not retrieve the sentry")
	game.team_view.select_slot(2)
	advance(2)
	check(game.team_state.me.weapon == "Minigun" and game.team_state.me.ammo == 0,"slot two recovers empty gun")
	game.team_action("class",{"role":"Hacker"})
	game.team_view.select_slot(2)
	advance(14)
	game.team_action("ability")
	advance(1)
	check(game.team_state.clouds[0].has("decoy"),"shotgun smoke decoy")
	advance(8)
	await process_frame
	await process_frame
	var cloud: Dictionary = game.team_state.clouds[0]
	check(not cloud.decoy.flying and cloud.position.distance_to(cloud.decoy.position)>1.,"ground decoy runs away")
	check(cloud.decoy.velocity.normalized().is_equal_approx(Vector3.FORWARD.rotated(Vector3.UP,game.yaw)),"ground decoy runs along heading")
	check(game.team_view.decoys.has(1),"decoy suit belongs to the pilot who deployed it")
	var double = game.team_view.decoys[1]
	var opponent: Dictionary = game.view_for(2)
	game.camera.position = double.position+Vector3(0,2,4)
	game.camera.look_at(double.position)
	check(game.hud.decoy_tag(opponent,1,double).is_empty(),"opponent cannot see a tag through smoke")
	advance(80)
	await process_frame
	await process_frame
	opponent = game.view_for(2)
	game.camera.position = double.position+Vector3(0,2,4)
	game.camera.look_at(double.position)
	game.assign_name(1,"Jet")
	var tag: String = game.hud.decoy_tag(opponent,1,double)
	check(1 in opponent.me.smoked and tag.strip_edges() == "Jet   /   Hacker","visible decoy carries hidden pilot's callsign and class")
	check(tag == game.hud.pilot_tag(1,opponent.players[1].slot_id,"Hacker"),"decoy and pilot tags match")
	var other_cloud: Dictionary = opponent.clouds[0].duplicate(true)
	other_cloud.decoy.owner = 2
	other_cloud.team = opponent.players[2].team
	game.team_view.present_decoys({"players":{},"clouds":[opponent.clouds[0],other_cloud]},1./60.)
	check(game.team_view.decoys.has(1) and game.team_view.decoys.has(2),"decoys deployed at the same point retain separate identities")
	advance(155)
	await process_frame
	await process_frame
	check(game.team_view.decoys.is_empty() and game.team_state.clouds.size() == 1,"decoy expires independently")
	check(coin_visuals(),"coin presentation completed")
	game.restart_practice()
	await process_frame
	game.team_action("class",{"role":"Rogue"})
	game.team_action("ability")
	advance(1)
	check(game.teams.players[1].dash > 0 and not game.team_state.players[1].get("hidden",0),"dash slash without concealment")
	game.team_action("class",{"role":"Operator"})
	game.team_view.select_slot(2)
	advance(15)
	check(game.team_state.me.weapon == "Minigun" and not game.team_view.overcharged(),"slot two minigun equipped")
	var shots: int = game.teams.players[1].shot_seq
	game.team_view.fire_held = true
	Input.action_press("fire")
	advance(60)
	check(game.teams.players[1].shot_seq == shots+7 and not game.team_state.me.reload,"one second of sustained minigun")
	Input.action_release("fire")
	game.team_view.fire_held = false
	advance(15)
	check(game.teams.players[1].shot_seq == shots+7,"release stops minigun")
	game.team_view.select_slot(1)
	advance(15)
	game.pilot.position = Vector3(0,100,0)
	game.pilot.velocity = Vector3.ZERO
	game.pitch = .45
	Input.action_press("aim")
	game.team_action("charge")
	advance(25)
	game.team_action("release_charge")
	advance(9)
	var parked: Vector3 = game.pilot.position
	var facing: float = game.yaw
	var mouse := InputEventMouseMotion.new()
	mouse.screen_relative = Vector2(120,0)
	game._unhandled_input(mouse)
	advance(3)
	check(game.pilot.controlling_rocket() and game.pilot.position == parked,"remote locks pilot in place")
	check(game.camera.position.distance_to(game.pilot.rockets[game.pilot.remote_index][0]) < 6. and game.camera.position.distance_to(parked) > 8.,"chase camera follows rocket")
	check(game.pilot.rockets[game.pilot.remote_index][1].x > 0 and game.yaw == facing,"mouse steers independently")
	Input.action_release("aim")
	advance(1)
	check(not game.pilot.controlling_rocket() and game.camera.position.is_equal_approx(game.pilot.position+game.pilot.eye_offset),"release returns camera")
	check(game.pilot.rockets.size() == 2 and game.pilot.hp == 100 and game.team_state.me.ammo == 4,"holding aim keeps both rockets in flight")
	game.restart_practice()
	check(not game.pilot.safe and game.teams.settings.impact,"restart preserves training impact preference")
	check(game.team_state.clouds.is_empty() and game.pilot.hp == 100,"clean restart")
	game.team_action("class",{"role":"Operator"})
	game.team_view.select_slot(1)
	game.yaw = 0.
	game.pitch = -atan2(1.5,12.)
	advance(16)
	var dummy = game.teams.players[2]
	game.team_action("charge")
	game.team_action("release_charge")
	advance(10)
	check(game.team_state.me.ready_target == 2 and dummy.body.velocity.y > 15,"foot rocket opens practice airshot")
	game.pitch = .25
	game.team_action("ability")
	advance(30)
	check(dummy.body.hp == 10 and not game.team_state.me.airshot_hit and game.team_state.me.ammo == 4,"practice missile hits airborne pilot with two rounds")
	game.offline("")
	game.start_practice(true)
	var enemy = game.teams.players[2]
	var start: Vector3 = enemy.body.position
	var opening_shots: int = enemy.shot_seq
	game.show_menu(true)
	advance(12)
	check(game.teams.timer == 7200 and start == enemy.body.position,"paused")
	game.show_menu(false)
	advance(30)
	check(start.distance_to(enemy.body.position) > 1 and game.pilot.hp == 100,"advance before firing")
	advance(100)
	check(enemy.shot_seq>opening_shots,"bot fires its primary or secondary")
	for i in 9000:
		if game.teams.phase == "result": break
		advance(1)
	check(game.teams.players[1].incoming_seq > 0,"bot hit")
	print(game.teams.result," ",game.team_state.effective)
	check(game.teams.phase == "result" and game.team_state.effective.min() == 0,"bot match finishes")
	check(game.team_view.death_feed.size() == game.team_view.DEATH_FEED_LIMIT,"rapid eliminations cap the feed")
	game.team_action("rematch")
	check(game.teams.phase == "live" and game.teams.timer == 7200,"fresh match")
	check(game.team_view.death_feed.is_empty(),"rematch clears old deaths")
	game.go_home()
	await process_frame
	await process_frame
	check(game.roster.is_empty() and game.team_view.suits.is_empty() and not game.pilot.team_mode,"clean home")
	print("OFFLINE COMPLETE %d checks, %d failures"%[checks,failures])
	quit(1 if failures else 0)
