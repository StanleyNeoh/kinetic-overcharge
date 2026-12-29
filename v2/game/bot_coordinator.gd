extends RefCounted
# One host-side coordinator per team. Reports are from one simulation snapshot.
# Only the caller knows about player bodies, visibility and controller commands.
const TeamMatch = preload("res://team_match.gd")
const SQUAD_SIZE := 4
const REVIEW := 30
const REPORT_AGE := 24
const MAX_WAIT := 120
const OVERLAP := 24
const HILL := Vector3(0,1,0)

enum FirePlan { WATCH, FOCUS, RESET }
const FOCUS_TICKS := 150
const RESET_TICKS := 60

class Squad:
	var index: int
	var ids := []
	var jobs := {}
	var play := {}
	var retry := 0
	var next_push := 0
	var flank := false
	var fire_plan := FirePlan.WATCH
	var focus_id := 0
	var focus_spawn := -1
	var until := 0

var _squads: Array[Squad] = []
var _orders := {}
var _roster := []
var _objective := []
var _revision := 0
var _review := 0
var _frame := -1

func reset():
	_squads.clear()
	_orders.clear()
	_roster.clear()
	_objective.clear()
	_review = 0
	_frame = -1
	# Never recycle a revision across respawns or round boundaries.

func _issue(id: int, squad: int, job: String, stage: String, lane: float, extra := {}):
	var old: Dictionary = _orders.get(id,{})
	var order := {"job":job, "stage":stage, "squad":squad, "lane":lane,
		"revision":old.get("revision",0), "partner":0, "air":job=="air",
		"ground":job in ["carrier","anchor"], "hold":job in ["anchor","cover"], "wait":false}
	order.merge(extra,true)
	if old != order:
		_revision += 1
		order.revision = _revision
		_orders[id] = order

func _current(p: Dictionary) -> bool:
	var age: int = _frame-p.get("tick",_frame-REPORT_AGE)
	return age>=0 and age<REPORT_AGE and p.get("revision",-1)==_orders[p.id].revision

static func _inside(at: Vector3) -> bool:
	return at.y >= 0 and at.y <= 8 and Vector2(at.x,at.z).length() <= TeamMatch.HILL_RADIUS

# Divide 5 into 3+2, 9 into 3+3+3, etc. Assignment cost is bounded by
# four pilots per squad even in synthetic tests with much larger rosters.
func _partition(bots: Array, lead: int):
	_squads.clear()
	_orders.clear()
	var count := ceili(float(bots.size())/SQUAD_SIZE)
	for i in count:
		var s := Squad.new()
		s.index = i
		_squads.append(s)
	var first := bots.find(lead)
	if first > 0:
		bots[first] = bots[0]
		bots[0] = lead
	for i in bots.size():
		_squads[i%count].ids.append(bots[i])

# Waiting costs a held hill twice: the opponent gains a second while we
# lose a second of possible scoring. Preserve a late lead in kill modes.
func _urgent(c: Dictionary) -> bool:
	if c.phase!="live": return false
	var scores: Array = c.wins
	if c.mode=="lts": scores = c.effective
	if c.mode=="elimination": scores = c.living
	var deficit: int = scores[1-c.team]-scores[c.team]
	if c.mode=="hill":
		return c.timer <= MAX_WAIT + maxi(0,deficit)*60
	return c.timer<=MAX_WAIT and (deficit>0 or c.mode=="ctf")

func plan(frame: int, context: Dictionary, reports: Array) -> Dictionary:
	if context.phase not in ["live","sudden","sandbox"]:
		reset()
		return {}
	if frame < _frame: reset()
	_frame = frame
	var roster := [context.mode,context.team,context.phase]
	var pilots := {}
	var bots := []
	var anchor := 0
	var human_home := false
	var sorted := reports.duplicate()
	sorted.sort_custom(func(a,b): return a.slot < b.slot)
	for p in sorted:
		pilots[p.id] = p
		roster.append([p.id,p.slot,p.spawn,p.role,p.get("kit",0),p.human,p.recovering,p.carrying])
		if p.recovering: continue
		if p.human:
			if context.mode=="ctf" and p.ground and p.position.distance_to(context.home) < 16: human_home = true
		else:
			bots.append(p.id)
		if context.mode=="hill" and _inside(p.position):
			if not anchor or (p.human and not pilots[anchor].human) or (not p.human and not pilots[anchor].human and pilots[anchor].hurt and not p.hurt):
				anchor = p.id
	var urgent := _urgent(context)
	var objective := [anchor,anchor!=0 and pilots[anchor].hurt,context.holder,context.escort,context.locked,human_home,urgent,
		context.hill_owner if context.mode=="hill" else -1]
	var changed := _roster != roster
	if changed:
		_roster = roster
		_partition(bots,context.escort if context.mode=="ctf" else anchor)
		for p in sorted:
			if not p.human and p.recovering:
				_issue(p.id,-1,"recover","recover",1.)
	var new_goal := _objective != objective
	_objective = objective
	var review := changed or new_goal or frame >= _review
	if review: _review = frame + REVIEW
	for s in _squads:
		if not s.play.is_empty():
			if not new_goal and _advance(s,pilots,context): continue
			if s.play.kind=="retreat": s.retry = frame+MAX_WAIT
			s.play.clear()
			s.jobs.clear()
		var flank := frame>=s.next_push and _can_flank(s,pilots,context)
		if review or s.jobs.is_empty() or s.flank!=flank:
			s.flank = flank
			_assign(s,pilots,context,anchor,human_home)
		if not urgent and s.ids.size() >= 2:
			if frame >= s.retry and _withdraw(s,pilots,context): continue
			if frame >= s.next_push: _stage(s,pilots,context,anchor)
	# Fire priorities are independent of movement revisions. A new mark
	# must not restart a departure countdown or invalidate a handoff.
	var orders := _orders.duplicate()
	for s in _squads:
		_focus_fire(s,pilots,context,orders)
	return orders

func _focus_fire(s: Squad, pilots: Dictionary, c: Dictionary, orders: Dictionary):
	if s.ids.size()<2 or c.holder or s.play.get("kind","")=="retreat":
		s.fire_plan = FirePlan.WATCH
		return
	# Only confirmed effects count. A mine in flight or a lock attempt can miss.
	var exposed := {}
	for id in s.ids:
		var p: Dictionary = pilots[id]
		if p.get("mine_hit",false): exposed[p.contact] = p.contact_spawn
	for id in c.get("marked",{}): exposed[id] = c.marked[id]
	match s.fire_plan:
		FirePlan.RESET:
			if _frame<s.until: return
			s.fire_plan = FirePlan.WATCH
		FirePlan.FOCUS:
			if _frame>=s.until or exposed.get(s.focus_id,-1)!=s.focus_spawn:
				s.fire_plan = FirePlan.RESET
				s.until = _frame+RESET_TICKS
				return
	if s.fire_plan==FirePlan.WATCH:
		if not exposed: return
		# Reports arrive in stable slot order. Prefer a visible pilot wounded by a mine.
		s.focus_id = exposed.keys()[0]
		s.focus_spawn = exposed[s.focus_id]
		s.fire_plan = FirePlan.FOCUS
		s.until = _frame+FOCUS_TICKS
	for id in s.ids:
		if orders[id].job in ["cover","withdraw","carrier","intercept","escort"] or orders[id].wait: continue
		orders[id] = orders[id].duplicate()
		orders[id].focus_id = s.focus_id
		orders[id].focus_spawn = s.focus_spawn

# A nearby sighting justifies trading the usual second job for a split.
# Never wait in melee, during sudden death or while a reserved life returns.
func _can_flank(s: Squad, pilots: Dictionary, c: Dictionary) -> bool:
	if c.mode in ["hill","ctf"] or c.threat==Vector3.ZERO or s.ids.size()<2: return false
	if c.phase!="sandbox" and (c.phase!="live" or c.timer<=180): return false
	if c.mode=="lts" and c.reserved[c.team]: return false
	var count := 0
	for id in s.ids:
		if _flank_ready(pilots[id],c.threat): count += 1
	return count>=2

func _flank_ready(p: Dictionary, threat: Vector3) -> bool:
	if p.hurt or p.blocked or not p.ground or not p.ready: return false
	var distance: float = p.position.distance_to(threat)
	return distance>=23. and distance<=44.

func _roles(s: Squad, pilots: Dictionary, c: Dictionary, anchor: int, home_guard: bool) -> Array:
	var n := s.ids.size()
	var jobs := []
	if c.mode == "ctf":
		if c.escort in s.ids: jobs.append("carrier")
		if c.locked or c.holder:
			jobs.append("intercept")
		if c.escort:
			jobs.append("escort")
		else:
			jobs.append("steal")
		# In a tied or losing pair, commit the second pilot to the last
		# attack. A stolen hammer immediately reinstates interception.
		var last_push: bool = n==2 and c.living[c.team]==2 and not c.escort and c.timer<=30*60 and c.wins[c.team]<=c.wins[1-c.team]
		if not c.locked and not home_guard and s.index==0 and not last_push: jobs.append("defend")
		jobs.append_array(["air","support","watch"])
	elif c.mode == "hill":
		if anchor in s.ids:
			jobs.append("anchor")
			if pilots[anchor].hurt: jobs.append("relief")
		elif not anchor:
			jobs.append("entry")
		if anchor and pilots[anchor].human and s.index==0:
			jobs = ["support","air","watch","entry"]
		else:
			jobs.append_array(["air","watch","support","entry"])
	elif n == 1:
		jobs.append("solo")
	elif s.flank:
		jobs = ["entry","air","support","watch"]
	elif c.mode == "elimination":
		jobs = ["entry","watch","support","air"]
	elif c.mode == "lts" and (c.reserved[c.team] or c.living[c.team] < c.living[1-c.team]):
		jobs = ["entry","support","watch","air"]
	else:
		jobs = ["entry","support","air","watch"]
	if s.index%2 and "entry" in jobs.slice(0,n) and "air" not in jobs.slice(0,n):
		jobs[jobs.find("entry")] = "air"
	return jobs.slice(0,n)

# Score all feasible assignments together. Existing jobs have a small
# persistence bonus. Equal scores retain the first stable slot ordering.
func _fit(p: Dictionary, job: String, aim: Vector3, previous: String) -> float:
	var preferred := false
	match job:
		"watch","defend","cover": preferred = p.role=="Hacker"
		"anchor","support": preferred = p.role=="Operator"
		"air","steal","intercept","entry","relief": preferred = p.role=="Rogue"
	var near := 1.-clampf(p.position.distance_to(aim)/100.,0.,1.)
	var fit := near*(.40 if job in ["entry","intercept","relief"] else .12)
	fit += (.25 if preferred else 0.) + (.08 if previous==job else 0.)
	if job in ["support","escort","relief"] and p.get("dome",false): fit += .16
	if job in ["intercept","defend"] and p.get("control",false): fit += .14
	if job=="watch" and p.get("marksman",false): fit += .10
	if job in ["entry","steal","relief","intercept","air"]:
		if not p.hurt: fit += .20
		if not p.blocked and p.ready: fit += .14
		if job == "air" and not p.ground: fit += .14
	elif job in ["watch","support","defend"] and p.ready:
		fit += .15
	return fit

func _match(scores: Array, choices: Array, used: int, sum: float, best: Dictionary):
	var row := choices.size()
	if row == scores.size():
		if sum > best.score:
			best.score = sum
			best.choices = choices.duplicate()
		return
	for col in scores.size():
		if used & (1<<col) or scores[row][col]<0: continue
		choices.append(col)
		_match(scores,choices,used|(1<<col),sum+scores[row][col],best)
		choices.pop_back()

func _assign(s: Squad, pilots: Dictionary, c: Dictionary, anchor: int, home_guard: bool):
	var roles := _roles(s,pilots,c,anchor,home_guard)
	var scores := []
	for job in roles:
		var aim: Vector3 = HILL if c.mode=="hill" or c.threat==Vector3.ZERO else c.threat
		if job=="defend": aim = c.home
		if job=="steal": aim = c.away
		if job=="escort" and pilots.has(c.escort): aim = pilots[c.escort].position
		var row := []
		for id in s.ids:
			if s.flank and job in ["entry","air"] and not _flank_ready(pilots[id],aim):
				row.append(-1.)
			elif (job=="anchor" and id!=anchor) or (job=="carrier" and id!=c.escort):
				row.append(-1.)
			else:
				row.append(_fit(pilots[id],job,aim,s.jobs.get(id,"")))
		scores.append(row)
	var best := {"score":-1., "choices":[]}
	_match(scores,[],0,0.,best)
	for i in roles.size():
		var id: int = s.ids[best.choices[i]]
		var job: String = roles[i]
		s.jobs[id] = job
		var partner: int = 0
		if roles.size()>1:
			var pair := i^1
			partner = s.ids[best.choices[pair if pair<roles.size() else 0]]
		if job=="escort": partner = c.escort
		if job=="relief": partner = anchor
		var lane := -1. if (s.index+i)%2 else 1.
		_issue(id,s.index,job,"hold" if job=="anchor" else "active",lane,{"partner":partner})

func _advance(s: Squad, pilots: Dictionary, c: Dictionary) -> bool:
	if _frame >= s.play.until: return false
	if s.play.kind == "push": return _push(s,pilots,c)
	return _handoff(s,pilots)

# Stage near the actual approach, never at spawn or while airborne.
# Optional overwatch stays mobile and does not gate the push.
func _stage(s: Squad, pilots: Dictionary, c: Dictionary, anchor: int):
	var goal: Vector3 = c.threat
	if c.mode=="hill":
		if anchor or c.hill_owner != 1-c.team: return
		goal = HILL
	elif c.mode=="ctf":
		if c.locked or c.escort: return
		goal = c.away
	elif not s.flank: return
	var lead = s.jobs.find_key("steal" if c.mode=="ctf" else "entry")
	var air = s.jobs.find_key("air")
	if not lead or not air: return
	var points := {}
	for id in s.ids:
		if id!=lead and id!=air and not (c.mode=="hill" and s.jobs[id]=="support"): continue
		var p: Dictionary = pilots[id]
		if p.blocked or p.hurt or not p.ground: return
		if c.mode=="hill":
			if p.position.distance_to(goal)>65.: return
		elif not p.ready or p.position.distance_to(goal)<(14. if c.mode=="ctf" else 23.): return
		if _eta(p,s.jobs[id],goal,c.mode)>=MAX_WAIT: return
		points[id] = p.position
	s.play = {"kind":"push","points":points,"goal":goal,"until":_frame+MAX_WAIT,"depart":{},
		"prepare":_frame+(MAX_WAIT if c.mode=="hill" else 18),"engaged":false}
	s.next_push = _frame+MAX_WAIT*2
	var lane: float = _orders[lead].lane
	for id in points:
		_issue(id,s.index,s.jobs[id],"stage",-lane if id==air else lane,{"point":points[id],
			"focus":goal,"hold":true,"wait":true,"air":false,"partner":air if id==lead else lead})

func _eta(p: Dictionary, job: String, goal: Vector3, mode: String) -> int:
	if job=="support": return 48
	var offset: Vector3 = goal-p.position
	var radius := 4. if mode=="ctf" else 13.
	if mode=="hill": radius = TeamMatch.HILL_RADIUS
	var speed := clampf(p.velocity.dot(offset.normalized()),20.,40.)
	var measured := ceili(maxf(0.,offset.length()-radius)*60./speed)
	if mode=="hill": measured = p.get("duration",measured)
	# Air takes a wider arc and needs room to pull out.
	return maxi(1,measured)+(24 if job=="air" else 0)

func _release(s: Squad, id: int, stage: String):
	var order: Dictionary = _orders[id]
	var extra := {"partner":order.partner}
	if s.flank:
		extra.attack = s.play.goal
		extra.ground = s.jobs[id]=="entry"
	_issue(id,s.index,s.jobs[id],stage,order.lane,extra)

func _push(s: Squad, pilots: Dictionary, c: Dictionary) -> bool:
	var play := s.play
	if s.flank and (c.threat==Vector3.ZERO or c.threat.distance_to(play.goal)>10.): return false
	if play.engaged:
		for id in play.points:
			if pilots[id].hurt or pilots[id].blocked: return false
		return true
	var deadline: int = _frame+c.timer if c.phase=="live" else play.until
	var ready := true
	var arrival := _frame
	var durations := {}
	for id in play.points:
		var p: Dictionary = pilots[id]
		if p.blocked or p.hurt: return false
		var pending: bool = _orders[id].wait
		if pending and not p.ground: return false
		if not pending and not _current(p): return false
		if pending and (not _current(p) or not p.ready or not p.arrived): ready = false
		durations[id] = _eta(p,s.jobs[id],play.goal,c.mode)
		arrival = maxi(arrival,_frame+durations[id])
	# Align the effects. Operator pressure starts 0.3 s before the main entry.
	if play.depart.is_empty():
		if not ready: return _frame<play.prepare
		if arrival >= deadline or arrival > play.until: return false
		for id in play.points:
			var lead := 18 if s.jobs[id]=="support" else 0
			play.depart[id] = maxi(_frame,arrival-durations[id]-lead)
	elif not ready:
		return false
	else:
		var first_end := 2147483647
		var last_start := 0
		for id in play.points:
			var effect: int = play.depart[id]+durations[id]
			if not _orders[id].wait and s.jobs[id]!="support":
				effect = _frame+durations[id]
			first_end = mini(first_end,effect+(36 if s.jobs[id]=="air" else 60))
			last_start = maxi(last_start,effect)
		if first_end-last_start < OVERLAP or last_start>=deadline: return false
	var waiting := false
	for id in play.points:
		var order: Dictionary = _orders[id]
		if _frame < play.depart[id]:
			waiting = true
			continue
		if order.wait: _release(s,id,"commit")
	if not waiting:
		for id in play.points: _release(s,id,"engage")
		play.engaged = true
		play.until = _frame+REVIEW
	return true

# Use ground the mover actually occupied if possible. The pilot can reject the
# fallback when its local sweep, health or available movement no longer allows it.
func _fallback(p: Dictionary, c: Dictionary, lane: float) -> Vector3:
	if p.has("retreat"): return p.retreat
	var back: Vector3 = c.home-p.position
	back.y = 0.
	return p.position+back.normalized()*12.+Vector3.RIGHT*lane*3.

func _withdraw(s: Squad, pilots: Dictionary, c: Dictionary) -> bool:
	# Only promise fire on a real sighting. An ally's position is never a
	# substitute and a solo objective holder may not abandon the score.
	if c.threat==Vector3.ZERO: return false
	var guards := []
	var movers := []
	for id in s.ids:
		var p: Dictionary = pilots[id]
		if p.blocked or p.carrying or not p.ground: continue
		if s.jobs[id] in ["anchor","relief","escort","intercept","defend"]: continue
		if p.hurt and (p.contact or p.position.distance_to(c.threat)<=60.):
			movers.append(id)
		elif p.ready and not p.hurt:
			guards.append(id)
	if movers.is_empty() or guards.is_empty(): return false
	var first: Vector3 = pilots[movers[0]].position
	guards = guards.filter(func(id): return pilots[id].position.distance_to(first)<=40.)
	if guards.is_empty(): return false
	guards.sort_custom(func(a,b):
		if (pilots[a].role=="Rogue") != (pilots[b].role=="Rogue"):
			return pilots[b].role=="Rogue"
		return pilots[a].position.distance_squared_to(first)<pilots[b].position.distance_squared_to(first))
	if guards.size()>=3:
		movers.append(guards.pop_back())
	guards.resize(mini(guards.size(),movers.size()))
	var focus: Vector3 = c.threat
	var points := {}
	for id in movers+guards:
		var lane: float = _orders[id].lane
		points[id] = _fallback(pilots[id],c,lane)
		var moving: bool = id in movers
		_issue(id,s.index,"withdraw" if moving else "cover","withdraw",lane,
			{"point":pilots[id].position,"focus":focus,"wait":moving,"hold":true,
			"partner":guards[0] if moving else movers[0]})
	s.play = {"kind":"retreat","movers":movers,"guards":guards,"points":points,"focus":focus,
		"phase":"prepare","until":_frame+30}
	return true

func _cross(s: Squad, movers: Array, partner: int, stage: String):
	for id in movers:
		var order: Dictionary = _orders[id]
		_issue(id,s.index,"withdraw",stage,order.lane,{"point":s.play.points[id],
			"focus":s.play.focus,"partner":partner})
	s.play.until = _frame+MAX_WAIT

func _handoff(s: Squad, pilots: Dictionary) -> bool:
	var play := s.play
	for id in play.points:
		if pilots[id].blocked: return false
	if play.phase=="return":
		var replacement: Dictionary = pilots[play.replacement]
		if not replacement.cover or not replacement.ready or not _current(replacement): return false
		var leaving: Dictionary = pilots[play.leaving]
		if not leaving.arrived or not _current(leaving): return true
		if play.guards.is_empty(): return false
		_release_guard(s)
		return true
	var covered := true
	for id in play.guards:
		var guard: Dictionary = pilots[id]
		if guard.hurt or not guard.ground: return false
		if not _current(guard) or not guard.arrived or not guard.cover or not guard.ready: covered = false
	if play.phase=="prepare":
		if covered:
			_cross(s,play.movers,play.guards[0],"withdraw")
			play.phase = "cross"
		return true
	if not covered: return false
	var replacement := 0
	for id in play.movers:
		var mover: Dictionary = pilots[id]
		if not _current(mover) or not mover.arrived: return true
		if mover.cover and mover.ready: replacement = id
	if not replacement: return true
	play.replacement = replacement
	play.phase = "return"
	for id in play.movers:
		_issue(id,s.index,"cover" if id==replacement else "withdraw","regroup",_orders[id].lane,
			{"point":play.points[id],"focus":play.focus,"hold":true,"partner":play.guards[0]})
	_release_guard(s)
	return true

func _release_guard(s: Squad):
	s.play.leaving = s.play.guards.pop_front()
	_cross(s,[s.play.leaving],s.play.replacement,"regroup")
