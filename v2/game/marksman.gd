extends RefCounted

const GUN := {"name":"Marksman rifle","reach":200,"power":70,"delay":24,"capacity":8,"reload":96}
const LOCK := 30
const DURATION := 20*60
const RECHARGE := 8*60
const MIN_DOT := .99027 # Eight degrees from the reticle.

# Press once, then keep the same pilot in sight. A broken lock costs nothing.
static func track(combat, p: Dictionary):
	if p.mark_cd or p.slot or p.commands.get("slot",0) or p.body.tool_equipped or p.body.hammer or p.blind or not combat.settings.abilities:
		p.lock_ticks = 0
		return
	p.ready_target = 0
	var eye: Vector3 = p.start+p.body.eye_offset
	var look: Vector3 = p.commands.get("ability1",p.look)
	var best := MIN_DOT
	var target := {}
	for q in combat.live:
		if q.team == p.team or q.body.hp <= 0 or q.has("image_of"): continue
		if p.lock_ticks and (q.id != p.tag_id or q.spawn_id != p.tag_spawn): continue
		var point: Vector3 = q.start+q.body.eye_offset*.5
		var alignment := eye.direction_to(point).dot(look)
		if alignment < best or eye.distance_to(point) > GUN.reach: continue
		if p.body.ray(eye,point) or combat._smoke(p,eye,point): continue
		best = alignment
		target = q
	if not target:
		p.lock_ticks = 0
		return
	p.ready_target = target.id
	if not p.lock_ticks and not p.commands.has("ability1"): return
	p.tag_id = target.id
	p.tag_spawn = target.spawn_id
	p.lock_ticks += 1
	if p.lock_ticks < LOCK: return
	p.lock_ticks = 0
	p.mark_cd = RECHARGE
	target.marked = DURATION
	target.mark_team = p.team
	# A teammate can refresh the shared contact without extending our refund window.
	p.marks[target.id] = {"spawn":target.spawn_id,"until":combat.combat_tick+DURATION}
	combat._burst(p,target.start,"radar-double")

static func expire(combat, p: Dictionary):
	for id in p.marks.keys():
		var q: Dictionary = combat.players.get(id,{})
		var mark: Dictionary = p.marks[id]
		if not q or not q.alive or q.spawn_id != mark.spawn or not q.marked or q.mark_team != p.team or mark.until <= combat.combat_tick:
			p.marks.erase(id)

static func remaining(p: Dictionary, tick: int) -> float:
	if p.marks.is_empty(): return 0.
	var next := DURATION
	for mark in p.marks.values(): next = mini(next,mark.until-tick)
	return next/60.
