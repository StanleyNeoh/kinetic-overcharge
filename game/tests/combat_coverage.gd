extends SceneTree

const Teams = preload("res://team_match.gd")
const Pilot = preload("res://pilot.gd")
var teams := Teams.new()
var p: Dictionary
var q: Dictionary
var failures := 0

func check(ok: bool, label: String):
	if not ok:
		failures += 1
		printerr("FAIL ",label)

func setup(role: String, distance: float, axis := Vector3.FORWARD):
	teams.settings.contact = false
	teams.action(1,"sandbox",{})
	teams.action(1,"class",{"role":role})
	teams.action(2,"class",{"role":"Rogue"})
	teams.action(1,"start",{})
	# Reset per-step events because these fixtures can skip movement.
	p.body.tool_blasts.clear()
	p.body.boosted = false
	q.body.boosted = false
	p.body.tool_equipped = false
	q.body.tool_equipped = false
	p.body.position = Vector3(0,100,0)
	q.body.position = p.body.position + axis*distance
	p.look = axis
	q.look = -axis

func compare_views(label: String):
	var attacker := teams.state_for(1)
	var victim := teams.state_for(2)
	var observer := teams.state_for(99)
	for state in [attacker,victim,observer]:
		var seen: Dictionary = state.players[2]
		check(seen.alive == q.alive and seen.deaths == q.deaths and is_equal_approx(seen.shield,q.shield/60.),label+" public outcome")
	check(attacker.me.amount == victim.me.loss,label+" damage feedback")

# Each case resolves one attack tick. The active endpoints refer to the
# timer value at impact, after before_tick advances the timer.
func attack(kind: String, shield: int, damage: float, impulse: float, blocked: bool):
	var role := "Operator"
	if kind in ["sniper","scoped","pellet","spread","splash"]: role = "Hacker"
	if kind in ["arrow","blade","heavy","wave","dash"]: role = "Rogue"
	setup(role,2.)
	var combat = teams.combat
	q.shield = 0 if shield == 21 else shield+1
	var axis := Vector3.FORWARD
	p.look = (p.body.position+p.body.eye_offset).direction_to(q.body.position)
	match kind:
		"scoped":
			p.scoped = true
			p.charging = combat.SCOPE_TICKS-1
			teams.action(1,"fire",{})
		"sniper","flame","blue":
			p.slot = int(kind != "sniper")
			if kind == "blue": p.armor = 10
			teams.action(1,"fire",{})
		"pellet","spread","arrow":
			for i in (5 if kind == "spread" else 1):
				combat._launch(p,"Arrow" if kind == "arrow" else "Pellet",q.body.position-axis,axis*95.,2)
				combat.orbs.back().merge({"power":60.,"remaining":10.,"volley":{"splash":{},"hit":false}})
		"strike":
			p.look = axis
			teams.action(1,"melee",{})
		"blade","heavy":
			p.slot = 0
			p.look = axis
			if kind == "heavy": p.charging = combat.BLADE_TICKS
			teams.action(1,"release_charge" if kind == "heavy" else "fire",{})
		"missile splash":
			combat._launch(p,"Missile",q.body.position+Vector3.RIGHT*4.-axis*1.3,axis*78.,1)
		"missile","wave":
			p.target = 2
			combat._launch(p,"Missile" if kind == "missile" else "Wave",q.body.position-axis,axis*78.,12)
			if kind == "wave":
				combat.orbs.back().axis = Vector3.RIGHT
				combat.orbs.back().struck = {}
		"burn":
			q.burn_owner = 1
			q.burn_until = combat.combat_tick+1+combat.BURN_TICKS-combat.BURN_INTERVAL
	teams.before_tick()
	# The Boost event grants shield in after_tick, before melee, rockets
	# and pulses. Earlier fire is resolved before the movement step.
	if shield == 21:
		q.body.boosted = true
		q.body.pulse_origin = q.start
	match kind:
		"rocket","blast","grounded":
			q.body.ground = kind == "grounded"
			p.body.tool_blasts.append({"at":q.start-axis,"tail":p.start,"direction":axis,
				"target":null if kind == "blast" else q.body,"critical":false,"push":1.})
		"splash": combat._pellet(p,{"position":q.start-axis,"volley":{"splash":{}}},{},1.)
		"strike": p.body.tool_equipped = true
		"contact":
			teams.settings.contact = true
			p.body.velocity = axis*200.
			p.body.position += axis*1.5
		"dash":
			p.dash = 12
			p.body.position += axis
		"pulse":
			p.body.boosted = true
			p.body.pulse_origin = p.start
	teams.after_tick()
	var loss: float = 100.-q.body.hp
	var push: float = q.body.velocity.length()
	var label := "%s shield=%d damage=%.1f push=%.1f" % [kind,shield,loss,push]
	print("COVERAGE ",label)
	var covered := blocked and shield > 0
	check(q.shield == shield and is_equal_approx(loss,0. if covered else damage),label)
	check(is_equal_approx(push,0. if covered else impulse),label+" impulse")
	check((q.received == "PROTECTED") == covered,label+" blocked cue")
	compare_views(label)

func close_range(weapon: String, approach: String, defense: String, distance: float) -> bool:
	var axis := Vector3.DOWN if approach == "vertical" else Vector3.FORWARD
	setup("Rogue",distance,axis)
	match defense:
		"guard":
			q.slot = 0
			teams.action(2,"guard",{})
		"shield": q.shield = 2
		"armor":
			q.role = "Operator"
			teams.action(2,"ability2",{})
	if approach in ["fast","vertical"]: p.body.velocity = axis*60.
	if approach == "reel":
		p.body.tethered = true
		p.body.anchor = q.body.position
		p.body.rope_length = distance
	var flags := 0
	if weapon == "strike":
		flags = Pilot.UTILITY
		if approach == "reel": flags |= Pilot.REEL
		teams.action(1,"melee",{})
	else:
		p.slot = 0
		teams.action(1,"fire",{})
	teams.before_tick()
	p.body.step([0.,-PI/2 if approach == "vertical" else 0.,Vector2.ZERO,flags])
	teams.after_tick()
	var label := "%s %s %s %.1fm" % [weapon,approach,defense,distance]
	var hits := weapon == "blade" or (distance <= 2.5 and defense != "shield")
	var expected := 10. if defense == "armor" else 100.
	if hits and defense != "guard":
		var raw := 55. if weapon == "blade" else expected
		expected -= q.body.damage_taken(raw)
	check(is_equal_approx(q.body.hp,expected),label+" HP="+str(q.body.hp))
	if defense == "guard": check(q.blocking,label+" guard active")
	if weapon == "strike":
		check(p.melee_cd == teams.combat.MELEE_TICKS,label+" recovery")
		if approach == "reel": check(p.body.tethered and p.body.rope_length < distance,label+" reel")
	compare_views(label)
	return not q.alive

func extinguish():
	setup("Operator",5.)
	p.slot = 1
	teams.action(1,"fire",{})
	teams.before_tick()
	teams.after_tick()
	check(q.burn_owner == 1,"flame ignites")
	teams.before_tick()
	q.body.step([0.,0.,Vector2.ZERO,Pilot.BOOST])
	teams.after_tick()
	check(not q.burn_owner and q.shield > 0,"Boost extinguishes")
	q.body.step([0.,0.,Vector2.ZERO,0])
	p.cooldown = 0
	teams.action(1,"fire",{})
	teams.before_tick()
	teams.after_tick()
	check(q.burn_owner == 1 and q.shield > 0,"new flame can ignite during shield")

func _initialize():
	await physics_frame
	for id in [1,2]:
		var body := Pilot.new()
		root.add_child(body)
		teams.join(id,body,str(id))
	p = teams.players[1]
	q = teams.players[2]
	var damage := {"arrow":60,"scoped":100,"missile splash":15,"sniper":85,"flame":6,"blue":15,"pellet":18,"spread":90,"splash":4,
		"blade":55,"heavy":105,"dash":70,"wave":45,"burn":1,"missile":45}
	for shield in [21,20,1,0]:
		for spec in [["grounded",45.,32.],["rocket",90.,32.],["blast",37.,32.],["pulse",45.,13.],["strike",100.,0.]]:
			attack(spec[0],shield,spec[1],spec[2],true)
		if shield == 21: continue
		attack("contact",shield,8.,150.,false)
		for kind in damage:
			attack(kind,shield,damage[kind],0.,false)
	extinguish()
	for weapon in ["strike","blade"]:
		for approach in ["still","fast","vertical","reel"]:
			var finishes := 0
			for defense in ["open","shield","guard","armor"]:
				for distance in [2.4,2.6,4.]:
					finishes += int(close_range(weapon,approach,defense,distance))
			print("CLOSE ",weapon," ",approach," finishes=",finishes,"/12")
	print("COMBAT COVERAGE COMPLETE failures=",failures)
	quit(1 if failures else 0)
