extends SceneTree

const Teams = preload("res://team_match.gd")
const Pilot = preload("res://pilot.gd")
var failed := 0
var checks := 0
var teams
var bodies := {}

func fire_weapon(held := {}):
	if teams.state_for(1).me.weapon == "Minigun":
		teams.aim(1,0.,-.1)
		for i in 16:
			teams.action(1,"fire",{})
			tick(held)
	elif teams.state_for(1).me.weapon == "Shotgun":
		teams.action(1,"charge",{})
		tick(held,48)
		if held:
			var to: Vector3 = bodies[2].position-bodies[1].position-bodies[1].eye_offset
			var speed := 130.
			to += bodies[2].velocity*to.length()/speed
			teams.aim(1,atan2(-to.x,-to.z),asin(to.normalized().y))
		teams.action(1,"release_charge",{})
	else:
		teams.action(1,"fire",{})

func _initialize():
	await process_frame
	for test in [timed_modes, capture_zone, hammer_throw, hammer_run, hammer_jump, roster, decoy_takeoff, flags_and_sight, contested_flags, beacons, beacon_hits, damage_tiers, revolver, projectile_headshots, movement_accuracy, projectile_accuracy, flashbang, coin_impact, coin_landing, mirage_switch, marksman, overlapping_marks, autocannon, coin_motion, coin_bounce, coin_stack, coin_paths, coin_timing, coin_angles, coin_fan, coin_fan.bind(40,0.), coin_fan.bind(30,30.), coin_fan_limits, coin_fan_motion, coin_shots, coin_targeting, coin_range, fan_fire, respawn_deployables, projectile_parry, reflect_gap, twin_fang, vault_cut, vault_cover, vault_landing, fang_catch, catch_projectiles, demolisher, mine_triggers, mine_limit, mine_disarm, mine_cleanup, blade_combo, blade_wave, sniper_charge, sniper_range, sword, dash_recharge, minigun, shot_counts, enemy_health, rockets, sentry, sentry_equipment, charge_and_lock, airshots, missile_ammo, operator_and_reload, class_switch, action_view, pursuit_reset, departures, cover, encounters, effects, loadouts, ties, rounds, round_resources, melee, guest_melee]:
		teams = Teams.new()
		if test.call() != true:
			failed += 1
		for body in bodies.values():
			body.free()
		bodies.clear()
	print("TEAM RULES %d checks, %d failures" % [checks, failed])
	quit(1 if failed or checks == 0 else 0)

func check(ok: bool, label: String):
	checks += 1
	if not ok:
		failed += 1
		push_error(label)

func enter(id: int, token := "") -> String:
	var body := Pilot.new()
	body.online = true
	root.add_child(body)
	bodies[id] = body
	return teams.join(id,body,token if token else str(id))

func timed_modes() -> bool:
	duel()
	teams.action(1,"settings",{"mode":"hill"})
	teams.action(1,"start",{})
	bodies[1].position = Vector3.UP
	bodies[2].position = Vector3(10,1,0)
	teams._resolve()
	check(teams.hill_owner == -2 and teams.hill_ticks == [0,0],"contested center pauses scoring")
	bodies[2].position.y = 10
	for i in 60: teams._resolve()
	check(teams.wins == [1,0],"one point per uncontested second")
	teams.timer = 0
	teams._resolve()
	check(teams.final_score == [1,0],"hill final")
	teams.action(1,"settings",{"mode":"deathmatch"})
	teams.action(1,"rematch",{})
	tick()
	teams.combat._damage(teams.players[1],teams.players[2],101.)
	tick()
	check(teams.wins == [1,0] and teams.players[2].respawn == 180,"kill scores and schedules return")
	teams.timer = 1
	bodies[1].hp = 0
	tick()
	check(teams.final_score == [1,0] and teams.winning_team == 0,"uncredited death gives no points")
	teams.action(1,"rematch",{})
	teams.timer = 1
	teams.combat._damage(teams.players[2],teams.players[1],101.)
	tick()
	check(teams.final_score == [0,1],"final tick kill counts after rematch")
	return true

func capture_zone() -> bool:
	duel()
	for team in 2:
		var id := team+1
		var home: Vector3 = Teams.BASES[team]
		var away: Vector3 = Teams.BASES[1-team]
		var body: Pilot = bodies[id]
		teams.action(1,"sandbox",{})
		teams.action(1,"settings",{"mode":"ctf"})
		teams.action(1,"start",{})
		body.position = away
		teams._resolve()
		body.position = home + Vector3(0,6,0)
		teams._resolve()
		check(body.hammer,"above the ring does not score")
		body.position = home - Vector3.UP*2
		teams._resolve()
		check(body.hammer,"below the deck does not score")
		body.position = home + Vector3.RIGHT*5.4
		teams._resolve()
		check(body.hammer,"outside the home ring")
		body.position = home + Vector3.RIGHT*5
		teams._resolve()
		check(not body.hammer and teams.wins[team] == 1,"walking into the visible edge scores")
		body.position = away
		teams._resolve()
		body.position = home + Vector3.RIGHT*12
		teams.aim(id,PI*.5,0.)
		teams.action(id,"throw_hammer",{})
		tick({},12)
		check(teams.wins[team] == 2 and teams.players[id].captures == 2,"throw into home credits thrower once")
		check(teams.combat.loose_hammers.is_empty() and teams.carriers == [0,0],"scored hammer resets")
		body.position = away
		teams._resolve()
		body.position = home + Vector3.RIGHT*12
		bodies[2-team].position = home
		teams.action(id,"throw_hammer",{})
		tick({},7)
		check(teams.wins[team] == 2 and teams.state_for(id).has("hammers"),"stolen hammer locks thrown scores")
		bodies[2-team].hp = 0
		tick()
		check(teams.wins[team] == 3 and teams.phase == "result","in-zone hammer scores on unlock")
	return true

func hammer_throw() -> bool:
	duel()
	enter(3)
	enter(4)
	teams.action(1,"settings",{"mode":"ctf"})
	teams.action(1,"start",{})
	var floor_body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = Vector3(60,2,60)
	floor_body.add_child(shape)
	floor_body.position = Vector3(0,11,-96)
	root.add_child(floor_body)
	var p: Dictionary = teams.players[1]
	var base: Vector3 = Teams.BASES[1]
	p.body.position = base
	bodies[2].position = base + Vector3.FORWARD*12
	bodies[3].position = base + Vector3.FORWARD*6
	bodies[4].position = Teams.BASES[0]
	tick()
	check(teams.action(1,"throw_hammer",{}) == "","throw accepted")
	tick()
	check(not p.body.hammer and teams.state_for(1).me.weapon == "Sniper","throw releases carrier and restores weapons")
	check(teams.carriers == [4,0] and not teams.state_for(1).hammers[1].landed,"one hammer in flight")
	bodies[4].position = base + Vector3.RIGHT*3
	tick({},32)
	check(teams.players[3].alive and not teams.players[2].alive and p.kills == 1,"throw passes ally and kills enemy")
	check(teams.wins == [0,0] and not p.body.hammer,"missing hammer denies score and base pickup")
	var loose: Dictionary = teams.state_for(1).hammers[1]
	check(loose.landed and loose.position.distance_to(bodies[2].position) < 2,"throw lands at victim")
	bodies[3].position = loose.position + Vector3.UP
	tick()
	check(teams.carriers[1] == 3 and bodies[3].hammer,"teammate can pick up the throw")
	teams.aim(3,0,-1.5)
	teams.action(3,"throw_hammer",{})
	tick({},6)
	check(not bodies[3].hammer and teams.combat.loose_hammers[1].landed,"no immediate self pickup")
	bodies[4].position = bodies[3].position + Vector3.RIGHT*2
	p.body.position = base+Vector3.RIGHT*10
	tick()
	check(not teams.combat.loose_hammers.has(1),"defender returns dropped hammer")
	bodies[4].position = base
	tick()
	check(teams.wins[1] == 1,"recovered hammer enables capture")
	bodies[4].position = base + Vector3.FORWARD*15
	bodies[3].position = base + Vector3.LEFT*10
	p.body.position = base
	tick()
	var wall := StaticBody3D.new()
	var barrier := CollisionShape3D.new()
	barrier.shape = BoxShape3D.new()
	barrier.shape.size = Vector3(12,10,.2)
	wall.add_child(barrier)
	wall.position = base + Vector3.FORWARD*8
	root.add_child(wall)
	teams.aim(1,0,0)
	teams.action(1,"throw_hammer",{})
	tick({},40)
	check(teams.players[4].alive and teams.combat.loose_hammers[1].landed,"wall stops throw before enemy")
	check(teams.combat.loose_hammers[1].position.z > wall.position.z,"throw drops on near side of cover")
	p.body.position = base + Vector3.RIGHT*10
	teams.combat.loose_hammers[1].ticks = 1
	tick()
	check(teams.combat.loose_hammers.is_empty() and not p.body.hammer,"unclaimed hammer resets to base")
	wall.free()
	floor_body.free()
	return true

func hammer_jump() -> bool:
	duel()
	enter(3)
	enter(4)
	teams.action(1,"settings",{"mode":"ctf"})
	teams.action(1,"start",{})
	var floor_body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = Vector3(40,2,40)
	floor_body.add_child(shape)
	floor_body.position = Vector3(0,11,-96)
	root.add_child(floor_body)
	var p: Dictionary = teams.players[1]
	p.body.position = Teams.BASES[1]
	bodies[2].position = p.body.position + Vector3.RIGHT*2
	bodies[4].position = p.body.position + Vector3.LEFT*6
	tick({},3)
	check(p.body.hammer and p.body.ground,"ready at hammer base")
	p.body.velocity = Vector3.FORWARD*6
	teams.action(1,"super_jump",{})
	tick()
	check(p.body.velocity.y > 47 and p.body.velocity.z == -6,"super jump preserves forward speed")
	teams.action(1,"super_jump",{})
	tick({},40)
	check(p.body.position.y > Teams.BASES[1].y+24 and is_equal_approx(p.body.velocity.y,27.5),"no forced dive or double jump")
	p.body.step([0.,0.,Vector2.RIGHT,Pilot.WING])
	check(p.body.velocity.x > 0 and not p.body.deployed,"carrier strafes without flying")
	p.body.velocity.x = 0
	p.body.velocity.z = 0
	bodies[2].position = Vector3(p.body.position.x+2,12.903,p.body.position.z)
	tick({},155)
	check(p.body.ground and bodies[2].hp == 100 and not p.bursts,"landing has no attack")
	var wall := test_wall()
	p.body.position = Vector3(0,80,-11.4)
	p.body.ground = false
	p.body.velocity = Vector3.RIGHT*18.
	p.body.step([0.,0.,Vector2.ZERO,Pilot.JUMP|Pilot.WING])
	check(p.body.wall_running and not p.body.deployed,"hammer wall run")
	p.body.step([0.,0.,Vector2.ZERO,Pilot.PRESS|Pilot.JUMP])
	check(not p.body.wall_running and p.body.velocity.z > 9 and p.body.velocity.y > 10,"hammer wall kick")
	wall.free()
	floor_body.free()
	return true

func hammer_run() -> bool:
	duel()
	enter(3)
	enter(4)
	teams.action(1,"settings",{"mode":"ctf"})
	teams.action(1,"start",{})
	var p: Dictionary = teams.players[1]
	p.body.position = Teams.BASES[1]
	p.body.tethered = true
	p.body.modifier_id = Pilot.Modifier.PERMANENT_WINGS
	teams._resolve()
	check(teams.state_for(1).me.weapon == "Power hammer" and not p.body.tethered,"pickup replaces weapon and cuts tether")
	for action in ["ability","slot_2","charge","guard","melee"]:
		check(teams.action(1,action,{}) != "","carrier blocks "+action)
	bodies[2].position = p.body.position + Vector3.FORWARD*3
	bodies[4].position = bodies[2].position + Vector3.RIGHT*2
	teams.action(1,"fire",{})
	tick({1:Pilot.WING|Pilot.UTILITY|Pilot.USE_TOOL|Pilot.BOOST})
	check(not p.body.deployed and not p.body.hook_flying and not p.body.boosted,"no carrier movement powers")
	check(not teams.players[2].alive and bodies[4].hp < 100 and bodies[4].hp > 0,"lethal strike with weaker splash")
	teams.action(1,"fire",{})
	tick()
	check(teams.players[4].alive and p.cooldown > 0,"hammer recovery")
	p.body.position = Teams.BASES[0]
	teams._resolve()
	check(not p.body.hammer and teams.state_for(1).me.weapon == "Sniper","capture restores loadout")
	return true

func roster() -> bool:
	teams.action(1,"sandbox",{})
	var starts := []
	for id in range(1,9):
		check(enter(id) == "", "team admission")
		check(not bodies[id].position in starts, "distinct spawn")
		starts.append(bodies[id].position)
	check(enter(9) != "", "capacity")
	check(teams.state_for(1).living == [4,4], "balanced teams")
	check(teams.action(1,"class",{"role":"Rogue"}) == "", "choose class")
	check(teams.state_for(2).players[1].role == "Rogue", "replicated role")
	return true

func tick(flags := {}, count := 1):
	for i in count:
		teams.before_tick()
		for id in bodies:
			bodies[id].tool_targets = bodies.values()
			bodies[id].step([0.0,0.0,Vector2.ZERO,flags.get(id,0)])
		teams.after_tick()

func duel():
	teams.action(1,"sandbox",{})
	enter(1)
	enter(2)

func test_wall() -> StaticBody3D:
	var wall := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = Vector3(12,10,.2)
	wall.add_child(shape)
	wall.position = Vector3(0,80,-12)
	root.add_child(wall)
	bodies[1].position = Vector3(0,80,0)
	bodies[2].position = Vector3(3,80,-6)
	teams.aim(1,0,0)
	return wall

func beacons() -> bool:
	duel()
	var wall := test_wall()
	var p: Dictionary = teams.players[1]
	var cores: Array = teams.combat.beacons
	for armed in [true,false,true]:
		teams.action(1,"ability",{})
		combat_ticks(1)
		check(p.beacon_loaded == armed and cores.is_empty(),"toggle next round")
	teams.action(1,"fire",{})
	combat_ticks(2)
	check(cores.size() == 1 and cores[0].hp == 45 and p.ammo[0] == 3,"one beacon on the wall")
	check(2 in teams.state_for(1).contacts and teams.state_for(2).scanned,"scan and warning")
	combat_ticks(897)
	teams.action(1,"ability",{})
	combat_ticks(1)
	check(cores.size() == 1 and p.beacon_cd == 1,"cannot recall early")
	teams.action(1,"ability",{})
	combat_ticks(1)
	check(cores.is_empty() and not p.beacon_cd,"recall at 15 seconds")
	teams.action(1,"ability",{})
	teams.action(1,"fire",{})
	combat_ticks(1)
	check(cores.size() == 1,"immediate reuse")
	shoot_core(cores[0])
	check(cores.is_empty() and p.beacon_cd == 1800,"destruction locks beacon for 30 seconds")
	combat_ticks(1799)
	check(p.beacon_cd == 1,"rebuild duration")
	combat_ticks(1)
	check(not p.beacon_cd,"rebuild complete")
	teams.action(1,"ability",{})
	teams.action(1,"fire",{})
	combat_ticks(1)
	var beacon: Dictionary = cores[0]
	check(p.cooldown == 24,"terrain plant recovers in 0.4 seconds")
	check(teams.state_for(2).beacons[0].normal.is_equal_approx(Vector3.BACK),"beacon mount normal replicated")
	var center: Vector3 = beacon.position
	var sweep := {"axis":Vector3.RIGHT,"position":center+Vector3.FORWARD*2,"struck":{},"time":20}
	teams.combat._wave(teams.players[2],sweep,center+Vector3.FORWARD*.42,true)
	check(beacon.hp == 45,"wall protects beacon from wave on opposite face")
	sweep.position = center+Vector3.BACK*2
	teams.combat._wave(p,sweep,center,false)
	check(beacon.hp == 45,"friendly wave leaves beacon intact")
	sweep.position = center+Vector3.BACK*2+Vector3.RIGHT*3.3
	teams.combat._wave(teams.players[2],sweep,center+Vector3.RIGHT*3.3,false)
	check(beacon.hp == 45,"outside wave span misses")
	sweep.position = center+Vector3.BACK*2+Vector3.RIGHT*2.4
	teams.combat._wave(teams.players[2],sweep,center+Vector3.RIGHT*2.4,false)
	check(cores.is_empty() and p.beacon_cd == 1800 and not teams.state_for(2).scanned,"wave edge destroys beacon and ends scan")
	wall.free()
	return true

func beacon_hits() -> bool:
	duel()
	enter(3)
	enter(4)
	var combat = teams.combat
	var shooter: Dictionary = teams.players[1]
	var victim: Dictionary = teams.players[2]
	var ally: Dictionary = teams.players[3]
	var behind: Dictionary = teams.players[4]
	ally.team = shooter.team
	behind.team = victim.team
	teams.settings.friendly = false
	var wall := test_wall()
	shooter.body.ground = true
	ally.body.position = Vector3(0,80,-2)
	var at := Vector3(0,80,-6)
	victim.body.position = at
	victim.body.deployed = true
	victim.body.velocity = Vector3.UP*30.
	behind.body.position = Vector3(0,80,-9)
	shooter.range_stats = {"shots":0,"hits":0,"damage":0.}
	teams.aim(1,0.,-.1)
	teams.action(1,"ability",{})
	teams.action(1,"fire",{})
	combat_ticks(1)
	check(not victim.alive and shooter.kills == 1 and victim.death.cause == combat.BEACON_HIT,"direct beacon kill credited")
	check(shooter.cooldown == 48,"lethal beacon keeps sniper recovery")
	check(not shooter.range_stats.shots and not shooter.range_stats.hits,"direct beacon leaves training accuracy intact")
	shooter.erase("range_stats")
	check(ally.body.hp == 100 and behind.body.hp == 100,"beacon skips friendly and stops at first enemy")
	check(shooter.shot[4] and shooter.shot[2].z > -7. and not shooter.beacon_loaded,"tracer stops at pilot")
	check(combat.beacons.size() == 1 and shooter.beacon_cd == combat.BEACON_RETRIEVE,"one beacon and normal cooldown")
	check(behind.id in teams.state_for(1).contacts,"airborne beacon scans nearby survivors")
	combat_ticks(181)
	var core: Dictionary = teams.state_for(4).beacons[0]
	check(victim.alive and core.position == at and core.normal == Vector3.UP,"beacon floats at kill position after respawn")
	check(core.hp == combat.BEACON_HP and core.radius == combat.BEACON_RADIUS,"floating beacon properties")
	combat.beacons.clear()
	shooter.beacon_cd = 0
	victim.body.position = Vector3(0,80,-16)
	behind.body.position = Vector3(0,80,-20)
	teams.aim(1,0.,0.)
	teams.action(1,"ability",{})
	teams.action(1,"fire",{})
	combat_ticks(1)
	check(victim.alive and behind.alive and combat.beacons[0].normal == Vector3.BACK,"wall stops beacon before enemy")
	wall.free()
	combat.beacons.clear()
	shooter.beacon_cd = 0
	shooter.cooldown = 0
	victim.armor = 120
	victim.body.ground = true
	teams.aim(1,0.,-.04)
	teams.action(1,"ability",{})
	teams.action(1,"fire",{})
	combat_ticks(1)
	check(not victim.alive and shooter.kills == 2,"beacon round eliminates armored pilot without backdrop")
	check(combat.beacons.size() == 1 and combat.beacons[0].position == victim.start,"grounded pilot anchors beacon at hit location")
	return true

func shoot_core(core: Dictionary):
	var enemy: Dictionary = teams.players[2]
	enemy.cooldown = 0
	enemy.look = (enemy.body.position+enemy.body.eye_offset).direction_to(core.position)
	teams.action(2,"fire",{})
	combat_ticks(1)

func damage_tiers() -> bool:
	duel()
	var p: Dictionary = teams.players[1]
	var q: Dictionary = teams.players[2]
	var combat = teams.combat
	p.body.position = Vector3(0,80,0)
	q.body.position = Vector3(0,80,-30)
	p.body.ground = true
	combat_ticks(1)
	var eye: Vector3 = p.start+p.body.eye_offset
	var aim := eye.direction_to(q.start+Vector3.UP*.76)
	combat._hitscan(p,eye,eye.direction_to(q.start),combat.KITS.Rogue[1],true)
	check(q.body.hp == 65 and p.amount == 35 and p.hit == "HIT","fan body hit deals 35")
	for row in [[combat.KITS.Hacker[0],false,255],[combat.KITS.Hacker[0],true,300],
			[combat.Marksman.GUN,false,210],[combat.KITS.Rogue[1],false,135],[combat.KITS.Rogue[1],true,105]]:
		q.body.hp = 100
		var headshots: int = p.headshot_seq
		combat._hitscan(p,eye,aim,row[0],row[1])
		check(combat.private_state(p).headshot_seq == headshots+1,"headshot announcement sequence")
		check(p.amount == row[2] and p.hit_multiplier == 3. and p.hit == "SUPER CRIT","direct headshot "+row[0].name+" "+str(row[2]))
	for ground in [true,false]:
		for head in [true,false]:
			q.body.hp = 100
			q.body.ground = ground
			combat._tool_blast(p,{"target":q.body,"critical":head,"direction":Vector3.FORWARD,"at":q.start,"tail":eye,"push":1.})
			var factor := 2. if head or not ground else 1.
			check(p.amount == 45*factor and p.hit_multiplier == factor,"rocket head and air bonuses never stack")
	return true

func revolver() -> bool:
	duel()
	teams.action(1,"class",{"role":"Rogue","revolver":"Frontier"})
	var p: Dictionary = teams.players[1]
	var q: Dictionary = teams.players[2]
	p.slot = 1
	p.body.position = Vector3(0,80,0)
	q.body.position = Vector3(0,80,-12)
	teams.aim(1,0,-.05)
	for hp in [55,10,0]:
		if p.cooldown: combat_ticks(p.cooldown-1)
		teams.action(1,"fire",{})
		combat_ticks(1)
		check(p.amount == 45 and maxf(0.,q.body.hp) == hp and q.alive == (hp > 0),"revolver body hit leaves %d HP"%hp)
	check(p.kills == 1 and p.ammo[1] == 3,"three regular rounds eliminate a full-health pilot")
	return true

func projectile_headshots() -> bool:
	duel()
	var p: Dictionary = teams.players[1]
	var q: Dictionary = teams.players[2]
	var combat = teams.combat
	p.body.position = Vector3(0,80,0)
	q.body.position = Vector3(0,80,-8)
	combat_ticks(1)
	for row in [["Sentry",7.,7.],["Wave",45.,67.5],["Pellet",9.,13.5]]:
		for head in [false,true]:
			for reflected in [false,true]:
				q.body.hp = 100
				var at: Vector3 = q.start+Vector3.UP*(.76 if head else .25)
				combat._launch(p,row[0],at+Vector3.BACK,Vector3.FORWARD*120.,5)
				var orb: Dictionary = combat.orbs.back()
				orb.merge({"remaining":20.,"axis":Vector3.RIGHT,"struck":{},"volley":{"hit":false}})
				if reflected:
					p.look = Vector3.FORWARD
					combat._reflect(orb,p)
					orb.position = at+Vector3.BACK
				combat._projectiles()
				var amount: float = row[2] if head else row[1]
				check(q.body.hp == 100.-amount and p.receipts.back().event[2] == amount,"projectile damage "+str([row[0],head,reflected]))
				check(p.hit_multiplier == amount/row[1],"projectile tier "+row[0])
				if row[0] == "Wave" and head:
					check(p.hit == "MINI CRIT" and q.received == "MINI CRIT","wave headshot feedback")
				combat.orbs.clear()
	q.body.hp = 150
	var volley := {"hit":false}
	for i in 10:
		var at: Vector3 = q.start+Vector3.UP*(.76 if i < 3 else .25)
		combat._launch(p,"Pellet",at+Vector3.BACK,Vector3.FORWARD*120.,5)
		combat.orbs.back().merge({"remaining":20.,"volley":volley})
	combat._projectiles()
	check(q.body.hp == 46.5,"three head and seven body pellets deal 103.5")
	return true

func movement_accuracy() -> bool:
	duel()
	var p: Dictionary = teams.players[1]
	var body: Pilot = p.body
	var combat = teams.combat
	body.position = Vector3(0,80,0)
	for row in [[true,false,0.],[true,false,8.],[true,false,22.],[false,false,44.],[false,true,50.]]:
		body.ground = row[0]
		body.deployed = row[1]
		body.velocity = Vector3.RIGHT*row[2]
		for kit in [combat.KITS.Rogue[1],combat.KITS.Hacker[0]]:
			for charged in [false,true]:
				combat._hitscan(p,body.position,Vector3.FORWARD,kit,charged)
				var ray: Vector3 = p.shot[combat.Shot.END]-body.position
				check(ray.normalized().is_equal_approx(Vector3.FORWARD),"exact "+kit.name+" "+str(row))
	body.deployed = false
	body.team_mode = true
	# Inspect fixed-step braking before the collision pass in this empty scene.
	body.defer_motion = true
	for input in [Vector2.ZERO,Vector2.LEFT]:
		body.velocity = Vector3.RIGHT*Pilot.WALK_SPEED
		for i in 3:
			body.ground = true
			body.step([0.,0.,input,0])
		check((absf(body.velocity.x) <= .8) == (input == Vector2.LEFT),"opposite tap stops faster than release")
	return true

func projectile_accuracy() -> bool:
	duel()
	var p: Dictionary = teams.players[1]
	var combat = teams.combat
	var body: Pilot = p.body
	for row in [[true,false,0.],[true,false,8.],[true,false,22.],[false,false,8.],[false,true,50.]]:
		body.ground = row[0]
		body.deployed = row[1]
		body.velocity = Vector3.RIGHT*row[2]
		var gun := deg_to_rad(1.8)
		var eye := Vector3(0,80,0)
		var rng := RandomNumberGenerator.new()
		rng.seed = hash([p.slot_id,p.shot_seq,combat.combat_tick])
		var expected := gun*sqrt(rng.randf())
		combat._hitscan(p,eye,Vector3.FORWARD,combat.KITS.Operator[1],false)
		var ray: Vector3 = p.shot[2]-eye
		check(absf(ray.angle_to(Vector3.FORWARD)-expected) < .00001,"fixed minigun cone "+str(row))
		check(is_equal_approx(ray.length(),110.) and combat.orbs.is_empty(),"minigun hitscan range")
		combat._sentry_round(p,eye,Vector3.FORWARD)
		var bullet: Dictionary = combat.orbs.pop_back()
		check(bullet.velocity.normalized().is_equal_approx(Vector3.FORWARD),"exact sentry")
		for draw in [0.,1.]:
			var cone: float = deg_to_rad(.32 if draw else 6.)
			combat._shotgun(p,body.position,Vector3.FORWARD,draw)
			var widest := 0.
			for pellet in combat.orbs:
				widest = maxf(widest,pellet.velocity.angle_to(Vector3.FORWARD))
			check(widest >= cone*.859 and widest <= cone+.00001,"outer pellets match reticle")
			combat.orbs.clear()
	return true

func marksman() -> bool:
	duel()
	enter(3)
	var p: Dictionary = teams.players[1]
	var q: Dictionary = teams.players[2]
	p.loadout.sniper = "Marksman rifle"
	teams.ready_kit(p)
	var wall := test_wall()
	bodies[3].position = Vector3(12,80,-6)
	q.body.position = Vector3(0,80,-24)
	teams.action(1,"ability",{})
	combat_ticks(31)
	check(not p.lock_ticks and not p.mark_cd and not q.marked,"solid cover prevents acquiring a mark")
	wall.free()
	teams.action(1,"ability",{})
	combat_ticks(15)
	check(teams.state_for(1).me.lock_progress == .5 and not p.mark_cd,"partial lock has no cooldown")
	teams.aim(1,PI,0)
	combat_ticks(1)
	check(not p.lock_ticks and not p.mark_cd and not q.marked,"broken sight costs nothing")
	teams.aim(1,0,0)
	teams.action(1,"ability",{})
	combat_ticks(15)
	teams.combat.clouds.append({"team":q.team,"owner":2,"position":Vector3(0,80,-12),"radius":4.,"time":15})
	combat_ticks(1)
	check(not p.lock_ticks and not p.mark_cd,"smoke breaks the lock")
	teams.combat.clouds.clear()
	teams.action(1,"ability",{})
	combat_ticks(15)
	teams.action(1,"slot_2",{})
	combat_ticks(1)
	check(not p.lock_ticks and not p.mark_cd,"stowing the rifle cancels acquisition")
	teams.action(1,"slot_1",{})
	combat_ticks(1)
	teams.aim(1,0,-.025)
	p.ammo[0] = 0
	teams.action(1,"ability",{})
	combat_ticks(30)
	check(q.marked == 1200 and p.mark_cd == 480 and not p.shot_seq and not p.beacon_loaded,"20 second reveal and 8 second cooldown without ammo")
	check(teams.state_for(2).marked and teams.state_for(2).contacts.is_empty(),"marked player gets a warning only")
	check(teams.state_for(1).me.tag_time == 20 and teams.state_for(3).contacts == [2],"mark shared with an ally")
	wall = test_wall()
	q.body.position = Vector3(0,80,-24)
	combat_ticks(2)
	check(teams.state_for(3).outlines.get(2) == 1.,"team retains contact behind cover")
	wall.free()
	q.marked = 1
	combat_ticks(1)
	check(teams.state_for(3).contacts.is_empty() and not teams.state_for(2).marked,"mark expires")
	q.marked = teams.combat.Marksman.DURATION
	teams.ready_kit(q)
	check(not q.marked,"respawning clears a mark")
	teams.ready_kit(p)
	check(p.mark_cd and p.ammo[0] == 8 and teams.state_for(1).me.weapon == "Marksman rifle","rifle respawn retains cooldown")
	teams.aim(1,0,-.025)
	teams.action(1,"fire",{})
	combat_ticks(23)
	check(p.ammo[0] == 7 and p.cooldown == 2 and q.body.hp == 30,"semi-auto 70 body damage")
	combat_ticks(1)
	teams.action(1,"fire",{})
	combat_ticks(1)
	check(p.ammo[0] == 6 and not q.alive and p.amount == 70,"rifle follow-up eliminates after 0.4 s")
	return true

func overlapping_marks() -> bool:
	duel()
	enter(3)
	enter(4)
	var p: Dictionary = teams.players[1]
	var ally: Dictionary = teams.players[3]
	for hacker in [p,ally]:
		teams.action(hacker.id,"class",{"role":"Hacker","sniper":"Marksman rifle"})
		hacker.body.position = Vector3(0,80,0)
	bodies[2].position = Vector3(0,80,-24)
	bodies[4].position = Vector3(24,80,0)
	teams.action(1,"ability",{})
	combat_ticks(30)
	teams.aim(1,-PI*.5,0)
	combat_ticks(478)
	teams.action(1,"ability",{})
	combat_ticks(1)
	check(p.mark_cd == 1 and not p.lock_ticks,"a second lock cannot start a tick early")
	teams.action(1,"ability",{})
	combat_ticks(30)
	var info: Dictionary = teams.state_for(1).me
	check(info.tag_count == 2 and is_equal_approx(info.tag_time,691./60.) and teams.state_for(3).contacts == [2,4],"two team reveals with independent timers")
	bodies[2].hp = 0
	combat_ticks(1)
	check(p.mark_cd == 240 and teams.state_for(3).contacts == [4] and teams.state_for(1).me.tag_count == 1,"the first target still rewards its Hacker and the second stays marked")
	teams.aim(3,-PI*.5,0)
	teams.action(3,"ability",{})
	combat_ticks(30)
	check(teams.state_for(3).me.tag_time == 20 and teams.state_for(1).me.tag_time < 20,"an allied refresh cannot extend another Hacker's timer")
	combat_ticks(1169)
	check(not teams.state_for(1).me.tag_count and teams.state_for(3).me.tag_count == 1 and teams.state_for(1).contacts == [4],"only the later lock remains active")
	combat_ticks(31)
	check(teams.state_for(1).contacts.is_empty() and not teams.state_for(3).me.tag_time,"last reveal expires after 20 seconds")
	return true

func autocannon() -> bool:
	duel()
	enter(3)
	enter(4)
	var p: Dictionary = teams.players[1]
	var q: Dictionary = teams.players[2]
	var combat = teams.combat
	p.loadout.minigun = "Autocannon"
	teams.action(1,"class",{"role":"Operator"})
	p.slot = 1
	p.body.position = Vector3(0,80,0)
	q.body.position = Vector3(0,80,-15)
	bodies[3].position = Vector3(8,80,0)
	bodies[4].position = Vector3(2,80,-15)
	teams.aim(1,0,-.04)
	teams.aim(2,PI,-.04)
	teams.action(1,"ability",{})
	combat_ticks(1)
	check(not p.barrier_cd and combat.barriers.is_empty(),"no floor costs no cooldown")
	var platform := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = Vector3(20,1,20)
	platform.add_child(shape)
	platform.position = Vector3(0,78.5,0)
	root.add_child(platform)
	teams.action(1,"ability",{})
	combat_ticks(1)
	check(teams.state_for(2).barriers.size() == 1 and p.slot == 1 and combat.sentries.is_empty(),"barrier deployed without sacrificing gun")
	check(teams.state_for(1).me.cd2 == 10.,"successful placement starts a ten-second recall cooldown")
	if combat.barriers.is_empty():
		platform.free()
		return false
	var dome: Dictionary = combat.barriers[0]
	var center: Vector3 = dome.position
	var n := Vector3.FORWARD
	var radius: float = combat.Autocannon.RADIUS
	var point := center+Vector3.UP+n*sqrt(radius*radius-1.)
	check(center.is_equal_approx(Vector3(0,79,-2.5)) and not dome.has("ticks"),"dome starts on the ground and has no expiration")
	for axis in [Vector3.FORWARD,Vector3.BACK,Vector3.RIGHT,Vector3.LEFT,Vector3.UP,Vector3(1,1,-1).normalized()]:
		var outside: Vector3 = center+axis*10.
		check(Pilot.Utility.core_contact(outside,center,dome).is_equal_approx(center+axis*radius),"dome stops entry from "+str(axis))
		check(not Pilot.Utility.core_contact(center,outside,dome).is_finite(),"dome allows exit toward "+str(axis))
	check(not Pilot.Utility.core_contact(center+Vector3.DOWN*6.,center+Vector3.UP*8.,dome).is_finite(),"no hidden lower hemisphere")
	check(not Pilot.Utility.core_contact(point+n,point+n*.01,dome).is_finite(),"short ray ends outside the dome")
	check(combat._panel_hit(p,point+n,point-n).is_empty(),"ally outside shoots into the dome")
	check(combat.core_visible(q,q.body.position,dome) and not combat.core_visible(q,p.body.position,dome),"bots can target the dome only from outside")
	var muzzle: Vector3 = combat._rocket_spawn(q,point+n*.45,-n)
	check((muzzle-point).dot(n) >= 0.,"point-blank rocket starts on incoming side")
	check(Pilot.Utility.core_contact(muzzle,muzzle-n,dome,Pilot.Utility.ROCKET_RADIUS).is_finite(),"rocket sweep catches dome at muzzle")
	teams.action(2,"fire",{})
	teams.action(1,"fire",{})
	combat_ticks(1)
	check(dome.hp == 165 and p.body.hp == 100,"barrier intercepts hostile hitscan")
	check(p.ammo[1] == 15 and q.body.hp == 100 and combat.orbs.back().kind == "Shell","shell has travel time and no spin-up")
	combat_ticks(7)
	check(q.body.hp == 76 and bodies[4].hp < 100 and bodies[4].hp >= 86,"outgoing shell deals direct or splash once")
	check(teams.action(1,"slot_1",{}) == "","stow while barrier up")
	combat_ticks(1)
	check(teams.action(1,"slot_2",{}) == "","no minigun rebuild during barrier cooldown")
	combat_ticks(1)
	var start: Vector3 = p.body.position
	p.body.position = point-n
	combat._launch(q,"Shell",point+n*2,-n*150.,60)
	combat_ticks(1)
	check(dome.hp == 141 and p.body.hp == 100 and combat.orbs.is_empty(),"shell stops and cannot splash through")
	dome.hp = 10
	combat._tool_blast(q,{"at":point,"tail":point+n,"target":null,"direction":-n,"push":1.,"beacon":dome})
	check(combat.barriers.is_empty() and p.body.hp == 100,"breaking rocket cannot leak through shield")
	p.body.position = start
	check(p.barrier_cd == 1800 and not p.dome_hp,"destroyed dome has 30s rebuild")
	teams.action(1,"ability",{})
	combat_ticks(1799)
	check(not combat.barriers and p.barrier_cd == 1,"cannot deploy early")
	combat_ticks(1)
	teams.action(1,"ability",{})
	combat_ticks(1)
	check(combat.barriers.size()==1 and combat.barriers[0].hp==250,"fresh replacement")
	combat._damage_beacon(q,combat.barriers[0],60.)
	teams.action(1,"ability",{})
	combat_ticks(1)
	check(combat.barriers.size() == 1 and teams.state_for(1).me.barrier_hp == 190,"immediate recall leaves the damaged dome in place")
	combat_ticks(597)
	teams.action(1,"ability",{})
	combat_ticks(1)
	check(combat.barriers.size() == 1 and p.barrier_cd == 1 and teams.state_for(1).me.barrier_hp == 190,"recall stays locked through tick 599 without repairing or restarting")
	teams.action(1,"ability",{})
	combat_ticks(1)
	check(not combat.barriers and not p.barrier_cd and p.dome_hp == 190.,"recall succeeds exactly ten seconds after placement")
	combat_ticks(120)
	check(not combat.barriers and is_equal_approx(p.dome_hp,215.),"recall repairs 25 HP in two seconds")
	teams.action(1,"ability",{})
	combat_ticks(1)
	var view: Dictionary = teams.state_for(1)
	check(view.barriers.size()==1 and view.me.barrier_hp==215 and view.barriers[0].w==215.,"redeploy preserves partial repair")
	teams.ready_kit(p)
	check(teams.state_for(1).me.cd2 == 10.,"redeploy starts a fresh recall cooldown that survives respawn")
	teams.action(1,"class",{"role":"Hacker"})
	combat_ticks(1)
	check(combat.barriers.size() == 1,"shield survives respawn and changing pilot")
	teams.action(1,"sandbox",{})
	check(combat.barriers.is_empty(),"new round clears the domes")
	platform.free()
	return true

func mirage_switch() -> bool:
	duel()
	var p: Dictionary = teams.players[1]
	var q: Dictionary = teams.players[2]
	var combat = teams.combat
	p.loadout.shotgun = "Mirage"
	teams.ready_kit(p)
	p.slot = 1
	p.body.position = Vector3(0,80,0)
	q.body.position = Vector3(0,80,-12)
	teams.aim(1,0,-.05)
	teams.aim(2,PI,0)
	check(p.ammo[1] == 30 and teams.state_for(1).me.weapon == "Mirage","Hacker equips SMG")
	for i in 10:
		teams.action(1,"fire",{})
		combat_ticks(1)
	check(p.ammo[1] == 28 and q.body.hp == 80,"two 10 damage hits in ten ticks")
	teams.action(1,"ability",{})
	combat_ticks(20)
	check(p.mirage != null and p.mirage_cd == 1301,"deployment starts the 22 second recharge")
	if not p.mirage: return false
	var ai: Dictionary = p.mirage.actor
	check(ai.shot_seq == 0 and ai.ammo[1] == 28 and q.body.hp == 80,"AI tracks the enemy without firing or spending ammo")
	check(ai.body.position != p.body.position and combat.clouds.is_empty(),"clone moves independently without smoke")
	check(teams.players.size() == 2 and combat.live.size() == 3,"clone is a target with no seat")
	var enemy: Dictionary = teams.state_for(2)
	check(enemy.players[1].has("clone") and not enemy.me.clone and not enemy.players[1].clone.has("b"),"control marker is private")
	check(enemy.players[1].clone.deployed == ai.body.deployed,"clone shows its own wing state")
	check(not enemy.players[1].clone.has("shot"),"no clone shot effects reach opponents")
	combat._damage(q,ai,67.)
	check(teams.state_for(2).me.health.get(ai.id,Vector2.ZERO).x == 33,"enemy earns the same health feedback on the AI")
	q.target = ai.id
	ai.ammo[1] = 14
	ai.look = Vector3.RIGHT
	var target: Vector3 = ai.body.position
	teams.action(1,"body_switch",{})
	combat_ticks(1)
	check(p.body.position == target and p.look == Vector3.RIGHT and p.body.hp == 33 and p.ammo[1] == 14,"switch takes the other body's position, aim, HP and ammo")
	check(ai.body.hp == 100 and ai.ammo[1] == 28 and teams.state_for(1).me.clone.b,"former body becomes the decoy")
	check(q.target == p.id and teams.state_for(2).me.health.get(p.id,Vector2.ZERO).x == 33,"lock and damage feedback stay on the same body")
	q.target = 0
	check(teams.state_for(1).me.clone.wait == .5,"HUD shows half a second between swaps")
	teams.action(1,"fire",{})
	combat_ticks(1)
	check(p.ammo[1] == 13 and p.shot_seq == 3 and ai.ammo[1] == 28,"only the player fires after taking control of body B")
	combat_ticks(27)
	teams.action(1,"body_switch",{})
	combat_ticks(1)
	check(p.switch_seq == 1 and p.mirage.side_b,"switch one tick early is ignored")
	teams.action(1,"body_switch",{})
	combat_ticks(1)
	check(p.switch_seq == 2 and not p.mirage.side_b and p.body.hp == 100,"switch back after exactly 0.5 seconds")
	check(ai.shot_seq == 0 and ai.ammo[1] == 13 and p.ammo[1] == 28,"only manual shots count across both swaps")
	teams.action(1,"slot_1",{})
	combat_ticks(1)
	check(not p.mirage and p.mirage_cd > 0,"switching weapons dismisses the clone without refund")
	teams.action(1,"slot_2",{})
	combat_ticks(1)
	teams.action(1,"ability",{})
	combat_ticks(1)
	check(not p.mirage,"cannot immediately redeploy")
	for reason in ["tool","timeout","decoy","owner"]:
		p.mirage_cd = 0
		teams.action(1,"ability",{})
		combat_ticks(2)
		check(p.mirage != null,"redeploy for "+reason)
		if not p.mirage: return false
		match reason:
			"tool":
				p.body.tool_equipped = true
			"timeout":
				teams.action(1,"body_switch",{})
				combat_ticks(1)
				p.body.hp = 41.
				p.mirage.ticks = combat.Mirage.LIFE
			"decoy":
				var copy: Dictionary = p.mirage.actor
				copy.start = q.start+Vector3.RIGHT*6.
				combat._hitscan(q,q.start,Vector3.RIGHT,combat.weapon_kit(q),true)
				check(copy.body.hp <= 0,"a charged sniper round hits the decoy")
			"owner":
				teams.action(1,"body_switch",{})
				combat_ticks(1)
				combat._damage(q,p,120.)
		combat_ticks(1)
		check(not p.mirage,"dismiss on "+reason)
		if reason != "owner": check(p.alive and q.kills == 0,"player survives "+reason)
		if reason == "timeout": check(p.body.hp == 41.,"expiry keeps the currently controlled body")
		p.body.tool_equipped = false
	check(not p.alive and q.kills == 1,"lethal damage to the controlled body ends both lives with one kill")
	return true

func flashbang() -> bool:
	duel()
	teams.action(1,"class",{"role":"Rogue","revolver":"Flashpoint"})
	var p: Dictionary = teams.players[1]
	var q: Dictionary = teams.players[2]
	p.slot = 1
	p.body.position = Vector3(0,80,0)
	q.body.position = Vector3(0,80,-10)
	teams.aim(1,0,-.06)
	teams.aim(2,PI,0)
	teams.action(1,"ability",{})
	combat_ticks(1)
	check(q.flash == 69 and q.blind == q.flash,"a facing target at 10 m gets the full 0.8 s hold and 0.35 s fade")
	check(p.ammo[1]==15 and p.pulse_cd==150 and q.body.hp==100,"directional flash spends no rounds")
	check(teams.state_for(1).me.cd2 == 2.5 and not p.evade_cd,"Flash Pulse starts only the Ability cooldown")
	teams.action(1,"sidearm_alt",{})
	teams.action(1,"fire",{})
	tick({},9)
	check(not p.body.evade_ticks and absf(p.body.position.x-9.)<.01,"Afterimage defaults to 9 m right in 0.15 seconds")
	check(q.imprint.get("active",false) and q.imprint.at == Vector3(0,80,0),"the image stays at the flash position")
	check(p.ammo[1]==14 and q.body.hp==75,"can fire pistol while evading")
	combat_ticks(50)
	teams.action(1,"sidearm_alt",{"x":-100})
	combat_ticks(1)
	check(p.evade_cd == 1 and not p.body.evade_ticks,"Flashpoint cannot sidestep again before one second")
	teams.action(1,"sidearm_alt",{"x":-100})
	combat_ticks(1)
	var me: Dictionary = teams.state_for(1).me
	check(me.evade_cd == 1. and p.body.evade_velocity.x < 0 and me.cd2 == 89./60.,"sidestep recovers at one second independently of Flash Pulse")
	var wall := test_wall()
	wall.rotation.y = PI*.5
	wall.position = Vector3(-4.5,80,0)
	wall.force_update_transform()
	tick({},9)
	check(p.body.position.x > -4.5 and p.body.position.x < -3.9,"a thin wall stops a full-speed left sidestep")
	wall.free()
	combat_ticks(91)
	p.body.position = Vector3(0,80,0)
	q.body.position = Vector3(0,80,-15)
	teams.aim(2,0.,0.)
	teams.action(1,"ability",{})
	combat_ticks(1)
	check(not q.flash and not q.imprint,"turning away avoids flash")
	combat_ticks(149)
	teams.aim(2,PI-1.,0.)
	teams.action(1,"ability",{})
	combat_ticks(1)
	check(q.flash == 69,"a glancing hit at 15 m gets the same full flash")
	return true

func coin_impact() -> bool:
	duel()
	teams.action(1,"class",{"role":"Rogue","revolver":"Frontier"})
	var p: Dictionary = teams.players[1]
	var q: Dictionary = teams.players[2]
	p.slot = 1
	p.body.position = Vector3(0,80,0)
	q.body.position = Vector3(0,80,-7)
	teams.aim(1,0,-.08)
	teams.action(1,"ability",{})
	combat_ticks(1)
	check(p.coins == 2 and p.ammo[1] == 6 and not p.body.scoped,"E tosses a coin without shooting or zooming")
	teams.aim(1,PI,0)
	combat_ticks(85)
	check(not teams.combat.orbs and p.ammo[1] == 6 and not p.shot_seq and q.body.hp == 100,"a toss alone never spends a round")
	teams.aim(1,0,-.08)
	teams.action(1,"ability",{})
	teams.action(1,"charge",{})
	combat_ticks(10)
	teams.action(1,"slot_1",{})
	combat_ticks(80)
	check(not p.shot_seq and not p.charging,"holstering Frontier cancels the queued fan")
	teams.action(1,"slot_2",{})
	combat_ticks(32)
	teams.action(1,"ability",{})
	combat_ticks(12)
	teams.aim(1,PI,0)
	teams.action(1,"charge",{})
	combat_ticks(42)
	check(teams.state_for(1).me.fan == 6 and not p.shot_seq,"a full fan waits for Aim release")
	for i in 30:
		combat_ticks(1)
		if not teams.combat.orbs: break
	check(not teams.combat.orbs and not p.shot_seq and not p.salvo and p.ammo[1] == 6 and q.body.hp == 100,"enemy contact cannot fire the held fan")
	check(teams.state_for(1).me.fan == 6,"all rounds remain queued after contact")
	var impact: Vector3 = p.bursts.back().event[1]
	check(impact.distance_to(q.start) < 1. and p.look.z > .99 and not p.refund_seq,"coin contact consumes the coin without a refund or camera turn")
	teams.action(1,"release_charge",{})
	combat_ticks(1)
	check(p.shot_seq == 1 and p.salvo == 5 and p.shot[2].z > 0,"releasing Aim fires toward the crosshair")
	combat_ticks(25)
	check(p.shot_seq == 6 and q.body.hp == 100 and not p.ammo[1] and p.reload == 90,"the manual fan ignores the old impact point")
	return true

func coin_landing() -> bool:
	duel()
	teams.action(1,"class",{"role":"Rogue","revolver":"Frontier"})
	var p: Dictionary = teams.players[1]
	p.slot = 1
	var ground := test_wall()
	ground.rotation.x = PI/2
	ground.position = Vector3(0,79,-6)
	ground.force_update_transform()
	teams.aim(1,0,-.08)
	teams.action(1,"ability",{})
	combat_ticks(58)
	var coin: Dictionary = teams.combat._owned(p,"Disc")
	teams.aim(1,PI,0)
	teams.action(1,"charge",{})
	combat_ticks(16)
	check(teams.state_for(1).me.fan == 3 and not p.shot_seq,"Aim queues rounds while the coin is airborne")
	for i in 12:
		combat_ticks(1)
		if coin.has("rest_normal"): break
	check(coin.has("rest_normal") and p.charging and not p.shot_seq and not p.salvo and p.ammo[1] == 6,"ground contact cannot fire the held fan")
	var queued: int = teams.state_for(1).me.fan
	teams.action(1,"release_charge",{})
	combat_ticks(1+(queued-1)*teams.combat.FAN_INTERVAL)
	check(p.shot_seq == queued and p.ammo[1] == 6-queued and p.shot[2].z > 0,"release fires the queued rounds along the crosshair after landing")
	combat_ticks(30)
	teams.action(1,"fire",{})
	combat_ticks(1)
	check(p.shot_seq == queued+1 and p.shot[2].z > 0 and not p.shot[5],"the next single shot uses the crosshair")
	p.ammo[1] = 0
	teams.aim(1,0,-.08)
	teams.action(1,"ability",{})
	teams.action(1,"charge",{})
	combat_ticks(80)
	check(p.shot_seq == queued+1 and not p.salvo and p.reload,"a landing during an empty reload cannot grant a fan")
	ground.free()
	return true

func coin_motion() -> bool:
	duel()
	var combat = teams.combat
	var forward := Vector3.FORWARD
	var still: Vector3 = combat._disc_velocity(forward)
	check(still.is_equal_approx(Vector3(0,6,-6)),"stationary toss keeps its arc")
	for pitch in [-1.3,0.,1.3]:
		var aim := forward.rotated(Vector3.RIGHT,pitch)
		var arc: Vector3 = combat._disc_velocity(aim)
		check(arc.dot(aim) >= 3.999,"minimum throw speed relative to pilot")

	# A coasting pilot should see the stationary arc, including after a hit.
	var motion := Vector3(96,24,-36)
	for id in [1,2]:
		teams.action(id,"class",{"role":"Rogue","revolver":"Frontier"})
		teams.players[id].slot = 1
		bodies[id].position = Vector3(100*(id-1),80,0)
		teams.aim(id,0,0)
		teams.action(id,"ability",{})
	bodies[2].velocity = motion
	for shot in [1,2]:
		var drift := 0.
		for i in 30:
			teams.before_tick()
			teams.aim(2,PI,.4)
			bodies[2].position += bodies[2].velocity*Pilot.DT
			teams.after_tick()
			var a: Vector3 = combat.orbs[0].position-bodies[1].position
			var b: Vector3 = combat.orbs[1].position-bodies[2].position
			drift = maxf(drift,a.distance_to(b))
		var reference: Dictionary = combat._owned(teams.players[1],"Disc")
		var flying: Dictionary = combat._owned(teams.players[2],"Disc")
		var offset: Vector3 = reference.position-bodies[1].position
		check(drift < .001,"coin arc %d drifted %.4f m at constant velocity"%[shot,drift])
		var direction: Vector3 = (offset-bodies[1].eye_offset).normalized()
		for id in [1,2]:
			teams.aim(id,atan2(-direction.x,-direction.z),asin(direction.y))
			teams.action(id,"fire",{})
		teams.before_tick()
		bodies[2].position += bodies[2].velocity*Pilot.DT
		teams.after_tick()
		check(reference.kick == shot and flying.kick == shot,"same aim hits both coins on shot %d"%shot)
		check((flying.velocity-motion).is_equal_approx(reference.velocity),"kick retains release momentum")
		var own: Dictionary = teams.state_for(2).orbs[1]
		check(not own.has("offset") and own.position == teams.state_for(1).orbs[1].position,"all pilots see the same world position")
	# Both coins have the same kick and gravity. Their world-space separation
	# must keep growing at the release velocity even if the pilot turns back.
	var still_coin: Dictionary = combat.orbs[0]
	var moving_coin: Dictionary = combat.orbs[1]
	var separation: Vector3 = moving_coin.position-still_coin.position
	bodies[2].velocity = Vector3.BACK*8.
	tick({2:Pilot.BOOST | Pilot.REAR})
	check(bodies[2].boosted and bodies[2].velocity.z < 0,"boost reverses flight during a coin kick")
	tick({2:Pilot.WING},16)
	var expected := separation+motion*(17*Pilot.DT)
	check(bodies[2].deployed and expected.distance_to(moving_coin.position-still_coin.position) < .001,"boost and glide cannot steer the coin")
	combat._ricochet(teams.players[2],moving_coin,moving_coin.position)
	check(moving_coin.velocity.is_equal_approx(motion+Vector3.UP*6),"a later kick uses the original momentum after a reversal")
	return true

func coin_bounce() -> bool:
	duel()
	teams.action(1,"class",{"role":"Rogue","revolver":"Frontier"})
	var wall := test_wall()
	var p: Dictionary = teams.players[1]
	var combat = teams.combat
	p.slot = 1
	p.body.ground = true
	p.body.position.z = 8.
	p.body.velocity = Vector3.FORWARD*90.
	teams.action(1,"ability",{})
	teams.action(1,"charge",{})
	combat_ticks(1)
	p.body.velocity = Vector3.BACK*90.
	combat_ticks(12)
	var disc: Dictionary = combat._owned(p,"Disc")
	check(disc.get("banked",false) and disc.position.z > -11.9 and is_equal_approx(disc.velocity.z,72.) and disc.velocity.y > 0,"release momentum carries the coin into a thin wall after reversal")
	check(not p.shot_seq and teams.state_for(1).me.fan == 2,"a wall bounce leaves the fan charging")
	teams.action(1,"cancel_charge",{})
	p.body.velocity = Vector3.ZERO
	p.body.position.x -= 4. # Strafe to open the bank angle.
	combat_ticks(1)
	var eye: Vector3 = p.start+p.body.eye_offset
	shoot_coin(disc)
	check(disc.kick == 1 and disc.time == combat.DISC_LIFE,"revolver kicks a bounced coin")
	# Drop onto the top face of the same box.
	var watcher: Dictionary = teams.players[2]
	watcher.body.position = Vector3(0,86,-8)
	watcher.flash = 0
	watcher.flash_immunity = 0
	watcher.look = Vector3.FORWARD
	disc.position = Vector3(0,85.05,-12)
	disc.velocity = Vector3.DOWN*6
	disc.history = [disc.position]
	teams.action(1,"charge",{})
	combat_ticks(1)
	var landed: Vector3 = disc.position
	check(p.shot_seq == 1 and not p.salvo and p.charging,"a kicked coin landing during recovery leaves Aim held")
	check(not watcher.flash,"landing a shot coin has no flash")
	check(disc in combat.orbs and disc.velocity == Vector3.ZERO and disc.history.is_empty(),"landing retires shot history")
	check(not combat._owned(p,"Disc") and disc not in combat._cores(),"resting coin is no longer a target")
	p.body.position.x += 3.
	combat_ticks(29)
	check(p.shot_seq == 1 and p.ammo[1] == 6 and not p.salvo and p.charging,"recovery cannot trigger a delayed fan")
	check(teams.state_for(1).orbs[0].position == landed,"landed coin stays at the collision point")
	combat._hitscan(p,eye,eye.direction_to(landed),combat.KITS.Rogue[1],false)
	check(disc.kick == 1 and disc.position == landed,"resting coin stays put when shot")
	disc.time = 1
	combat_ticks(1)
	check(disc not in combat.orbs,"resting coin expires")
	wall.free()
	return true

func shoot_coin(coin: Dictionary, fan := false):
	var eye: Vector3 = bodies[1].position+bodies[1].eye_offset
	var aim := eye.direction_to(coin.position)
	teams.aim(1,atan2(-aim.x,-aim.z),asin(aim.y))
	teams.action(1,"release_charge" if fan else "fire",{})
	combat_ticks(1)

func coin_stack() -> bool:
	duel()
	teams.action(1,"class",{"role":"Rogue","revolver":"Frontier"})
	var p: Dictionary = teams.players[1]
	p.slot = 1
	var wall := test_wall()
	p.body.ground = true
	var combat = teams.combat
	bodies[2].hp = 500
	for i in 4:
		teams.action(1,"ability",{})
		combat_ticks(1)
	check(combat.orbs.size() == 3 and p.coins == 0 and p.disc_cd == 117,"three throws cap without restarting timer")
	combat_ticks(25)
	var first: Dictionary = combat.orbs[0]
	for i in [1,2]:
		check(first.history[i].is_equal_approx(combat.orbs[i].position),"matching throws share the same path at equal age")
	p.body.position.x -= 2.
	for i in 3:
		var selected: Dictionary = combat.orbs[2-i]
		shoot_coin(selected)
		check(combat.orbs.size() == 3 and selected.time == combat.DISC_LIFE,"hit only selected coin")
		check(selected.velocity.is_equal_approx(Vector3(3.75,5,0)),"each coin starts right in the original throw frame")
		combat_ticks(29)
	check(p.ammo[1] == 6 and combat.orbs.size() == 3 and p.coins == 0,"three independent reusable coins refund three shots")
	combat_ticks(2)
	check(p.coins == 1 and p.disc_cd == 120,"one coin after two seconds")
	combat_ticks(240)
	check(p.coins == 3 and not p.disc_cd,"sequential refill stops at three")
	wall.free()
	return true

func coin_paths() -> bool:
	duel()
	teams.action(1,"class",{"role":"Rogue","revolver":"Frontier"})
	var p: Dictionary = teams.players[1]
	p.slot = 1
	p.body.position = Vector3(0,80,0)
	teams.aim(1,.83,.24)
	var right: Vector3 = p.look.cross(Vector3.UP).normalized()
	var kicks := [right*3.75+Vector3.UP*5,-right*3.75+Vector3.UP*5,Vector3.UP*6]
	var path := PackedVector3Array()
	var sideways := 0.
	var drift := 0.
	# Reverse between tosses and stop after the third. Subtract each coin's
	# own release motion to compare all three arcs at matching flight ages.
	var motions := [Vector3.ZERO,Vector3(24,8,-12),Vector3(-24,-8,12)]
	for i in 122:
		if i < 3:
			p.body.velocity = motions[i]
			teams.action(1,"ability",{})
		else:
			p.body.velocity = Vector3.ZERO
			teams.aim(1,-1.7,-.6)
		combat_ticks(1)
		for j in teams.combat.orbs.size():
			var coin: Dictionary = teams.combat.orbs[j]
			var age: int = coin.age
			var point: Vector3 = coin.position-p.body.position-p.body.eye_offset
			point -= motions[j]*(age*Pilot.DT)
			if age <= 30: sideways = maxf(sideways,absf(point.dot(right)))
			if age > path.size(): path.append(point)
			else: drift = maxf(drift,point.distance_to(path[age-1]))
			if age in [30,60,90]:
				teams.combat._ricochet(p,coin,coin.position)
				check(coin.velocity.is_equal_approx(motions[j]+kicks[age/30-1]),"fixed coin kick at tick %d"%age)
	check(teams.combat.orbs.size() == 3 and path.size() == 122,"all three coins complete the kick cycle")
	check(sideways < .001,"coin toss strays %.4f m from the center of aim"%sideways)
	check(drift < .001,"successive coins diverge by %.4f m at matching ages"%drift)
	return true

func coin_timing() -> bool:
	duel()
	teams.action(1,"class",{"role":"Rogue","revolver":"Frontier"})
	var p: Dictionary = teams.players[1]
	var q: Dictionary = teams.players[2]
	var combat = teams.combat
	p.slot = 1
	p.body.position = Vector3(0,80,0)
	q.body.position = Vector3(6,80,-5)
	# Check the arming boundary and longer flights with both trigger modes.
	for age in [3,11,12,89,90]:
		for fan in [false,true]:
			combat.clear_coins(p)
			p.coins = 3
			p.cooldown = 0
			p.ammo[1] = 6
			p.salvo = 0
			q.body.hp = 100
			teams.aim(1,0,.95)
			teams.action(1,"ability",{})
			combat_ticks(age-1)
			if fan: p.charging = combat.FAN_LOAD_TICKS
			combat_ticks(1)
			var coin: Dictionary = combat._owned(p,"Disc")
			if not coin: return false
			var ready: bool = age >= 12
			var label := "tick %d fan=%s"%[age,fan]
			var state: Dictionary = teams.state_for(1)
			check(state.me.disc_active == ready and state.orbs[0].ready == ready and (coin in combat._cores()) == ready,"coin readiness "+label)
			check(coin.history.size() == clampi(age-11,0,7),"only armed positions count "+label)
			var refunds: int = p.refund_seq
			shoot_coin(coin,fan)
			if not ready:
				check(coin.kick == 0 and p.refund_seq == refunds and p.ammo[1] == 5 and q.body.hp == 100,"early shot passes through "+label)
				continue
			p.salvo = 0
			var damage := 35 if fan else 90
			check(coin.kick == (0 if fan else 1) and p.refund_seq == refunds+1 and q.body.hp == 100-damage,"ricochet damage "+label)
			check(p.hit == ("HIT" if fan else "CRIT") and p.hit_multiplier == (1. if fan else 2.) and not p.headshot_seq,"ricochet feedback "+label)
	return true

func coin_angles() -> bool:
	duel()
	teams.action(1,"class",{"role":"Rogue","revolver":"Frontier"})
	var p: Dictionary = teams.players[1]
	var q: Dictionary = teams.players[2]
	var combat = teams.combat
	p.slot = 1
	p.body.position = Vector3(0,80,0)
	q.body.position = Vector3(6,80,-5)
	teams.aim(1,0,PI*.5)
	teams.action(1,"ability",{})
	combat_ticks(15)
	var coin: Dictionary = combat._owned(p,"Disc")
	var eye: Vector3 = p.start+p.body.eye_offset
	var open: Vector3 = coin.position
	check(open.distance_to(eye+Vector3.UP*(open.y-eye.y)) > 1.4 and combat.disc_ready(coin),"vertical toss still peels to the side")
	for fan in [false,true]:
		var refunds: int = p.refund_seq
		combat._hitscan(p,eye,Vector3.UP,combat.KITS.Rogue[1],fan)
		check(p.refund_seq == refunds and q.body.hp == 100,"holding aim straight up misses a real toss")
		# A turn or inherited momentum can put an armed coin straight overhead.
		coin.position = eye+Vector3.UP*3.
		coin.history = [coin.position]
		check(teams.state_for(1).me.disc_active and teams.state_for(1).orbs[0].ready and coin in combat._cores(),"overhead coin is ready for both sides")
		combat._hitscan(p,eye,Vector3.UP,combat.KITS.Rogue[1],fan)
		check(p.refund_seq == refunds+1 and q.body.hp == (65 if fan else 10),"an aimed shot can hit the overhead coin")
		check(teams.state_for(1).me.disc_active and coin.history.is_empty(),"a redirect discards old positions without switching the ring off")
		q.body.hp = 100
		coin.position = open
		coin.history = [open]
	return true

func coin_fan(release_tick := 14, speed := 0.) -> bool:
	# Preloading, charging alongside a toss and inheriting sideways motion.
	duel()
	teams.action(1,"class",{"role":"Rogue","revolver":"Frontier"})
	var p: Dictionary = teams.players[1]
	var q: Dictionary = teams.players[2]
	var combat = teams.combat
	p.slot = 1
	p.body.position = Vector3(0,80,0)
	p.body.velocity = Vector3.RIGHT*speed
	q.body.position = Vector3(6,80,-5)
	q.body.hp = 500
	teams.aim(1,0,0)
	teams.action(1,"charge",{})
	combat_ticks(40-release_tick)
	teams.action(1,"ability",{})
	combat_ticks(release_tick)
	var coin: Dictionary = combat._owned(p,"Disc")
	var eye: Vector3 = p.start+p.body.eye_offset
	var start: Vector3 = coin.position
	var velocity: Vector3 = coin.velocity
	var lifetime: int = coin.time
	for i in 5*combat.FAN_INTERVAL+1:
		var aim := eye.direction_to(coin.position)
		var state: Dictionary = teams.state_for(1)
		var row: Dictionary = state.orbs[0]
		check(state.me.disc_active and row.ready,"blue ring through a tracked fan at tick "+str(coin.age))
		teams.aim(1,atan2(-aim.x,-aim.z),asin(aim.y))
		if i == 0: teams.action(1,"release_charge",{})
		combat_ticks(1)
		if i%combat.FAN_INTERVAL: continue
		var hits := 1+floori(float(i)/combat.FAN_INTERVAL)
		check(p.shot_seq == hits and p.refund_seq == hits and p.ammo[1] == 6,"track and refund fan round "+str(hits))
		check(q.body.hp == 500-35*hits and not p.headshot_seq and p.hit == "HIT","fan redirects for exactly 35 per round "+str(hits))
		check(coin.position.distance_to(start+combat.disc_travel(velocity,i+1)) < .001 and coin.time == lifetime-i-1,"free flight continues through fan round "+str(hits))
		check(not coin.kick and coin.history == [coin.position],"no kick or stale hit position after round "+str(hits))
		check(not p.shot[combat.Shot.HIT] and p.bursts.back().event[2] == "Ricochet","each redirect shows only the coin spark")
	check(not p.salvo and not p.charging and not p.reload,"fan ends after the original six queued rounds")
	check(teams.state_for(1).me.disc_active and teams.state_for(1).orbs[0].ready,"the blue ring stays after the last round")
	return true

func coin_fan_limits() -> bool:
	duel()
	teams.action(1,"class",{"role":"Rogue","revolver":"Frontier"})
	var p: Dictionary = teams.players[1]
	var combat = teams.combat
	var wall := test_wall()
	p.slot = 1
	teams.action(1,"charge",{})
	teams.action(1,"ability",{})
	combat_ticks(55)
	var coin: Dictionary = combat._owned(p,"Disc")
	var eye: Vector3 = p.start+p.body.eye_offset
	# Start a fan while the coin is crossing the old angle threshold.
	var seen := eye.direction_to(coin.previous)
	check(seen.y > sin(deg_to_rad(10.)) and eye.direction_to(coin.position).y < sin(deg_to_rad(10.)),"release as the coin returns to the throw line")
	teams.aim(1,0.,asin(seen.y))
	teams.action(1,"release_charge",{})
	combat_ticks(1)
	check(p.refund_seq == 1 and p.shot[combat.Shot.END] == coin.previous,"the returning coin accepts a fan opener")
	var shared: Dictionary = teams.broadcast_views()
	var mine: Dictionary = teams.state_for(1,{},55,shared).orbs[0]
	var other: Dictionary = teams.state_for(2,{},55,shared).orbs[0]
	check(mine.ready and other.ready and mine.has("previous") and not other.has("previous"),"both sides see readiness but prediction is private")
	teams.aim(1,PI,0.)
	combat_ticks(combat.FAN_INTERVAL)
	check(p.shot_seq == 2 and p.refund_seq == 1 and p.ammo[1] == 5,"looking away misses the next fan round")
	var open: Vector3 = eye+Vector3.FORWARD*5.
	coin.position = eye+Vector3.FORWARD*16.
	coin.history = [coin.position]
	check(not combat._aimed_coin(p,eye,Vector3.FORWARD,eye+Vector3.FORWARD*50.,true),"a wall stops a tracked fan shot")
	coin.position = open
	coin.history = [open]
	check(not combat._aimed_coin(p,eye,Vector3.FORWARD,eye+Vector3.FORWARD*50.,false).is_empty(),"a single shot can also hit on the throw line")
	var second: Dictionary = coin.duplicate(true)
	second.position = eye+Vector3.LEFT*3.
	second.history = [second.position]
	combat.orbs.append(second)
	check(is_same(combat._aimed_coin(p,eye,Vector3.LEFT,eye+Vector3.LEFT*50.,true).get("disc"),second),"the crosshair can switch to another live coin")
	check(combat.disc_ready(coin),"the first coin is still eligible")
	var q: Dictionary = teams.players[2]
	q.start = eye+Vector3.FORWARD*3.-q.body.eye_offset
	check(not combat._aimed_coin(p,eye,Vector3.FORWARD,eye+Vector3.FORWARD*50.,true),"a pilot in front of the coin blocks the fan")
	teams.action(1,"slot_1",{})
	combat_ticks(1)
	check(not p.salvo and combat.disc_ready(coin),"cancelling a fan leaves a live coin shootable")
	wall.free()
	return true

func coin_fan_motion() -> bool:
	duel()
	teams.action(1,"class",{"role":"Rogue","revolver":"Frontier"})
	var p: Dictionary = teams.players[1]
	var combat = teams.combat
	p.slot = 1
	p.body.position = Vector3(0,80,0)
	bodies[2].position = Vector3(6,80,-5)
	teams.aim(1,0,0)
	teams.action(1,"charge",{})
	teams.action(1,"ability",{})
	combat_ticks(39)
	var coin: Dictionary = combat._owned(p,"Disc")
	var before: Vector3 = p.body.position+p.body.eye_offset
	teams.before_tick()
	p.body.position.x += .6
	teams.after_tick()
	# A frame halfway through the turn blends both the eye and the coin.
	var eye: Vector3 = p.body.position+p.body.eye_offset
	var visible: Vector3 = coin.previous.lerp(coin.position,.5)
	var aim := before.lerp(eye,.5).direction_to(visible)
	check(not combat._aimed_coin(p,eye+Vector3.RIGHT*5.,aim,eye+Vector3.RIGHT*5.+aim*50.,true),"a large correction cannot bridge a gap to the old camera")
	teams.aim(1,atan2(-aim.x,-aim.z),asin(aim.y))
	teams.action(1,"release_charge",{})
	combat_ticks(1)
	check(p.refund_seq == 1 and p.shot[combat.Shot.END].is_equal_approx(visible),"fan hits the displayed coin between two moving camera positions")
	return true

func coin_shots() -> bool:
	duel()
	teams.action(1,"class",{"role":"Rogue","revolver":"Frontier"})
	var p: Dictionary = teams.players[1]
	p.slot = 1
	var wall := test_wall()
	var combat = teams.combat
	var q: Dictionary = teams.players[2]
	q.body.ground = true
	q.body.velocity = Vector3.ZERO
	teams.action(1,"ability",{})
	combat_ticks(1)
	var disc: Dictionary = combat._owned(p,"Disc")
	check(not disc.is_empty() and p.disc_cd == 120 and p.coins == 2,"toss starts recharge")
	if not disc: return false
	var start: Vector3 = disc.position
	p.body.ground = true
	combat_ticks(28)
	check(combat.orbs.size() == 1 and disc.position.y > start.y+1.,"coin rises")
	shoot_coin(disc)
	check(p.disc_used and combat.orbs.size() == 1 and p.ammo[1] == 6,"shot keeps coin in play and returns the round")
	check(disc.time == combat.DISC_LIFE and disc.velocity.y > 0 and disc.history == [disc.position],"jump retains only the fresh arc")
	check(q.alive and q.body.hp == 10 and p.kills == 0,"first coin shot leaves a full-health pilot at 10 HP")
	check(p.receipts.any(func(r): return r.event[3] and r.event[2] == 90 and r.event[5] == 2.),"coin hit reports a 90 damage crit")
	check(p.hit == "CRIT" and q.received == "CRIT" and not p.headshot_seq,"both pilots get crit feedback without a direct headshot")
	var first: Vector3 = disc.velocity
	combat_ticks(23)
	teams.action(1,"fire",{})
	combat_ticks(1)
	check(p.ammo[1] == 6 and p.cooldown == 6,"revolver cannot repeat at the old 24 tick boundary")
	combat_ticks(5)
	shoot_coin(disc)
	check(p.ammo[1] == 6 and p.coins == 2 and disc.time == combat.DISC_LIFE,"second shot reuses the same coin")
	check(disc.velocity.is_equal_approx(Vector3(-3.75,5,0)) and disc.hp == combat.DISC_HP,"second kick goes left without damaging the coin")
	check(not q.alive and p.kills == 1 and p.amount == 90,"second coin shot eliminates the same pilot")
	check(q.has("death") and q.death.critical and q.death.multiplier == 2.,"coin elimination preserves the crit")
	combat_ticks(29)
	shoot_coin(disc)
	check(disc.velocity == Vector3.UP*6 and p.ammo[1] == 6,"third kick rises vertically and refunds the round")
	teams.aim(1,PI/2,0)
	check(disc.age == 90 and disc.time > 0,"kicks preserve total airtime")
	teams._spawn(q)
	q.body.position = Vector3(3,80,-6)
	p.body.position.x -= 1.5 # Track across the last vertical kick.
	combat_ticks(29)
	shoot_coin(disc)
	check(disc.velocity.is_equal_approx(first),"fourth kick repeats the first after turning")
	check(q.body.hp == 10 and p.hit == "CRIT" and p.hit_multiplier == 2. and not p.headshot_seq,"longer airtime keeps the same 90 damage crit")
	combat_ticks(combat.DISC_LIFE)
	check(combat.orbs.is_empty(),"unattended coin expires")
	wall.free()
	return true

func coin_targeting() -> bool:
	duel()
	enter(3)
	enter(4)
	teams.action(1,"class",{"role":"Rogue","revolver":"Frontier"})
	var wall := test_wall()
	var combat = teams.combat
	var p: Dictionary = teams.players[1]
	p.slot = 1
	var near: Dictionary = teams.players[2]
	var far: Dictionary = teams.players[3]
	var ally: Dictionary = teams.players[4]
	far.team = near.team
	ally.team = p.team
	p.body.ground = true
	ally.body.position = Vector3(1,80,-3)
	far.body.position = Vector3(14,80,-6)
	near.body.position = Vector3(0,80,-13)
	teams.action(1,"ability",{})
	combat_ticks(30)
	var disc: Dictionary = combat._owned(p,"Disc")
	var aim: Vector3 = disc.position-p.start-p.body.eye_offset
	teams.action(1,"charge",{})
	combat_ticks(1)
	p.charging = combat.FAN_LOAD_TICKS
	teams.aim(1,atan2(-aim.x,-aim.z),asin(aim.normalized().y))
	teams.action(1,"release_charge",{})
	combat_ticks(1)
	check(far.alive and far.body.hp == 65 and p.amount == 35,"fan ricochet deals 35 damage")
	check(p.hit == "HIT" and p.hit_multiplier == 1. and not p.headshot_seq,"fan ricochet is a regular hit")
	check(near.body.hp == 100 and ally.body.hp == 100,"ricochet skips cover and allies")
	check(p.ammo[1] == 6 and p.salvo == 1 and teams.state_for(1).me.refund_seq == 1,"fan refunds the shot without extending the burst")
	check(teams.state_for(1).me.fanning,"fan animates hammer")
	p.salvo = 0
	wall.free()
	near.body.position = Vector3(4,80,-6)
	near.body.velocity = Vector3.LEFT*15.
	combat_ticks(combat.FAN_INTERVAL)
	check(not teams.state_for(1).me.fanning and teams.state_for(1).me.refund_fan,"late fan confirmation skips the reload slide")
	combat_ticks(15-combat.FAN_INTERVAL)
	var hit: Dictionary = combat._ricochet(p,disc,disc.position)
	check(hit.get("player") == near,"nearest visible enemy wins even while moving")
	near.body.position = Vector3(70,80,0)
	far.body.position = Vector3(-70,80,0)
	combat_ticks(15)
	check(not combat._ricochet(p,disc,disc.position),"no target beyond coin range")
	check(disc.velocity.y > 0 and disc.time == combat.DISC_LIFE,"coin jumps even without a target")
	return true

func coin_range() -> bool:
	duel()
	teams.action(1,"class",{"role":"Rogue","revolver":"Frontier"})
	var p: Dictionary = teams.players[1]
	var q: Dictionary = teams.players[2]
	p.slot = 1
	p.body.ground = true
	p.body.position = Vector3(0,80,0)
	teams.aim(1,0,0)
	var combat = teams.combat
	for distance in [27.99,28.01]:
		teams.action(1,"ability",{})
		combat_ticks(30)
		var disc: Dictionary = combat._owned(p,"Disc")
		# Put the shooter and coin on opposite sides of the range threshold.
		var direction := Vector3.FORWARD if distance < 28. else Vector3.BACK
		q.start = disc.position + direction*distance - Pilot.Utility.head_center(Vector3.ZERO,q.body)
		var hit: Dictionary = combat._ricochet(p,disc,disc.position)
		check(hit.has("player") == (distance < 28.),"coin radius at %.2f m"%distance)
		combat.clear_coins(p)
	q.body.position = Vector3(0,80,-80)
	teams.aim(1,0,-.007)
	teams.action(1,"fire",{})
	combat_ticks(1)
	check(q.body.hp == 55,"direct revolver deals 45 at 80 m")
	teams.action(1,"ability",{})
	combat_ticks(12)
	var coin: Dictionary = combat._owned(p,"Disc")
	var eye: Vector3 = p.start+p.body.eye_offset
	for offset in [.121,.119]:
		coin.position = eye+Vector3.FORWARD*5.+Vector3.RIGHT*offset
		coin.history = [coin.position]
		check(Pilot.Utility.core_contact(eye,eye+Vector3.FORWARD*10.,coin).is_finite() == (offset < .12),"enemy coin hit boundary at %.3f m"%offset)
		var fan: Dictionary = combat._aimed_coin(p,eye,Vector3.FORWARD,eye+Vector3.FORWARD*10.,true)
		check(not fan.is_empty() == (offset < .12),"fan hit boundary at %.3f m"%offset)
		combat._hitscan(p,eye,Vector3.FORWARD,combat.KITS.Rogue[1],false)
		check(coin.history.is_empty() == (offset < .12),"coin hit boundary at %.3f m"%offset)
	check(p.refund_seq == 1 and p.ammo[1] == 6,"only a live coin hit refunds without a target")
	p.ammo[1] = 1
	p.cooldown = 0
	coin.position = eye+Vector3.FORWARD*5.
	coin.history = [coin.position]
	teams.aim(1,0,0)
	teams.action(1,"fire",{})
	combat_ticks(1)
	check(p.ammo[1] == 1 and not p.reload and p.refund_seq == 2 and not teams.state_for(1).me.refund_fan,"last single round returns without automatic reload")
	return true

func fan_fire() -> bool:
	duel()
	teams.action(1,"class",{"role":"Rogue","revolver":"Frontier"})
	var p: Dictionary = teams.players[1]
	p.slot = 1
	var wall := test_wall()
	teams.action(1,"charge",{})
	combat_ticks(40)
	check(teams.state_for(1).me.fan == 6 and p.ammo[1] == 6,"hold queues the cylinder without firing")
	teams.action(1,"release_charge",{})
	combat_ticks(1)
	check(p.ammo[1] == 5 and p.salvo == 5,"first fan round on release")
	var previous := Vector3.FORWARD
	for i in 6:
		if i: combat_ticks(5)
		var direction: Vector3 = p.shot[1].direction_to(p.shot[2])
		var angle := direction.angle_to(Vector3.FORWARD)
		check(angle>0 and angle<=deg_to_rad(1.) and not direction.is_equal_approx(previous),"small independent fan deviation "+str(i))
		previous = direction
		if i==4:
			check(p.ammo[1] == 1 and p.shot_seq == 5,"five ticks per fan round")
	check(p.shot_seq == 6 and not p.ammo[1] and p.reload == 90,"empty cylinder auto reloads")
	combat_ticks(90)
	check(p.ammo[1] == 6 and not p.reload,"reload restores six rounds")
	for count in [6,1]:
		p.ammo[1] = count
		teams.action(1,"charge",{})
		combat_ticks(40 if count==1 else 1)
		teams.action(1,"release_charge",{})
		combat_ticks(1)
		check(p.ammo[1]==count-1 and not p.salvo and p.shot[1].direction_to(p.shot[2]).is_equal_approx(Vector3.FORWARD),"single charged round is exact")
		combat_ticks(25)
	wall.free()
	return true

func respawn_deployables() -> bool:
	duel()
	enter(3)
	var wall := test_wall()
	var hacker: Dictionary = teams.players[1]
	var rogue: Dictionary = teams.players[3]
	teams.action(3,"class",{"role":"Rogue","revolver":"Frontier"})
	rogue.team = hacker.team
	rogue.slot = 1
	rogue.body.position = Vector3(-3,80,0)
	teams.aim(3,0,0)
	teams.action(1,"ability",{})
	teams.action(1,"fire",{})
	teams.action(3,"ability",{})
	combat_ticks(20)
	check(teams.state_for(2).scanned and teams.state_for(3).me.disc_active,"teammates have active deployables")
	var beacon_cd: int = hacker.beacon_cd
	teams._spawn(hacker)
	check(teams.combat.beacons.is_empty() and not teams.state_for(2).scanned,"Hacker respawn clears beacon and scan")
	check(hacker.beacon_cd == beacon_cd and teams.state_for(3).me.disc_active,"respawn preserves cooldown and teammate disc")
	var disc_cd: int = rogue.disc_cd
	teams._spawn(rogue)
	check(teams.combat.orbs.is_empty() and not teams.state_for(3).me.disc_active,"Rogue respawn clears disc and marker")
	check(rogue.disc_cd == disc_cd,"Rogue respawn preserves cooldown")
	wall.free()
	return true

func shot_counts() -> bool:
	duel()
	var p: Dictionary = teams.players[1]
	p.slot = 1
	bodies[1].position = Vector3(0,80,0)
	bodies[1].ground = true
	bodies[2].position = Vector3(0,80,-8)
	teams.aim(1,0,-.07)
	for row in [[1,82,25,6],[24,111,42.5,3.16],[48,140,60,.32]]:
		p.cooldown = 0
		teams.action(1,"charge",{})
		combat_ticks(row[0])
		teams.action(1,"release_charge",{})
		combat_ticks(1)
		check(teams.combat.orbs.size() == 10 and bodies[2].hp == 100,"ten projectiles before impact")
		for orb in teams.combat.orbs:
			check(is_equal_approx(orb.velocity.length(),float(row[1])) and is_equal_approx(orb.remaining,float(row[2])),"speed and range")
			check(rad_to_deg(orb.velocity.angle_to(p.look)) <= row[3]+.01,"spread limit")
		combat_ticks(30)
		check(bodies[2].hp <= 46 and bodies[2].hp >= 10,"at least six centered hits at eight metres")
		bodies[2].hp = 100
	check(p.ammo[1] == 3,"one shell per volley")
	return true

func projectile_parry() -> bool:
	duel()
	teams.action(2,"class",{"role":"Rogue"})
	var p: Dictionary = teams.players[1]
	var q: Dictionary = teams.players[2]
	var combat = teams.combat
	p.body.position = Vector3(0,80,0)
	p.body.deployed = true
	q.body.position = Vector3(0,80,-6)
	teams.aim(2,PI,-.1)
	teams.action(2,"guard",{})
	combat_ticks(1)
	combat._hitscan(p,p.start+p.body.eye_offset,Vector3.FORWARD,combat.KITS.Rogue[1],false)
	check(q.body.hp == 100 and p.body.hp == 55 and q.amount == 45,"reflected precision shot credited to defender")
	p.body.hp = 100
	combat._tool_blast(p,{"target":q.body,"direction":Vector3.FORWARD,"push":1.})
	check(combat.orbs.size() == 1 and combat.orbs[0].kind == "Rocket" and combat.orbs[0].owner == 2,"parry redirects rocket")
	combat_ticks(4)
	check(p.body.hp == 10 and q.body.hp < 100,"returned rocket hits attacker and splash bypasses guard")
	teams.action(2,"unguard",{})
	combat_ticks(1)
	teams.action(2,"guard",{})
	combat_ticks(1)
	check(q.reflect and q.guard_meter == 55,"a quick re-raise reflects immediately without resetting the meter")
	return true

func reflect_gap() -> bool:
	duel()
	teams.action(1,"class",{"role":"Rogue"})
	var p: Dictionary = teams.players[1]
	var q: Dictionary = teams.players[2]
	p.body.position = Vector3(0,80,0)
	q.body.position = Vector3(0,80,-4)
	teams.aim(1,0,0)
	teams.action(1,"guard",{})
	combat_ticks(60)
	check(p.reflect and p.blocking and p.guard_meter == 0,"the last unit reflects through tick 60")
	combat_ticks(60)
	check(not p.reflect and p.blocking and not p.guard_meter,"held guard stays up without automatic reflection")
	teams.action(1,"unguard",{})
	combat_ticks(15)
	check(not p.blocking and teams.state_for(1).me.guard_meter == .25,"lowering the katana restores a quarter meter in a quarter second")
	teams.action(1,"guard",{})
	combat_ticks(15)
	check(p.reflect and not p.guard_meter,"a partial meter buys exactly its remaining time")
	combat_ticks(1)
	check(not p.reflect and p.blocking,"reflect ends when the partial refill runs out")
	teams.action(1,"slot_2",{})
	combat_ticks(72)
	check(not p.guard_held and not p.blocking and p.guard_meter == 60,"stowing lowers guard and regeneration stops at full")
	teams.action(1,"slot_1",{})
	combat_ticks(12)
	teams.action(1,"guard",{})
	teams.action(1,"ability1",{})
	combat_ticks(1)
	check(p.reflect and not p.dash and p.charges == 3,"raising a powered guard prevents a simultaneous dash")
	teams.action(1,"unguard",{})
	teams.action(1,"ability1",{})
	combat_ticks(1)
	check(not p.blocking and p.dash and p.charges == 2,"releasing guard allows a dash on the same tick")
	return true

func twin_fang() -> bool:
	duel()
	var p: Dictionary = teams.players[1]
	var q: Dictionary = teams.players[2]
	p.body.position = Vector3(0,80,0)
	q.body.position = Vector3(0,80,-4)
	teams.aim(1,0,0)
	teams.action(1,"class",{"role":"Rogue","katana":"Twin Fang"})
	combat_ticks(25)
	enter(3)
	enter(4)
	bodies[3].position = Vector3(0,80,-2)
	bodies[4].position = Vector3(1,80,-5)
	var delay: int = teams.combat.TWIN_FANG.delay
	check(delay == 10 and delay < teams.combat.KITS.Rogue[0].delay,"Twin Fang strikes six times per second, faster than the katana")
	q.body.velocity = Vector3(49,-25,13)
	teams.action(1,"guard",{})
	teams.action(1,"fire",{})
	combat_ticks(1)
	check(p.blocking and p.catching and not p.swing and q.body.hp == 100,"guard takes priority over simultaneous Fire")
	teams.action(1,"unguard",{})
	teams.action(1,"fire",{})
	combat_ticks(1)
	check(not p.blocking and q.body.hp == 55 and q.get("last_damage_kind") == "Twin Fang","release to strike immediately for 45")
	check(q.body.velocity == Vector3(49,-25,13),"alternating strikes leave both pilots free to move")
	check(bodies[3].hp == 100 and bodies[4].hp == 100,"only the nearest enemy is struck")
	check(p.bursts and p.bursts.back().event[teams.combat.Burst.KIND] == "Fang strike","one strike cue per attack")
	var first_cut: int = p.cut
	for i in delay-1:
		teams.action(1,"fire",{})
		combat_ticks(1)
	check(q.body.hp == 55 and p.cut == first_cut,"no extra hits during recovery")
	teams.action(1,"fire",{})
	combat_ticks(1)
	check(q.body.hp == 10 and p.cut != first_cut and teams.state_for(1).me.blade.get("cut") == p.cut,"next strike alternates blades on the first ready tick")
	combat_ticks(delay)
	check(q.body.hp == 10 and not p.swing and not teams.combat.orbs,"release stops the chain without a katana wave")
	teams.combat.beacons.append({"owner":2,"team":q.team,"created":teams.combat.combat_tick,"discovery":{},"position":Vector3(0,80,-3),"hp":45})
	teams.action(1,"fire",{})
	combat_ticks(delay)
	check(teams.combat.beacons.is_empty() and q.body.hp == 10,"a closer beacon takes the strike instead of the pilot")
	q.body.position = Vector3(0,80,-7.1)
	bodies[4].position = Vector3(4,80,-3)
	teams.action(1,"fire",{})
	combat_ticks(delay)
	check(q.body.hp == 10 and bodies[4].hp == 100,"rapid melee misses distant targets and targets outside the forward cone")
	Pilot.Utility.step(p.body,Pilot.USE_TOOL,Vector3.FORWARD)
	check(not p.body.hook_flying and not p.body.tethered,"the blades cannot launch a hook")
	Pilot.Utility.step(p.body,Pilot.UTILITY|Pilot.USE_TOOL,Vector3.FORWARD)
	check(p.body.tool_equipped and p.body.hook_flying,"slot three still launches the independent grapple")
	Pilot.Utility.step(p.body,Pilot.UTILITY|Pilot.RELEASE_TOOL,Vector3.FORWARD)
	check(not p.body.hook_flying and not p.body.tethered,"slot three releases the line")
	return true

func fang_duel():
	duel()
	teams.action(1,"class",{"role":"Rogue","katana":"Twin Fang"})
	teams.action(2,"class",{"role":"Rogue","revolver":"Frontier"})
	teams.players[2].slot = 1
	bodies[1].position = Vector3(0,80,0)
	bodies[2].position = Vector3(0,80,-6)
	teams.aim(1,0,0)
	teams.aim(2,PI,0)
	combat_ticks(24)

func vault_floor() -> StaticBody3D:
	var floor_body := test_wall()
	floor_body.get_child(0).shape.size = Vector3(20,.2,60)
	floor_body.position.y = 78.999
	floor_body.force_update_transform()
	return floor_body

func vault_cut() -> bool:
	fang_duel()
	var platform := vault_floor()
	var p: Dictionary = teams.players[1]
	var q: Dictionary = teams.players[2]
	var origin: Vector3 = p.body.position
	q.body.position = origin+Vector3.FORWARD*10.
	check(teams.action(1,"ability",{"x":"left"}) == "Invalid direction","only integer steering is accepted")
	teams.action(1,"ability",{"x":-100})
	tick()
	var info: Dictionary = teams.state_for(1).me
	check(info.charges == 2 and info.recharge == 2. and p.body.vault_ticks == 29,"a half-second vault spends one charge and starts regenerating")
	check(teams.state_for(2).players[1].blade.vault == p.body.vault_ticks and not p.body.tethered,"opponents see an untethered vault")
	var replay := Pilot.new()
	root.add_child(replay)
	replay.restore(p.body.snapshot())
	for i in Pilot.VAULT_TICKS-1:
		if i == 3:
			teams.action(1,"ability",{"x":100})
			teams.action(1,"fire",{})
		tick()
		replay.step([0.,0.,Vector2.ZERO,0])
		if i+2 == Pilot.VAULT_TICKS/2:
			check(p.body.position.distance_to(origin+Vector3(-3,3.5,-10)) < .01,"left vault clears the opponent at the apex")
			check(q.body.hp == 40 and q.last_damage_kind == "Vaulting Cut","crossing delivers one 60 damage cut")
	check(replay.position.distance_to(p.body.position)<.001 and replay.velocity==p.body.velocity,"guest replay reproduces the arc and exit speed")
	replay.free()
	platform.free()
	check(p.body.position.distance_to(origin+Vector3.FORWARD*20.)<.01 and p.body.velocity == Vector3.FORWARD*40.,"clear exit carries momentum")
	check(q.body.hp == 40 and not p.vault and not p.body.vault_ticks and p.charges == 2,"a mid-vault press cannot double hit or spend a charge")
	p.body.velocity = Vector3.FORWARD*52.
	q.body.position = Vector3(30,80,30)
	teams.action(1,"ability",{"x":50})
	tick({},15)
	check(p.charges == 1 and p.body.position.x > 2.99 and p.body.velocity.z == -52. and not p.ready_target,"the next vault starts immediately and preserves faster flight speed")
	tick({},15)
	teams.action(1,"ability",{})
	tick({},30)
	info = teams.state_for(1).me
	check(not info.charges and p.recharge == 31 and not p.vault,"three consecutive vaults share the original recharge clock")
	teams.action(1,"ability",{})
	tick()
	check(not p.vault and not p.charges and p.recharge == 30,"a fourth press without a charge does nothing")
	check(preload("res://hud.gd").rogue_recharge_label(teams.state_for(1).me) == "+1  0.5s","Vaulting Cut shows the next charge")
	combat_ticks(29)
	check(not p.charges and p.recharge == 1,"no early refill")
	combat_ticks(1)
	check(p.charges == 1 and p.recharge == 120,"first charge returns exactly two seconds after takeoff")
	combat_ticks(120)
	check(p.charges == 2 and p.recharge == 120,"one charge returns at a time")
	combat_ticks(121)
	check(p.charges == 3 and not p.recharge,"recharge stops at three")
	teams.action(1,"ability",{})
	tick()
	teams.action(1,"slot_2",{})
	tick()
	check(not p.body.fang_drawn and not p.body.vault_ticks and not p.vault and p.charges == 2,"switching weapons cancels the arc without a refund")
	return true

func vault_cover() -> bool:
	fang_duel()
	var p: Dictionary = teams.players[1]
	bodies[2].position = p.body.position+Vector3.FORWARD*10.
	teams.action(1,"ability",{})
	tick({},Pilot.VAULT_TICKS)
	check(bodies[2].position.y < 77. and bodies[2].hp == 100,"an opponent falling below blade reach escapes the cut")
	var wall := test_wall()
	p.body.position.z = -8.
	bodies[2].position = Vector3(0,80,-14)
	teams.action(1,"ability",{})
	tick({},12)
	check(p.body.position.z > -12. and not p.body.vault_ticks and bodies[2].hp == 100,"a solid wall stops the arc and the blade")
	wall.free()
	teams.action(1,"settings",{"abilities":false})
	var charges: int = p.charges
	teams.action(1,"ability",{})
	teams.action(1,"guard",{})
	tick()
	check(p.charges == charges and not p.blocking and not p.catching and not p.body.vault_ticks,"no vault or catch when abilities are disabled")
	return true

func vault_landing() -> bool:
	fang_duel()
	var p: Dictionary = teams.players[1]
	var floor_body := vault_floor()
	var pillar := test_wall()
	pillar.get_child(0).shape.size = Vector3(1.,10.,1.)
	pillar.position = Vector3(-1.5,80,-10.)
	pillar.force_update_transform()
	bodies[2].position = Vector3(0,80,-10.)
	p.body.ground = true
	teams.action(1,"ability",{"x":-100})
	tick({},Pilot.VAULT_TICKS)
	check(p.body.ground and p.body.position.z < -19.9 and p.body.velocity.z < -39.9,"vault curves around a narrow pillar and carries speed onto level ground")
	check(bodies[2].hp == 100,"the crossing blade cannot reach through the pillar")
	tick()
	check(is_equal_approx(p.body.velocity.z,-40.+Pilot.GROUND_ACCEL*Pilot.DT),"landing brakes at the normal ground rate")
	pillar.free()
	floor_body.free()
	return true

func fang_catch() -> bool:
	fang_duel()
	var p: Dictionary = teams.players[1]
	var q: Dictionary = teams.players[2]
	var combat = teams.combat
	var direction: Vector3 = (q.body.position+q.body.eye_offset).direction_to(p.body.position)
	q.look = direction
	teams.action(1,"guard",{})
	combat_ticks(39)
	var shown: Dictionary = teams.state_for(2).players[1].blade
	check(p.guard_meter == 21 and shown.guard and shown["catch"],"opponents see guards held beyond half a second")
	teams.action(2,"fire",{})
	combat_ticks(1)
	check(p.primed and p.catching and p.body.hp == 100 and q.body.hp == 100,"catch absorbs the first incoming shot without reflecting")
	check(p.blocking and not p.reflect and teams.state_for(2).players[1].blade.primed,"caught charge is visible to both sides")
	var first_cue: int = p.burst_seq
	combat._hitscan(q,q.start+q.body.eye_offset,direction,combat.KITS.Rogue[1],false)
	check(p.body.hp == 100 and p.primed and p.guard_meter == 20,"a second catch neither drains extra meter nor stacks bonus blades")
	check(p.burst_seq == first_cue,"simultaneous rounds share one catch cue")
	combat_ticks(1)
	combat._hitscan(q,q.start+q.body.eye_offset,direction,combat.KITS.Rogue[1],false)
	check(p.body.hp == 100 and p.burst_seq == first_cue+1,"another powered tick can catch a fresh round")
	teams.action(1,"ability",{"x":100})
	tick()
	check(not p.primed and not p.blocking and not p.catching and teams.state_for(1).me.blade.double,"vault lowers guard and spends exactly one stored catch")
	tick({},10)
	check(not q.alive and q.death.cause == "Vaulting Cut" and q.death.overkill == 5,"a 60 cut plus a 45 second blade defeats a full-health opponent")
	teams._spawn(p)
	check(not p.primed and not p.guard_held and not p.vault and not p.body.vault_ticks and p.guard_meter == 60,"respawn resets guard, stored power and motion")
	return true

func catch_projectiles() -> bool:
	fang_duel()
	var p: Dictionary = teams.players[1]
	var q: Dictionary = teams.players[2]
	var combat = teams.combat
	teams.action(1,"guard",{})
	combat_ticks(1)
	check(p.catching and p.guard_meter == 59 and teams.state_for(1).me.guard_meter == 59./60.,"raising guard spends one tick")
	var eye: Vector3 = p.start+Vector3.BACK*3.
	combat._hitscan(q,eye,Vector3.FORWARD,combat.KITS.Rogue[1],false)
	check(p.body.hp == 55 and not p.primed and p.catching,"a shot from behind bypasses catch")
	combat_ticks(59)
	check(p.catching and not p.guard_meter,"catch is still live on the last powered tick")
	combat_ticks(30)
	check(p.blocking and not p.catching and not p.guard_meter,"guard can be held empty without recharging")
	var from: Vector3 = q.start+q.body.eye_offset
	combat._hitscan(q,from,from.direction_to(p.start),combat.KITS.Rogue[1],false)
	check(p.body.hp == 32.5 and not p.primed,"empty guard halves frontal damage without storing a charge")
	teams.action(1,"unguard",{})
	combat_ticks(1)
	check(not p.blocking and not p.catching and p.guard_meter == 1,"lowering the crossed blades starts recharging immediately")
	teams.action(1,"guard",{})
	combat._launch(q,"Shell",p.start+Vector3.FORWARD,Vector3.BACK*90.,120)
	combat_ticks(1)
	check(p.primed and p.body.hp == 32.5 and not combat.orbs and not p.guard_meter,"one regenerated tick can absorb a shell with no splash or reflection")
	teams.action(1,"unguard",{})
	combat_ticks(10)
	check(p.primed and p.guard_meter == 10 and not p.blocking,"a lowered guard keeps the bonus cut")
	teams.action(1,"guard",{})
	combat_ticks(1)
	check(p.catching and p.primed and p.guard_meter == 9,"guard can be raised again while primed")
	teams.action(1,"class",{"role":"Rogue","katana":"Katana"})
	check(not p.primed and not p.catching and not p.guard_held and p.guard_meter == 9,"swapping blades clears the catch without refilling the meter")
	teams.action(1,"guard",{})
	combat_ticks(1)
	check(p.reflect and p.guard_meter == 8,"the katana spends the same meter")
	teams.action(1,"class",{"role":"Operator"})
	check(not p.blocking and not p.reflect,"changing class lowers guard")
	return true

func demolisher() -> bool:
	duel()
	var p: Dictionary = teams.players[1]
	var q: Dictionary = teams.players[2]
	var combat = teams.combat
	p.loadout.launcher = "Demolisher"
	teams.action(1,"class",{"role":"Operator"})
	p.body.position = Vector3(0,80,0)
	q.body.position = Vector3(0,80,-12)
	teams.aim(1,0,-.055)
	q.body.ground = true
	teams.action(1,"fire",{})
	combat_ticks(16)
	check(p.ammo[0]==4 and q.body.hp == 45 and not p.ready_target,"fresh direct grenade deals 55 with no missile lock")
	q.body.hp = 100
	q.body.ground = false
	teams.action(1,"fire",{})
	combat_ticks(16)
	check(teams.state_for(1).me.airshot_hit and q.death.cause == "Demolisher","airshot doubles direct grenade damage")
	teams.action(1,"sandbox",{})
	p.body.position = Vector3(0,80,0)
	q.body.position = Vector3(0,80,-12)
	var floor_body := StaticBody3D.new()
	var surface := CollisionShape3D.new()
	surface.shape = BoxShape3D.new()
	surface.shape.size = Vector3(80,.2,80)
	floor_body.add_child(surface)
	floor_body.position = Vector3(0,78.9,-12)
	root.add_child(floor_body)
	q.body.position.x = 7.
	teams.aim(1,0,-.2)
	teams.action(1,"fire",{})
	combat_ticks(16)
	var pill: Dictionary = combat._owned(p,"Grenade")
	check(pill.get("landed",false) and q.body.hp==100,"roller loses direct contact damage")
	if not pill:
		floor_body.free()
		return false
	var landing: Vector3 = pill.position
	combat_ticks(6)
	check(pill.position.z < landing.z and pill.time > 0,"grenade continues rolling before detonation")
	combat_ticks(pill.time-1)
	check(q.body.hp == 100,"fuse cannot explode early")
	q.body.position = pill.position+Vector3.UP
	combat_ticks(1)
	check(q.body.hp >= 75 and q.body.hp < 100 and not combat.orbs,"spent grenade has weaker timed splash")
	q.body.position = p.body.position+Vector3.RIGHT*16.
	q.body.hp = 100
	combat_ticks(1)
	combat.Demolisher.explode(combat,p,{"position":p.start,"landed":false},{})
	check(q.body.hp < 100 and q.body.hp > 90,"grenade splash extends past the 15 m rocket radius")
	floor_body.free()
	teams.action(1,"sandbox",{})
	p.body.position = Vector3(0,80,0)
	q.body.position = Vector3(30,80,0)
	teams.aim(1,0,0)
	check(teams.state_for(1).me.capacity == 5 and p.ammo[0] == 5,"five grenades in a full drum")
	for i in 5:
		teams.action(1,"fire",{})
		combat_ticks(1)
		check(p.ammo[0] == 4-i and not p.cooldown and combat.orbs.size() == i+1,"consecutive grenade "+str(i+1))
	check(p.reload == combat.Demolisher.GUN.reload,"the fifth shot starts the drum reload")
	teams.action(1,"fire",{})
	combat_ticks(1)
	check(not p.ammo[0] and combat.orbs.size() == 5,"no sixth grenade before reloading")
	combat_ticks(p.reload)
	check(p.ammo[0] == 5 and not p.reload,"reload restores the five-round drum")
	var previous: int = combat.orbs.size()
	for i in 7:
		teams.aim(1,.2*i,0.)
		teams.action(1,"fire",{})
	combat_ticks(1)
	check(p.ammo[0] == 0 and p.reload and combat.orbs.size() == previous+5,"presses delivered together consume at most one drum")
	for i in 5:
		var travel: Vector3 = combat.orbs[previous+i].velocity
		check(travel.slide(Vector3.UP).normalized().is_equal_approx(Vector3.FORWARD.rotated(Vector3.UP,.2*i)),"preserve batched grenade aim "+str(i+1))
	combat_ticks(p.reload+1)
	check(p.ammo[0] == 5,"excess presses never spill into a fresh drum")
	return true

func mine_lane() -> StaticBody3D:
	duel()
	enter(3)
	teams.action(1,"class",{"role":"Operator","launcher":"Demolisher"})
	bodies[1].position = Vector3(0,80,0)
	bodies[2].position = Vector3(18,80,-12)
	bodies[3].position = Vector3(-18,80,-12)
	teams.aim(1,0.,-.12)
	var floor_body := StaticBody3D.new()
	var surface := CollisionShape3D.new()
	surface.shape = BoxShape3D.new()
	surface.shape.size = Vector3(100,.2,100)
	floor_body.add_child(surface)
	floor_body.position = Vector3(0,78.9,-12)
	root.add_child(floor_body)
	return floor_body

func mine_triggers() -> bool:
	var floor_body := mine_lane()
	var combat = teams.combat
	var p: Dictionary = teams.players[1]
	var q: Dictionary = teams.players[2]
	teams.action(1,"charge",{})
	teams.action(1,"release_charge",{})
	combat_ticks(1)
	var mine: Dictionary = combat._owned(p,"Mine")
	check(mine and not mine.landed and p.ammo[0] == 5 and not p.missile,"same-tick tap launches directly without spending a grenade")
	check(teams.state_for(1).me.cd1 == 2. and teams.state_for(1).me.mine_count == 1,"a launched mine has its own cooldown and count")
	for i in 30:
		if mine.landed: break
		combat_ticks(1)
	check(mine.landed and mine.arm == 30 and is_equal_approx(mine.position.y,79.15),"mine settles on the floor before arming")
	var at: Vector3 = mine.position
	q.body.position = at+Vector3.UP
	combat_ticks(29)
	check(mine.hp == 20 and q.body.hp == 100 and not teams.state_for(2).orbs[0].armed,"cannot trigger during the first half-second")
	q.body.position += Vector3.RIGHT*4.
	bodies[3].position = at+Vector3.UP
	combat_ticks(1)
	var other: Dictionary = teams.state_for(2).orbs[0]
	check(other.armed and not other.own and other.normal == Vector3.UP and teams.state_for(1).orbs[0].own,"all pilots see the armed mine and only its owner sees ownership")
	combat_ticks(p.mine_cd-2)
	teams.action(1,"ability",{})
	combat_ticks(1)
	check(combat.orbs.size() == 1 and p.mine_cd == 1 and mine.position == at,"friendly pilots cannot trigger, and a tap one tick early cannot replace a mine")
	q.body.position.x -= 1.
	combat_ticks(1)
	check(not combat.orbs and q.body.hp == 30 and q.last_damage_kind == "Proximity Mine","an enemy entering the 3.5 m radius detonates once for 70 damage")
	check(q.body.velocity.x > 0. and bodies[3].hp == 100 and p.body.hp == 100,"blast pushes the enemy and spares the nearby ally")
	check(combat.Demolisher.mine_damage(5.25) == 35. and not combat.Demolisher.mine_damage(7.),"falloff outside the trigger ends at seven metres")
	floor_body.free()
	return true

func mine_limit() -> bool:
	var floor_body := mine_lane()
	var combat = teams.combat
	var p: Dictionary = teams.players[1]
	var ally: Dictionary = teams.players[3]
	teams.action(3,"class",{"role":"Operator","launcher":"Demolisher"})
	teams.aim(3,0.,-.16)
	teams.action(3,"ability",{})
	for i in 5:
		teams.aim(1,(i-2)*.25,-.13)
		teams.action(1,"ability",{})
		combat_ticks(120)
	var oldest: Dictionary = combat._owned(p,"Mine")
	var other: Dictionary = combat._owned(ally,"Mine")
	check(oldest and other and combat.orbs.size() == 6 and teams.state_for(1).me.mine_count == 5,"the cap is per Operator, and mines persist beyond flight lifetime")
	teams.action(1,"ability",{})
	combat_ticks(1)
	check(not oldest.hp and other.hp and combat.orbs.size() == 6 and p.bursts[-2].event[2] == "Mine","sixth launch detonates exactly the oldest owned mine")
	combat_ticks(50)
	teams.action(1,"charge",{})
	combat_ticks(23)
	check(teams.state_for(1).me.mine_hold > .9 and combat.orbs.size() == 6,"hold shows progress and cannot detonate early")
	combat_ticks(1)
	check(combat.orbs == [other] and p.mine_cd > 0 and not p.mine_hold,"hold detonates all five planted mines during cooldown without touching an ally's")
	combat_ticks(p.mine_cd)
	teams.action(1,"release_charge",{})
	combat_ticks(1)
	check(combat.orbs == [other] and not p.mine_cd,"release after a hold never launches a stray mine")
	teams.aim(1,0.,.55)
	teams.action(1,"ability",{})
	combat_ticks(1)
	var flying: Dictionary = combat._owned(p,"Mine")
	teams.action(1,"charge",{})
	combat_ticks(24)
	check(not flying.landed and not flying.hp and combat.orbs == [other],"holding detonates even the last mine still in flight")
	floor_body.free()
	return true

func mine_disarm() -> bool:
	var floor_body := mine_lane()
	var combat = teams.combat
	var p: Dictionary = teams.players[1]
	var q: Dictionary = teams.players[2]
	teams.action(1,"ability",{})
	combat_ticks(60)
	var mine: Dictionary = combat._owned(p,"Mine")
	var at: Vector3 = mine.position
	var wall := test_wall()
	wall.position = at+Vector3.FORWARD
	wall.force_update_transform()
	q.body.position = at+Vector3.FORWARD*2.+Vector3.UP
	combat_ticks(1)
	check(mine.hp == 20 and q.body.hp == 100,"solid cover blocks proximity")
	var eye: Vector3 = q.body.position+q.body.eye_offset
	combat._hitscan(q,eye,eye.direction_to(at),combat.KITS.Rogue[1],false)
	check(mine.hp == 20 and mine in combat.orbs,"a pistol cannot disarm a mine through cover")
	teams.action(1,"charge",{})
	combat_ticks(24)
	check(not combat.orbs and q.body.hp == 100,"solid cover also blocks manual blast damage")
	wall.free()
	q.body.position = Vector3(15,80,-10)
	teams.aim(1,0.,-.14)
	combat_ticks(p.mine_cd)
	teams.action(1,"ability",{})
	combat_ticks(55)
	mine = combat._owned(p,"Mine")
	q.body.position = mine.position+Vector3.UP+Vector3.FORWARD*6.
	teams.action(2,"class",{"role":"Rogue","revolver":"Flashpoint"})
	q.slot = 1
	var dir: Vector3 = (q.body.position+q.body.eye_offset).direction_to(mine.position)
	teams.aim(2,atan2(-dir.x,-dir.z),asin(dir.y))
	teams.action(2,"fire",{})
	combat_ticks(1)
	check(not mine.hp and not combat.orbs and q.hit == "HIT" and not teams.state_for(1).me.mine_count,"a real pistol shot disarms the hostile mine")
	check(q.body.hp == 100 and q.bursts.back().event[2] == "Mine destroyed","shooting it causes no damaging blast")
	floor_body.free()
	return true

func mine_cleanup() -> bool:
	var floor_body := mine_lane()
	var p: Dictionary = teams.players[1]
	var combat = teams.combat
	teams.action(1,"charge",{})
	combat_ticks(15)
	teams.action(1,"slot_2",{})
	combat_ticks(1)
	teams.action(1,"release_charge",{})
	combat_ticks(24)
	check(not p.mine_hold and not p.mine_cd and not combat.orbs,"switching slots cancels a partial hold")
	teams.action(1,"slot_1",{})
	combat_ticks(12)
	teams.action(1,"settings",{"abilities":false})
	check(teams.action(1,"ability",{}) == "Abilities off","mine respects the ability setting")
	teams.action(1,"charge",{})
	teams.action(1,"release_charge",{})
	combat_ticks(1)
	check(not combat.orbs and not p.mine_cd,"a tap cannot bypass disabled abilities")
	teams.action(1,"settings",{"abilities":true})
	teams.action(1,"ability",{})
	combat_ticks(60)
	teams.action(1,"slot_2",{})
	combat_ticks(1)
	check(combat.orbs.size() == 1,"stowing the launcher preserves the trap")
	teams.action(1,"class",{"role":"Hacker"})
	check(not combat.orbs,"changing kit clears placed mines")
	teams.action(1,"class",{"role":"Operator"})
	combat_ticks(p.mine_cd)
	teams.action(1,"ability",{})
	combat_ticks(60)
	p.body.hp = 0.
	combat_ticks(1)
	check(not p.alive and not combat.orbs,"death clears mines before respawn")
	floor_body.free()
	return true

func blade_combo() -> bool:
	duel()
	teams.action(1,"class",{"role":"Rogue"})
	var p: Dictionary = teams.players[1]
	p.slot = 0
	bodies[1].position = Vector3(0,90,0)
	bodies[2].position = Vector3(0,90,-3)
	teams.aim(1,0,0)
	teams.action(1,"fire",{})
	tick({},15)
	check(bodies[2].hp == 45 and p.amount > teams.combat.TWIN_FANG.power and p.hit == "HIT","normal katana cut deals 55, more than the faster blades")
	teams.action(1,"charge",{})
	teams.action(1,"release_charge",{})
	tick({},3)
	check(p.cut == 1 and p.cut_buffer > 0,"early tap waits for katana recovery")
	tick()
	check(p.cut == 2 and p.link == 1. and not p.cut_buffer,"buffered cut chains at normal cadence")
	check(not teams.players[2].alive and teams.players[2].death.overkill == 10,"two quick katana cuts defeat a full-health opponent")
	tick({},41)
	check(not p.follow and p.cut == 2,"combo ends without repeating")
	return true

func blade_wave() -> bool:
	duel()
	teams.action(1,"class",{"role":"Rogue"})
	teams.players[1].slot = 0
	bodies[1].position = Vector3(0,130,0)
	bodies[2].position = Vector3(0,130,-45)
	teams.aim(1,0,0)
	teams.action(1,"charge",{})
	tick({},29)
	check(teams.state_for(1).me.charge < 1,"blade charge not ready early")
	tick()
	check(teams.state_for(1).me.charge == 1,"blade ready in half a second")
	teams.action(1,"release_charge",{})
	tick()
	var wave: Dictionary = teams.state_for(2).orbs[0]
	check(wave.kind == "Wave" and wave.axis.is_normalized(),"wave cut replicated")
	var owner: Dictionary = teams.players[2]
	teams.combat.beacons.append({"owner":2,"team":owner.team,"hp":45,"position":wave.position+Vector3.FORWARD*15,
		"created":teams.combat.combat_tick,"discovery":{}})
	var height: float = wave.position.y-.25 # Chest level, below Hacker’s visible jaw.
	for i in 60:
		bodies[2].position.y = height
		bodies[2].velocity = Vector3.ZERO
		tick()
		if i == 12: check(teams.combat.beacons.is_empty() and owner.beacon_cd > 0,"charged katana wave breaks a beacon in flight")
		if i == 25: check(bodies[2].hp == 100,"wave takes time to travel")
	check(bodies[2].hp == 55 and teams.combat.orbs.is_empty(),"ranged wave hits once and expires")
	return true

func sniper_range() -> bool:
	duel()
	var wall := test_wall()
	var p: Dictionary = teams.players[1]
	var q: Dictionary = teams.players[2]
	var combat = teams.combat
	p.body.position = Vector3(0,80,1000)
	q.body.position = Vector3(0,80,-1000)
	combat_ticks(1)
	var eye: Vector3 = p.start+p.body.eye_offset
	var aim := eye.direction_to(q.start)
	var sniper: Dictionary = combat.KITS.Hacker[0]
	combat._hitscan(p,eye,aim,sniper,false)
	check(q.body.hp == 100 and p.shot[combat.Shot.HIT] and p.shot[combat.Shot.END].distance_to(wall.position) < 1.,"distant cover stops the sniper tracer")
	combat._beacon_round(p,eye,aim)
	check(combat.beacons.size() == 1 and combat.beacons[0].position.distance_to(wall.position) < 1.,"Beacon Round plants on distant cover")
	wall.free()
	combat._hitscan(p,eye,Vector3.UP,sniper,false)
	check(not p.shot[combat.Shot.HIT] and p.shot[combat.Shot.END].is_finite(),"open sky leaves a finite tracer without an impact")
	combat._hitscan(p,eye,aim,combat.Marksman.GUN,false)
	check(q.body.hp == 100 and not p.shot[combat.Shot.HIT],"marksman rifle retains its range limit")
	combat._hitscan(p,eye,aim,sniper,false)
	check(q.body.hp == 15 and p.shot[combat.Shot.END].distance_to(q.start) < 1.,"sniper deals 85 body damage across 2 km")
	q.body.hp = 100
	combat._hitscan(p,eye,aim,sniper,true)
	check(q.body.hp == 0,"charged sniper deals 100 body damage across 2 km")
	return true

func sniper_charge() -> bool:
	duel()
	teams.action(1,"class",{"role":"Hacker"})
	bodies[1].position = Vector3(0,140,0)
	bodies[2].position = Vector3(0,140,-10)
	teams.aim(1,0,-.05)
	teams.action(1,"scope",{})
	tick({},90)
	check(teams.state_for(1).me.charge == .5,"scope half charged after 1.5 seconds")
	check(bodies[1].scoped,"scope slows movement")
	teams.action(1,"unscope",{})
	tick()
	check(not teams.state_for(1).me.charge and not bodies[1].scoped,"unscoping resets charge and movement")
	teams.action(1,"scope",{})
	tick({},180)
	check(teams.state_for(1).me.charge == 1,"scope full after 3 seconds")
	bodies[1].deployed = true
	teams.action(1,"fire",{})
	tick()
	check(not teams.players[2].alive and teams.players[1].receipts.back().event[2] == 100 and not teams.players[1].receipts.back().event[3],"charged sniper body hit deals 100")
	check(not teams.state_for(1).me.charge and teams.players[1].cooldown == 48,"scoped shot resets and keeps cadence")
	return true

func sword() -> bool:
	duel()
	teams.action(2,"class",{"role":"Rogue"})
	teams.players[2].slot = 0
	bodies[1].position = Vector3(0,90,0)
	bodies[1].ground = true
	bodies[2].position = Vector3(0,90,-5)
	teams.aim(2,PI,-.08)
	teams.aim(1,0,-.08)
	teams.action(2,"guard",{})
	combat_ticks(59)
	teams.action(1,"fire",{})
	combat_ticks(1)
	check(bodies[2].hp == 100 and teams.players[2].parry > 0,"Katana reflects through tick sixty")
	bodies[2].hp = 100
	teams.players[1].cooldown = 0
	teams.action(1,"fire",{})
	combat_ticks(1)
	check(bodies[2].hp == 57.5,"held guard halves damage from tick 61")
	bodies[2].hp = 100
	teams.aim(2,0,0)
	teams.players[1].cooldown = 0
	teams.action(1,"fire",{})
	tick()
	check(bodies[2].hp == 15,"rear shot bypasses guard")
	teams.aim(2,PI,0)
	teams.action(2,"unguard",{})
	bodies[1].hp = 100
	teams.action(2,"charge",{})
	tick({},30)
	check(teams.state_for(2).me.charge == 1,"sword fully charged")
	# Keep the target alive long enough for the wave to pass through.
	bodies[1].hp = 150
	teams.action(2,"release_charge",{})
	tick()
	var attacker: Dictionary = teams.players[2]
	check(bodies[1].hp == 40 and attacker.swing > 0,"charged slash deals 110 at five metres")
	check(attacker.hit == "CRIT" and attacker.hit_multiplier == 2. and attacker.amount == 110 and not attacker.headshot_seq,"heavy cut reports a 110 damage crit")
	tick({},6)
	check(bodies[1].hp == 40 and attacker.receipts.size() == 1,"the wave skips a pilot already hit by the blade")
	teams.action(1,"sandbox",{})
	teams.action(1,"class",{"role":"Rogue"})
	bodies[1].position = Vector3(0,90,0)
	bodies[2].position = Vector3(0,90,-3)
	teams.aim(1,0,0)
	teams.action(1,"ability1",{})
	tick({},11)
	check(bodies[1].position.z < -4 and bodies[2].hp == 30,"dash through rival exactly once")
	return true

func dash_recharge() -> bool:
	const hud = preload("res://hud.gd")
	duel()
	teams.action(1,"class",{"role":"Rogue"})
	for i in 3:
		teams.action(1,"ability1",{})
		combat_ticks(18)
	# Sample halfway through each three-second recharge, starting at tick 91.
	combat_ticks(37)
	for charges in 3:
		var info: Dictionary = teams.state_for(1).me
		check(info.charges == charges and hud.rogue_recharge_label(info) == "+1  1.5s","next dash countdown at %d/3"%charges)
		combat_ticks(180)
	var full: Dictionary = teams.state_for(1).me
	check(full.charges == 3 and hud.rogue_recharge_label(full) == "READY","full dash charges clear the countdown")
	return true

func combat_ticks(count: int):
	for i in count:
		teams.before_tick()
		teams.after_tick()

func minigun() -> bool:
	duel()
	teams.action(1,"class",{"role":"Operator"})
	var p: Dictionary = teams.players[1]
	p.slot = 1
	bodies[1].position = Vector3(0,60,0)
	bodies[1].ground = true
	bodies[2].position = Vector3(0,60,-6)
	teams.aim(1,0,-.1)
	for i in 14:
		teams.action(1,"fire",{})
		combat_ticks(1)
	check(p.ammo[1] == 120 and not p.shot_seq,"wind-up spends no ammo")
	teams.action(1,"fire",{})
	combat_ticks(1)
	check(bodies[2].hp == 93 and p.ammo[1] == 119,"first minigun hit on firing tick")
	check(teams.combat.orbs.is_empty() and p.shot[4],"minigun records an instant impact")
	check(not p.shot[1].direction_to(p.shot[2]).is_equal_approx(p.look),"round has spread")
	combat_ticks(10)
	check(not p.charging and bodies[2].hp == 93,"spin down without afterburn")
	var kit: Dictionary = teams.combat.KITS.Operator[1]
	var head: Vector3 = teams.players[2].start+Vector3.UP*.76
	teams.combat._hitscan(p,head+Vector3.BACK,Vector3.FORWARD,kit,false)
	check(bodies[2].hp == 82.5 and p.hit_multiplier == 1.5,"instant minigun headshot")
	var wall := test_wall()
	bodies[2].position = Vector3(0,80,-14)
	combat_ticks(1)
	teams.combat._hitscan(p,p.start,Vector3.FORWARD,kit,false)
	check(bodies[2].hp == 82.5 and p.shot[4] and p.shot[2].z > -12.,"cover stops minigun ray")
	var edge := Vector3(6.06,80,-10)
	check(not bodies[1].ray(edge,edge+Vector3.FORWARD*4.),"centre line clears wall")
	check(not teams.combat._bullet_wall(bodies[1],edge,Vector3.FORWARD*4.).is_empty(),"bullet radius clips edge of cover")
	wall.free()
	return true

func enemy_health() -> bool:
	duel()
	enter(3)
	bodies[1].position = Vector3(0,80,0)
	bodies[1].ground = true
	bodies[2].position = Vector3(0,80,-8)
	teams.aim(1,0,-.06)
	check(teams.state_for(1).me.health.is_empty(),"no health before damage")
	fire_weapon()
	tick()
	check(teams.state_for(1).me.health[2] == Vector2(15,1),"health after sniper shot")
	check(teams.state_for(3).me.health.is_empty(),"private to attacker")
	for i in 135:
		for id in bodies:
			bodies[id].position.y = 80
			bodies[id].velocity = Vector3.ZERO
		tick()
	check(is_equal_approx(teams.state_for(1).me.health[2].y,.5),"half faded after 2.25s")
	teams.combat._damage(teams.players[1],teams.players[2],5.)
	check(teams.state_for(1).me.health[2] == Vector2(10,1),"fresh damage resets fade")
	teams.combat.clouds.append({"team":1,"position":bodies[2].position,"radius":4,"time":4})
	tick()
	check(teams.state_for(1).me.health.is_empty(),"smoke hides health")
	tick({},149)
	check(teams.state_for(1).me.health.is_empty() and teams.players[1].focus.is_empty(),"disengagement clears health")
	return true

func rockets() -> bool:
	duel()
	for spec in [[0,6,1],[23,6,1],[24,6,2],[48,6,3],[75,2,2]]:
		teams.action(1,"sandbox",{})
		teams.action(1,"class",{"role":"Operator"})
		var shooter: Dictionary = teams.players[1]
		shooter.ammo[0] = spec[1]
		bodies[1].position = Vector3(0,100,0)
		teams.aim(1,0,.6)
		teams.action(1,"charge",{})
		tick({},spec[0])
		if spec[0]:
			check(teams.state_for(1).me.salvo == spec[2] and shooter.ammo[0] == spec[1],"salvo preview "+str(spec))
		teams.action(1,"release_charge",{})
		tick()
		check(bodies[1].rockets.size() == 1,"one launch on release")
		tick({},14)
		check(bodies[1].rockets.size() == spec[2] and shooter.ammo[0] == spec[1]-spec[2],"salvo size and ammo "+str(spec))
		for rocket in bodies[1].rockets:
			check(rocket[2] == spec[2],"each rocket retains the loaded count")
			check(Pilot.Utility.ROCKET_PUSH[rocket[2]] == [0.,1.,.35,.2][spec[2]],"knockback scales with loaded count")
		if not shooter.ammo[0]: check(shooter.reload > 0,"last salvo starts reload")
	for role in ["Hacker","Rogue","Operator"]:
		teams.action(1,"sandbox",{})
		teams.action(1,"class",{"role":role})
		tick({1:Pilot.WING|Pilot.JUMP|Pilot.UTILITY|Pilot.USE_TOOL})
		check(bodies[1].tool_cue == "Grapple" and bodies[1].rockets.is_empty(),"grapple only for "+role)
		check(bodies[1].deployed and bodies[1].tool_equipped,"Grapple and wings together for "+role)
		if role != "Operator":
			check(not Pilot.Utility.launch(bodies[1],Vector3.ZERO,Vector3.UP),"reject direct launch for "+role)
	teams.action(1,"sandbox",{})
	teams.action(1,"class",{"role":"Operator"})
	bodies[1].position = Vector3(0,80,0)
	bodies[2].position = Vector3(0,80,-5)
	teams.aim(1,0.,0.)
	teams.action(1,"fire",{})
	tick()
	check(bodies[1].rockets.size() == 1 and bodies[2].hp == 100,"rocket travel time")
	tick({},2)
	check(bodies[2].hp == 10 and bodies[2].velocity.z < -25 and teams.state_for(1).me.airshot_hit,"direct rocket doubles damage in midair and pushes")
	check(bodies[1].hp < 100 and bodies[1].velocity.z > 10,"rocket splash hurts and pushes shooter with friendly fire off")
	var single_push: float = bodies[1].velocity.z
	teams.action(1,"sandbox",{})
	bodies[1].position = Vector3(0,80,0)
	bodies[2].position = Vector3(0,80,-5)
	Pilot.Utility.launch(bodies[1],bodies[1].position+Vector3.UP*.6+Vector3.FORWARD,Vector3.FORWARD,3)
	tick({},3)
	check(bodies[2].hp == 10 and is_equal_approx(bodies[2].velocity.z,-6.4),"salvo keeps damage and reduces direct push")
	check(is_equal_approx(bodies[1].velocity.z,single_push*.2),"salvo reduces shooter recoil")
	enter(3)
	for enabled in [false,true]:
		teams.action(1,"settings",{"friendly":enabled})
		bodies[1].position = Vector3(0,80,0)
		bodies[3].position = Vector3(3,80,0)
		bodies[1].velocity = Vector3.ZERO
		bodies[3].velocity = Vector3.ZERO
		bodies[1].hp = 100.
		var before: float = bodies[1].hp
		Pilot.Utility.launch(bodies[1],bodies[1].position,Vector3.FORWARD,2)
		teams.combat._tool_blast(teams.players[1],Pilot.Utility.explode(bodies[1],bodies[1].rockets.pop_back(),180,bodies[1].position))
		bodies[1].rocket_ticks.remove_at(0)
		tick()
		check(bodies[1].hp == before-10,"quarter self splash independent of friendly fire")
		check(bodies[3].hp == (68 if enabled else 100),"friendly fire controls allied rocket splash")
		if enabled: check(is_equal_approx(bodies[3].velocity.x,32.*.35*10./12.),"two-round impact reduces splash push")
	teams.action(1,"sandbox",{})
	teams.action(1,"class",{"role":"Operator"})
	teams.aim(1,0.,.7)
	for i in 6:
		for j in 31:
			bodies[1].position = Vector3(0,80,0)
			bodies[1].velocity = Vector3.ZERO
			if j == 30: teams.action(1,"fire",{})
			tick()
		check(teams.state_for(1).me.ammo == 5-i,"Operator magazine "+str(i))
	check(teams.state_for(1).me.reload > 0,"sixth rocket starts automatic reload")
	var newest: Array = bodies[1].rockets.back()
	var initial: Vector3 = newest[1]
	check(teams.action(1,"detonate",{}) != "","airburst command rejected")
	var fixed: Vector3 = bodies[1].position
	var older: Array = bodies[1].rockets[-2]
	var heading: Vector3 = older[1]
	tick({1:Pilot.GUIDE | Pilot.BOOST})
	check(bodies[1].position == fixed and bodies[1].velocity == Vector3.ZERO and not bodies[1].boosted,"remote control freezes pilot")
	check(older[1] == heading and bodies[1].controlling_rocket(),"only latest steers")
	check(newest in bodies[1].rockets and initial.angle_to(newest[1]) > 0 and initial.angle_to(newest[1]) <= .053,"guidance curves gradually")
	check(is_equal_approx(newest[1].length(),Pilot.Utility.PULSE_SPEED),"guidance preserves speed")
	var released: Vector3 = newest[1]
	tick()
	check(newest[1] == released,"release preserves heading")
	tick({1:Pilot.UTILITY|Pilot.USE_TOOL})
	check(teams.state_for(1).me.ammo == 0 and bodies[1].tool_cue == "Grapple","slot three cannot bypass empty magazine")
	tick({},93)
	check(teams.state_for(1).me.ammo == 6 and not teams.state_for(1).me.reload,"Operator reload completes")
	teams.action(1,"sandbox",{})
	bodies[1].position = Vector3(0,80,0)
	for sample in [[0,40],[6,24],[12,8],[15,0],[16,0]]:
		var blast := {"at":bodies[2].position+Vector3.UP*sample[0],"target":null}
		check(Pilot.Utility.damage(blast,bodies[2]) == sample[1],"airburst falloff "+str(sample))
	return true

func sentry_equipment() -> bool:
	duel()
	for id in [1,2]: teams.action(id,"class",{"role":"Operator"})
	var combat = teams.combat
	bodies[1].position = Vector3(0,80,120)
	bodies[2].position = Vector3(0,80,-120)
	var gun := {"owner":1,"team":0,"kind":"Sentry","position":Vector3(0,80,0),"hp":75,
		"ammo":120,"spotted":{},"next":0,"aim":Vector3.FORWARD}
	var rival := gun.duplicate(true)
	rival.merge({"team":1,"owner":2,"position":Vector3(0,80,-70),"aim":Vector3.BACK},true)
	combat.sentries.append_array([gun,rival])
	combat_ticks(30)
	check(gun.ammo == 120 and rival.ammo == 120,"sentries respect equipment range")
	rival.position.z = -30
	combat.clouds.append({"position":Vector3(0,80,-15),"team":0,"radius":5.,"time":50})
	combat_ticks(30)
	check(gun.ammo == 120 and rival.ammo == 120,"smoke hides opposing guns")
	combat.clouds.clear()
	var wall := test_wall()
	bodies[1].position = Vector3(0,80,120)
	bodies[2].position = Vector3(0,80,-120)
	combat_ticks(30)
	check(gun.ammo == 120 and rival.ammo == 120,"sentries do not shoot through cover")
	wall.free()
	combat_ticks(25)
	check(gun.hp < 75 and rival.hp < 75,"opposing guns deliberately exchange fire")
	combat.sentries.erase(rival)
	teams.action(2,"class",{"role":"Hacker"})
	var beacon := {"team":1,"owner":2,"created":combat.combat_tick,"discovery":{},"position":Vector3(0,80,-30),"hp":45}
	combat.beacons.append(beacon)
	combat_ticks(90)
	check(not beacon.hp and combat.beacons.is_empty(),"sentry destroys exposed beacon")
	teams.action(2,"class",{"role":"Rogue"})
	var coin := {"kind":"Disc","history":[],"owner":2,"team":1,"position":Vector3(0,80,-20),"hp":30,"time":combat.DISC_LIFE,"age":0,"velocity":Vector3.UP*4.,"trail":PackedVector3Array([Vector3(0,80,-20)]),"yaw":0.}
	combat.orbs.append(coin)
	combat_ticks(75)
	check(not coin.hp and coin not in combat.orbs,"sentry shoots down flying Disc")
	return true

func sentry() -> bool:
	duel()
	enter(3)
	enter(4)
	teams.action(1,"class",{"role":"Operator"})
	var platform := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = Vector3(20,1,20)
	platform.add_child(shape)
	platform.position = Vector3(0,78.5,0)
	root.add_child(platform)
	bodies[1].position = Vector3(0,80,0)
	var p: Dictionary = teams.players[1]
	p.slot = 1
	teams.aim(1,0,0)
	teams.aim(2,0,0)
	bodies[2].position = Vector3(0,80,-12)
	bodies[4].position = Vector3(0,80,-100)
	teams.action(1,"ability",{})
	combat_ticks(1)
	var guns: Array = teams.combat.sentries
	check(guns.size() == 1 and p.slot == 0,"deploy on floor and switch to rockets")
	if guns.is_empty():
		platform.free()
		return false
	check(not teams.state_for(4).beacons[0].revealed,"unseen sentry stays unmarked")
	teams.aim(2,PI,0)
	combat_ticks(15)
	check(teams.state_for(4).beacons[0].revealed,"spotting shared with teammate")
	check(bodies[2].hp == 100 and teams.combat.orbs.size() == 1,"sentry rounds travel")
	combat_ticks(4)
	check(bodies[2].hp == 93 and p.ammo[1] == 119,"sentry fires from shared magazine")
	bodies[1].position.x += 10
	check(teams.action(1,"slot_2",{}) != "","cannot equip remotely")
	combat_ticks(4)
	check(p.ammo[1] == 119,"slower sentry cadence")
	bodies[1].position.x -= 10
	teams.action(1,"slot_2",{})
	combat_ticks(1)
	check(p.slot == 1 and guns.is_empty() and p.ammo[1] == 119,"recover remaining ammo")
	teams.action(1,"ability",{})
	combat_ticks(1)
	bodies[2].position.z = -80
	combat_ticks(25)
	check(p.ammo[1] == 119,"sentry ignores enemies beyond range")
	teams.combat._damage_beacon(teams.players[2],guns[0],75)
	check(guns.is_empty() and teams.state_for(4).beacons.is_empty(),"destroyed sentry leaves the map")
	check(teams.state_for(1).me.cd2 == 30. and teams.action(1,"slot_2",{}) != "","destruction locks slot two for 30 seconds")
	check(teams.action(1,"swap",{}) != "" and teams.action(1,"fire",{}) == "","swap blocked but rockets available")
	combat_ticks(1)
	check(p.ammo[0] == 5 and p.slot == 0,"launcher remains usable")
	teams.combat.spawn(p)
	combat_ticks(1798)
	check(p.sentry_cd == 1 and teams.action(1,"slot_2",{}) != "","respawn retains last recovery tick")
	combat_ticks(1)
	check(not p.sentry_cd and p.ammo[1] == 120,"replacement magazine ready at 30 seconds")
	p.ammo[1] = 1
	bodies[2].position.z = -12
	teams.action(1,"slot_2",{})
	combat_ticks(1)
	teams.action(1,"ability",{})
	combat_ticks(1)
	var initial: Vector3 = guns[0].aim
	bodies[2].position.z = 12
	combat_ticks(30)
	check(absf(initial.angle_to(guns[0].aim)-PI/2.) < .01,"sentry turns 90 degrees in half a second")
	check(p.ammo[1] == 1,"sentry holds fire while turning after spin-up")
	combat_ticks(31)
	check(not p.ammo[1] and guns[0].aim.z > .99,"sentry fires once facing the new target")
	combat_ticks(135)
	check(guns.size() == 1 and teams.state_for(1).me.sentry_ammo == 0,"empty sentry stays deployed")
	check(p.bursts.back().event[2] == "Empty","repeated dry-fire click")
	teams.action(1,"slot_2",{})
	combat_ticks(2)
	check(not p.sentry_cd and p.slot == 1 and not p.ammo[1] and not p.reload and guns.is_empty(),"empty pickup needs a reload")
	platform.free()
	return true

func charge_and_lock() -> bool:
	duel()
	bodies[1].position = Vector3(0,80,0)
	bodies[2].position = Vector3(0,80,-10)
	teams.players[1].slot = 1
	teams.aim(1,0,0)
	teams.action(1,"charge",{})
	tick()
	teams.action(1,"swap",{})
	tick()
	check(not teams.state_for(1).me.charge,"swap cancels charge")
	teams.action(1,"class",{"role":"Operator"})
	teams.action(1,"slot_1",{})
	tick()
	check(teams.state_for(1).me.ready_target == 2,"missile brackets")
	teams.combat.clouds.append({"owner":1,"position":bodies[1].position,"team":0,"radius":5,"time":10})
	tick()
	check(teams.state_for(1).me.ready_target == 2 and not teams.state_for(1).me.blind and 1 in teams.state_for(2).me.smoked,"only owner sees through smoke")
	teams.combat.clouds.append({"position":bodies[1].position,"team":0,"radius":5,"time":10})
	tick()
	check(not teams.state_for(1).me.ready_target,"smoke clears brackets")
	return true

func airshots() -> bool:
	duel()
	var floor_body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(20,1,140)
	shape.shape = box
	floor_body.add_child(shape)
	floor_body.position = Vector3(0,29.5,-50)
	root.add_child(floor_body)
	for distance in [16.,32.,56.]:
		teams.action(1,"sandbox",{})
		teams.action(1,"class",{"role":"Operator"})
		var p: Dictionary = teams.players[1]
		bodies[1].position = Vector3(0,30.903,0)
		bodies[2].position = Vector3(0,30.903,-distance)
		tick({},3)
		# Aim at the feet up close and just in front of them farther out.
		teams.aim(1,0,-atan2(1.5,distance if distance == 16. else distance-1.))
		teams.action(1,"charge",{})
		teams.action(1,"release_charge",{})
		for i in 36:
			tick()
			if bodies[2].hp < 100: break
		var first: float = 100-bodies[2].hp
		check(first >= 35 and bodies[2].velocity.y > 20,"rocket launches grounded pilot at %d m"%distance)
		if distance == 32.: bodies[2].velocity.x = 12.
		tick({},4)
		check(p.ready_target == 2,"missile prompt after launch at %d m"%distance)
		if distance == 16.: check(p.cooldown > 0,"missile available during rocket recovery")
		teams.action(1,"ability",{})
		for i in 72:
			tick()
			if bodies[2].hp < 100-first: break
		print("AIRSHOT ",distance," m opener=",first," follow-up=",p.amount," height=",bodies[2].position.y-30.903)
		check(teams.players[2].alive and p.amount == 45 and bodies[2].position.y > 32.,"standard missile damage in midair at %d m"%distance)
		check(p.ammo[0] == 4,"combo spends two launcher rounds")
		check(not teams.state_for(1).me.airshot_hit,"homing missile has no airshot bonus")
		if distance == 32.: check(bodies[2].position.x > 5.,"intercept follows lateral movement")
	floor_body.free()
	return true

func missile_ammo() -> bool:
	duel()
	teams.action(1,"class",{"role":"Operator"})
	var p: Dictionary = teams.players[1]
	bodies[1].position = Vector3(0,80,0)
	bodies[2].position = Vector3(0,80,-24)
	p.ammo[0] = 1
	check(teams.combat._missile_damage(4.,false) == 15 and teams.combat._missile_damage(8.,false) == 0,"missile splash falls off to zero")
	teams.action(1,"ability",{})
	combat_ticks(6)
	teams.aim(1,PI,0)
	combat_ticks(1)
	check(p.ammo[0] == 1 and p.missile == 15 and not p.windup,"broken lock costs no ammo")
	teams.aim(1,0,0)
	combat_ticks(15)
	teams.action(1,"ability",{})
	combat_ticks(2)
	teams.action(1,"swap",{})
	combat_ticks(16)
	check(not p.windup and p.ammo[0] == 1 and teams.combat.orbs.is_empty(),"switching weapons cancels lock")
	teams.action(1,"slot_1",{})
	combat_ticks(13)
	teams.action(1,"ability",{})
	combat_ticks(13)
	check(not p.ammo[0] and p.reload == 90 and p.missile == 240,"final missile starts automatic reload")
	check(p.cooldown == 30,"missile shares launcher recovery")
	p.missile = 0
	teams.action(1,"ability",{})
	combat_ticks(1)
	check(not p.windup and not p.ready_target,"no lock while empty or reloading")
	combat_ticks(89)
	check(p.ammo[0] == 6,"launcher refills after missile")
	teams.action(1,"charge",{})
	combat_ticks(25)
	teams.action(1,"ability",{})
	combat_ticks(1)
	check(not p.windup and p.charging > 0,"salvo and lock cannot spend the same round")
	teams.action(1,"cancel_charge",{})
	combat_ticks(1)
	teams.action(1,"ability",{})
	combat_ticks(2)
	teams.combat.clouds.append({"owner":2,"position":bodies[2].position,"team":1,"radius":5,"time":30})
	combat_ticks(12)
	check(not p.windup and p.ammo[0] == 6,"smoke breaks tracking without spending a round")
	return true

func operator_and_reload() -> bool:
	duel()
	teams.action(1,"class",{"role":"Operator"})
	var p: Dictionary = teams.players[1]
	bodies[1].position = Vector3(0,80,0)
	bodies[2].position = Vector3(0,80,-16)
	teams.action(1,"ability1",{})
	tick()
	check(p.target == 2 and teams.players[2].warning == "Lock","lock and warning")
	combat_ticks(11)
	check(p.windup == 1 and p.ammo[0] == 6,"no ammo spent before lock completes")
	combat_ticks(1)
	check(p.missile == 240 and p.ammo[0] == 5 and teams.players[2].warning == "Missile","0.2 second lock and 4 second cooldown")
	combat_ticks(13)
	check(teams.players[2].alive and bodies[2].hp == 55,"missile deals 45 damage")
	teams.action(1,"class",{"role":"Hacker"})
	p.slot = 1
	p.ammo[1] = 1
	fire_weapon()
	tick()
	check(p.reload > 0 and p.ammo[1] == 0,"last shot reloads automatically")
	teams.action(1,"swap",{})
	tick()
	check(p.reload == 0 and p.ammo[1] == 0,"swap cancels reload")
	teams.action(1,"swap",{})
	tick({},2)
	check(p.reload > 0,"empty weapon reloads on equip")
	tick({},96)
	check(p.ammo[1] == 6 and not p.reload,"automatic refill")
	p.ammo[1] = 2
	teams.action(1,"reload",{})
	tick()
	fire_weapon()
	tick()
	check(p.ammo[1] == 1 and not p.reload,"charge cancels partial reload")
	fire_weapon()
	tick()
	check(p.ammo[1] == 0 and p.reload > 0,"charged shot empties magazine and reloads")
	return true

func class_switch() -> bool:
	duel()
	var p: Dictionary = teams.players[2]
	p.body.position = Vector3(6,23,-9)
	p.body.hp = 37
	p.ammo[0] = 1
	p.cooldown = 9
	p.beacon_cd = 42
	p.slow = 7
	var spawn: int = p.spawn_id
	check(teams.action(2,"class",{"role":"Unknown"}) != "", "reject invalid class")
	teams.action(2,"class",{"role":"Rogue"})
	check(p.role == "Rogue" and p.spawn_id == spawn and p.body.position == Vector3(6,23,-9),"sandbox changes in place")
	check(p.body.hp == 37 and p.cooldown == 9 and p.slow == 7,"no sandbox heal or timer reset")
	teams.action(2,"class",{"role":"Hacker"})
	check(p.ammo[0] == 1 and p.beacon_cd == 42,"switching back preserves magazines and abilities")
	teams.action(2,"class",{"role":"Hacker","sniper":"Marksman rifle","shotgun":"Mirage","cheat":true})
	check(p.loadout == {"sniper":"Marksman rifle","shotgun":"Mirage"} and p.ammo == teams.combat.full_ammo(p.role,p.loadout),"only catalog weapons can replace a live sandbox kit")
	p.ammo[0] -= 2
	var spent: int = p.ammo[0]
	p.slot = 1
	teams.action(2,"class",{"role":"Hacker","grapple":"Glacier","sniper":"Invalid"})
	check(p.slot == 1 and p.ammo[0] == spent and p.loadout.sniper == "Marksman rifle","cosmetic or invalid changes keep the current weapon")
	teams.action(2,"class",{"role":"Hacker","sniper":"Sniper"})
	check(p.ammo[0] == 1 and p.slot == 0 and p.body.hp == 37 and p.spawn_id == spawn,"same pilot can swap guns in place and recover spent sniper magazine")
	teams.action(2,"class",{"role":"Hacker","sniper":"Marksman rifle"})
	check(p.ammo[0] == spent,"separate magazines for alternate guns")
	teams.action(1,"start",{})
	p.slot = 1
	p.ammo[1] = 3
	p.body.hp = 27
	spawn = p.spawn_id
	teams.action(2,"class",{"role":"Hacker","sniper":"Sniper","shotgun":"Pump shotgun"})
	check(p.loadout.shotgun == "Mirage" and teams.state_for(2).me.get("loadout_pending",false),"same-pilot match loadout waits for respawn")
	teams.action(2,"class",{"role":"Hacker","sniper":"Marksman rifle","shotgun":"Mirage","revolver":"Flashpoint"})
	check(not p.has("next_loadout"),"reselecting current guns cancels the pending edit even with explicit defaults")
	teams.action(2,"class",{"role":"Rogue","katana":"Twin Fang","revolver":"Frontier"})
	for role in ["Operator","Hacker","Rogue","Rogue"]:
		teams.action(2,"class",{"role":role})
	check(p.role == "Hacker" and p.next == "Rogue" and p.spawn_id == spawn,"live changes only update next class")
	check(p.body.hp == 27 and p.slot == 1 and p.ammo[1] == 3,"queued changes keep active loadout")
	p.body.hp = 0
	tick({},181)
	check(p.role == "Rogue" and p.spawn_id == spawn+1,"queued class on LTS return")
	check(p.loadout.revolver == "Frontier" and p.loadout.katana == "Twin Fang" and not p.has("next_loadout"),"spawn equips both queued weapons")
	return true

func guest_melee() -> bool:
	duel()
	teams.action(1,"settings",{"mode":"elimination"})
	teams.action(1,"start",{})
	bodies[1].position = Vector3(0,30,0)
	bodies[2].position = Vector3(0,32,0)
	var stream := preload("res://movement_stream.gd").new()
	var flags := Pilot.UTILITY | Pilot.REEL
	teams.aim(2,0,-1.5)
	teams.action(2,"melee",{})
	teams.aim(2,0,0)
	for i in 4:
		if i == 3:
			# The reliable melee press can arrive before the movement packet.
			stream.receive(1,[[0.0,-1.5,Vector2.ZERO,flags]])
			bodies[2].tethered = true
			bodies[2].anchor = bodies[1].position
			bodies[2].rope_length = Pilot.Utility.MIN_LENGTH
		teams.before_tick()
		bodies[1].step([0.0,0.0,Vector2.ZERO,0])
		stream.advance(bodies[2])
		teams.after_tick()
		check(teams.players[1].alive == (i < 3),"wait for buffered movement slot")
	check(teams.wins == [0,1] and teams.players[2].kills == 1,"vertical reel melee scores round")
	check(bodies[2].tethered and bodies[2].rope_length == Pilot.Utility.MIN_LENGTH,"strike preserves close tether")
	return true

func melee() -> bool:
	duel()
	enter(3)
	enter(4)
	var flags := {1:Pilot.UTILITY}
	bodies[1].position = Vector3(0,60,0)
	bodies[2].position = Vector3(0,60,-2)
	bodies[3].position = Vector3(0,60,-1)
	bodies[4].position = Vector3(0,60,-2.4)
	teams.action(1,"melee",{})
	tick({},13)
	tick(flags)
	check(not teams.players[1].kills,"holstered melee expires")
	teams.action(1,"melee",{})
	tick(flags)
	check(teams.players[2].deaths == 1 and teams.players[3].alive and teams.players[4].alive,"nearest enemy only")
	check(bodies[1].hp == 100,"free grapple strike")
	check(teams.state_for(1).me.melee_cd > 0,"replicate recovery")
	teams.action(1,"melee",{})
	tick(flags,36)
	check(teams.players[4].alive,"no repeat through recovery")
	for condition in ["behind","far","shield","armor","friendly"]:
		bodies[1].position = Vector3(0,60,0)
		bodies[3].position = Vector3(0,60,-1)
		bodies[4].position = Vector3(0,60,-2)
		match condition:
			"behind": bodies[4].position.z = 1
			"far": bodies[4].position.z = -3
			"shield","armor": teams.players[4][condition] = 5
			"friendly": teams.action(1,"settings",{"friendly":true})
		teams.action(1,"melee",{})
		tick(flags)
		check(teams.players[4].alive and teams.players[1].melee_cd > 0,"melee blocked or missed: "+condition)
		if condition == "friendly":
			check(not teams.players[3].alive and teams.players[1].kills == 1,"friendly melee grants no kill")
		tick(flags,35)
	teams.action(1,"sandbox",{})
	bodies[1].position = Vector3(0,30,0)
	bodies[2].position = Vector3(0,30,-2)
	teams.action(1,"melee",{})
	tick({1:Pilot.UTILITY | Pilot.BOOST})
	check(not teams.players[2].alive and bodies[1].hp == 100-Pilot.BOOST_COST,"boost strike costs only boost")
	return true

func action_view() -> bool:
	duel()
	teams.action(1,"settings",{"continuous":true})
	bodies[1].position = Vector3(0,30,0)
	bodies[2].position = Vector3(6,30,0)
	tick()
	bodies[1].deployed = true
	teams.aim(1,-PI/2,0)
	fire_weapon()
	bodies[2].hp = 85
	teams.aim(1,0,0)
	tick()
	check(teams.players[1].kills == 1,"press view and exact lethal through continuous healing")
	return true

func pursuit_reset() -> bool:
	duel()
	var predicted := Pilot.new()
	root.add_child(predicted)
	predicted.restore(bodies[2].snapshot())
	teams.action(1,"pursuit",{})
	check(teams.action(1,"melee",{}) == "","Pursuit accepts a grapple strike")
	var stream := preload("res://movement_stream.gd").new()
	stream.predict(predicted,[0.0,0.0,Vector2.ZERO,Pilot.RESET])
	stream.reconcile(predicted,0,bodies[2].snapshot())
	check(predicted.position == bodies[2].spawn,"replayed reset uses Pursuit spawn")
	predicted.free()
	return true

func rounds() -> bool:
	duel()
	check(teams.action(1,"settings",{"respawns":1}) == "", "custom pool")
	check(teams.action(1,"start",{}) == "", "begin LTS")
	tick({1:Pilot.BOOST,2:Pilot.BOOST},ceili(100.0/Pilot.BOOST_COST))
	var s: Dictionary = teams.state_for(1)
	check(s.pool == [0,0] and s.reserved == [1,1] and s.effective == [1,1],"reserve on simultaneous deaths")
	check(teams.action(1,"class",{"role":"Operator"}) == "", "select on reservation")
	teams.leave(1)
	bodies[1].free()
	bodies.erase(1)
	tick({},60)
	check(enter(3,"1") == "" and teams.state_for(3).players[3].respawn == 2.0,"rejoin reservation")
	tick({},120)
	check(teams.state_for(3).players[3].role == "Operator" and bodies[3].hp == 100,"return selected")
	tick({3:Pilot.BOOST,2:Pilot.BOOST},10)
	check(teams.phase == "result" and teams.result == "Draw","simultaneous final deaths")
	teams.action(2,"settings",{"mode":"elimination"})
	teams.action(2,"rematch",{})
	teams.action(3,"class",{"role":"Rogue"})
	for i in 5:
		tick({2:Pilot.BOOST},10)
		if i < 4:
			check(teams.phase == "break","between rounds")
			tick({},300)
			check(teams.players[3].role == "Rogue","queued class on next elimination round")
	check(teams.phase == "result" and teams.wins == [5,0],"first to five")
	return true

func ties() -> bool:
	duel()
	enter(3)
	enter(4)
	teams.action(1,"settings",{"respawns":1})
	teams.action(1,"start",{})
	tick({1:Pilot.BOOST},10)
	tick({},180)
	tick({1:Pilot.BOOST,3:Pilot.BOOST},10)
	var s: Dictionary = teams.state_for(1)
	check(s.reserved == [1,0] and s.players[1].respawn > 0 and not s.players[3].alive,"one last return")
	teams.action(1,"sandbox",{})
	teams.action(1,"settings",{"mode":"elimination","duration":10})
	teams.action(1,"start",{})
	tick({1:Pilot.BOOST,2:Pilot.BOOST,3:Pilot.BOOST,4:Pilot.BOOST},10)
	check(teams.phase == "break" and teams.wins == [0,0],"tie awards no point")
	teams.action(1,"sandbox",{})
	teams.action(1,"settings",{"mode":"lts","duration":10})
	teams.action(1,"start",{})
	for i in 590:
		for body in bodies.values():
			body.position.y = 50
		tick()
	tick({1:Pilot.BOOST,2:Pilot.BOOST},10)
	s = teams.state_for(1)
	check(s.phase == "sudden" and s.reserved == [1,1] and s.pool == [0,0],"expiry honors existing reservations")
	tick({3:Pilot.BOOST,4:Pilot.BOOST},10)
	check(teams.state_for(1).effective == [1,1],"no new returns")
	return true

func loadouts() -> bool:
	duel()
	var glide := {1:Pilot.WING,2:Pilot.WING}
	for role in ["Hacker","Operator","Rogue"]:
		for slot in 2:
			teams.action(1,"sandbox",{})
			teams.action(1,"class",{"role":role})
			teams.action(2,"class",{"role":"Hacker"})
			bodies[1].position = Vector3(0,30,0)
			bodies[2].position = Vector3(0,30,-3 if role=="Rogue" and slot==0 else -6)
			for body in bodies.values():
				body.velocity = Vector3.RIGHT*12
				body.deployed = true
				body.axis = Vector3.RIGHT
			if slot == 1:
				teams.action(1,"swap",{})
				tick(glide,15)
			teams.aim(1,-.10 if (slot==1 and role=="Hacker") or role=="Operator" else 0.,-.07)
			fire_weapon(glide)
			tick(glide,20)
			check(bodies[2].hp < 100 and bodies[2].deployed,"gliding hit %s %d" % [role,slot])
			var s: Dictionary = teams.state_for(1)
			if role == "Operator" and slot == 0:
				teams.action(1,"reload",{})
				tick(glide)
				check(s.me.ammo == 5 and teams.state_for(1).me.reload > 0,"Operator rocket reload")
				continue
			if s.me.weapon == "Katana":
				check(s.me.ammo == 1 and not s.me.reload,"unlimited "+s.me.weapon)
				continue
			check(s.me.slot == slot and s.me.ammo < s.me.capacity,"host ammo")
			teams.action(1,"reload",{})
			tick(glide)
			check(teams.state_for(1).me.reload > 0 and bodies[1].deployed,"reload without disruption")
	teams.action(1,"practice",{})
	tick()
	check(bodies[1].hp == 1,"low HP drill")
	for i in 422:
		for body in bodies.values():
			body.position.y = 50
		tick()
	check(bodies[1].hp == 100,"heal in seven seconds")
	return true

func effects() -> bool:
	duel()
	teams.action(2,"class",{"role":"Rogue"})
	for speed in [0.0, 390.0]:
		bodies[2].velocity = Vector3.RIGHT * speed
		teams.action(2,"ability1",{})
		teams.before_tick()
		check(is_equal_approx(bodies[2].velocity.length(),48.0 if speed == 0 else 400.0),"redirect launch and cap")
		teams.after_tick()
		tick({},18)
	teams.action(1,"class",{"role":"Rogue"})
	bodies[1].velocity = Vector3.BACK*40
	bodies[1].deployed = true
	teams.action(1,"ability1",{})
	tick()
	check(is_equal_approx(bodies[1].axis.z,-1) and absf(bodies[1].velocity.z+64)<0.1,"redirect 180")
	check(teams.state_for(1).me.charges == 2,"charge spent")
	teams.action(1,"class",{"role":"Hacker"})
	teams.players[1].slot = 1
	teams.action(1,"ability2",{})
	tick()
	var s: Dictionary = teams.state_for(1)
	check(s.clouds.size() == 1 and s.clouds[0].radius == 15 and teams.players[1].smoke_cd == 1200,"smoke cooldown")
	check(s.clouds[0].decoy.flying and s.clouds[0].decoy.velocity.normalized().is_equal_approx(teams.players[1].look),"airborne smoke decoy follows aim")
	tick()
	var moved: Dictionary = teams.state_for(2).clouds[0].decoy
	check(moved.position != s.clouds[0].position and moved == teams.state_for(1).clouds[0].decoy,"shared decoy movement")
	teams.action(1,"sandbox",{})
	teams.action(1,"class",{"role":"Hacker"})
	teams.action(2,"class",{"role":"Operator"})
	bodies[1].position = Vector3(0,70,0)
	bodies[2].position = Vector3(0,70,-10)
	teams.action(2,"slot_2",{})
	tick({2:Pilot.WING},65)
	check(bodies[2].deployed and teams.state_for(2).me.weapon == "Minigun","glide with minigun")
	return true

func encounters() -> bool:
	duel()
	bodies[1].position = Vector3(0,30,0)
	bodies[2].position = Vector3(0,30,2)
	tick({1:Pilot.BOOST,2:Pilot.BOOST})
	check(bodies[1].hp == 90 and bodies[2].hp == 90,"simultaneous boost protection")
	teams.action(1,"sandbox",{})
	bodies[1].position = Vector3(0,30,0)
	bodies[2].position = Vector3(0,30,2)
	tick({1:Pilot.BOOST})
	check(bodies[1].hp == 90 and bodies[2].hp == 80,"boost costs 10 HP and deals 20 damage to the opponent")
	check(bodies[2].velocity.z > 0 and bodies[2].velocity.z <= 15,"opponent pulse impulse")
	for enabled in [true,false]:
		teams.action(1,"sandbox",{})
		teams.action(1,"settings",{"contact":enabled})
		bodies[1].position = Vector3(-0.6,30,0)
		bodies[2].position = Vector3(0.6,30,0)
		bodies[1].velocity = Vector3.RIGHT*20
		bodies[2].velocity = Vector3.LEFT*20
		tick()
		check((bodies[1].velocity.x < 0) == enabled,"contact toggle")
		check((bodies[1].hp < 100) == enabled,"contact damage toggle")
	teams.action(1,"sandbox",{})
	teams.action(1,"settings",{"contact":true})
	for id in [1,2]:
		bodies[id].position = Vector3(-0.6 if id == 1 else 0.6,30,0)
		bodies[id].velocity = Vector3.RIGHT * (100 if id == 1 else -100)
		bodies[id].hp = 2
	tick()
	check(bodies[1].hp == 1 and bodies[2].hp == 1,"high-speed contact cannot kill")
	teams.action(1,"sandbox",{})
	teams.action(1,"class",{"role":"Hacker"})
	for id in [1,2]:
		bodies[id].position = Vector3(-.6 if id == 1 else .6,30,0)
		bodies[id].velocity = Vector3.RIGHT * (100 if id == 1 else -100)
		bodies[id].hp = 5
	teams.action(1,"ability1",{})
	tick()
	check(teams.players[1].beacon_loaded and bodies[2].hp == 1,"arming a beacon during contact cannot kill")
	return true

func cover() -> bool:
	duel()
	var wall := StaticBody3D.new()
	var collision := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(8,10,0.2)
	collision.shape = box
	wall.add_child(collision)
	wall.position = Vector3(0,30,3.5)
	root.add_child(wall)
	teams.action(1,"charge",{})
	for i in 24:
		teams.before_tick()
		teams.after_tick()
	bodies[1].position = Vector3(0,30,5)
	bodies[2].position = Vector3(0,30,2)
	teams.action(1,"fire",{})
	teams.action(1,"ability1",{})
	tick({},25)
	check(bodies[2].hp == 100 and teams.state_for(1).outlines.get(2,0) == 1,"wall stops hit but allows scan")
	bodies[1].position.z = 4.5
	bodies[2].position.z = 2.5
	teams.action(1,"melee",{})
	tick({1:Pilot.UTILITY})
	check(bodies[2].hp == 100,"wall stops melee")
	teams.action(1,"class",{"role":"Rogue"})
	teams.players[1].slot = 0
	tick()
	teams.action(1,"charge",{})
	tick({},30)
	bodies[1].position = Vector3(0,30,5)
	bodies[2].position = Vector3(0,30,2)
	teams.action(1,"release_charge",{})
	tick({},3)
	check(bodies[2].hp == 100 and teams.combat.orbs.is_empty() and teams.players[1].bursts.back().event[2] == "Slice","wall stops blade and wave")
	teams.action(1,"sandbox",{})
	teams.action(1,"class",{"role":"Operator"})
	bodies[1].position = Vector3(0,30,4.1)
	bodies[2].position = Vector3(0,30,2.)
	teams.aim(1,0.,0.)
	teams.action(1,"fire",{})
	tick()
	check(teams.players[1].bursts.back().event[1].z > 3.6 and bodies[2].hp == 100,"close wall clips rocket and blocks splash")
	var operator: Dictionary = teams.players[1]
	operator.body.tool_blasts.clear()
	operator.target = 2
	teams.combat._launch(operator,"Missile",operator.body.position,Vector3.FORWARD*78.,180)
	combat_ticks(1)
	var burst: Array = operator.bursts.back().event
	check(teams.combat.orbs.is_empty() and burst[2] == "Missile" and burst[1].z > 3.6 and bodies[2].hp == 100,"missile explodes against cover and cannot splash through")
	for speed in [29,50]:
		teams.action(1,"sandbox",{})
		bodies[1].position = Vector3(0,30,0)
		bodies[2].position = Vector3(0,30,1)
		bodies[2].velocity = Vector3.BACK*speed
		tick({1:Pilot.BOOST})
		tick({},5)
		var s: Dictionary = teams.state_for(1)
		check(s.players[2].deaths == 0 and bodies[2].hp >= 72 and bodies[2].hp <= 80,"minor collision after pulse")
		check(s.players[1].kills == 0,"no collision kills")
	teams.action(1,"start",{})
	bodies[1].position = Vector3(0,30,0)
	bodies[2].position = Vector3(0,30,1)
	bodies[2].velocity = Vector3.BACK*29
	tick({1:Pilot.BOOST})
	teams.leave(1)
	bodies[1].free()
	bodies.erase(1)
	enter(3,"1")
	tick({},5)
	check(teams.players[3].kills == 0,"rejoin after nonlethal impact")
	wall.free()
	return true

func departures() -> bool:
	duel()
	teams.action(1,"start",{})
	tick({2:Pilot.BOOST},10)
	teams.leave(2)
	bodies[2].free()
	bodies.erase(2)
	tick({},181)
	check(enter(3,"2") == "" and teams.state_for(3).players[3].alive,"overdue reservation granted immediately")
	teams.action(3,"class",{"role":"Operator"})
	check(teams.players[3].role == "Hacker" and teams.players[3].next == "Operator","reconnection still queues changes")
	teams.leave(3)
	bodies[3].free()
	bodies.erase(3)
	for i in 1800:
		bodies[1].position.y = 50
		tick()
	check(teams.phase == "result" and teams.result == "Volt wins","forfeit after grace")
	return true

func contested_flags() -> bool:
	duel()
	teams.action(1,"settings",{"mode":"ctf"})
	teams.action(1,"start",{})
	for volt in [1,3]:
		if volt == 3:
			# Rejoin with a new peer ID and reverse iteration order.
			teams.leave(1)
			bodies[1].free()
			bodies.erase(1)
			check(enter(3,"1") == "","carrier rejoins")
		var ids := [volt,2]
		for team in 2:
			var runner: int = ids[team]
			var thief: int = ids[1-team]
			teams.carriers = [0,0]
			teams.carriers[1-team] = runner
			bodies[runner].position = Teams.BASES[team]
			bodies[thief].position = Teams.BASES[team]
			teams.timer = 2
			teams.before_tick()
			teams.after_tick()
			for id in ids:
				var state: Dictionary = teams.state_for(id)
				check(state.wins == [0,0] and state.carriers == [2,volt],"steal blocks simultaneous capture")
			bodies[thief].position = Teams.BASES[1-team]
			teams.before_tick()
			teams.after_tick()
			check(teams.result == "Draw" and teams.carriers == [2,volt],"both flags held at timeout")
			teams.action(volt,"rematch",{})
			teams.carriers = [2,volt]
			teams.timer = 1
			bodies[runner].position = Teams.BASES[team]
			bodies[thief].hp = 0
			teams.before_tick()
			teams.after_tick()
			for id in ids:
				var state: Dictionary = teams.state_for(id)
				check(state.wins[team] == 1 and state.wins[1-team] == 0 and state.carriers == [0,0]
					and state.result == Teams.TEAM_NAMES[team]+" wins","death returns flag before final capture")
			teams.action(volt,"rematch",{})
	teams.action(3,"sandbox",{})
	enter(4)
	teams.action(3,"start",{})
	teams.leave(3)
	bodies[3].free()
	bodies.erase(3)
	check(enter(5,"1") == "","first slot rejoins behind teammate")
	bodies[4].position = Teams.BASES[1]
	bodies[5].position = Teams.BASES[1]
	teams._resolve()
	check(teams.carriers[1] == 5,"stable slot breaks allied pickup tie")
	return true

func flags_and_sight() -> bool:
	duel()
	enter(3)
	teams.action(1,"settings",{"mode":"ctf"})
	teams.action(1,"start",{})
	bodies[1].position = Vector3(0,20,12)
	bodies[2].position = Vector3(0,20,0)
	teams.aim(1,0,0)
	teams.aim(3,PI,0)
	for i in 3: teams.update_sightings()
	var ally := teams.state_for(3) as Dictionary
	check(2 in ally.sightings and 2 not in ally.outlines,"share sight but not rim")
	teams.aim(1,PI,0)
	bodies[2].position.x += 2
	for i in 60: teams.update_sightings()
	var seen: Dictionary = teams.state_for(1)
	check(is_equal_approx(seen.outlines[2],.5) and seen.sightings[2].position.x == 0,"fade at last known position")
	for i in 60: teams.update_sightings()
	check(teams.state_for(3).sightings.is_empty() and teams.state_for(1).outlines.is_empty(),"contacts expire")
	bodies[1].position = Teams.BASES[1]
	teams._resolve()
	check(teams.carriers[1] == 1,"flag pickup")
	bodies[1].hp = 0
	tick()
	check(not teams.carriers[1] and teams.players[1].respawn > 0,"flag returned on death")
	for i in 3:
		bodies[3].position = Teams.BASES[1]
		teams._resolve()
		bodies[3].position = Teams.BASES[0]
		teams._resolve()
	check(teams.result == "Volt wins" and teams.wins == [3,0],"three captures win")
	return true

func decoy_takeoff() -> bool:
	duel()
	var floor_body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = Vector3(20,1,200)
	floor_body.add_child(shape)
	floor_body.position.y = 49.5
	root.add_child(floor_body)
	teams.players[1].slot = 1
	bodies[1].position = Vector3(0,50.9,0)
	bodies[1].ground = true
	teams.aim(1,0,0)
	teams.action(1,"ability",{})
	tick()
	tick({},44)
	var d: Dictionary = teams.state_for(2).clouds[0].decoy
	check(d.get("owner",0) == 1,"opponent can identify the pilot who deployed the decoy")
	check(not d.flying and not d.jumping and is_equal_approx(d.position.z,-44*Pilot.DT*Pilot.SPRINT_SPEED),"decoy sprints along heading")
	tick({},6)
	d = teams.state_for(2).clouds[0].decoy
	check(d.jumping and not d.flying and d.position.y > 51.5,"decoy jumps before wing deployment")
	tick({},7)
	d = teams.state_for(2).clouds[0].decoy
	check(d.flying and not d.jumping and d.velocity.y > 0 and d == teams.state_for(1).clouds[0].decoy,"both teams see decoy take flight on flat terrain")
	tick({},80)
	d = teams.state_for(2).clouds[0].decoy
	check(d.flying and d.velocity.y < 0 and d.velocity.z < -30,"decoy levels into a glide")
	tick({},103)
	check(not teams.state_for(2).clouds[0].has("decoy"),"decoy expires after four seconds")
	floor_body.free()
	return true

func round_resources() -> bool:
	duel()
	teams.action(1,"settings",{"mode":"elimination"})
	teams.action(1,"start",{})
	for outcome in [1,2,0]:
		for player in teams.players.values():
			player.charges = 0
			player.recharge = 180
			player.armor_cd = 1800
			player.recovery = 240
			player.missile = 60
			player.beacon_cd = 900
			if not outcome or player.id == outcome: player.body.hp = 0
		tick()
		check(teams.phase == "break","round ended")
		teams.action(1,"class",{"role":"Rogue"})
		tick({},300)
		for player in teams.players.values():
			check(player.charges == 3 and not player.recharge and not player.missile,"round starts with full charges")
			check(not player.armor_cd and not player.recovery and not player.body.healing_blocked,"round clears vent penalties")
			check(player.beacon_cd == 0,"round restores beacons")
	return true
