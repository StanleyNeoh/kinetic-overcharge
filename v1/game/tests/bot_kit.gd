extends SceneTree

const Bot = preload("res://practice_bot.gd")
const Pilot = preload("res://pilot.gd")
const Teams = preload("res://team_match.gd")
var failures := 0

func check(ok: bool, key: String):
	if not ok:
		printerr("BOT KIT FAIL ",key)
		failures += 1

# Hold position so a successful kit decision cannot be attributed to pathing.
# Run real action, guard, attack, cooldown and damage resolution.
func encounter(role: String, team: int, distance: float, needs: Array, enabled := true, hp := 100.):
	var teams := Teams.new()
	var bot := Bot.new(true)
	bot.difficulty = 2
	var a := Pilot.new()
	var b := Pilot.new()
	var floor_body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = Vector3(100,1,120)
	floor_body.add_child(shape)
	floor_body.position.y = 148.5
	root.add_child(floor_body)
	root.add_child(a)
	root.add_child(b)
	var id := 9 if team else 1
	teams.join(id,a,"a")
	teams.join(2,b,"b")
	teams.action(1,"sandbox",{})
	var p: Dictionary = teams.players[id]
	var q: Dictionary = teams.players[2]
	p.team = team
	q.team = 1-team
	teams.action(id,"class",{"role":role})
	teams.action(1,"settings",{"abilities":enabled})
	teams.action(1,"start",{})
	a.position = Vector3(0,150,0)
	a.hp = hp
	b.position = a.position + Vector3.FORWARD*distance*(-1 if team else 1)
	var key := "%s side=%d range=%s abilities=%s hp=%s" % [role,team,distance,enabled,hp]
	var observed := {}
	if hp < 30:
		p.slot = 1
		p.guard_held = false
	for tick in 110:
		if not q.alive: break
		var cmd := bot.think(teams,id)
		if tick < bot.REACTION[bot.difficulty]-1:
			check(p.commands.is_empty(),key+" early command")
		if cmd[3] & Pilot.BOOST: observed.boost = true
		if cmd[3] & Pilot.SPRINT: observed.sprint = true
		if cmd[2].y > .7: observed.retreat = true
		teams.before_tick()
		teams.after_tick()
		if p.disc_cd: observed.disc = true
		if p.slot: observed.secondary = true
		if p.blocking: observed.guard = true
		if p.swing: observed.slash = true
		if p.dash: observed.dash = true
		if teams.combat.sentries: observed.sentry = true
		if p.shot_ticks and p.shot[3] == "Minigun": observed.minigun = true
		if teams.combat.beacons: observed.beacon = true
		if teams.combat.clouds and not observed.has("smoke"):
			check(p.slot == 1 and not p.blocking,key+" smoke requires a shotgun")
			observed.smoke = true
		if p.shot_ticks and p.shot[3] == "Shotgun": observed.shotgun = true
		if b.hp < 100.: observed.damage = true
	for need in needs:
		check(observed.has(need),key+" missing "+need)
	if not enabled:
		for ability in ["sentry","dash","smoke","beacon","disc"]:
			check(not observed.has(ability),key+" illegal "+ability)
	if hp <= Pilot.BOOST_COST:
		check(not observed.has("boost") and not observed.has("dash"),key+" unsafe escape")
	if role == "Rogue" and distance > 40.: check(not observed.has("disc"),key+" coin out of range")
	if distance > 40.: check(observed.has("secondary") == (role == "Rogue"),key+" wrong range")
	print("KIT ",key," ",observed," ",bot.get("stats"))
	floor_body.free()
	a.free()
	b.free()

# Isolate equipment aim from pathing. The enemy pilot stays out of sight.
func equipment_trial(role: String, kind: String, level: int, seed_id: int, first_only := false) -> bool:
	var teams := Teams.new()
	var bot := Bot.new(true)
	bot.difficulty = level
	bot.seed_value = seed_id
	var a := Pilot.new()
	var b := Pilot.new()
	root.add_child(a)
	root.add_child(b)
	teams.join(1,a,"a")
	teams.join(2,b,"b")
	teams.action(1,"sandbox",{})
	teams.action(1,"class",{"role":role})
	var combat = teams.combat
	a.position = Vector3(0,1,60)
	a.ground = true
	b.position = Vector3(0,100,150)
	var p: Dictionary = teams.players[1]
	var core := {"owner":2,"team":1,"position":a.position+Vector3.FORWARD*40,"normal":Vector3.UP}
	match kind:
		"Sentry":
			teams.action(2,"class",{"role":"Operator"})
			core.merge({"kind":kind,"hp":combat.SENTRY_HP,"ammo":120,"aim":Vector3.BACK,"spotted":{},"next":combat.combat_tick+combat.SPIN_START})
			combat.sentries.append(core)
		"Disc":
			teams.action(2,"class",{"role":"Rogue"})
			core.erase("normal")
			core.merge({"kind":kind,"history":[],"hp":combat.DISC_HP,"time":120,"velocity":Vector3.UP*6.,"yaw":0.,"trail":PackedVector3Array([core.position])})
			combat.orbs.append(core)
		_:
			core.merge({"hp":combat.BEACON_HP,"created":0,"discovery":{}})
			combat.beacons.append(core)
	for step in 420:
		bot.think(teams,1)
		a.tool_blasts.clear()
		teams.before_tick()
		Pilot.Utility.advance_pulses(a)
		teams.after_tick()
		if step < Bot.REACTION[level]-1: check(not p.shot_seq and not a.rockets,"reaction delay")
		if core.hp <= 0 or not p.alive or (first_only and p.shot_seq): break
	var hit: bool = core.hp <= 0
	if not first_only:
		check(hit,role+" failed to destroy "+kind)
		if kind == "Sentry": check(a.hp < 100 and p.alive,role+" survived return fire")
		bot.think(teams,1)
		check(not bot.core,"release destroyed "+kind)
	a.free()
	b.free()
	return hit

func _initialize():
	await physics_frame
	for role in Teams.ROLES:
		for kind in ["Sentry","Beacon","Disc"]:
			equipment_trial(role,kind,1,2)
	var hits := [0,0,0]
	for level in 3:
		for seed_id in 24:
			if equipment_trial("Hacker","Beacon",level,seed_id,true): hits[level] += 1
	print("ACCURACY 40m first hits / 24 ",hits)
	check(hits[0] < hits[1] and hits[1] < hits[2] and hits[2] < 24,"difficulty aim progression")
	for team in 2:
		encounter("Hacker",team,18.,["secondary","beacon","shotgun","damage"])
		encounter("Operator",team,10.,["secondary","minigun","damage"])
		encounter("Rogue",team,3.,["guard","slash","damage"])
		encounter("Rogue",team,9.,["dash"])
		encounter("Hacker",team,10.,["smoke","retreat","sprint"],true,12.)
		for role in Teams.ROLES:
			encounter(role,team,3.,["damage"] if role == "Rogue" else ["secondary","damage"],false)
			encounter(role,team,50.,[])
		encounter("Rogue",team,20.,["disc"])
	print("BOT KIT COMPLETE failures=",failures)
	quit(1 if failures else 0)
