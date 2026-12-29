extends RefCounted

const Pilot = preload("res://pilot.gd")
const BLADES := {"name":"Twin Fang","reach":7.,"power":45,"delay":10,"capacity":1,"reload":0}
const RECHARGE := 2*60
const CATCH_WINDOW := 30
const CATCH_DELAY := 75
# At the peak the pilot is 3 m to the side and 3.5 m above the aim line.
const REACH := 5.
const POWER := 60

static func clear(p: Dictionary):
	p.catch_window = 0
	p.primed = false
	p.vault = {}
	if p.body: p.body.vault_ticks = 0

static func state(p: Dictionary) -> Dictionary:
	return {"swing":p.swing/float(BLADES.delay),"cut":p.cut,"catch":p.catch_window,
		"primed":p.primed,"vault":p.body.vault_ticks,"double":p.vault.get("double",false)}

static func prepare(combat, p: Dictionary):
	if not combat.settings.abilities or p.body.hammer or p.body.disabled:
		clear(p)
		return
	if not p.body.fang_drawn or p.commands.get("slot",0):
		p.catch_window = 0
		p.body.vault_ticks = 0
		p.vault = {}
		return
	if p.body.vault_ticks: return
	if p.commands.has("ability1") and not p.vault_cd:
		var side: int = p.commands.get("vault_side",0)
		if not side: side = 1 if p.cut else -1
		p.body.start_cut(p.commands.ability1,side)
		p.vault = {"double":p.primed,"hits":{}}
		p.primed = false
		p.catch_window = 0
		p.cut = int(side < 0)
		p.swing = 0
		p.vault_cd = RECHARGE
		combat._burst(p,p.start,"Vaulting Cut")
	elif p.commands.has("catch") and not p.parry_cd and not p.primed and not p.swing:
		p.catch_window = CATCH_WINDOW
		p.parry_cd = CATCH_DELAY
		combat._burst(p,p.start,"Fang guard")

# Only direct shots enter this check. A melee strike or splash can still land.
static func catch_shot(combat, attacker: Dictionary, p: Dictionary, direction: Vector3) -> bool:
	if not p.get("catch_window",0) or p.team == attacker.team or p.look.dot(-direction) < .5: return false
	p.catch_window = 0
	p.primed = true
	combat._damage(attacker,p,0,false,true)
	combat._burst(p,p.start+p.body.eye_offset+p.look,"Fang catch")
	return true

# Intersect the moving opponent with the plane through the pilot perpendicular
# to the vault. Strike once on crossing, even if both pass in a single tick.
static func after(combat, p: Dictionary):
	var body: Pilot = p.body
	if not body.fang_drawn or body.hp <= 0 or body.hammer or body.boosted or body.disabled:
		p.vault = {}
		body.vault_ticks = 0
		return
	for q in combat.live:
		if p == q or q.id in p.vault.hits or q.body.hp <= 0: continue
		if p.team == q.team and not combat.settings.friendly: continue
		var start := body.vault_axis.dot(q.start-p.start)
		var end := body.vault_axis.dot(q.body.position-body.position)
		if start < 0. or end > 0. or start <= end: continue
		var t := start/(start-end)
		var from: Vector3 = p.start.lerp(body.position,t)
		var at: Vector3 = q.start.lerp(q.body.position,t)
		if from.distance_squared_to(at) > REACH*REACH or combat.covered(p,from,at): continue
		p.vault.hits[q.id] = true
		var scale: float = combat._guard(q,from.direction_to(at))
		combat._damage(p,q,POWER*scale,false,not scale,false,"Vaulting Cut")
		combat._burst(p,at,"Slice")
		if p.vault.double and q.body.hp > 0:
			combat._damage(p,q,BLADES.power*scale,false,not scale,false,"Vaulting Cut")
			combat._burst(p,at,"Fang strike")
	if not body.vault_ticks: p.vault = {}
