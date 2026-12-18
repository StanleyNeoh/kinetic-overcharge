extends SceneTree

const Teams = preload("res://team_match.gd")
const Pilot = preload("res://pilot.gd")
var failed := 0
var checks := 0
var teams
var bodies := {}

func fire_weapon(held := {}):
	if teams.state_for(1).me.weapon in ["Shotgun","Bow"]:
		teams.action(1,"charge",{})
		tick(held,48)
		if held:
			var to: Vector3 = bodies[2].position-bodies[1].position-bodies[1].eye_offset
			var speed := 130. if teams.players[1].role == "Hacker" else 150.
			to += bodies[2].velocity*to.length()/speed
			teams.aim(1,atan2(-to.x,-to.z),asin(to.normalized().y))
		teams.action(1,"release_charge",{})
	else:
		teams.action(1,"fire",{})

func _initialize():
	await process_frame
	for test in [roster, decoy_takeoff, flags_and_sight, contested_flags, beacons, blink_arrows, blink_wave, respawn_deployables, projectile_parry, blade_combo, blade_wave, sniper_charge, sword, flame_cone, shot_counts, enemy_health, rockets, armor_kit, charge_and_lock, airshots, missile_ammo, operator_and_reload, class_switch, action_view, pursuit_reset, departures, cover, encounters, effects, loadouts, ties, rounds, round_resources, melee, guest_melee]:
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

func shoot_core(core: Dictionary):
	var enemy: Dictionary = teams.players[2]
	enemy.cooldown = 0
	enemy.look = (enemy.body.position+enemy.body.eye_offset).direction_to(core.position)
	teams.action(2,"fire",{})
	combat_ticks(1)

func hold_blink(p: Dictionary, ticks: int):
	for i in ticks:
		p.commands.blink_hold = true
		combat_ticks(1)

func blink_arrows() -> bool:
	duel()
	teams.action(1,"class",{"role":"Rogue"})
	var wall := test_wall()
	var p: Dictionary = teams.players[1]
	p.slot = 1
	var orbs: Array = teams.combat.orbs
	for armed in [true,false]:
		teams.action(1,"ability",{})
		combat_ticks(1)
		check(teams.state_for(1).me.blink_loaded == armed and orbs.is_empty() and not p.blink_cd,"load or cancel without launching")
	for trial in 4:
		var ticks: int = [3,16,16,180][trial]
		p.blink_cd = 0
		p.cooldown = 0
		teams.action(1,"ability",{})
		teams.action(1,"charge",{})
		if trial == 3: teams.aim(1,PI,.5)
		var draw: int = [1,1,24,48][trial]
		combat_ticks(draw)
		check(p.blink_loaded and not p.blink_cd and orbs.is_empty(),"drawing keeps blink loaded")
		teams.action(1,"release_charge",{})
		combat_ticks(1)
		check(not p.blink_loaded and p.blink_cd == 1200 and orbs.size() == 1 and orbs[0].time == 180,"release launches one blink and starts timers")
		check(is_equal_approx(orbs[0].velocity.length(),[55.,55.,95.,150.][trial]),"draw sets blink speed")
		combat_ticks(ticks)
		if ticks == 180:
			check(orbs.is_empty(),"unplanted arrow expires in three seconds")
			break
		check(orbs.size() == 1 and orbs[0].hp == 30 and orbs[0].has("normal") == (ticks == 16),"moving and planted blink anchors")
		if trial in [1,2]:
			var at: Vector3 = orbs[0].position
			combat_ticks(600 if trial == 1 else 1500)
			var me: Dictionary = teams.state_for(1).me
			check(me.blink_planted and not me.blink and me.blink_hp == 30 and orbs[0].position == at,"planted anchor has no expiry")
		if trial < 2:
			hold_blink(p,1)
			check(p.casting == "Blink","channel moving or planted marker")
			shoot_core(orbs[0])
			check(orbs.is_empty() and p.blink_cd > 0,"enemy destroys anchor")
			hold_blink(p,1)
			check(not p.casting and not p.blink_used and orbs.is_empty(),"destroyed anchor denies teleport")
		else:
			bodies[2].position = orbs[0].position+Vector3.BACK
			teams.action(1,"ability",{})
			combat_ticks(1)
			check(not p.blink_used and not p.casting,"tap cannot teleport")
			hold_blink(p,300)
			check(not p.blink_used and orbs.size() == 1,"occupied landing denied")
			bodies[2].position.x = 4
			hold_blink(p,298)
			for action in ["slot_1","fire","charge","melee"]: teams.action(1,action,{})
			hold_blink(p,1)
			check(p.windup == 1 and p.slot == 1 and not p.charging and not p.melee_buffer and orbs.size() == 1,"channel locks weapons")
			combat_ticks(1)
			check(not p.casting and not p.windup and not p.blink_used,"release cancels")
			hold_blink(p,299)
			check(p.windup == 1 and not p.blink_used,"restart requires full five seconds")
			hold_blink(p,1)
			check(p.blink_used and orbs.is_empty() and p.body.position.z < -10,"safe wall teleport")
			p.body.position = Vector3(0,80,0)
	wall.free()
	return true

func blink_wave() -> bool:
	duel()
	teams.action(1,"class",{"role":"Rogue"})
	teams.action(2,"class",{"role":"Rogue"})
	var owner: Dictionary = teams.players[1]
	var attacker: Dictionary = teams.players[2]
	owner.slot = 1
	var surface := test_wall()
	var combat = teams.combat
	for normal in [Vector3.BACK,Vector3.UP,Vector3.ZERO]:
		var direction: Vector3 = Vector3.BACK if normal == Vector3.ZERO else normal
		surface.rotation.x = -PI/2 if normal == Vector3.UP else 0.
		surface.force_update_transform()
		var start: Vector3 = surface.position+direction*(4. if normal == Vector3.ZERO else 1.)
		combat._launch(owner,"Blink",start,-direction*90.,180)
		var arrow: Dictionary = combat.orbs.back()
		arrow.hp = 30
		owner.blink_cd = 1200
		hold_blink(owner,1)
		check(arrow.get("normal",Vector3.ZERO).is_equal_approx(normal),"Blink Arrow surface normal "+str(normal))
		var at: Vector3 = arrow.position
		var sweep := {"axis":Vector3.RIGHT,"position":at+direction*2,"struck":{},"time":20}
		combat._wave(owner,sweep,at,false)
		check(arrow.hp == 30,"friendly wave leaves Blink Arrow intact")
		if normal != Vector3.ZERO:
			sweep.position = at-direction*2
			combat._wave(attacker,sweep,at-direction*.28,true)
			check(arrow.hp == 30,"opposite face protects planted Blink Arrow")
		combat._launch(attacker,"Wave",at+direction*1.2,-direction*90.,60)
		combat.orbs.back().merge({"axis":Vector3.RIGHT,"struck":{}})
		hold_blink(owner,1)
		check(not arrow.hp and not teams.state_for(1).me.blink_hp,"wave destroys Blink Arrow "+str(normal))
		check(not owner.casting and not owner.blink_used and owner.blink_cd > 0,"wave interrupts Blink and preserves cooldown")
		combat.orbs.clear()
	surface.free()
	return true

func respawn_deployables() -> bool:
	duel()
	enter(3)
	var wall := test_wall()
	var hacker: Dictionary = teams.players[1]
	var rogue: Dictionary = teams.players[3]
	teams.action(3,"class",{"role":"Rogue"})
	rogue.team = hacker.team
	rogue.slot = 1
	rogue.body.position = Vector3(-3,80,0)
	teams.aim(3,0,0)
	teams.action(1,"ability",{})
	teams.action(1,"fire",{})
	teams.action(3,"ability",{})
	teams.action(3,"charge",{})
	teams.action(3,"release_charge",{})
	combat_ticks(20)
	check(teams.state_for(2).scanned and teams.state_for(3).me.blink_planted,"teammates have active deployables")
	var beacon_cd: int = hacker.beacon_cd
	teams._spawn(hacker)
	check(teams.combat.beacons.is_empty() and not teams.state_for(2).scanned,"Hacker respawn clears beacon and scan")
	check(hacker.beacon_cd == beacon_cd and teams.state_for(3).me.blink_planted,"respawn preserves cooldown and teammate arrow")
	var blink_cd: int = rogue.blink_cd
	teams._spawn(rogue)
	check(teams.combat.orbs.is_empty() and not teams.state_for(3).me.blink_hp,"Rogue respawn clears anchor and marker")
	check(rogue.blink_cd == blink_cd,"Rogue respawn preserves cooldown")
	wall.free()
	return true

func shot_counts() -> bool:
	duel()
	var p: Dictionary = teams.players[1]
	p.slot = 1
	bodies[1].position = Vector3(0,80,0)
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
	q.body.position = Vector3(0,80,-6)
	teams.aim(2,PI,-.1)
	teams.action(2,"guard",{})
	combat_ticks(1)
	combat._fire_bow(p,p.start.direction_to(q.start),1.)
	combat_ticks(3)
	check(combat.orbs.size() == 1 and combat.orbs[0].owner == 2 and combat.orbs[0].velocity.z > 0,"reflected arrow changes owner and direction")
	combat_ticks(3)
	check(q.body.hp == 100 and p.body.hp == 10 and q.amount == 90,"reflected arrow damage credited to defender")
	p.body.hp = 100
	combat._tool_blast(p,{"target":q.body,"direction":Vector3.FORWARD,"push":1.})
	check(combat.orbs.size() == 1 and combat.orbs[0].kind == "Rocket" and combat.orbs[0].owner == 2,"parry redirects rocket")
	combat_ticks(4)
	check(p.body.hp == 10 and q.body.hp < 100,"returned rocket hits attacker and splash bypasses guard")
	teams.action(2,"unguard",{})
	combat_ticks(1)
	teams.action(2,"guard",{})
	combat_ticks(1)
	check(q.blocking and not q.reflect,"guard tapping cannot refresh reflection")
	return true

func blade_combo() -> bool:
	duel()
	teams.action(1,"class",{"role":"Rogue"})
	var p: Dictionary = teams.players[1]
	p.slot = 0
	teams.action(1,"fire",{})
	tick({},15)
	teams.action(1,"charge",{})
	teams.action(1,"release_charge",{})
	tick({},3)
	check(p.cut == 1 and p.cut_buffer > 0,"early tap waits for katana recovery")
	tick()
	check(p.cut == 2 and p.link == 1. and not p.cut_buffer,"buffered cut chains at normal cadence")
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
	var height: float = wave.position.y-.6
	for i in 60:
		bodies[2].position.y = height
		bodies[2].velocity = Vector3.ZERO
		tick()
		if i == 12: check(teams.combat.beacons.is_empty() and owner.beacon_cd > 0,"charged katana wave breaks a beacon in flight")
		if i == 25: check(bodies[2].hp == 100,"wave takes time to travel")
	check(bodies[2].hp == 55 and teams.combat.orbs.is_empty(),"ranged wave hits once and expires")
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
	bodies[2].position = Vector3(0,90,-5)
	teams.aim(2,PI,-.08)
	teams.aim(1,0,-.08)
	teams.action(2,"guard",{})
	teams.action(1,"fire",{})
	combat_ticks(1)
	check(bodies[2].hp == 100 and bodies[1].hp == 15 and teams.players[2].parry == 10,"timed reflect returns sniper fire")
	combat_ticks(47)
	teams.action(1,"fire",{})
	combat_ticks(1)
	check(bodies[2].hp == 57.5,"held guard halves damage")
	bodies[2].hp = 100
	teams.aim(2,0,0)
	teams.players[1].cooldown = 0
	teams.action(1,"fire",{})
	tick()
	check(bodies[2].hp == 15,"rear shot bypasses guard")
	teams.aim(2,PI,0)
	teams.action(2,"unguard",{})
	teams.action(2,"charge",{})
	tick({},30)
	check(teams.state_for(2).me.charge == 1,"sword fully charged")
	teams.action(2,"release_charge",{})
	tick()
	check(not teams.players[1].alive and teams.players[2].swing > 0,"charged slash at five metres")
	teams.action(1,"sandbox",{})
	teams.action(1,"class",{"role":"Rogue"})
	bodies[1].position = Vector3(0,90,0)
	bodies[2].position = Vector3(0,90,-3)
	teams.aim(1,0,0)
	teams.action(1,"ability1",{})
	tick({},11)
	check(bodies[1].position.z < -4 and bodies[2].hp == 30,"dash through rival exactly once")
	return true

func combat_ticks(count: int):
	for i in count:
		teams.before_tick()
		teams.after_tick()

func flame_cone() -> bool:
	duel()
	teams.action(1,"class",{"role":"Operator"})
	var p: Dictionary = teams.players[1]
	p.slot = 1
	bodies[1].position = Vector3(0,60,0)
	bodies[2].position = Vector3(0,60,-16)
	teams.aim(1,0,-.0375)
	teams.action(1,"fire",{})
	tick()
	check(not p.armor and bodies[2].hp == 100 and p.shot[3] == "Flamethrower","base flame stops before 16 metres")
	bodies[2].position.z = -8
	var seq: int = p.shot_seq
	for i in 5:
		teams.action(1,"fire",{})
		tick()
	check(p.shot_seq == seq,"no early flame tick")
	teams.action(1,"fire",{})
	tick()
	check(p.shot_seq == seq+1 and bodies[2].hp == 94 and not p.reload,"base flame deals 6 every six ticks")
	check(teams.state_for(2).players[2].burning == 10.,"victim sees ten-second burn")
	combat_ticks(19)
	check(bodies[2].healing_blocked,"burn prevents regeneration between ticks")
	check(bodies[2].hp == 94,"no early burn tick")
	teams.action(1,"fire",{})
	tick()
	check(bodies[2].hp == 88,"direct hit refreshes burn without stacking")
	bodies[2].position.z = -20
	combat_ticks(19)
	check(bodies[2].hp == 88,"afterburn waits one third of a second")
	combat_ticks(1)
	check(bodies[2].hp == 87,"burn deals 1 outside flame range")
	combat_ticks(40)
	check(bodies[2].hp == 85,"three burn ticks in one second")
	combat_ticks(19)
	tick({2:Pilot.BOOST})
	check(bodies[2].hp == 75 and not teams.state_for(2).players[2].has("burning"),"boost cancels pending burn and clears warning")
	combat_ticks(40)
	check(bodies[2].hp == 75 and not bodies[2].healing_blocked,"boost extinguishes subsequent ticks")
	tick()
	bodies[2].position = bodies[1].position+Vector3.FORWARD*6.
	bodies[2].hp = 100
	teams.action(1,"fire",{})
	combat_ticks(600)
	check(bodies[2].hp == 65 and teams.state_for(2).players[2].has("burning"),"29 burn ticks before the ten-second mark")
	combat_ticks(1)
	check(bodies[2].hp == 64 and not teams.state_for(2).players[2].has("burning"),"final burn tick and warning expiry at ten seconds")
	combat_ticks(20)
	check(bodies[2].hp == 64,"no burn damage after expiry")
	teams.action(1,"sandbox",{})
	p.slot = 1
	bodies[1].position = Vector3(0,80,0)
	bodies[2].position = Vector3(0,80,-6)
	bodies[2].hp = 7
	teams.action(1,"fire",{})
	combat_ticks(21)
	check(not teams.players[2].alive and p.kills == 1,"lethal burn credits the Operator")
	return true

func enemy_health() -> bool:
	duel()
	enter(3)
	bodies[1].position = Vector3(0,80,0)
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
		tick({1:Pilot.UTILITY|Pilot.USE_TOOL})
		check(bodies[1].tool_cue == "Grapple" and bodies[1].rockets.is_empty(),"grapple only for "+role)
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
		teams.action(1,"detonate",{})
		tick()
		check(bodies[1].hp == before-10,"quarter self splash independent of friendly fire")
		check(bodies[3].hp == (68 if enabled else 100),"friendly fire controls allied rocket splash")
		if enabled: check(is_equal_approx(bodies[3].velocity.x,32.*.35*10./12.),"two-round manual burst reduces splash push")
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
	var newest: Vector3 = bodies[1].rockets.back()[0]
	var remaining: int = bodies[1].rocket_ticks.size()-1
	teams.action(1,"detonate",{})
	tick()
	check(bodies[1].rockets.size() == remaining and bodies[1].rocket_ticks.size() == remaining,"detonate one rocket")
	var burst: Array = teams.players[1].bursts.back().event
	check(burst[2] == "Rocket" and burst[1] == newest,"airburst at newest rocket position")
	check(bodies[1].velocity.length() > 15 and teams.state_for(1).me.reload > 0,"airburst recoil during reload")
	tick({1:Pilot.UTILITY|Pilot.USE_TOOL})
	check(teams.state_for(1).me.ammo == 0 and bodies[1].tool_cue == "Grapple","slot three cannot bypass empty magazine")
	tick({},93)
	check(teams.state_for(1).me.ammo == 6 and not teams.state_for(1).me.reload,"Operator reload completes")
	teams.action(1,"sandbox",{})
	bodies[1].position = Vector3(0,80,0)
	for sample in [[0,40],[6,24],[12,8],[15,0],[16,0]]:
		var blast := {"at":bodies[2].position+Vector3.UP*sample[0],"target":null}
		check(Pilot.Utility.damage(blast,bodies[2]) == sample[1],"airburst falloff "+str(sample))
	teams.aim(1,0.,0.)
	teams.action(1,"fire",{})
	teams.action(1,"detonate",{})
	combat_ticks(1)
	check(bodies[1].rockets.is_empty() and bodies[1].hp < 100 and teams.state_for(1).me.ammo == 5,"same tick launch and detonation")
	check(teams.players[1].bursts.back().event[1].is_equal_approx(Vector3(0,80.6,-1)),"instant burst one metre ahead of eye")
	check(bodies[1].velocity.is_equal_approx(Vector3.BACK*32.),"level instant detonation pushes straight back")
	teams.action(1,"sandbox",{})
	bodies[1].position = Vector3(0,80,0)
	teams.aim(1,0.,-PI/2)
	teams.action(1,"fire",{})
	teams.action(1,"detonate",{})
	combat_ticks(1)
	check(bodies[1].velocity.is_equal_approx(Vector3.UP*32.),"downward instant detonation launches straight up")
	return true

func armor_kit() -> bool:
	duel()
	teams.action(1,"class",{"role":"Operator"})
	var p: Dictionary = teams.players[1]
	bodies[1].position = Vector3(0,90,0)
	bodies[2].position = Vector3(0,90,-14)
	p.slot = 1
	p.ammo[1] = 0
	p.reload = 60
	teams.aim(1,0,0)
	teams.action(1,"ability",{})
	teams.action(1,"fire",{})
	tick()
	check(p.armor == 1800 and bodies[2].hp == 85,"blue flame reaches beyond 12 m and hits for 15")
	check(p.body.hp == 10 and not p.reload and p.ammo[1] == 39,"activation refills an empty tank before same-tick fire")
	bodies[2].position.z = -25.
	combat_ticks(5)
	teams.action(1,"fire",{})
	combat_ticks(1)
	check(bodies[2].hp == 85 and is_equal_approx(p.shot[1].distance_to(p.shot[2]),24.),"blue flames stop at 24 m")
	p.slot = 0
	p.ammo[1] = 1
	combat_ticks(5)
	teams.action(1,"fire",{})
	tick()
	var seq: int = p.shot_seq
	for i in 100:
		teams.action(1,"reload",{})
		teams.action(1,"fire",{})
		combat_ticks(1)
	check(p.shot_seq == seq and not p.reload and not teams.state_for(1).me.ammo and p.ammo[0] == 6,"empty armor cannot reload or spend launcher ammo")
	p.slot = 1

	check(p.shot[teams.combat.Shot.CHARGED],"Overcharge marks blue flames at firing time")
	teams.action(1,"lightning",{})
	tick()
	check(teams.combat.orbs.is_empty(),"retired grenade command cannot spawn a projectile")
	teams.action(1,"ability",{})
	tick()
	check(not p.armor and p.recovery == 240 and teams.state_for(1).me.cd2 == 30.,"manual armor shutdown starts 30 second cooldown")
	check(p.reload == 90,"shutdown starts empty tank reload")
	p.body.hp = 100.
	for i in 1799:
		p.body.position = Vector3(0,80,0)
		p.body.velocity = Vector3.ZERO
		teams.action(1,"ability",{})
		tick()
	check(not p.armor and p.armor_cd == 1,"cannot bypass 30 second cooldown")
	check(p.body.hp == 100.,"cooldown attempts have no health cost")
	p.ammo[1] = 7
	p.ammo[0] = 2
	teams.action(1,"ability",{})
	tick()
	check(p.armor == 1800 and teams.state_for(1).me.cd2 == 0,"reactivate exactly after 30 seconds")
	check(p.body.hp == 10 and p.ammo == [2,40],"activation tops up only the flamethrower tank")
	p.body.hp = 80.
	tick({},60)
	check(p.body.hp == 80,"no armor drain")
	teams.combat._damage(teams.players[2],p,50.)
	check(is_equal_approx(p.body.hp,70.),"80 percent damage resistance")
	check(is_equal_approx(p.body.boost_cost,2.),"armor reduces boost cost by 80 percent")
	bodies[2].position = p.body.position + Vector3.RIGHT*4
	bodies[2].velocity = Vector3.ZERO
	tick({2:Pilot.BOOST})
	check(is_equal_approx(p.body.hp,61.),"armor reduces incoming boost pulse to 9 damage")
	check(is_equal_approx(p.body.damage_taken(Pilot.impact(400)),1.6),"armor reduces maximum impact damage")
	p.body.modifier_id = Pilot.Modifier.UNLIMITED_BOOST
	check(p.body.boost_cost == 0.,"unlimited boost stays free in armor")
	p.body.modifier_id = Pilot.Modifier.STANDARD
	p.body.hp = 1.
	tick()
	check(not p.armor and p.body.hp == 1.,"reserve final HP")
	check(p.armor_cd == 1800,"automatic shutdown also starts a 30 second cooldown")
	p.body.hp = 60
	p.body.continuous = true
	check(p.body.hp == 60 and p.body.healing_blocked and teams.state_for(1).players[1].recovery == 4.,"vent blocks continuous healing")
	check(teams.state_for(1).me.ammo == 40 and p.bursts.back().event[2] == "Vent","exit sound and restored base kit")
	p.armor_cd = 0
	p.body.hp = 29.99
	teams.action(1,"ability",{})
	combat_ticks(1)
	check(not p.armor and not p.armor_cd and p.body.hp == 29.99,"under 30 HP cannot activate")
	p.body.hp = 30.
	teams.action(1,"ability",{})
	combat_ticks(1)
	check(p.armor and p.body.hp == 10.,"exactly 30 HP activates at 10 HP")
	p.body.hp = 1.
	combat_ticks(1)
	check(not p.armor and p.armor_cd,"reserve HP triggers shutdown")
	p.body.hp = 60.
	teams.action(1,"class",{"role":"Rogue"})
	for i in 239:
		p.body.position = Vector3(0,80,0)
		p.body.velocity = Vector3.ZERO
		tick()
	check(p.body.hp == 60 and p.body.healing_blocked,"switch cannot skip vent")
	tick()
	check(p.body.hp > 60 and not p.body.healing_blocked,"regen resumes after four seconds")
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
	teams.action(1,"start",{})
	p.slot = 1
	p.ammo[1] = 3
	p.body.hp = 27
	spawn = p.spawn_id
	for role in ["Operator","Hacker","Rogue","Rogue"]:
		teams.action(2,"class",{"role":role})
	check(p.role == "Hacker" and p.next == "Rogue" and p.spawn_id == spawn,"live changes only update next class")
	check(p.body.hp == 27 and p.slot == 1 and p.ammo[1] == 3,"queued changes keep active loadout")
	p.body.hp = 0
	tick({},181)
	check(p.role == "Rogue" and p.spawn_id == spawn+1,"queued class on LTS return")
	return true

func guest_melee() -> bool:
	duel()
	teams.action(1,"settings",{"mode":"elimination"})
	teams.action(1,"start",{})
	bodies[1].position = Vector3(0,30,0)
	bodies[2].position = Vector3(0,32,0)
	var stream := preload("res://movement_stream.gd").new()
	var flags := Pilot.UTILITY | Pilot.REEL
	stream.receive(1,[[0.0,-1.5,Vector2.ZERO,flags]])
	teams.aim(2,0,-1.5)
	teams.action(2,"melee",{})
	teams.aim(2,0,0)
	for i in 4:
		if i == 3:
			bodies[2].tethered = true
			bodies[2].anchor = bodies[1].position
			bodies[2].rope_length = 2.0
		teams.before_tick()
		bodies[1].step([0.0,0.0,Vector2.ZERO,0])
		stream.advance(bodies[2])
		teams.after_tick()
		check(teams.players[1].alive == (i < 3),"wait for buffered movement slot")
	check(teams.wins == [0,1] and teams.players[2].kills == 1,"vertical reel melee scores round")
	check(bodies[2].tethered and bodies[2].rope_length < 2,"strike preserves reel")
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
	check(teams.action(1,"melee",{}) != "","Pursuit stays unarmed")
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
			teams.aim(1,-.10 if slot==1 or role=="Operator" else 0.,-.07)
			fire_weapon(glide)
			tick(glide,20)
			check(bodies[2].hp < 100 and bodies[2].deployed,"gliding hit %s %d" % [role,slot])
			var s: Dictionary = teams.state_for(1)
			if role == "Operator" and slot == 0:
				teams.action(1,"reload",{})
				tick(glide)
				check(s.me.ammo == 5 and teams.state_for(1).me.reload > 0,"Operator rocket reload")
				continue
			if s.me.weapon in ["Katana","Bow"]:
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
	teams.action(2,"ability2",{})
	tick({2:Pilot.BOOST})
	check(bodies[2].armored and is_equal_approx(bodies[2].hp,10.-2.),"armor reduces boost damage")
	tick({2:Pilot.WING})
	tick({2:Pilot.WING},65)
	check(not bodies[2].frozen and bodies[2].deployed,"beacon leaves wings active")
	check(teams.state_for(2).me.weapon == "Flamethrower","armor keeps flame kit")
	for i in 1740:
		for body in bodies.values():
			body.position = Vector3(0,70,0) if body == bodies[1] else Vector3(0,70,-10)
			body.velocity = Vector3.ZERO
		tick({2:Pilot.WING})
	check(bodies[2].deployed and not bodies[2].armored,"armor expiry")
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
	check(bodies[2].hp == 55 and bodies[2].velocity.z > 0 and bodies[2].velocity.z <= 15,"opponent pulse impulse")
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
	teams.action(1,"detonate",{})
	combat_ticks(1)
	check(teams.players[1].bursts.back().event[1].z > 3.6 and bodies[2].hp == 100,"close wall clips instant burst and blocks splash")
	var operator: Dictionary = teams.players[1]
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
		check(s.players[2].deaths == 0 and bodies[2].hp >= 47 and bodies[2].hp <= 55,"minor collision after pulse")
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
