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
		if tick == 53 and "vent" in needs: b.position.z *= 5
		var cmd := bot.think(teams,id)
		if tick < bot.REACTION[bot.difficulty]-1:
			check(p.commands.is_empty(),key+" early command")
		if cmd[3] & Pilot.BOOST: observed.boost = true
		if cmd[3] & Pilot.SPRINT: observed.sprint = true
		if cmd[2].y > .7: observed.retreat = true
		teams.before_tick()
		teams.after_tick()
		if p.slot: observed.secondary = true
		if p.blocking: observed.guard = true
		if p.swing: observed.slash = true
		if p.dash: observed.dash = true
		if p.armor: observed.armor = true
		if p.recovery: observed.vent = true
		if p.armor and p.shot_ticks and p.shot[3] == "Flamethrower": observed.blue = true
		if teams.combat.beacons: observed.beacon = true
		if teams.combat.clouds and not observed.has("smoke"):
			check(p.slot == 0 and not p.blocking,key+" smoke requires a primary switch")
			observed.smoke = true
		if q.tracked: observed.stall = true
		if p.shot_ticks and p.shot[3] == "Laser gun": observed.laser = true
		if b.hp < 100.: observed.damage = true
	for need in needs:
		check(observed.has(need),key+" missing "+need)
	if not enabled:
		for ability in ["armor","dash","smoke","beacon","stall"]:
			check(not observed.has(ability),key+" illegal "+ability)
	if hp <= Pilot.BOOST_COST:
		check(not observed.has("boost") and not observed.has("dash"),key+" unsafe escape")
	if distance > 40.: check(not observed.has("secondary"),key+" wrong range")
	print("KIT ",key," ",observed," ",bot.get("stats"))
	a.free()
	b.free()

func _initialize():
	await physics_frame
	for team in 2:
		encounter("Hacker",team,18.,["secondary","beacon","stall","laser","damage"])
		encounter("Operator",team,10.,["secondary","armor","blue","vent","damage"])
		encounter("Rogue",team,3.,["secondary","guard","slash","damage"])
		encounter("Rogue",team,9.,["dash"])
		encounter("Rogue",team,10.,["smoke","retreat","sprint"],true,12.)
		for role in Teams.ROLES:
			encounter(role,team,3.,["secondary","damage"],false)
			encounter(role,team,50.,[])
	print("BOT KIT COMPLETE failures=",failures)
	quit(1 if failures else 0)
