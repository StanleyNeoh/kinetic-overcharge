extends SceneTree

const Teams = preload("res://team_match.gd")
const Pilot = preload("res://pilot.gd")
var failed := 0
var checks := 0
var teams
var bodies := {}

func fire_weapon(held := {}):
	if teams.state_for(1).me.weapon == "Autocannon":
		teams.action(1,"charge",{})
		tick(held,48)
		teams.action(1,"release_charge",{})
	else:
		teams.action(1,"fire",{})

func _initialize():
	await process_frame
	for test in [roster, decoy_takeoff, moving_bot_stall, flags_and_sight, contested_flags, beacons, beacon_defense, stall_time, blade_combo, blade_wave, sniper_charge, sword, flame_cone, shot_counts, laser_spread, enemy_health, rockets, armor_kit, charge_and_lock, airshots, missile_ammo, operator_and_reload, class_switch, action_view, pursuit_reset, departures, cover, encounters, effects, loadouts, ties, rounds, round_resources, melee, guest_melee]:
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

func beacons() -> bool:
	duel()
	bodies[1].position = Vector3(0,100,0)
	bodies[2].position = Vector3(0,118,-92)
	teams.aim(1,0,0)
	teams.action(1,"charge_beacon",{})
	for i in 15:
		teams.before_tick()
		teams.after_tick()
	teams.action(1,"throw_beacon",{})
	tick()
	check(teams.state_for(1).beacons[0].time == 30.,"thrown beacon lasts 30 seconds")
	check(not teams.state_for(2).scanned,"outside initial beacon range")
	for i in 60:
		teams.before_tick()
		teams.after_tick()
	check(teams.state_for(2).scanned and is_equal_approx(teams.state_for(2).beacons[0].position.z,-8.),"minimum throw travels eight metres per second")
	combat_ticks(1739)
	check(teams.combat.beacons.size() == 1,"thrown beacon remains until 30 seconds")
	combat_ticks(1)
	check(teams.combat.beacons.is_empty(),"throw expires at 30 seconds")
	teams.action(1,"charge_beacon",{})
	tick({},75)
	check(teams.state_for(1).me.beacon_speed == 63.,"full speed at 1.25 seconds")
	tick({},30)
	teams.action(1,"throw_beacon",{})
	tick()
	check(teams.combat.beacons.back().velocity == Vector3.FORWARD*63.,"extra hold cannot exceed maximum speed")
	teams.action(1,"charge_beacon",{})
	tick({},20)
	teams.action(1,"cancel_beacon",{})
	teams.action(1,"throw_beacon",{})
	tick()
	check(teams.state_for(1).me.beacon_slots == 2,"cancelled beacon costs no charge")
	teams.action(1,"sandbox",{})
	enter(3)
	var p: Dictionary = teams.players[1]
	bodies[1].position = Vector3(0,100,0)
	bodies[2].position = Vector3(0,100,-10)
	bodies[3].position = Vector3(30,100,0)
	p.slot = 0
	teams.aim(1,0,-.05)
	for i in 4:
		teams.action(1,"ability",{})
		tick()
	var s: Dictionary = teams.state_for(1)
	check(s.beacons[0].radius == 90.0,"90 m radar range")
	check(s.beacons.size() == 3 and s.me.beacon_slots == 0 and s.me.cd1 > 14 and s.beacons[0].time > 29 and s.beacons[0].time <= 30,"max three active beacons")
	check(s.contacts == [2] and teams.state_for(3).contacts == [2],"scan unique and shared with ally")
	var foe: Dictionary = teams.state_for(2)
	check(foe.scanned and foe.contacts.is_empty() and foe.beacons.size() == 3,"opponent sees scan area only")
	check(foe.beacon_multiplier == 1.5 and not s.has("beacon_multiplier"),"immediate victim warning")
	check(s.amplified == {2:1.5},"owner sees initial tier")
	teams.combat._damage(p,teams.players[2],12.)
	check(bodies[2].hp == 82 and p.receipts.back().event[5] == 1.5,"overlap grants one 1.5x bonus")
	combat_ticks(296)
	check(not teams.state_for(2).beacons[0].revealed,"hidden before five seconds")
	check(teams.state_for(2).beacon_multiplier == 1.5,"first tier until five seconds")
	bodies[2].hp = 100
	p.slot = 1
	teams.action(1,"fire",{})
	tick()
	check(teams.state_for(2).beacons[0].revealed,"discovered at five seconds")
	check(teams.state_for(2).beacon_multiplier == 2.,"double at five seconds")
	check(teams.state_for(1).amplified == {2:2.} and teams.state_for(3).amplified.is_empty(),"only beacon owner sees doubled damage")
	check(bodies[2].hp == 76 and p.hit == "MINI CRIT","overlap awards exactly double laser damage")
	tick({},4)
	teams.aim(1,0,.025)
	teams.action(1,"fire",{})
	tick()
	check(bodies[2].hp == 40 and p.hit == "CRITICAL","headshot stays triple")
	teams.combat._damage(teams.players[3],teams.players[2],5.)
	check(bodies[2].hp == 35,"friendly beacon does not amplify another Hacker")
	combat_ticks(594)
	check(teams.state_for(2).beacon_multiplier == 2.,"double until 15 seconds")
	combat_ticks(1)
	check(teams.state_for(2).beacon_multiplier == 3. and teams.state_for(1).amplified == {2:3.},"triple at 15 seconds")
	bodies[2].hp = 100
	teams.combat._damage(p,teams.players[2],12.)
	check(bodies[2].hp == 64,"triple body damage")
	check(teams.state_for(1).me.beacon_slots == 1 and teams.combat.beacons.size() == 3,"charge returns before expiry")
	bodies[2].position = s.beacons[0].position+Vector3.UP*91.
	check(teams.state_for(1).contacts.is_empty() and not teams.state_for(2).scanned,"altitude counts for range")
	tick()
	check(teams.state_for(2).beacons[0].revealed,"discovery survives exit")
	bodies[2].position = s.beacons[0].position+Vector3.RIGHT*89.
	tick()
	check(teams.state_for(2).beacon_multiplier == 1.5,"re-entry resets exposure")
	var oldest: int = teams.combat.beacons.front().expires
	teams.action(1,"ability1",{})
	tick()
	check(teams.combat.beacons.size() == 3 and teams.combat.beacons.front().expires > oldest and teams.combat.beacons.back().expires == teams.combat.combat_tick+1800,"fourth placement replaces oldest for 30 seconds")
	teams.combat.combat_tick = teams.combat.beacons.back().expires-1
	tick()
	check(teams.state_for(1).contacts.is_empty() and teams.state_for(1).me.beacon_slots == 3,"all expire independently")
	return true

func beacon_defense() -> bool:
	duel()
	var combat = teams.combat
	var hacker: Dictionary = teams.players[1]
	var rival: Dictionary = teams.players[2]
	bodies[1].position = Vector3(0,80,-20)
	bodies[2].position = Vector3(0,97.4,0)
	teams.action(1,"ability1",{})
	combat_ticks(1)
	var core: Dictionary = combat.beacons.front()
	var missile := {"position":bodies[2].position,"velocity":Vector3.FORWARD*78.,"team":hacker.team}
	combat._steer_missile(missile,{"body":rival.body,"start":missile.position+Vector3.RIGHT,"freeze":0})
	check(is_equal_approx(missile.velocity.length(),78.) and is_equal_approx(rad_to_deg(Vector3.FORWARD.angle_to(missile.velocity)),3.5),"friendly field preserves speed and limited turn")
	missile.team = rival.team
	combat._steer_missile(missile,hacker)
	check(is_equal_approx(missile.velocity.length(),19.5) and missile.target == 0,"hostile field jams and quarters missile speed")
	missile.position += Vector3.UP*95.
	combat._steer_missile(missile,hacker)
	check(is_equal_approx(missile.velocity.length(),78.),"missile recovers outside field")
	combat._damage_beacon(hacker,core,100.)
	check(core.hp == 45,"friendly damage ignored")
	rival.slot = 1
	teams.aim(2,0,0)
	for i in 3:
		teams.action(2,"fire",{})
		combat_ticks(4)
	check(teams.state_for(2).beacons[0].hp == 9,"laser damages the core")
	teams.action(2,"fire",{})
	combat_ticks(1)
	check(combat.beacons.is_empty() and not teams.state_for(2).scanned and teams.state_for(1).contacts.is_empty(),"destroyed beacon stops scanning")
	check(teams.state_for(1).me.beacon_slots == 2 and rival.kills == 0,"no refund or pilot kill")
	teams.action(1,"ability1",{})
	teams.action(2,"class",{"role":"Operator"})
	teams.action(2,"slot_1",{})
	tick({},5)
	teams.action(2,"fire",{})
	tick({},12)
	check(combat.beacons.is_empty() and bodies[2].rockets.is_empty(),"direct rocket destroys hostile beacon")
	return true

func blade_combo() -> bool:
	duel()
	teams.action(1,"class",{"role":"Rogue"})
	var p: Dictionary = teams.players[1]
	p.slot = 1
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
	teams.players[1].slot = 1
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
	var height: float = wave.position.y-.6
	for i in 60:
		bodies[2].position.y = height
		bodies[2].velocity = Vector3.ZERO
		tick()
		if i == 25: check(bodies[2].hp == 100,"wave takes time to travel")
	check(bodies[2].hp == 45 and teams.combat.orbs.is_empty(),"ranged wave hits once and expires")
	return true

func sniper_charge() -> bool:
	duel()
	teams.action(1,"class",{"role":"Rogue"})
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
	teams.players[2].slot = 1
	bodies[1].position = Vector3(0,90,0)
	bodies[2].position = Vector3(0,90,-5)
	teams.aim(2,PI,0)
	teams.aim(1,0,-.08)
	teams.action(2,"guard",{})
	for kit in [["Hacker",0],["Hacker",1],["Rogue",0]]:
		teams.action(1,"class",{"role":kit[0]})
		teams.players[1].slot = kit[1]
		teams.players[1].cooldown = 0
		fire_weapon()
		tick()
		check(bodies[2].hp == 100 and teams.players[2].parry == 10,"front guard "+str(kit))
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
	teams.action(1,"ability2",{})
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
	check(bodies[2].hp == 69 and not teams.state_for(2).players[2].has("burning"),"boost cancels pending burn and clears warning")
	combat_ticks(40)
	check(bodies[2].hp == 69 and not bodies[2].healing_blocked,"boost extinguishes subsequent ticks")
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

func tap_autocannon():
	teams.action(1,"charge",{})
	teams.action(1,"release_charge",{})
	combat_ticks(1)

func shot_counts() -> bool:
	duel()
	bodies[1].position = Vector3(0,60,0)
	bodies[2].position = Vector3(0,60,-6)
	teams.aim(1,0,-.08)
	for shot in range(1,5):
		tap_autocannon()
		check(teams.players[1].ammo[0] == 6-shot and bodies[2].hp == 100-25*shot,"tap shot %d consumes one round and deals 25"%shot)
		check(teams.players[2].alive == (shot < 4),"four taps to eliminate a full-health pilot")
		if shot < 4: combat_ticks(14)
	check(teams.state_for(1).me.capacity == 6 and not teams.players[1].reload,"two rounds left after four taps")
	combat_ticks(13)
	tap_autocannon()
	check(teams.players[1].ammo[0] == 2,"tap before 0.25 seconds is blocked")
	tap_autocannon()
	check(teams.players[1].ammo[0] == 1,"tap at 0.25 seconds fires")
	combat_ticks(14)
	tap_autocannon()
	check(teams.players[1].ammo[0] == 0 and teams.players[1].reload > 0,"sixth tap starts automatic reload")
	for spec in [["Hacker",0,1,1],["Hacker",1,9,3],["Operator",0,2,1],["Operator",1,17,17],["Rogue",0,2,1],["Rogue",1,2,2]]:
		for critical in [false,true]:
			teams.action(1,"sandbox",{})
			teams.action(1,"class",{"role":spec[0]})
			var p: Dictionary = teams.players[1]
			p.slot = spec[1]
			var shots := 0
			var elapsed := 0
			var distance := 3. if p.role == "Rogue" and p.slot == 1 else 6.
			teams.aim(1,0,.025 if critical else -.08)
			while teams.players[2].alive and elapsed < 300:
				bodies[1].position = Vector3(0,60,0)
				bodies[2].position = Vector3(0,60,-distance)
				for body in bodies.values(): body.velocity = Vector3.ZERO
				if p.role == "Hacker" and p.slot == 0:
					if not p.charging:
						teams.action(1,"charge",{})
					elif p.charging == teams.combat.CHARGE_TICKS:
						teams.action(1,"release_charge",{})
						shots += 1
				elif not p.reload and (not p.cooldown or (p.role == "Operator" and p.slot == 1 and p.cooldown == 1)):
					teams.action(1,"fire",{})
					shots += 1
				tick()
				elapsed += 1
			var kit: String = teams.state_for(1).me.weapon
			print("DUEL ",kit," critical=",critical," shots=",shots," ticks=",elapsed)
			if kit == "Flamethrower": check(elapsed == 97,"1.6 seconds from first hit to lethal hit")
			check(not teams.players[2].alive and shots == spec[3 if critical else 2],"shots to kill "+kit)
			if critical and kit not in ["Katana","Flamethrower"]:
				check(p.receipts.back().event[3],"lethal headshot retained "+kit)
				var base: int = teams.combat.KITS[p.role][p.slot].power
				check(p.receipts.back().event[2] == 3*base,"triple critical damage "+kit)
	return true

func laser_spread() -> bool:
	duel()
	var p: Dictionary = teams.players[1]
	bodies[1].position = Vector3(0,80,0)
	bodies[2].position = Vector3(0,80,-150)
	teams.aim(1,0,-.004)
	teams.action(1,"charge",{})
	combat_ticks(48)
	teams.action(1,"release_charge",{})
	combat_ticks(1)
	var rays: PackedVector3Array = p.shot[teams.combat.Shot.PELLETS]
	check(rays.size() == 5 and rays[1].distance_to(rays[3]) > 3.,"five distinct long-range beams")
	check(bodies[2].hp == 75 and p.ammo[0] == 5,"one beam hits at 150 m for tap damage")
	return true

func enemy_health() -> bool:
	duel()
	enter(3)
	bodies[1].position = Vector3(0,80,0)
	bodies[2].position = Vector3(0,80,-8)
	teams.aim(1,0,-.06)
	check(teams.state_for(1).me.health.is_empty(),"no health before damage")
	tap_autocannon()
	check(teams.state_for(1).me.health[2] == Vector2(75,1),"health after explosive tap")
	check(teams.state_for(3).me.health.is_empty(),"private to attacker")
	for i in 135:
		for id in bodies:
			bodies[id].position.y = 80
			bodies[id].velocity = Vector3.ZERO
		tick()
	check(is_equal_approx(teams.state_for(1).me.health[2].y,.5),"half faded after 2.25s")
	teams.combat._damage(teams.players[1],teams.players[2],5.)
	check(teams.state_for(1).me.health[2] == Vector2(70,1),"fresh damage resets fade")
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
	check(is_equal_approx(p.body.boost_cost,3.2),"armor reduces boost cost by 80 percent")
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

func stall_time() -> bool:
	duel()
	bodies[1].position = Vector3(0,80,0)
	bodies[2].position = Vector3(0,80,-10)
	var q: Dictionary = teams.players[2]
	teams.players[1].slot = 1
	teams.action(1,"ability1",{})
	combat_ticks(1)
	for miss in [Vector2(0,-.09),Vector2(.055,0)]:
		teams.aim(1,miss.x,miss.y)
		teams.action(1,"ability2",{})
		combat_ticks(1)
		check(not q.tracked and not teams.state_for(1).me.ready_target,"lower body and wide near misses do not acquire")
	teams.aim(1,.045,0)
	combat_ticks(1)
	check(teams.state_for(1).me.ready_target == 2,"small margin beside the head")
	teams.aim(1,.025,-.05)
	combat_ticks(1)
	check(teams.state_for(1).me.ready_target == 2,"upper chest is in the Stall guide")
	teams.action(1,"ability2",{})
	combat_ticks(1)
	check(q.tracked and q.body.frozen and q.body.motion_rate == 0,"instant freeze on press")
	teams.aim(1,.2,0)
	combat_ticks(23)
	check(q.body.frozen and q.tracked,"tracking is more forgiving after acquisition")
	teams.aim(1,1.,0)
	combat_ticks(1)
	check(q.slow == 299 and not q.tracked,"turning away starts recovery")
	teams.aim(1,0,0)
	combat_ticks(299)
	check(not q.tracked and not q.slow,"regaining sight requires a fresh press")
	q.body.crouched = true
	teams.action(1,"ability2",{})
	combat_ticks(1)
	check(not q.tracked,"standing head height misses crouching target")
	teams.aim(1,0,-.09)
	teams.action(1,"ability2",{})
	combat_ticks(1)
	check(q.body.frozen,"aim follows the crouched chest")
	q.body.crouched = false
	teams.aim(1,0,0)
	var original: Vector3 = q.body.position
	q.body.position.z -= 180
	combat_ticks(1)
	check(not q.body.frozen and not q.tracked,"leaving coverage ends tracking immediately")
	q.body.position = original
	teams.action(1,"ability2",{})
	combat_ticks(1)
	teams.action(2,"class",{"role":"Rogue"})
	teams.action(2,"ability1",{})
	combat_ticks(1)
	check(not q.body.frozen and not q.tracked and 2 not in teams.state_for(1).contacts,"smoke breaks Stall and hides from radar")
	teams.combat.clouds.clear()
	q.body.velocity = Vector3.FORWARD*12
	teams.action(1,"ability2",{})
	combat_ticks(1)




































	var at: Vector3 = q.body.position
	var momentum: Vector3 = q.body.velocity
	check(q.body.frozen and q.body.motion_rate == 0,"fresh hit freezes during recovery")
	# Keep the caster stationary while the airborne target steps.
	for i in 12:
		teams.before_tick()
		q.body.step([0.,0.,Vector2.ZERO,0])
		teams.after_tick()
	check(q.body.position == at and q.body.velocity == momentum,"tracking suspends motion and preserves momentum")
	teams.aim(1,1.,0)
	for i in 300:
		teams.before_tick()
		teams.after_tick()
		if i == 149: check(q.body.motion_rate == .5,"halfway through recovery")
	check(not q.body.frozen and q.body.motion_rate == 1. and q.slow == 0,"full recovery in five seconds")
	return true

func charge_and_lock() -> bool:
	duel()
	bodies[1].position = Vector3(0,80,0)
	bodies[2].position = Vector3(0,80,-10)
	teams.players[1].slot = 1
	tick()
	check(not teams.state_for(1).me.ready_target,"Stall requires coverage")
	teams.action(1,"ability1",{})
	tick()
	check(teams.state_for(1).me.ready_target == 2,"Stall brackets over enemy")
	teams.aim(1,PI/2,0)
	tick()
	check(not teams.state_for(1).me.ready_target,"no brackets outside cone")
	teams.combat.beacons.clear()
	teams.players[1].slot = 0
	teams.aim(1,0,-.05)
	enter(3)
	enter(4)
	bodies[4].position = bodies[2].position + Vector3.RIGHT*2.
	bodies[4].velocity = bodies[2].velocity
	teams.action(1,"fire",{})
	tick()
	check(teams.players[1].ammo[0] == 6 and bodies[2].hp == 100,"no instant Autocannon fire")
	teams.action(1,"charge",{})
	tick({},47)
	teams.action(1,"release_charge",{})
	tick()
	check(not teams.players[1].charging and teams.players[1].ammo[0] == 5 and bodies[2].hp == 75,"release just before full charge fires a tap")
	check(bodies[4].hp < 100 and not teams.players[1].shot[teams.combat.Shot.CHARGED],"tap has splash")
	teams.action(1,"charge",{})
	tick({},48)
	check(teams.state_for(1).me.charge == 1 and teams.state_for(1).me.ammo == 5,"full charge takes 0.8 seconds without spending ammo")
	teams.action(1,"release_charge",{})
	tick()
	check(teams.players[1].shot[teams.combat.Shot.PELLETS].size() == 5 and not teams.players[2].alive and teams.state_for(1).me.ammo == 4, "charged release fires five pellets for one round")
	check(bodies[4].hp < 96,"charged pellets add splash damage")
	# Reset the lethal spread before testing missile acquisition.
	teams.action(1,"sandbox",{})
	bodies[1].position = Vector3(0,80,0)
	bodies[2].position = Vector3(0,80,-10)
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
	p.ammo[0] = 1
	fire_weapon()
	tick()
	check(p.reload > 0 and p.ammo[0] == 0,"last shot reloads automatically")
	teams.action(1,"swap",{})
	tick()
	check(p.reload == 0 and p.ammo[0] == 0,"swap cancels reload")
	teams.action(1,"swap",{})
	tick({},2)
	check(p.reload > 0,"empty weapon reloads on equip")
	tick({},96)
	check(p.ammo[0] == 6 and not p.reload,"automatic refill")
	p.ammo[0] = 2
	teams.action(1,"reload",{})
	tick()
	fire_weapon()
	tick()
	check(p.ammo[0] == 1 and not p.reload,"charge cancels partial reload")
	fire_weapon()
	tick()
	check(p.ammo[0] == 0 and p.reload > 0,"charged shot empties magazine and reloads")
	return true

func class_switch() -> bool:
	duel()
	var p: Dictionary = teams.players[2]
	p.body.position = Vector3(6,23,-9)
	p.body.hp = 37
	p.ammo[0] = 1
	p.cooldown = 9
	p.beacon_ready.append(42)
	p.slow = 7
	var spawn: int = p.spawn_id
	check(teams.action(2,"class",{"role":"Unknown"}) != "", "reject invalid class")
	teams.action(2,"class",{"role":"Rogue"})
	check(p.role == "Rogue" and p.spawn_id == spawn and p.body.position == Vector3(6,23,-9),"sandbox changes in place")
	check(p.body.hp == 37 and p.cooldown == 9 and p.slow == 7,"no sandbox heal or timer reset")
	teams.action(2,"class",{"role":"Hacker"})
	check(p.ammo[0] == 1 and p.beacon_ready == [42],"switching back preserves magazines and abilities")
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
	teams.action(1,"ability1",{})
	tick()
	teams.aim(1,-PI/2,0)
	fire_weapon()
	bodies[2].hp = 45
	teams.action(1,"ability2",{})
	teams.aim(1,0,0)
	tick()
	check(teams.players[1].casting == "Stall","acquire with press view")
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
			bodies[2].position = Vector3(0,30,-3 if role=="Rogue" and slot==1 else -6)
			for body in bodies.values():
				body.velocity = Vector3.RIGHT*12
				body.deployed = true
				body.axis = Vector3.RIGHT
			if slot == 1:
				teams.action(1,"swap",{})
				tick(glide,15)
			teams.aim(1,-.10 if role=="Operator" and slot==0 else 0.,-.07)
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
		teams.action(2,"ability2",{})
		teams.before_tick()
		check(is_equal_approx(bodies[2].velocity.length(),48.0 if speed == 0 else 400.0),"redirect launch and cap")
		teams.after_tick()
		tick({},18)
	teams.action(1,"class",{"role":"Rogue"})
	bodies[1].velocity = Vector3.BACK*40
	bodies[1].deployed = true
	teams.action(1,"ability2",{})
	tick()
	check(is_equal_approx(bodies[1].axis.z,-1) and absf(bodies[1].velocity.z+64)<0.1,"redirect 180")
	check(teams.state_for(1).me.charges == 2,"charge spent")
	teams.action(1,"ability1",{})
	tick()
	var s: Dictionary = teams.state_for(1)
	check(s.clouds.size() == 1 and s.clouds[0].radius == 15 and s.me.charges == 0,"spend remaining on smoke")
	check(s.clouds[0].decoy.flying and s.clouds[0].decoy.velocity.normalized().is_equal_approx(teams.players[1].look),"airborne smoke decoy follows aim")
	tick()
	var moved: Dictionary = teams.state_for(2).clouds[0].decoy
	check(moved.position != s.clouds[0].position and moved == teams.state_for(1).clouds[0].decoy,"shared decoy movement")
	teams.action(1,"sandbox",{})
	teams.action(1,"class",{"role":"Hacker"})
	teams.action(2,"class",{"role":"Operator"})
	bodies[1].position = Vector3(0,70,0)
	bodies[2].position = Vector3(0,70,-10)
	teams.action(1,"ability1",{})
	tick()
	for i in 300:
		if i == 0: teams.action(1,"ability2",{})
		teams.before_tick()
		teams.after_tick()
		if i == 0: check(teams.state_for(2).players[2].tracked,"target warned")
	check(bodies[2].frozen,"stall lock")
	var at: Vector3 = bodies[2].position
	teams.action(2,"ability2",{})
	teams.action(1,"ability1",{})
	tick({2:Pilot.BOOST})
	check(bodies[2].position != at and not bodies[2].frozen and is_equal_approx(bodies[2].hp,10.-3.2),"armor breaks Stall and reduces boost damage")

	tick({},24)
	check(2 in teams.state_for(1).contacts and bodies[2].armored,"beacon detects armored enemy")
	tick({2:Pilot.WING})
	tick({2:Pilot.WING},65)
	check(not bodies[2].frozen and bodies[2].deployed,"beacon leaves wings active")
	check(teams.state_for(2).me.weapon == "Flamethrower","armor keeps flame kit")
	for i in 1710:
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
	check(bodies[1].hp == 84 and bodies[2].hp == 84,"simultaneous boost protection")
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
	check(teams.combat.beacons.size() == 1 and bodies[2].hp == 1,"amplified contact cannot kill")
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
	teams.action(1,"release_charge",{})
	teams.action(1,"ability1",{})
	tick({},25)
	check(bodies[2].hp == 100 and 2 in teams.state_for(1).contacts,"wall stops hit but allows scan")
	teams.action(1,"ability2",{})
	tick()
	check(not teams.players[2].slow,"wall blocks Stall under coverage")
	bodies[1].position.z = 4.5
	bodies[2].position.z = 2.5
	teams.action(1,"melee",{})
	tick({1:Pilot.UTILITY})
	check(bodies[2].hp == 100,"wall stops melee")
	teams.action(1,"class",{"role":"Rogue"})
	teams.players[1].slot = 1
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

func moving_bot_stall() -> bool:
	duel()
	var bot := preload("res://practice_bot.gd").new(true)
	var target: Pilot = bodies[2]
	var caster: Pilot = bodies[1]
	caster.position = Vector3(0,60,0)
	target.position = Vector3(0,60,-24)
	target.velocity = Vector3.RIGHT*8
	target.deployed = true
	target.axis = Vector3.RIGHT
	teams.action(1,"ability1",{})
	teams.before_tick()
	teams.after_tick()
	var start := target.position
	var frozen_at := Vector3.ZERO
	for i in 332:
		# Keep the caster alive through the bot's return fire for the full lock.
		caster.hp = 100
		var aim := caster.position.direction_to(target.position)
		teams.aim(1,atan2(-aim.x,-aim.z),asin(aim.y))
		if i == 0: teams.action(1,"ability2",{})
		var cmd := bot.think(teams,2)
		teams.before_tick()
		target.step(cmd)
		teams.after_tick()
		if i == 0: frozen_at = target.position
	print("Stall against moving bot: ",start.distance_to(frozen_at)," m during lock, ",frozen_at.distance_to(target.position)," m after")
	check(target.frozen and target.position == frozen_at and frozen_at == start,"moving bot stops on first tick")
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
	teams.action(1,"class",{"role":"Rogue"})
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
			player.beacon_ready.append(teams.combat.combat_tick+900)
			if not outcome or player.id == outcome: player.body.hp = 0
		tick()
		check(teams.phase == "break","round ended")
		teams.action(1,"class",{"role":"Rogue"})
		tick({},300)
		for player in teams.players.values():
			check(player.charges == 3 and not player.recharge and not player.missile,"round starts with full charges")
			check(not player.armor_cd and not player.recovery and not player.body.healing_blocked,"round clears vent penalties")
			check(player.beacon_ready.is_empty(),"round restores beacons")
	return true
