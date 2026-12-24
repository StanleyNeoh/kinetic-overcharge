extends RefCounted
# Each bid is a way to carry out the current job. The keys match the mode
# playbooks in v2/docs/studies/bot-tactics. No enemy bodies enter the scorer.
var state := ""
var runner_up := ""
var score := 0.
var since := 0
var bids := {}
var _next := 0
var _choice := {}
var _revision := -1
var _enemy := 0
var _holder := 0
var _escort := 0
var _loose := 0
var _equipment := false
var _supported := false
var _inside_zone := false
var _mode := ""
var _job := ""
var _stage := ""
var _hurt := false
var _locked := false
var _carrier := false
var _owner := -1
var _lost_ally := 0
var _living := -1
var _distance := INF
var _height := 0.
var _pattern := ""
var _approach := Vector3.ZERO
var _partner := Vector3.INF
var _late := false
var _lead := 0
var _ally_count := 0
var _rival_count := 0
var _threat := Vector3.ZERO
var _stolen_at := Vector3.INF
var _side := 1.
var _lane := 1.
var _origin := Vector3.ZERO
var _tick := 0
var _press := 0.
var _engage := 0.

func _offer(key: String, value: float, actions := {}):
	bids[key] = {"value":value,"actions":actions}

func _pick(interrupt: bool):
	var best := ""
	var second := ""
	var high := -INF
	var next := -INF
	for key in bids:
		var value: float = bids[key].value
		# Only extend a still valid choice. Never keep a vanished opportunity.
		if key == state and not interrupt:
			value += .08 if _tick-since>=36 else .16
		if value>high:
			second = best
			next = high
			high = value
			best = key
		elif value>next:
			second = key
			next = value
	if state!=best: since = _tick
	state = best
	score = bids[best].value
	runner_up = second
	_choice = bids[best].actions

func choose(teams, p: Dictionary, bot, order: Dictionary, hill_goal: Vector3) -> Dictionary:
	var context: Dictionary = order.get("context",{})
	var mode: String = "sandbox" if teams.phase=="sandbox" else teams.settings.mode
	var job: String = order.get("job","solo")
	var stage: String = order.get("stage","active")
	var hurt: bool = p.body.hp<35 and not p.armor
	var revision: int = order.get("revision",0)
	var holder: int = teams.carriers[p.team] if mode=="ctf" else 0
	var escort: int = teams.carriers[1-p.team] if mode=="ctf" else 0
	var loose := 0
	if mode=="ctf":
		for i in 2:
			if teams.combat.loose_hammers.get(i,{}).get("landed",false): loose |= 1<<i
	var locked: bool = mode=="ctf" and (holder!=0 or teams.combat.loose_hammers.has(p.team))
	var at: Vector3 = p.body.position
	var inside: bool = mode=="hill" and Vector2(at.x,at.z).length()<=teams.HILL_RADIUS and at.y>=0 and at.y<=8.
	var enemy: int = bot.hammer_contact if p.body.hammer else bot.target
	var equipment: bool = not bot.core.is_empty()
	var interrupt: bool = (_mode!=mode or _job!=job or _stage!=stage or _revision!=revision
		or _enemy!=enemy or _hurt!=hurt or _equipment!=equipment or _inside_zone!=inside
		or _locked!=locked or _carrier!=p.body.hammer or _owner!=teams.hill_owner
		or _holder!=holder or _escort!=escort or _loose!=loose or _supported!=order.get("supported",false))
	_tick = bot.tick
	if interrupt or _tick >= _next:
		_next = _tick+12
		_mode = mode
		_job = job
		_stage = stage
		_hurt = hurt
		_locked = locked
		_carrier = p.body.hammer
		_revision = revision
		_owner = teams.hill_owner
		_enemy = enemy
		_holder = holder
		_escort = escort
		_loose = loose
		_equipment = equipment
		_supported = order.get("supported",false)
		_inside_zone = inside
		_origin = p.body.position
		_side = bot.side
		_lane = order.get("lane",bot.lane)
		_threat = context.get("threat",Vector3.ZERO)
		_stolen_at = context.get("contacts",{}).get(holder,{}).get("at",Vector3.INF)
		_partner = Vector3.INF
		var ally: Dictionary = teams.players.get(order.get("partner",0),{})
		if ally and ally.alive and ally.team==p.team and ally.body: _partner = ally.body.position
		var counts: Dictionary = context if context else teams._counts()
		_ally_count = counts.living[p.team]
		_rival_count = counts.living[1-p.team]
		if _living>_ally_count: _lost_ally = _tick
		_living = _ally_count
		var scores: Array = teams.wins
		if mode=="lts": scores = counts.effective
		if mode=="elimination": scores = counts.living
		_lead = scores[p.team]-scores[1-p.team]
		_late = teams.timer>0 and teams.timer<=600 and teams.phase=="live"
		_distance = _origin.distance_to(bot.contact) if _enemy else INF
		_height = bot.contact.y-_origin.y if _enemy else 0.
		var habit: Dictionary = bot.positions.read(_tick,_enemy)
		_pattern = habit.pattern if habit.confidence>=.60 and habit.count>=2 else ""
		_approach = habit.approach
		# Crossing targets offer less time on the sights. Prefer an angle or
		# closing the distance over chasing a poor shot with improved accuracy.
		var transverse: float = bot.observed_velocity.slide(_origin.direction_to(bot.contact)).length()
		var range_factor := clampf(_distance/70.,0.,1.)
		var difficulty: float = [1.,.75,.55][bot.difficulty]
		_engage = clampf(1.-difficulty*(.4*range_factor+.6*minf(transverse/24.,1.)),0.,1.) if _enemy else 0.
		_press = clampf((p.body.hp-25.)/75.,0.,1.)
		bids.clear()
		match mode:
			"hill": _hill(teams,p,bot,hill_goal,counts)
			"ctf": _hammer(teams,p,bot)
			"deathmatch": _deathmatch(p,bot)
			"lts": _survival(teams,p,bot,counts)
			"elimination": _elimination(teams,p,bot)
			_: _sandbox(p,bot)
		_pick(interrupt)
	var result := _choice.duplicate()
	result.state = state
	result.mode = mode
	result.job = job
	result.stage = stage
	result.lane = _lane
	# A scheduled entry or handoff is binding. No local choice may start it early.
	if order.has("point"):
		result = {"mode":mode,"job":job,"stage":stage,"state":state,"lane":_lane}
		for key in ["point","focus","hold","wait","air","ground"]:
			if order.has(key): result[key] = order[key]
		result.assigned = true
	elif order.has("attack"):
		var mark: Vector3 = order.attack
		var flank := at.direction_to(mark).cross(Vector3.UP)*_lane*6.
		result = {"mode":mode,"job":job,"stage":stage,"state":state,"lane":_lane,
			"point":mark+flank,"focus":mark,"air":job=="air","ground":job!="air",
			"assigned":true,"press":true}
	else:
		if order.has("focus"): result.focus = order.focus
		if order.get("air",false) and not result.get("ground",false): result.air = true
		if order.get("ground",false):
			result.ground = true
			result.air = false
		if order.get("hold",false) and not result.has("hold"): result.hold = true
		if stage in ["commit","engage"] and job in ["entry","steal","air"]:
			result.air = job=="air"
			result.ground = job!="air"
			result.press = true
	return result

func _angle() -> Dictionary:
	var plan := {"angle":true}
	if _pattern!="" and _approach.is_finite() and _approach!=Vector3.ZERO:
		plan.focus = _approach
	elif _threat!=Vector3.ZERO:
		plan.focus = _threat
	return plan

func _pair() -> Dictionary:
	var plan := _angle()
	if _partner.is_finite():
		var delta := _partner-_origin
		plan.point = _partner+delta.cross(Vector3.UP).normalized()*_lane*6.
	return plan

func _flank(p: Dictionary, bot, air := false) -> Dictionary:
	var mark: Vector3 = bot.contact if _enemy else _threat
	if mark==Vector3.ZERO: return {"air":air,"angle":true}
	var offset := _origin.direction_to(mark).cross(Vector3.UP)*_lane
	var point := _origin.lerp(mark,.55)+offset*clampf(_origin.distance_to(mark)*.35,5.,15.)
	# A lateral option must be clear and have somewhere to land.
	var body = p.body
	var end: Vector3 = point+Vector3.UP*.35
	var floor_hit: Dictionary = body.ray(end,end+Vector3.DOWN*(20. if air else 6.))
	if not floor_hit or floor_hit.normal.y<.65 or body.ray(_origin,end): return _angle()
	point = floor_hit.position + Vector3.UP*.91
	if body.out_of_bounds(point): return _angle()
	return {"point":point,"focus":mark,"air":air,"angle":true}

func _hill(teams, p: Dictionary, bot, goal: Vector3, counts: Dictionary):
	var inside := _inside_zone
	var own: bool = teams.hill_owner==p.team
	var enemy: bool = teams.hill_owner==1-p.team
	var contest: bool = teams.hill_owner==-2
	var anchor := {"hold":true,"ground":true,"angle":true,"focus":Vector3(_lane*12.,2,-_side*42.)}
	var attack := {"air":true,"press":true}
	_offer("H01",.4,{"air":(_job in ["air","solo"] or _ally_count==1) and not _enemy})
	if (_job=="entry" and _ally_count>1) or _pattern=="perch": _offer("H02",.58,{"ground":true,"press":true})
	if inside:
		_offer("H03",.67,anchor)
		if _job in ["support","watch"]: _offer("H04",.73,_angle())
		if _enemy and contest: _offer("H08",.71+.13*_engage,{"ground":true,"press":true,"angle":true})
		if bot.sidestep or (_hurt and _job=="anchor"): _offer("H16",.88,{"point":goal,"ground":true})
		if _late and _lead>0: _offer("H18",1.,anchor)
	elif enemy:
		_offer("H07",.65+(.27 if _late else 0.),{"air":_job!="entry","press":true})
	if own and _job in ["watch","air"]:
		_offer("H05",.76,{"angle":true,"air":not inside,"focus":Vector3(0,2,-_side*42)})
		if _height>7.: _offer("H11",.84,_flank(p,bot,true))
		if _threat!=Vector3.ZERO: _offer("H15",.79,_angle())
	if _pattern=="dive" or (_height>5. and bot.observed_velocity.y< -7.): _offer("H06",.84,_angle())
	if bot.visible_count>=2:
		if _job=="air": _offer("H10",.85,attack)
		elif not inside: _offer("H09",.8,{"ground":true,"angle":true})
	if _job=="relief": _offer("H12",.96,attack)
	if _hurt and (_job=="withdraw" or (inside and own and _job!="anchor" and _ally_count>1)):
		_offer("H13",1.,{"evade":true,"point":Vector3(_lane*12.,1,_side*19.)})
	if counts.reserved[p.team] and not _late and _ally_count<_rival_count and not inside and not enemy:
		_offer("H14",.71,_pair())
	if bot.core: _offer("H17",.85,{"angle":true,"equipment":true})
	if _late and _lead<0 and not own: _offer("H19",1.,{"air":not inside,"press":true})
	if _stage in ["stage","commit","engage"] and not inside: _offer("H20",.89,{"air":_job=="air","press":true})

func _hammer(teams, p: Dictionary, bot):
	var home: Vector3 = teams.BASES[p.team]
	var away: Vector3 = teams.BASES[1-p.team]
	var defender: int = teams.carriers[p.team]
	var escort: int = teams.carriers[1-p.team]
	if _carrier:
		_offer("C06",.6,{"ground":true})
		if bot.sidestep or bot.tunnel_exit: _offer("C07",.82,{"vault":true})
		if _distance<teams.combat.HAMMER_REACH: _offer("C08",.98,{"fight":true})
		if _locked and home.distance_to(_origin)<10.:
			_offer("C11",.86,{"ground":true,"hold":true})
			if _hurt and _enemy and _distance>5.: _offer("C12",.9,{"point":home+Vector3(4*_lane,0,2*_side),"ground":true})
		if _hurt and (bot.sidestep or (state=="C09" and _tick-since<48)) and _partner.is_finite() and _partner.distance_to(home)+8 < _origin.distance_to(home):
			_offer("C09",.93,{"throw":_partner})
		if not _locked and home.distance_to(_origin)>7. and home.distance_to(_origin)<26. and (_late or _hurt or bot.sidestep):
			_offer("C10",.94,{"throw":home})
		return
	_offer("C01",.43,{"air":_job=="air"})
	if _job=="air": _offer("C02",.61,{"air":true,"angle":true})
	if _job=="steal": _offer("C03",.6,{"ground":_origin.distance_to(away)<36.,"air":_origin.distance_to(away)>60.,"press":_supported})
	if bot.core and not _supported: _offer("C04",.7,{"equipment":true})
	if _origin.distance_to(away)<14.: _offer("C05",.75,{"press":true,"ground":true})
	if _job=="defend" and not defender:
		_offer("C15",.87,{"point":home+Vector3(6*_lane,0,-4*_side),"focus":away,"angle":true,"ground":true})
	if escort and not defender:
		_offer("C13",.7,{"air":_job in ["air","escort"]})
		var ally: Dictionary = teams.players.get(escort,{})
		if _job in ["support","air"] and ally and ally.body:
			var rear: Vector3 = ally.body.position+home.direction_to(ally.body.position)*7.
			_offer("C14",.81,{"point":rear,"focus":away,"ground":true})
	if defender and (defender==_enemy or bot.thief_until>_tick or (_job=="intercept" and _stolen_at.is_finite())):
		var pursuit := {"press":true,"air":_distance>20.}
		if defender==_enemy:
			pursuit.point = bot.contact.move_toward(away,minf(_distance*.25,8.))
		elif _job=="intercept" and _stolen_at.is_finite():
			pursuit.point = _stolen_at
		_offer("C16",.94,pursuit)
	elif defender:
		_offer("C20" if escort else "C17",.84,{"air":_job in ["air","intercept"],"angle":true})
	for index in [p.team,1-p.team]:
		var dropped: Dictionary = teams.combat.loose_hammers.get(index,{})
		if dropped and dropped.landed:
			_offer("C18" if index==p.team else "C19",1.,{"ground":true,"press":true})
			break

func _deathmatch(p: Dictionary, bot):
	_offer("D01",.4,{"air":_job=="air"})
	if _partner.is_finite() and _threat!=Vector3.ZERO and _partner.distance_to(_threat)<26 and _job=="support":
		_offer("D02",.74,_pair())
	if _lost_ally and _tick-_lost_ally<90 and _enemy:
		_offer("D03",.68+.2*_engage,{"press":true})
	if bot.wounded_target and not _hurt:
		_offer("D04",.7+.2*_engage,{"press":true,"air":_distance>28})
	if bot.last_contact and not _enemy and _tick-bot.last_contact<65:
		_offer("D05",.67,{"angle":true,"focus":bot.contact,"ground":true})
	if bot.visible_count>=2: _offer("D06",.84,_angle())
	if _pattern in ["lane","flank"] or (_job=="watch" and _enemy): _offer("D07",.66,_angle())
	if _pattern=="perch": _offer("D08",.8,_flank(p,bot))
	if _pattern=="dive" or (_height>4 and bot.observed_velocity.y< -5):
		_offer("D09",.76,{"landing":true,"angle":true})
	if _height< -6 and bot.visible_count==1 and not _hurt:
		_offer("D10",.74,{"air":true,"press":true})
	if _enemy:
		var closing: float = bot.observed_velocity.dot(bot.contact.direction_to(_origin))
		if closing>12 and _distance<12 and _press>.5: _offer("D11",.87,{"brake":true,"spacing":5.})
		if _hurt and p.body.deployed: _offer("D12",.93,{"backwards":true,"evade":true})
		if _hurt: _offer("D13",.9,_escape())
		if p.reload: _offer("D14",.84,{"evade":true,"angle":true})
		if _distance>20. and not bids.has("D07"): _offer("D07",.45+.22*(1.-_engage),_angle())
	elif _threat!=Vector3.ZERO and _job in ["watch","support"]:
		_offer("D15",.64,{"point":_origin.move_toward(_threat,15.),"angle":true,"focus":_threat})
	if bot.core: _offer("D16",.8,{"equipment":true})
	if bot.lives>1 and _tick<120 and _partner.is_finite() and _partner.distance_to(_origin)>28 and not _enemy:
		_offer("D17",.74,_pair())
	if _late:
		if _lead>0: _offer("D18",.85,_pair() if _partner.is_finite() and _distance>18 else _angle())
		elif _lead<0: _offer("D19",.87,{"press":true,"air":_distance>25})
		else: _offer("D20",.7,_angle())

func _escape() -> Dictionary:
	var route := {"evade":true,"angle":true}
	if _partner.is_finite() and _partner.distance_to(_origin)>6.: route.point = _partner
	return route

func _survival(teams, p: Dictionary, bot, counts: Dictionary):
	var pool: int = teams.pool[p.team]
	var pressing := {"press":true,"air":_distance>30.}
	_offer("L01",.4,{"air":_job=="air"})
	if not _enemy and _job=="air": _offer("L02",.65,{"air":true,"angle":true})
	if _enemy and pool>1 and _engage>.6 and _partner.distance_to(_origin)<24:
		_offer("L03",.57+.15*_press,pressing)
	if pool==1 and _press<.55: _offer("L04",.79,_angle())
	if _job=="cover": _offer("L05",.94,_angle())
	if _hurt: _offer("L06",.8,_escape())
	if counts.reserved[p.team] and _ally_count<_rival_count and not _late:
		_offer("L07",.77,_angle())
	if _partner.is_finite() and _tick<=130 and bot.lives>1 and _distance>20.:
		_offer("L08",.62,_pair())
	if counts.reserved[1-p.team] and _ally_count>_rival_count and _enemy:
		_offer("L09",.72+.1*_press,pressing)
	if _pattern in ["lane","flank"]: _offer("L10",.72,_angle())
	if bot.visible_count==1 and _ally_count>1 and _distance<30 and _partner.distance_to(bot.contact)<25:
		_offer("L11",.71,_flank(p,bot))
	if _hurt and _enemy and p.body.deployed: _offer("L12",.91,{"evade":true,"backwards":true})
	if bot.visible_count>1 and _ally_count<_rival_count:
		_offer("L13",.89,_escape())
	if _late:
		if _lead>0: _offer("L14",.88,_pair() if _partner.is_finite() and not _enemy else _angle())
		elif _lead<0: _offer("L15",.93,pressing)
		else: _offer("L16",.72,{"angle":true,"ground":true})
	if counts.effective[1-p.team]==1 and _ally_count>1: _offer("L17",.74,_flank(p,bot,_job=="air"))
	if counts.effective[p.team]==1 and _rival_count>1: _offer("L18",.86,_angle())
	if counts.effective[1-p.team]==1 and _lead>0 and _distance<9 and bot.wounded_target:
		_offer("L19",.98,pressing)
	if _pattern=="rush" and _tick<210 and bot.lives>1:
		_offer("L20",.79,_flank(p,bot,_job=="air"))

func _elimination(teams, p: Dictionary, bot):
	var opening := _tick<240
	var support := _partner.is_finite()
	_offer("E01",.42,{"air":_job=="air"})
	if opening:
		if _pattern=="rush": _offer("E02",.76,_angle())
		if not _enemy and _tick>150 and _job=="entry":
			_offer("E03",.62,{"press":true,"air":true})
		if _pattern!="" and bot.lives>1:
			_offer("E04",.67,_flank(p,bot,_job=="air"))
			if _job=="air" and support: _offer("E05",.74,{"air":true,"spacing":21.})
	if _enemy and support:
		_offer("E06",.51+.2*(1.-_engage),_angle())
	if _job=="watch" or _pattern=="flank": _offer("E07",.6,_angle())
	if bot.visible_count==1 and _distance>24: _offer("E08",.64,{"angle":true,"spacing":26.})
	if _job=="support" and support and _threat!=Vector3.ZERO:
		_offer("E09",.66,_pair())
	if _lost_ally and _tick-_lost_ally<75 and _enemy: _offer("E10",.9,{"press":true})
	if _pattern=="rush" and bot.observed_velocity.dot(bot.contact.direction_to(_origin))< -4 and _distance<15:
		_offer("E11",.78,{"press":true})
	if _lead>0: _offer("E12",.63,_angle())
	if _lead<0 and bot.visible_count>1: _offer("E13",.73,_flank(p,bot,true))
	if _lead>0 and _rival_count==1 and not _enemy: _offer("E14",.68,_flank(p,bot))
	if _ally_count==1 and _rival_count==1 and _enemy: _offer("E15",.64,_angle())
	if _hurt and _enemy: _offer("E16",.84,_escape())
	if _pattern=="perch" or _height>10: _offer("E17",.78,_flank(p,bot,true))
	if _late:
		if _lead>0: _offer("E18",.91,_escape() if _enemy else _angle())
		elif _lead<0: _offer("E19",.94,{"press":true,"air":_distance>28})
		elif _engage<.5: _offer("E20",.85,_angle())

func _sandbox(p: Dictionary, bot):
	_offer("S01",.41,{"air":_job=="air"})
	if _enemy:
		_offer("S02",.49,{"spacing":12.})
		if _height>6: _offer("S03",.69,{"air":true,"press":true})
		if absf(bot.observed_velocity.y)>6: _offer("S04",.66,{"air":true,"spacing":16.})
		if p.body.deployed:
			_offer("S05",.58,{"air":true,"spacing":22.})
			if _distance<9: _offer("S06",.72,{"brake":true})
			if _hurt: _offer("S07",.84,{"backwards":true,"evade":true})
		if _pattern in ["lane","flank"]: _offer("S08",.77,_angle())
		if _pattern=="rush": _offer("S09",.69,{"angle":true,"spacing":8.})
		if _pattern=="perch": _offer("S10",.73,_flank(p,bot))
		if _height>12.: _offer("S11",.8,_flank(p,bot,true))
		if _distance>35.: _offer("S12",.62,{"press":true})
		if _distance<8. and p.role!="Rogue": _offer("S13",.64,{"spacing":16.})
	if bot.core: _offer("S14",.85,{"equipment":true})
	if p.blind or (not _enemy and p.smoked and bot.last_contact):
		_offer("S15",.71,{"focus":bot.contact,"angle":true})
	if _partner.is_finite() and _threat!=Vector3.ZERO and _job=="support": _offer("S16",.62,_pair())
	if bot.visible_count>1: _offer("S17",.7,_flank(p,bot,_job=="air"))
	if p.reload or _hurt: _offer("S18",.78,_escape())
	if _enemy and _origin.distance_to(Vector3(0,13,-_side*96))<10.:
		_offer("S19",.89,{"point":Vector3(_lane*12.,1.,-_side*45.)})
	if _pattern!="" and _tick%540<90: _offer("S20",.75,_flank(p,bot,true))
