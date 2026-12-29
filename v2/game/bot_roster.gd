extends RefCounted
# One planning pass before any pilot can queue an action or turn this tick.
const Coordinator = preload("res://bot_coordinator.gd")
const Assets = preload("res://assets.gd")

# The first bot of each class uses the weapon in the second column except
# in the listed mode. The next bot takes the other option in each slot.
const LOADOUTS := {
	"Hacker":[["sniper","Marksman rifle","hill"],["shotgun","Mirage","ctf"]],
	"Operator":[["launcher","Demolisher","elimination"],["minigun","Autocannon","deathmatch"]],
	"Rogue":[["katana","Twin Fang","hill"],["revolver","Flashpoint","elimination"]],
}

var sides := [Coordinator.new(),Coordinator.new()]
var frame := 0
var round_id := -1
var previous_phase := ""
var orders := {}

# Select once at match setup. Duplicate classes on a side bring complementary
# equipment. The normal class action validates choices and owns magazines.
func equip(teams, bots: Dictionary, mode: String):
	var counts := [{},{}]
	var ids := bots.keys()
	ids.sort_custom(func(a,b): return teams.players[a].slot_id < teams.players[b].slot_id)
	for id in ids:
		if not bots[id].active: continue
		var p: Dictionary = teams.players[id]
		var side: Dictionary = counts[p.team]
		var repeat: int = side.get(p.next,0)
		side[p.next] = repeat+1
		var gear := {"role":p.next}
		for choice in LOADOUTS[p.next]:
			var options := Assets.gear_options(choice[0])
			var index := options.find(choice[1])
			if mode==choice[2]: index = 1-index
			if repeat%2: index = 1-index
			gear[choice[0]] = options[index]
		teams.action(id,"class",gear)

func reset():
	for side in sides: side.reset()
	frame = 0
	round_id = -1
	previous_phase = ""
	orders.clear()

func commands(teams, bots: Dictionary) -> Dictionary:
	var result := {}
	if bots.is_empty(): return result
	var active := []
	for id in bots:
		if bots[id].active:
			active.append(id)
		else:
			# Includes the Free World lineup. Choreographed targets never bid for jobs.
			result[id] = bots[id].think(teams,id)
	if not active: return result
	if teams.phase in ["result","break"]:
		previous_phase = teams.phase
		orders.clear()
		for id in active: result[id] = bots[id].think(teams,id)
		return result

	var new_round: bool = teams.round_id != round_id
	var retain: bool = new_round and previous_phase == "break" and teams.settings.mode == "elimination"
	if new_round:
		reset()
		round_id = teams.round_id
	previous_phase = teams.phase
	frame += 1
	var mode: String = "sandbox" if teams.phase == "sandbox" else teams.settings.mode
	var counts: Dictionary = teams._counts()
	var members := [[],[]]
	var locations := [[],[]]
	var controlled := [false,false]
	for p in teams.players.values():
		if not p.body or not p.alive: continue
		members[p.team].append(p)
		locations[p.team].append(p.body.position)
		if bots.has(p.id) and bots[p.id].active: controlled[p.team] = true
	var scans: Array = teams.combat.scan_contacts() if teams.settings.abilities else []
	var next_orders := {}
	for side in 2:
		if not controlled[side]:
			sides[side].reset()
			continue
		var reports := []
		var context := _context(teams,side,mode,counts,members[side],scans)
		for p in members[side]:
			if bots.has(p.id) and bots[p.id].active:
				var bot = bots[p.id]
				if new_round and not retain: bot.lives = 0
				if new_round or bot.life != p.spawn_id:
					bot.reset_life(p,retain or (not new_round and mode!="sandbox"))
				else:
					bot.refresh_kit(p)
				reports.append(bot.report(teams,p,frame,locations[side],orders.get(p.id,{})))
			else:
				# The minimap shows teammates. A human never promises readiness.
				reports.append({"id":p.id,"slot":p.slot_id,"spawn":p.spawn_id,"role":p.role,
					"human":true,"position":p.body.position,"velocity":p.body.velocity,
					"ground":p.body.ground,"carrying":p.body.hammer,"ready":false,
					"cover":false,"recovering":false,"blocked":false,"hurt":false,
					"contact":0,"arrived":false,"tick":frame,"revision":-1})
		var plan: Dictionary = sides[side].plan(frame,context,reports)
		# A lone runner may stop to win a close duel. With another
		# attacker available the runner can leave that job to the partner.
		var support := {}
		if mode=="ctf":
			for duty in plan.values():
				if duty.job in ["air","support"]: support[duty.squad] = true
		for report in reports:
			if report.human: continue
			var order: Dictionary = plan.get(report.id,{}).duplicate()
			order.context = context
			context.jobs[report.id] = order.get("job","solo")
			var last: Dictionary = bots[report.id].skill
			if last.has("claim") and not report.recovering and not report.carrying and teams.settings.abilities:
				context.claims.append(last.claim)
			if order.get("job","")=="steal": order.supported = support.has(order.squad)
			next_orders[report.id] = order
	orders = next_orders
	# All orders already exist. Within a team use stable slot priority for
	# simultaneous placements. A claim is a plan and never counts as cover.
	active.sort_custom(func(a,b): return teams.players[a].slot_id<teams.players[b].slot_id)
	for id in active:
		var bot = bots[id]
		var order: Dictionary = orders.get(id,{})
		if order and bot.skill.has("claim"): order.context.claims.erase(bot.skill.claim)
		result[id] = bot.think(teams,id,order)
		if order and bot.skill.has("claim"):
			bot.skill.claim.owner = id
			order.context.claims.append(bot.skill.claim)
	return result

func _context(teams, side: int, mode: String, counts: Dictionary, allies: Array, scans := []) -> Dictionary:
	var capture := mode == "ctf"
	var holder: int = teams.carriers[side] if capture else 0
	var escort: int = teams.carriers[1-side] if capture else 0
	var contacts := {}
	var scanned := {}
	# A live beacon or Mark for Death grants a minimap position through cover.
	var marked := {}
	for ally in allies:
		var seen: Dictionary = teams.sightings.get(ally.id,{})
		for id in seen:
			var hit: Dictionary = seen[id]
			if teams.sight_tick-hit.tick >= teams.MEMORY_TICKS or not teams.players.has(id) or teams.players[id].team==side: continue
			if not contacts.has(id) or hit.tick > contacts[id].tick:
				contacts[id] = hit
	if teams.settings.abilities:
		if not scans: scans = teams.combat.scan_contacts()
		for id in scans[side]:
			var q: Dictionary = teams.players[id]
			if q.marked and q.mark_team==side: marked[id] = q.spawn_id
			scanned[id] = true
			contacts[id] = {"at":q.body.position,"tick":teams.sight_tick}
	var best := 0
	for id in contacts:
		if id == holder:
			best = id
			break
		if not best or contacts[id].tick > contacts[best].tick or (contacts[id].tick == contacts[best].tick and teams.players[id].slot_id < teams.players[best].slot_id):
			best = id
	return {"mode":mode,"phase":teams.phase,"team":side,"timer":teams.timer,
		"wins":teams.wins,"living":counts.living,"effective":counts.effective,
		"reserved":counts.reserved,"hill_owner":teams.hill_owner if mode=="hill" else -1,
		"holder":holder,"escort":escort,"locked":capture and (holder!=0 or teams.combat.loose_hammers.has(side)),
		"home":teams.BASES[side],"away":teams.BASES[1-side],
		"threat":contacts[best].at if best else Vector3.ZERO,"contacts":contacts,
		"scanned":scanned,"marked":marked,"jobs":{},"claims":[]}
