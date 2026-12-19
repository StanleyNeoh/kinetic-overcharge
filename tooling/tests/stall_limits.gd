extends SceneTree

# run_stall_limits.py replaces this reference only in the private probe copy.
const Teams = preload("res://team_match.gd")
const Pilot = preload("res://pilot.gd")
const HOLD := 600
const REST := 60
var rows := 0
var failures := 0

func block(at: Vector3, size: Vector3):
	var body := StaticBody3D.new()
	var hit := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	hit.shape = box
	body.add_child(hit)
	body.position = at
	root.add_child(body)

func run_case(role: String, chained: bool, scenario: String, distance: int):
	var teams := Teams.new()
	var attackers := [1,3] if chained else [1]
	for id in 4:
		var body := Pilot.new()
		root.add_child(body)
		teams.join(id+1,body,str(id+1))
	teams.action(1,"sandbox",{})
	teams.action(2,"class",{"role":role})
	teams.action(4,"class",{"role":"Rogue"})
	if scenario in ["return_fire","free_fire"]: teams.settings.respawns = 0
	teams.action(1,"start",{})
	var q: Dictionary = teams.players[2]
	var start := Vector3(0,.903,-distance)
	q.body.position = start
	teams.players[4].body.position = start+Vector3.FORWARD*3
	for id in [1,3]:
		var caster: Dictionary = teams.players[id]
		caster.body.position = Vector3(-1 if id == 1 else 1,.903,0)
		caster.slot = 1
	teams.action(1,"ability1",{})
	teams.before_tick()
	teams.after_tick()
	if scenario == "spent":
		q.charges = 0
		q.recharge = 900
		q.armor_cd = 900
		q.beacon_ready = [900,900,900]
	var freeze := 0
	var budget := 0
	var max_budget := 0
	var clear := 0
	var tracked := 0
	var full := 0
	var attempts := 0
	var hit_count := 0
	var broken := 0
	var clear_tick := 0
	var rate := -1.
	var recovered := -1.
	var travel := 0.
	var death := 0
	var fired := 0
	var cleared := 0
	var boosts := 0
	var response := scenario in ["sprint","boost","return_fire","free_fire"]
	var wall := response or scenario in ["cover","pressure","late","burst","free"]
	var move := Vector2.RIGHT if wall or scenario in ["spent","smoke","armor","destroy"] else Vector2.ZERO
	for step in range(1,HOLD+REST+1):
		if step == 31:
			match scenario:
				"smoke": teams.action(4,"ability1",{})
				"armor": teams.action(2,"ability2",{})
				"destroy":
					var core: Dictionary = teams.combat.beacons.front()
					teams.combat._damage_beacon(q,core,teams.combat.BEACON_HP)
		var active: int = attackers[((step-1)/15)%attackers.size()]
		var gap := scenario == "gap" and step%15 == 0
		for id in attackers:
			var p: Dictionary = teams.players[id]
			var eye: Vector3 = p.body.position+p.body.eye_offset
			var head: Vector3 = q.body.position+q.body.eye_offset
			var visible: bool = q.id not in p.smoked and not p.blind and not p.body.ray(eye,head)
			if not p.alive or id != active or step > HOLD or gap or not visible:
				p.look = Vector3.BACK
				continue
			p.look = eye.direction_to(head)
			if not p.casting and scenario not in ["free","free_fire"]:
				attempts += 1
				teams.action(id,"ability2",{})
			var first := 130 if scenario == "late" else 30
			var period := 6 if scenario == "burst" else 30
			if (response or scenario in ["pressure","late","burst","free"]) and step >= first and (step-first)%period == 0:
				teams.action(id,"fire",{})
				hit_count += 1
		# React after half a second. Face the current caster and strafe
		# toward the same cover line. Fire attempts obey ammo and recovery.
		var yaw := 0.
		var flags := 0
		if response:
			flags = Pilot.SPRINT if step >= 31 else 0
			if scenario == "boost" and step == 31:
				yaw = -PI/2
				flags |= Pilot.BOOST | Pilot.FORWARD
				move = Vector2.UP
			elif scenario in ["return_fire","free_fire"] and step >= 31:
				var caster: Dictionary = teams.players[active]
				var aim: Vector3 = (q.body.position+q.body.eye_offset).direction_to(caster.body.position+caster.body.eye_offset)
				q.look = aim
				yaw = atan2(-aim.x,-aim.z)
				move = Vector2.LEFT
				if caster.alive and not q.body.ray(q.body.position+q.body.eye_offset,caster.body.position+caster.body.eye_offset):
					var command := "fire"
					if role == "Hacker": command = "release_charge" if q.charging else "charge"
					teams.action(2,command,{})
			else:
				move = Vector2.RIGHT if step >= 31 else Vector2.ZERO
		var ammo: int = q.ammo[0]
		teams.before_tick()
		if q.ammo[0] < ammo: fired += 1
		q.body.step([yaw,0.,move,flags])
		if q.body.boosted: boosts += 1
		teams.after_tick()
		if q.alive and response and attackers.all(func(id): return not teams.players[id].alive):
			cleared = step
			break
		if not q.alive:
			death = step
			break
		if step <= HOLD:
			freeze += int(q.body.frozen)
			clear = 0 if q.tracked else clear+1
			if clear >= REST: budget = 0
			budget += int(q.body.frozen)
			max_budget = maxi(max_budget,budget)
			tracked += int(q.tracked)
			if not broken and not q.tracked: broken = step
			if not clear_tick and q.body.position.x >= 10: clear_tick = step
			if q.body.motion_rate >= 1.: full += 1
			rate = q.body.motion_rate
			travel = q.body.position.x
		else: recovered = q.body.motion_rate
		if step == 1 and scenario not in ["free","free_fire"] and not q.body.frozen: failures += 1
	if not death and scenario in ["smoke","armor","destroy"] and broken != 31: failures += 1
	if scenario in ["return_fire","free_fire"] and not fired: failures += 1
	if scenario == "hold" and (death or recovered < 0): failures += 1
	print("STALL_ROW ",JSON.stringify({"role":role,"attackers":attackers.size(),"case":scenario,
		"distance":distance,"budget":max_budget,"frozen":freeze,"tracked":tracked,"attempts":attempts,"full":full,
		"first_break":broken,"rate":rate,"recovered":recovered,"metres":travel,"escape":clear_tick,
		"death":death,"shots":hit_count,"fired":fired,"cleared":cleared,"boosts":boosts,"kills":q.kills}))
	rows += 1
	for p in teams.players.values(): p.body.free()

func _initialize():
	block(Vector3(0,-.5,0),Vector3(400,1,400))
	# Only the cover lanes have a barrier. The target crosses it transversely.
	await physics_frame
	await physics_frame
	for distance in [20,34]:
		for role in Teams.ROLES:
			for chained in [false,true]:
				for scenario in ["hold","gap","smoke","destroy","spent","armor"]:
					if scenario == "armor" and role != "Operator": continue
					run_case(role,chained,scenario,distance)
	block(Vector3(28,3,-14),Vector3(50,6,1))
	await physics_frame
	await physics_frame
	for distance in [20,34]:
		for role in Teams.ROLES:
			for chained in [false,true]:
				for scenario in ["cover","pressure","late","burst","free","sprint","boost","return_fire","free_fire"]:
					run_case(role,chained,scenario,distance)
	print("STALL LIMITS COMPLETE rows=",rows," failures=",failures)
	quit(1 if failures else 0)
