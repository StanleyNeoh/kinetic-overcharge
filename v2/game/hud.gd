extends Control

const Assets = preload("res://assets.gd")
const Pilot = preload("res://pilot.gd")
const Emitter = preload("res://flight_emitter.gd")
const Combat = preload("res://team_combat.gd")
const A = preload("res://arena.gd")
const L = A.LIME
const W = Color.WHITE
const DIM = Color("cccadb")
const BG = Color("141322ec")
var game
var radar := preload("res://minimap.gd").new()
var font := ThemeDB.fallback_font
var bold := FontVariation.new()
var right_y := 0.

func _ready():
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(radar)
	bold.base_font = font
	bold.variation_embolden = 0.8

func word(at: Vector2, text: String, px := 15, color := W, heavy := false):
	draw_string(bold if heavy else font,at,text,HORIZONTAL_ALIGNMENT_LEFT,-1,px,color)

func bar(at: Vector2, w: float, pct: float, color: Color):
	draw_rect(Rect2(at,Vector2(w,5)),Color("40506a"))
	draw_rect(Rect2(at,Vector2(w*clampf(pct,0,1),5)),color)

const SUIT = preload("res://flight_suit.gd")
const HOT = Color("ffa579")
const ABILITIES = {"Hacker":["Beacon round","Smoke decoy"],"Operator":["Lock-on","Deploy sentry"],"Rogue":["Dash slash","Ricochet Coin"]}

func caption(at: Vector2, text: String, color := W, px := 15):
	var extent := bold.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,px)
	draw_rect(Rect2(at-Vector2(extent.x/2+10,extent.y/2+4),extent+Vector2(20,8)),BG)
	word(at-Vector2(extent.x/2,-px*0.36),text,px,color,true)

func _draw():
	if not game: return
	var view = game.team_view
	radar.visible = not game.menu and not view.open and not view.follow_slot and not game.spectating
	radar.position = Vector2(26,106)
	radar.size = Vector2.ONE*clampf(size.y-405.,125.,205.)
	radar.game = game
	radar.queue_redraw()
	if view.open or game.menu:
		draw_rect(Rect2(Vector2.ZERO,size),Color("071023c8"))
		return
	# Stack the feed below the score, standings and active combat warnings.
	right_y = 105.
	draw_play(view)
	for row in view.death_feed:
		draw_death(row)
		right_y += 32.
	if game.link_rtt >= 150:
		caption(Vector2(size.x-115,maxf(size.y*.5,right_y+15)),"HIGH PING   %d ms"%game.link_rtt,HOT,13)

func draw_play(view):
	var x := size.x
	var y := size.y
	var center := size/2
	if game.spectating:
		var state: Dictionary = game.team_state
		var label := "SPECTATING    /    Waiting for pilots"
		for id in state.get("players",{}):
			if view.follow_slot and state.players[id].slot_id == view.follow_slot:
				label = "SPECTATING    /    %s    /    Fire to cycle"%game.pilot_name(id,view.follow_slot)
				break
		caption(Vector2(x/2,y-56),label,L,17)
		if state.get("phase","") == "result":
			caption(Vector2(x/2,55),"%s   /   %d–%d   /   %s"%[state.result,state.final_score[0],state.final_score[1],state.end_reason],L,22)
		elif state.get("phase","") == "break": caption(Vector2(x/2,55),state.result,L,22)
		elif state.get("active",false):
			var score: Array = state.effective if state.settings.mode == "lts" else state.wins
			caption(Vector2(x/2,55),"%s    %d    /    %d    %s"%[game.TeamMatch.TEAM_NAMES[0].to_upper(),score[0],score[1],game.TeamMatch.TEAM_NAMES[1].to_upper()],W,18)
		elif state.has("race"): standings(x)
		return
	var active: bool = game.team_state.get("active",false)
	if active:
		var recap := recap_lines(game.team_state,view)
		if not recap.is_empty():
			radar.hide()
			match_info(game.team_state,view,recap)
			return
	var minimal: bool = view.options.minimal
	# Peripheral streaks sell a rear pulse even when its origin is behind the camera.
	if view.thrust > 0 and not minimal and not view.options.reduced:
		var color := Color(view.boost_color(),view.thrust*(0.24 if view.options.dim else 0.62))
		for i in 32:
			var ray := Vector2.RIGHT.rotated(i*TAU/32)*size*0.5
			var reach: float = 0.72+0.14*sin(17*i)+0.4*(1-view.thrust)
			draw_line(center+ray*reach,center+ray*(reach+0.24),color,2,true)
	if game.pilot.tool_equipped and game.pilot.tethered and not game.pilot.ground and not game.pilot.hammer and not game.pilot.disabled:
		draw_forecast(game.pilot)
	if view.scoped: draw_scope(center,view.options.scope)
	if active:
		match_info(game.team_state,view)
	else:
		course_info(minimal)
		if game.team_state.get("armed",false):
			var state: Dictionary = game.team_state
			var mine: Dictionary = state.players[multiplayer.get_unique_id()]
			var on_coin: bool = mine.role == "Rogue" and scan_markers(state,mine)
			loadout(mine,state.me,state.settings.abilities,minimal)
			feedback(state.me,view,on_coin)
	var p = game.pilot
	var base := Vector2(26,y-100)
	draw_rect(Rect2(base,Vector2(267,74)),BG)
	word(base+Vector2(17,32),"%03d"%maxi(0,ceili(p.hp)),25,W,true)
	if p.boost_lethal:
		word(base+Vector2(82,29),"HP   /   BOOST LETHAL",14,HOT,true)
	else:
		word(base+Vector2(82,29),"HP",13,DIM)
	bar(base+Vector2(17,47),231,p.hp/100,L if p.hp>30 else A.ORANGE)
	if p.heal>0: bar(base+Vector2(17,58),231,1-p.heal/Pilot.HEAL_DELAY,A.ICE)
	if not minimal:
		base = Vector2(x/2-110,y-86)
		draw_rect(Rect2(base,Vector2(220,60)),BG)
		word(base+Vector2(15,39),"%02d"%roundi(p.velocity.length()*p.motion_rate),30,W,true)
		word(base+Vector2(80,39),"m/s",15,DIM)
		var state := "RISING" if p.velocity.y > 0. else "FREE FALL"
		if p.deployed: state = "AIR BRAKE" if p.motion_flags & Pilot.BRAKE else "GLIDE"
		if p.ground: state = "SPRINT" if p.sprinting else "GROUND"
		if p.vault_ticks: state = "VAULT"
		elif p.crouched: state = "CROUCH"
		elif p.wall_running: state = "WALL RUN"
		word(base+Vector2(114,25),state,14,L,true)
		word(base+Vector2(114,45),"STAMINA",11,DIM,true)
		bar(base+Vector2(15,51),188,float(p.stamina)/Pilot.STAMINA_MAX,A.ICE if p.stamina>=60 else HOT)
	else:
		caption(Vector2(x/2,y-64),"%d m/s"%roundi(p.velocity.length()*p.motion_rate),W,16)
	if not view.follow_slot:
		if game.equipped_slot == 3:
			tool_info(p)
		elif p.tethered:
			caption(Vector2(x/2,y-119),key("slot_3")+"   TETHERED   /   Return to detach",A.ICE,13)
	if p.outside > 0 and not p.boundary_expired(): caption(Vector2(x/2,149),"RETURN   /   %.1f"%tenths(3-p.outside),HOT,20)
	elif game.notice>0: caption(Vector2(x/2,128 if active else 49),game.message.left(75),L)
	if view.scoped: return
	for axis in [Vector2.RIGHT,Vector2.DOWN]:
		draw_line(center-axis*5,center+axis*5,A.INK,3,true)
		draw_line(center-axis*5,center+axis*5,W,1,true)

func feed_name(callsign: String, limit: float) -> String:
	if bold.get_string_size(callsign,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x <= limit: return callsign
	var short := callsign.left(-1)
	while short and bold.get_string_size(short+"…",HORIZONTAL_ALIGNMENT_LEFT,-1,15).x > limit:
		short = short.left(-1)
	return short+"…"

func layout_death(row: Dictionary):
	# Measure once. Share the score panel width, giving a longer name any spare room.
	row.label = ("Self  /  " if row.self_hit else "") + row.cause + ("  →" if row.has("killer") else "  •")
	var middle := font.get_string_size(row.label,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x + 10
	var space := 337. - 24. - middle
	row.cause_x = 0.
	if row.has("killer"):
		var victim_width := bold.get_string_size(row.victim,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x
		var names := space-10
		row.killer_label = feed_name(row.killer,names-minf(victim_width,ceilf(names*.5)))
		row.cause_x = bold.get_string_size(row.killer_label,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x + 10
	row.victim_label = feed_name(row.victim,space-row.cause_x)
	row.victim_x = row.cause_x + middle
	row.width = row.victim_x + bold.get_string_size(row.victim_label,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x + 24

func draw_death(row: Dictionary):
	var alpha := smoothstep(0.,.6,row.remaining)
	var at := Vector2(size.x-26-row.width,right_y)
	draw_rect(Rect2(at,Vector2(row.width,28)),Color(BG,BG.a*alpha))
	at += Vector2(12,19)
	if row.has("killer"):
		word(at,row.killer_label,15,Color(SUIT.COLORS[row.killer_team],alpha),true)
	word(at+Vector2(row.cause_x,-1),row.label,14,Color(DIM,alpha))
	word(at+Vector2(row.victim_x,0),row.victim_label,15,Color(SUIT.COLORS[row.victim_team],alpha),true)

func draw_scope(center: Vector2, zoom: int):
	var radius := minf(size.x,size.y)*.43
	var outer := size.length()*.55
	draw_arc(center,(outer+radius)*.5,0,TAU,192,Color("03060cf9"),outer-radius,true)
	draw_arc(center,radius,0,TAU,192,Color("263445"),7,true)
	draw_arc(center,radius-6,0,TAU,192,A.ICE,1,true)
	for i in 4:
		var axis := Vector2.RIGHT.rotated(i*PI/2)
		var side := axis.orthogonal()
		draw_line(center+axis*5,center+axis*(radius-7),A.INK,2,true)
		draw_line(center+axis*radius*.68,center+axis*(radius-7),A.INK,7,true)
		for j in range(1,11):
			var at := center+axis*radius*j*.06
			var tick := side*(7 if j%5 == 0 else 3)
			draw_line(at-tick,at+tick,A.INK,2,true)
	draw_circle(center,3,A.INK)
	draw_circle(center,1.8,Color("ff5834"))
	var charge: float = game.team_state.me.charge
	var color := L if charge >= 1. else A.ICE
	bar(center+Vector2(-64,radius*.63),128,charge,color)
	caption(center+Vector2(0,radius*.59),"FULL POWER" if charge >= 1. else "CHARGE   %d%%"%floori(charge*100),color,14)
	caption(center+Vector2(0,radius*.79),"%dx   /   WHEEL"%zoom,A.ICE,13)

func tool_info(p):
	var melee: bool = game.team_state.get("armed",false)
	var height := 68 if melee else 40
	var at := size-Vector2(302,26+height)
	var tint := Color("da9eff")
	draw_rect(Rect2(at,Vector2(276,height)),BG)
	draw_rect(Rect2(at,Vector2(4,height)),tint)
	word(at+Vector2(15,25),key("slot_3")+"   /   "+"GRAPPLE",16,W,true)
	var status := "TETHERED" if p.tethered else ("IN FLIGHT" if p.hook_flying else "READY")
	word(at+Vector2(183,25),status,13,tint,true)
	if melee:
		var cd: float = game.team_view.melee_cooldown()
		var label := "Melee"
		if game.team_view.overcharged():
			label = "End armor"
			cd = 0.
		word(at+Vector2(15,52),key("ability")+"   "+label,14,W,true)
		word(at+Vector2(201,52),"%.1fs"%(ceilf(cd*10)/10) if cd>0 else "READY",13,tint,true)

func chase_label() -> String:
	if not game.have_other: return "WARM-UP   /   Waiting for a pilot"
	var role := "CHASE" if game.hunter == multiplayer.get_unique_id() else "EVADE"
	return "%s   /   CATCHES   %02d" % [role,game.count]

func opponent_name() -> String:
	var me := multiplayer.get_unique_id()
	for id in game.team_state.get("players",{}):
		var other: Dictionary = game.team_state.players[id]
		if id != me and other.online: return game.pilot_name(id,other.slot_id)
	for id in game.pilot_names:
		if id != me: return game.pilot_names[id]
	return "Opponent"

func course_info(minimal: bool):
	var x := size.x
	var p = game.pilot
	if game.trial_index >= 0:
		trial_info()
		return
	if game.tag:
		caption(Vector2(x/2,45),chase_label(),L,18)
		if game.have_other:
			caption(Vector2(x/2,77),opponent_name(),W,15)
			if not minimal: marker(game.opponent.position,A.ICE,opponent_name())
		elif not minimal and game.local_room:
			caption(Vector2(x/2,77),"Return to lobby to invite a friend",W,15)
		return
	if minimal: return
	draw_rect(Rect2(26,25,322,62),BG)
	draw_rect(Rect2(26,25,5,62),L)
	draw_texture_rect(preload("res://kinetic.svg"),Rect2(43,39,34,34),false)
	word(Vector2(88,50),"KINETIC   /   "+A.Catalog.title(game.arena_id).to_upper(),17,W,true)
	if game.exploring:
		word(Vector2(88,73),"EXPLORE    /    %d m    /    ↑ LIFT"%roundi(p.position.y-.9),13,Color("ffc536"),true)
		return
	var mode := "SOLO    /    " + str(p.tuning).to_upper() if game.solo else "FREE PURSUIT"
	word(Vector2(88,73),mode,13,L,true)
	draw_rect(Rect2(x-294,25,268,62),BG)
	word(Vector2(x-277,49),"GATES    %02d / %02d"%[game.gate,game.arena.points.size()],14,L,true)
	if game.assisted: word(Vector2(x-161,46),"ASSISTED",12,A.ORANGE,true)
	word(Vector2(x-277,72),"BEST    "+("%.2f"%game.best if game.best else "--.--"),13,DIM)
	word(Vector2(x-161,67),"%06.2f"%game.clock,27,W,true)
	if game.gate<game.arena.points.size():
		marker(game.arena.points[game.gate],L,"%02d"%(game.gate+1))
	if game.have_other:
		marker(game.opponent.position,A.ICE,opponent_name())
	if game.notice<=0:
		var shortcut := "%s   Menu & settings     /     %s   Teams" % [key("menu"),key("roster")]
		caption(Vector2(x/2,51),shortcut,L)

func standings(x: float):
	var runs: Dictionary = game.team_state.get("race",{})
	if runs.size() > 1:
		var order := runs.keys()
		order.sort_custom(func(a,b): return (runs[a].best if runs[a].best else INF) < (runs[b].best if runs[b].best else INF))
		draw_rect(Rect2(x-265,95,239,30+order.size()*23),BG)
		right_y = 95+30+order.size()*23+10
		word(Vector2(x-250,115),"PILOT          GATES          BEST",13,DIM,true)
		for i in order.size():
			var id = order[i]
			var run: Dictionary = runs[id]
			var me: bool = id == multiplayer.get_unique_id()
			var who: String = "YOU" if me else game.pilot_name(id,game.team_state.players[id].slot_id).left(9)
			var time := "%.2f s"%(run.best/60.0) if run.best else "--"
			var row_y := 138+23*i
			word(Vector2(x-250,row_y),who,14,L if me else W,true)
			word(Vector2(x-156,row_y),"%02d"%run.gate,14,L if me else W,true)
			word(Vector2(x-91,row_y),time,14,L if me else W,true)

func trial_info():
	var x := size.x
	var points: Array = game.arena.points
	var complete: bool = game.gate == points.size()
	var assisted: bool = game.assisted or (not complete and game.pilot.safe)
	draw_rect(Rect2(26,25,245,62),BG)
	draw_rect(Rect2(26,25,5,62),L)
	word(Vector2(45,50),game.Catalog.tracks(game.arena_id)[game.trial_index].name.to_upper(),17,W,true)
	var progress := "GATES   %02d / %02d" % [game.gate,points.size()]
	word(Vector2(45,73),progress,13,L,true)
	if assisted: word(Vector2(164,73),"ASSISTED",13,HOT,true)
	draw_rect(Rect2(x-265,25,239,62),BG)
	word(Vector2(x-248,50),"BEST",13,DIM)
	word(Vector2(x-248,72),"%.2f"%game.best if game.best else "--.--",16,L,true)
	word(Vector2(x-158,66),"%06.2f"%game.clock,26,W,true)
	standings(x)
	var bindings = game.bindings
	var retry: String = bindings.describe_pad(bindings.pad.reset) if bindings.using_pad else key("reset")
	if complete:
		var result := "NEW BEST" if game.trial_record else "FINISH"
		if assisted: result = "ASSISTED FINISH"
		caption(Vector2(x/2,123),"%s    /    %.2f s" % [result,game.clock],L,22)
		caption(Vector2(x/2,162),retry+"   Retry     /     "+key("menu")+"   Menu")
	else:
		var goal: Vector3 = points[game.gate]
		var previous: Vector3 = game.arena.start_point if game.gate == 0 else points[game.gate-1]
		var approach := previous.direction_to(goal)
		var missed := approach.dot(game.pilot.position-goal) >= 0
		if missed:
			marker(goal-approach*game.arena.radius*2.0,HOT,"<<")
		else:
			marker(goal,L,"%02d"%(game.gate+1))
		var hint := "Move to start" if not game.running else "Gate %02d   /   %d m"%[game.gate+1,roundi(game.pilot.position.distance_to(goal))]
		if missed: hint = "Missed gate   /   Circle back"
		if game.notice <= 0:
			caption(Vector2(x/2,53),hint+"     "+retry+"   Retry",L,14)

func key(action: String) -> String:
	return game.bindings.prompt(action)

func marker(at: Vector3, color: Color, title: String):
	var pos: Vector2 = game.camera.unproject_position(at)
	if game.camera.is_position_behind(at):
		pos.x = 12 if game.camera.to_local(at).x<0 else size.x-12
		pos.y = size.y/2
	pos.y -= 42
	var width := bold.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x
	var half := maxf(21.,width*.5+7.)
	pos = pos.clamp(Vector2(half+14,116),size-Vector2(half+14,136))
	draw_rect(Rect2(pos-Vector2(half,14),Vector2(half*2,25)),BG)
	word(pos+Vector2(-width*.5,5),title,14,color,true)

static func tenths(seconds: float) -> float:
	return ceilf(seconds*10.)/10.

static func guard_label(info: Dictionary) -> String:
	if info.reflect: return "REFLECT"
	if info.blade.get("catch",false): return "CATCH"
	return "GUARD   /   50% REDUCTION"

static func rogue_recharge_label(info: Dictionary) -> String:
	# cd1 is the brief delay between dashes. Recharge tracks the next charge.
	var left: float = info.cd2 if info.slot else info.recharge
	return "+1  %.1fs"%tenths(left) if left > 0 else "READY"

func marker_visible(point: Vector3, clouds: Array, own := false) -> bool:
	if not game.camera.is_position_in_frustum(point): return false
	if own: return true
	var eye: Vector3 = game.camera.global_position
	if game.pilot.ray(eye,point): return false
	for cloud in clouds:
		if cloud.own: continue
		var closest := Geometry3D.get_closest_point_to_segment(cloud.position,eye,point)
		if closest.distance_to(cloud.position) < cloud.radius: return false
	return true

func scan_markers(state: Dictionary, mine: Dictionary, labels: Array[Rect2] = []) -> bool:
	var closest := 65.
	var on_coin := false
	var mine_label := ""
	var mine_pos := Vector2.ZERO
	var mine_color := HOT
	for orb in state.get("orbs",[]):
		# Explore, Trial and Pursuit only need the thrower's own coin cue.
		if not state.active and (orb.kind != "Disc" or not orb.own): continue
		if orb.kind == "Mine" and orb.landed:
			if game.camera.global_position.distance_squared_to(orb.position) > 24.*24. or not marker_visible(orb.position,state.clouds): continue
			var pos: Vector2 = game.camera.unproject_position(orb.position)
			var color := HOT if orb.team != mine.team else (L if orb.own else A.ICE)
			var tip := pos+Vector2.UP*16.
			var chevron := PackedVector2Array([tip+Vector2(-6,-5),tip,tip+Vector2(6,-5)])
			draw_polyline(chevron,A.INK,6,true)
			draw_polyline(chevron,color,2,true)
			var distance := pos.distance_to(size*.5)
			if distance < closest:
				closest = distance
				mine_pos = pos+Vector2(0,-32)
				mine_color = color
				mine_label = "YOUR MINE" if orb.own else "MINE   %d HP"%orb.hp
				if not orb.armed: mine_label = "ARMING"
			continue
		if orb.kind != "Disc" or not orb.ready: continue
		var point: Vector3 = game.team_view.coin_position(orb)
		if not marker_visible(point,state.clouds,orb.own): continue
		var at: Vector2 = game.camera.unproject_position(point)
		# Only the thrower's own coin can redirect their shots.
		if not orb.own and mine.team == orb.team:
			caption(at-Vector2(0,27),"ALLY COIN   %d HP"%orb.hp,DIM,13)
			continue
		var tint := A.ICE if orb.own else HOT
		draw_arc(at,15.,0.,TAU,28,A.INK,5,true)
		draw_arc(at,15.,0.,TAU,28,tint,2,true)
		if orb.own:
			# Keep the ring readable against the flash and reserve it before
			# positioning pilot names and health bars.
			var area := Rect2(at-Vector2.ONE*25.,Vector2.ONE*50.)
			labels.append(area)
			on_coin = on_coin or area.has_point(size*.5)
		for axis in [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN]:
			draw_line(at+axis*12.,at+axis*20.,tint,2,true)
		if not orb.own: caption(at-Vector2(0,27),"COIN   %d HP"%orb.hp,tint,13)

	if mine_label: caption(mine_pos,mine_label,mine_color,13)
	if mine.role != "Hacker": return on_coin
	var center := size*.5
	for id in state.contacts:
		var p: Dictionary = state.players[id]
		if not p.has("position"): continue
		var offset: Vector3 = p.position-game.camera.position
		var local: Vector3 = game.camera.basis.inverse()*offset
		var anchor := Vector2.ZERO
		if local.z < -.01:
			anchor = game.camera.unproject_position(p.position+Vector3.UP)-Vector2(0,55)
		var direction := Vector2.DOWN
		var offscreen := local.z >= -.01 or not Rect2(Vector2(53,115),size-Vector2(106,240)).has_point(anchor)
		if offscreen:
			direction = Vector2(local.x,-local.y)
			if direction.length_squared()<.001: direction = Vector2.DOWN
			direction = direction.normalized()
			anchor = center+direction*Vector2(size.x*.39,size.y*.29)
		var side := direction.orthogonal()
		var points := PackedVector2Array([anchor-direction*7-side*10,anchor+direction*3,anchor-direction*7+side*10])
		draw_polyline(points,A.INK,8,true)
		draw_polyline(points,Color("ff805a"),4,true)
		if offscreen or id in state.me.obscured:
			caption(anchor-direction*23,"%d m"%roundi(offset.length()),HOT,12)
	return on_coin

func recap_lines(state: Dictionary, view) -> Array[String]:
	var id := multiplayer.get_unique_id()
	var mine: Dictionary = state.players.get(id,{})
	if mine.is_empty() or (mine.alive and state.phase not in ["result","break"]): return []
	var title := "ELIMINATED"
	var roster := key("roster")
	var action := roster + "   /   Character select"
	if state.phase == "result":
		var mode: String = state.final_mode
		var score: Array = state.final_score
		var unit: String = {"deathmatch":"kills","hill":"points","ctf":"captures","lts":"lives","elimination":"rounds"}[mode]
		var verdict := ""
		if state.get("winning_team",-1) >= 0:
			verdict = "Victory   /   " if state.winning_team == mine.team else "Defeat   /   "
		title = "%s%s   •   %d–%d %s" % [verdict,state.result,score[0],score[1],unit]
		if game.practice_mode == "bots" or game.can_manage():
			action = roster + "   /   Rematch"
		else:
			action = "Waiting for host   /   " + action
	elif state.phase == "break":
		title = state.result
		action = "Next round in %.1fs   /   " % tenths(state.timer) + action
	else:
		if mine.respawn > 0:
			title = "RETURN   %.1fs" % (ceilf(mine.respawn*10.)/10.)
		else:
			action = "Waiting for the next round"
		if view.follow_slot:
			for peer in state.players:
				var ally: Dictionary = state.players[peer]
				if ally.slot_id == view.follow_slot and ally.online and ally.alive and ally.team == mine.team:
					action = "Following %s   /   %s   /   %s to cycle" % [game.pilot_name(peer,ally.slot_id),Assets.pilot_label(ally.role),key("fire")]
					break
	var detail := ""
	if not mine.alive:
		var death: Dictionary = state.me.get("death",{})
		detail = "0 HP"
		if death.has("source"):
			var source: String = "Self" if death.source == id else game.pilot_name(death.source,death.slot)
			detail += "    /    " + source
		if death.has("cause"): detail += "    /    " + death.cause
		if death.get("critical",false):
			detail += "  •  "+Combat.crit_label(death.get("multiplier",Combat.CRITICAL_MULTIPLIER)).capitalize()
		if death.get("overkill",0) > 0: detail += "  •  %d overkill" % death.overkill
	if state.phase == "result" and state.get("end_reason",""):
		action = state.end_reason + "   /   " + action
	return [title,detail,action]

func match_info(state: Dictionary, view, recap: Array[String] = []):
	var id := multiplayer.get_unique_id()
	if id not in state.players: return
	var mine: Dictionary = state.players[id]
	var info: Dictionary = state.me
	if info.is_empty(): return
	var x := size.x/2
	var y := size.y
	var mode_id: String = state.get("final_mode",state.settings.mode)
	var mode: String = {"lts":"LTS","elimination":"ELIMINATION","ctf":"CAPTURE THE HAMMER","deathmatch":"DEATHMATCH","hill":"KING OF THE HILL"}[mode_id]
	var seconds := ceili(state.timer)
	var title := "SANDBOX" if state.phase=="sandbox" else "%s    %02d:%02d"%[mode,int(seconds/60),seconds%60]
	if game.practice_mode == "solo": title = "SOLO TRAINING"
	if game.practice_mode == "bots": title = "BOTS    /    " + title
	if state.phase=="sudden": title = "SUDDEN DEATH"
	if game.training: game.training.draw_guide(self)
	elif game.tutorial: game.tutorial.draw_guide(self)
	else: caption(Vector2(x,39),title,L,19)
	var roster_prompt := key("roster")+"   Roster"
	if not game.tutorial and not game.training: caption(Vector2(x,83 if not recap.is_empty() else 75),"%s   /   %s    •    %s"%[game.TeamMatch.TEAM_NAMES[mine.team].to_upper(),Assets.pilot_label(mine.role).to_upper(),roster_prompt],W)
	for team in (0 if game.tutorial or game.training else 2):
		var base := Vector2(26 if team==0 else size.x-363,23)
		var tint: Color = SUIT.COLORS[team]
		draw_rect(Rect2(base,Vector2(337,69)),BG)
		symbol(base+Vector2(23,22),team)
		var score: String = game.TeamMatch.TEAM_NAMES[team].to_upper()+"    /    "
		var detail := "%d alive    •    %d reserved    •    %d available"%[state.living[team],state.reserved[team],state.pool[team]]
		if state.phase == "result":
			var unit: String = {"deathmatch":"kills","hill":"points","ctf":"captures","lts":"team lives","elimination":"rounds won"}[mode_id]
			if state.final_score[team] == 1: unit = {"deathmatch":"kill","hill":"point","ctf":"capture","lts":"team life","elimination":"round won"}[mode_id]
			score += "%d %s" % [state.final_score[team],unit]
			detail = "Final score"
		elif state.phase=="sandbox":
			score += "%d alive"%state.living[team]
			detail = "Practice   /   Unlimited respawns"
		elif mode_id == "deathmatch":
			score += "%d kills"%state.wins[team]
			detail = "Most kills at time wins"
		elif mode_id == "hill":
			score += "%d points"%state.wins[team]
			detail = "Contested" if state.hill_owner == -2 else ("Holding  +1/s" if state.hill_owner == team else "Take the center")
		elif mode_id == "ctf":
			score += "%d / 3 captures"%state.wins[team]
			detail = "Hammer at base" if not state.carriers[team] else "Hammer stolen"
			if view.flag_returns[team] > 0 and not state.carriers[team]: detail = "Hammer returned"
			var loose: Dictionary = state.get("hammers",{}).get(team,{})
			if loose:
				detail = "Hammer in flight"
				if loose.landed:
					var action := "Return hammer" if mine.team == team else "Pick up hammer"
					detail = "%s   /   %ds to reset"%[action,ceili(loose.ticks/60.)]
			if state.carriers[team] == multiplayer.get_unique_id():
				var missing: bool = game.TeamMatch.capture_locked(state,1-team)
				detail = "LOCKED   /   Recover your hammer" if missing else "Return to base   /   Enter the ring"
		elif mode=="LTS": score += "1 team life" if state.effective[team]==1 else "%d team lives"%state.effective[team]
		else:
			score += "%d rounds won"%state.wins[team]
			detail = "%d alive    /    First to five"%state.living[team]
		word(base+Vector2(43,29),score,17,tint,true)
		word(base+Vector2(17,55),detail,15,W)
	if not recap.is_empty():
		var at := Vector2(x,y*.37)
		caption(at,recap[0],L,26)
		if recap[1]: caption(at+Vector2(0,56),recap[1],HOT,18)
		caption(at+Vector2(0,102 if recap[1] else 56),recap[2],W,16)
		return
	if mode_id == "ctf" and state.phase == "live" and state.carriers[1-mine.team] == id:
		var home: Vector3 = game.TeamMatch.BASES[mine.team]
		var locked: bool = game.TeamMatch.capture_locked(state,mine.team)
		var distance := roundi(game.pilot.position.distance_to(home))
		if locked:
			caption(Vector2(x,174),"CAPTURE LOCKED   /   Recover your hammer",HOT,17)
		elif distance > 9:
			marker(home+Vector3.UP*5,SUIT.COLORS[mine.team],"HOME   %d m"%distance)
		else:
			caption(Vector2(x,174),"Enter the home ring to score",L,17)
	var labels: Array[Rect2] = []
	var on_coin := scan_markers(state,mine,labels)
	var pilots: Array[Rect2] = []
	var incoming: bool = info.warning in ["Lock","Missile"]
	var distant := []
	# Apply the same targeting brackets, health feedback and callsign to both bodies.
	var bodies: Dictionary = view.suits
	for owner in view.decoys:
		if owner == id or not state.players.get(owner,{}).has("clone"): continue
		if is_same(bodies,view.suits): bodies = bodies.duplicate()
		bodies[-owner] = view.decoys[owner]
	for other in bodies:
		if not absi(other) in state.players or other in info.obscured: continue
		var suit = bodies[other]
		if not suit.visible: continue
		if not game.camera.is_position_in_frustum(suit.position+Vector3.UP): continue
		var p: Dictionary = state.players[other] if other > 0 else state.players[-other].clone
		if (p.team != mine.team or view.options.reduced) and game.pilot.ray(game.camera.position,suit.position): continue
		var pos: Vector2 = game.camera.unproject_position(suit.position+Vector3.UP)
		if not tag_on_screen(pos): continue
		if incoming:
			var radius := maxf(12.,pos.distance_to(game.camera.unproject_position(suit.position)))
			pilots.append(Rect2(pos-Vector2(radius,0),Vector2(radius*2,radius*2)))
		var winding: bool = mine.casting == "Lock" and mine.target == other
		var ready: bool = info.ready_target == other and game.equipped_slot == info.slot+1
		if mine.alive and state.phase not in ["result","break"] and (ready or winding):
			var center: Vector2 = game.camera.unproject_position(suit.position)
			var pixels_per_meter := center.distance_to(pos)
			var radius := clampf(pixels_per_meter+10,32,82)
			var missile: bool = mine.role == "Operator"
			var skill := "MISSILE" if missile else "MARK"
			if winding:
				var remaining := clampf(mine.windup*60./Combat.LOCK_TICKS,0,1) if missile else 1.-float(p.slow)
				var ring := radius+12*remaining
				var tint := Color("ff703c")
				for i in 4:
					draw_arc(center,ring,i*PI/2+.12,(i+1)*PI/2-.12,18,tint,3,true)
				draw_arc(center,radius-4,-PI/2,-PI/2+TAU*(1-remaining),48,W,2,true)
				pos.y = center.y-ring
				if missile:
					caption(pos-Vector2(0,17),"%s LOCK   %.2f"%[skill,mine.windup],tint,15)
					pos.y -= 30
			else:
				for dx in [-1,1]:
					for dy in [-1,1]:
						var corner := center+Vector2(dx*.74,dy)*radius
						var points := PackedVector2Array([corner-Vector2(dx*12,0),corner,corner-Vector2(0,dy*12)])
						draw_polyline(points,A.INK,5,true)
						draw_polyline(points,L,2.5,true)
				pos.y = center.y-radius
				caption(pos-Vector2(0,17),key("ability")+"   /   "+skill+" READY",L,14)
				pos.y -= 30
		var hp: Vector2 = info.health.get(other,Vector2.ZERO)
		var show_health: bool = mine.alive and hp.y > 0 and game.pilot.ray(game.camera.position,suit.position).is_empty()
		if game.training and not (ready or winding or show_health):
			var center: Vector2 = game.camera.unproject_position(suit.position+Vector3.UP*1.5)
			if p.get("lineup",false) and game.camera.position.distance_to(suit.position)<15:
				var plate := Rect2(center-Vector2(45,50),Vector2(90,41))
				if not labels.any(func(rect): return plate.intersects(rect)):
					labels.append(plate)
					draw_rect(plate,BG)
					draw_string(bold,plate.position+Vector2(0,17),Assets.first_name(p.role).to_upper(),HORIZONTAL_ALIGNMENT_CENTER,plate.size.x,15,W)
					draw_string(font,plate.position+Vector2(0,33),p.role,HORIZONTAL_ALIGNMENT_CENTER,plate.size.x,12,DIM)
			draw_colored_polygon(PackedVector2Array([center+Vector2(-5,-6),center+Vector2(5,-6),center]),HOT)
			continue
		var tag := pilot_tag(absi(other),p.slot_id,p.role)
		if game.practice_mode == "solo": tag += "  TARGET"
		if p.armor>0: tag += "  ARMOR"
		elif p.freeze>0: tag += "  FROZEN"
		elif p.slow>0 and not winding: tag += "  STALL %d%%"%floori(p.slow*100)
		elif p.shield>0: tag += "  SHIELD"
		elif p.recovery>0: tag += "  VENT"
		elif p.casting: tag += "  "+str(p.casting).to_upper()
		var far: bool = not (ready or winding or show_health) and p.team != mine.team and game.camera.position.distance_to(suit.position)>60
		draw_pilot_tag(pos,tag,p.team,labels,distant,far,hp if show_health else Vector2.ZERO)
	for owner in view.decoys:
		if owner != id and state.players.get(owner,{}).has("clone"): continue
		var suit: SUIT = view.decoys[owner]
		var tag := decoy_tag(state,owner,suit)
		if tag.is_empty(): continue
		var pos: Vector2 = game.camera.unproject_position(suit.position+Vector3.UP)
		if not tag_on_screen(pos): continue
		var far: bool = suit.team != mine.team and game.camera.position.distance_to(suit.position)>60
		draw_pilot_tag(pos,tag,suit.team,labels,distant,far)
	for group in distant:
		var text: String = group.label if group.count == 1 else "%d enemies"%group.count
		var at: Vector2 = group.at
		var extent := bold.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,13)
		if labels.any(func(rect): return rect.grow(24).has_point(at)): continue
		if incoming: pilots.append(Rect2(at-extent*.5,extent).grow(10))
		caption(at,text,SUIT.COLORS[group.team],13)
	loadout(mine,info,state.settings.abilities,view.options.minimal)
	if incoming:
		pilots.append_array(labels)
		var warning := "MISSILE INBOUND" if info.warning == "Missile" else "MISSILE LOCK"
		caption(missile_anchor(warning,pilots),warning,Color("ff6248"),23)
	feedback(info,view,on_coin)

func tag_on_screen(pos: Vector2) -> bool:
	return pos.y>=114 and pos.y<=size.y-120 and pos.x>=84 and pos.x<=size.x-84

func pilot_tag(id: int, slot: int, role: String) -> String:
	if game.tutorial: return "      "+Assets.pilot_label(role)
	return "      %s   /   %s"%[game.pilot_name(id,slot),role]

func decoy_tag(state: Dictionary, owner, suit: SUIT) -> String:
	# The pilot can stay hidden in smoke while their double is in clear view.
	if owner == multiplayer.get_unique_id() and state.me.get("clone") and game.camera.is_position_in_frustum(suit.position):
		return "      AI   /   "+("A" if state.me.clone.b else "B")
	if owner not in state.players or not suit.visible or not marker_visible(suit.position,state.clouds): return ""
	return pilot_tag(owner,state.players[owner].slot_id,suit.role)

func draw_pilot_tag(pos: Vector2, tag: String, team: int, labels: Array[Rect2], distant: Array, far: bool, hp := Vector2.ZERO):
	pos.y -= 16
	if far:
		var group := distant.find_custom(func(item): return item.at.distance_to(pos)<55)
		if group >= 0: distant[group].count += 1
		else: distant.append({"at":pos,"count":1,"label":tag.strip_edges(),"team":team})
		return
	var width := bold.get_string_size(tag,HORIZONTAL_ALIGNMENT_LEFT,-1,13).x
	var bounds := Rect2(pos-Vector2(width/2+10,14),Vector2(width+20,28))
	if hp.y > 0:
		bounds.position.y -= 20
		bounds.size.y += 20
	for previous in labels:
		if bounds.intersects(previous):
			bounds.position.y = previous.position.y - bounds.size.y - 2
	labels.append(bounds)
	pos = Vector2(bounds.get_center().x,bounds.end.y-14)
	if hp.y > 0:
		var at := bounds.position
		var span := bounds.size.x-65.
		var tint := Color("ff674e") if hp.x <= 30 else Color("ffbc62")
		draw_rect(Rect2(at,Vector2(bounds.size.x,21)),Color(BG,hp.y*.94))
		draw_rect(Rect2(at+Vector2(9,9),Vector2(span,5)),Color(DIM,hp.y*.32))
		draw_rect(Rect2(at+Vector2(9,9),Vector2(span*hp.x/100.,5)),Color(tint,hp.y))
		word(at+Vector2(span+16,15),"%d HP"%int(hp.x),12,Color(W,hp.y),true)
	caption(pos,tag,SUIT.COLORS[team],13)
	symbol(pos-Vector2(width/2-5,0),team)

func missile_anchor(warning: String, occupied: Array[Rect2]) -> Vector2:
	var center := Vector2(size.x*.5,size.y*.37)
	var span := bold.get_string_size(warning,HORIZONTAL_ALIGNMENT_LEFT,-1,23)+Vector2(28,16)
	# Stay above the crosshair, offsetting only when a pilot or name is behind it.
	for offset in [0.,1.,-1.]:
		var candidate := center+Vector2(offset*255.,0.)
		var box := Rect2(candidate-span*.5,span)
		if not occupied.any(func(rect): return box.intersects(rect)): return candidate
	return center

func symbol(at: Vector2, team: int):
	if team==0: draw_colored_polygon([at+Vector2.UP*8,at+Vector2(7,6),at+Vector2(-7,6)],SUIT.COLORS[team])
	else: draw_rect(Rect2(at-Vector2.ONE*6,Vector2.ONE*12),SUIT.COLORS[team])

func draw_salvo(info: Dictionary):
	var gold := Color("ffca49")
	for i in 3:
		var at := size*.5 + Vector2((i-1)*21,46)
		var ready: bool = i < info.salvo
		var available: bool = i < info.ammo
		var rocket := PackedVector2Array([at+Vector2(0,-10),at+Vector2(4,-5),
			at+Vector2(4,2),at+Vector2(7,6),at+Vector2(7,9),at+Vector2(3,7),
			at+Vector2(-3,7),at+Vector2(-7,9),at+Vector2(-7,6),at+Vector2(-4,2),
			at+Vector2(-4,-5),at+Vector2(0,-10)])
		draw_polyline(rocket,A.INK,4,true)
		draw_colored_polygon(rocket,gold if ready else BG)
		draw_polyline(rocket,gold if ready else (DIM if available else Color("495268")),1.5,true)
		if ready:
			draw_circle(at+Vector2.UP*2,2,A.INK)
		if available:
			var progress := clampf(1.+info.charge*2.-i,0.,1.)
			draw_rect(Rect2(at+Vector2(-8,11),Vector2(16,5)),BG)
			draw_rect(Rect2(at+Vector2(-7,12),Vector2(14*progress,3)),gold if ready else A.ICE)

func loadout(p: Dictionary, info: Dictionary, enabled: bool, minimal: bool):
	var blade: bool = info.weapon in ["Katana","Twin Fang"]
	var guard: bool = info.weapon == "Katana" or (info.weapon == "Twin Fang" and enabled)
	# The scope, minimal HUD and hidden weapon setting remove the physical indicators.
	if enabled and game.equipped_slot != 3 and not game.team_view.emitter.visible:
		var at := size*.5-Vector2(0,clampf(size.y*.12,60.,112.))
		if info.weapon == "Sniper" and info.beacon_loaded:
			caption(at,"BEACON LOADED",Emitter.BEACON_LIGHT,14)
		elif info.weapon == "Revolver" and info.disc_active:
			caption(at,"COIN ACTIVE",A.ICE,14)
	if p.armor > 0:
		var remaining: float = p.armor
		var gold := Color("ffba32") if remaining > 3 else Color("ff6937")
		for corner in [Vector2.ZERO,Vector2(size.x,0),size,Vector2(0,size.y)]:
			var side := Vector2(1 if corner.x == 0 else -1,1 if corner.y == 0 else -1)
			var base: Vector2 = corner+side*5
			draw_line(base,base+Vector2(side.x*size.x*.21,0),gold,7)
			draw_line(base,base+Vector2(0,side.y*size.y*.32),gold,7)
		bar(size*.5+Vector2(-90,96),180,remaining*60./Combat.ARMOR_TICKS,gold)
		var armor_label := "ARMOR   %d%% RESIST"%roundi(Pilot.ARMOR_RESISTANCE*100)
		caption(size*.5+Vector2(0,89),("ARMOR ENDING" if remaining <= 1.5 else armor_label)+"   %.1fs"%tenths(remaining),gold,15)
	if info.weapon == "Power hammer":
		var ready := "Run home   /   Flight offline"
		if info.cooldown > 0: ready = "%.1fs"%info.cooldown
		caption(size-Vector2(200,82),info.weapon+"   /   "+ready,L,16)
		var alt := "SUPER JUMP" if game.pilot.ground else "LAND TO JUMP"
		caption(size-Vector2(200,108),"%s  THROW   /   No recall"%key("ability"),L,15)
		caption(size-Vector2(200,56),"%s  SWING     %s  %s"%[key("fire"),key("aim"),alt],W,14)
		return
	if info.get("clone"):
		var clone: Dictionary = info.clone
		var which := "B" if clone.b else "A"
		var other := "A" if clone.b else "B"
		var prompt := "SWITCH  %.1fs"%tenths(clone.wait) if clone.wait > 0 else key("aim")+"  SWITCH"
		var box := Vector2(26,size.y-187)
		draw_rect(Rect2(box,Vector2(267,79)),BG)
		word(box+Vector2(12,21),"YOU   "+which+"      AI   "+other+"     %d HP"%clone.hp,15,A.ICE,true)
		word(box+Vector2(12,44),"CLONE  %.1fs    /    "%tenths(clone.remaining)+prompt,15,L,true)
		word(box+Vector2(12,66),"Changing weapons ends the clone",13,DIM)
	if minimal and game.equipped_slot != 3:
		var ammo := "   %d / %d"%[info.charges,Combat.BLADE_CHARGES] if blade and enabled else ""
		if not blade: ammo = "   %d / %d"%[info.ammo,info.capacity]
		caption(size-Vector2(156,64),(info.skin if info.weapon=="Revolver" else info.weapon)+ammo,W,15)
	if not minimal and game.equipped_slot != 3:
		# Give long bindings room while keeping the ammo and status column anchored.
		var extra_width := 0.
		for action in ["fire","aim","reload","ability"]:
			extra_width = maxf(extra_width,bold.get_string_size(key(action),HORIZONTAL_ALIGNMENT_LEFT,-1,15).x-22)
		var at := size-Vector2(293+extra_width,116)
		draw_rect(Rect2(at,Vector2(267+extra_width,90)),BG)
		word(at+Vector2(14,25),"%d   /   %s"%( [info.slot+1,info.skin if info.weapon=="Revolver" else info.weapon] ),16,W,true)
		if guard:
			word(at+Vector2(189+extra_width,19),"CATCH" if info.weapon == "Twin Fang" else "REFLECT",12,A.ICE,true)
			bar(at+Vector2(189+extra_width,24),64,info.guard_meter,A.ICE)
		else:
			word(at+Vector2(189+extra_width,25),"BLADES" if blade else "%d / %d"%[info.ammo,info.capacity],15,L,true)
		var status := "READY"
		if game.pilot.controlling_rocket():
			status = "REMOTE   /   RELEASE "+key("aim")
		elif info.weapon == "Rocket launcher" and game.pilot.rockets:
			status = key("aim")+"   TAKE CONTROL"
			if info.reload>0: status += "   /   RELOAD %.1fs"%tenths(info.reload)
		elif info.reload>0: status = "RELOAD   %.1fs"%tenths(info.reload)
		elif p.armor and not info.ammo: status = key("ability")+" END ARMOR TO RELOAD"
		elif info.ammo==0: status = key("reload")+"   /   RELOAD"
		elif info.weapon == "Minigun" and info.charge > 0: status = "SPIN   %d%%"%roundi(info.charge*100)
		elif info.get("sentry",false): status = "SENTRY   /   %d ROUNDS"%info.sentry_ammo
		elif info.weapon == "Rocket launcher" and info.salvo: status = "SALVO"
		elif info.weapon == "Revolver" and info.get("fan",0):
			status = "RELEASE   /   %d SHOT%s"%[info.fan,"S" if info.fan > 1 else ""]
		elif info.get("fanning",false): status = "FANNING"
		elif info.weapon == "Sniper" and info.charge>0: status = key("fire")+"   FIRE" if info.charge == 1 else "CHARGING"
		elif info.weapon == "Shotgun" and info.charge == 1: status = "RELEASE   /   10 PELLETS"
		elif info.weapon == "Katana" and info.charge == 1: status = "RELEASE   /   ENERGY WAVE"
		elif info.charge>0: status = "CHARGED   /   RELEASE" if info.charge >= 1 else "CHARGING   %d%%"%roundi(info.charge*100)
		elif blade and info.blade.guard:
			status = "RELEASE "+key("aim")+" TO REFILL"
		elif info.weapon == "Twin Fang":
			status = key("fire")+"   SLASH"
			if enabled:
				if info.blade.get("vault",0): status = "DOUBLE CUT" if info.blade.get("double",false) else "VAULTING CUT"
				elif info.blade.get("primed",false): status = "DOUBLE CUT READY"
				else: status += "   /   HOLD "+key("aim")+"   CATCH"
		elif info.weapon == "Demolisher" and enabled:
			status = "HOLD "+key("ability")+"   DETONATE ALL" if info.mine_count else "TAP "+key("ability")+"   LAUNCH MINE"
		elif info.cooldown>0: status = "RECOVER   %.1fs"%tenths(info.cooldown)
		elif info.weapon == "Katana": status = "HOLD "+key("aim")+"   GUARD"
		elif info.weapon == "Autocannon":
			if info.barrier_count: status = "DEPLOYED   /   %d HP"%info.barrier_hp
			else: status = "DOME BROKEN" if info.cd2 else "STORED   /   %d HP"%info.barrier_hp
		if info.weapon == "Revolver" and status == "READY":
			if info.skin == "Frontier": status = key("aim")+"   HOLD TO FAN"
			elif info.skin == "Flashpoint" and enabled:
				status = key("aim")+"   AFTERIMAGE"
				if info.evade_cd: status += "   %.1fs"%tenths(info.evade_cd)
		word(at+Vector2(14,47),status,14,DIM)
		draw_line(at+Vector2(14,56),at+Vector2(253+extra_width,56),Color("40506a"))
		var cd: float = info.cd2 if info.slot else info.cd1
		var label := "READY" if cd<=0 else "%.1fs"%tenths(cd)
		var ability: String = ABILITIES[p.role][info.slot]
		if info.weapon == "Revolver": ability = Assets.SIDEARM_ABILITIES.get(info.skin,ability)
		if info.weapon == "Mirage": ability = "Clone"
		if info.weapon == "Twin Fang": ability = "Vaulting Cut"
		if info.weapon == "Marksman rifle":
			ability = "Mark for Death"
			if info.lock_progress: label = "LOCK"
		if info.weapon == "Autocannon": ability = "Recall dome" if info.barrier_count else "Barrier dome"
		if info.weapon == "Demolisher":
			ability = "Mines  %d/%d"%[info.mine_count,Combat.Demolisher.MINE_LIMIT]
		if not enabled: label = "OFF"
		elif p.armor > 0:
			ability = "End armor"
			label = "%.1fs"%tenths(p.armor)
		elif info.weapon == "Rocket launcher":
			if info.reload > 0: label = "RELOAD"
			elif cd <= 0: label = "LOCK" if p.windup else ("READY" if info.ready_target else "AIM")
		elif info.weapon == "Revolver" and info.skin == "Frontier":
			ability = "Coin  %d/3"%info.coins
			if info.coins: label = "READY"
		elif blade:
			ability += "  %d/%d"%[info.charges,Combat.BLADE_CHARGES]
			label = rogue_recharge_label(info)
		elif info.weapon == "Sniper":
			if info.beacon_loaded: label = "LOADED"
			elif info.placed and cd <= 0: label = "RECALL"
		word(at+Vector2(14,78),key("ability")+"   "+ability,15,W,true)
		word(at+Vector2(189+extra_width,78),label,13,L if label=="READY" else DIM,true)
	if game.pilot.controlling_rocket():
		caption(size*.5+Vector2(0,72),"ROCKET CAM    /    RELEASE "+key("aim")+" TO EXIT",A.ICE,14)
	elif guard and game.equipped_slot != 3:
		if info.blade.guard or info.guard_meter < 1.:
			bar(size*.5+Vector2(-36,26),72,info.guard_meter,A.ICE)
		var primed: bool = info.blade.get("primed",false)
		if info.blade.guard or primed:
			var label := guard_label(info) if info.blade.guard else ""
			if primed: label += ("   /   " if label else "")+"DOUBLE CUT"
			caption(size*.5+Vector2(0,56),label,Emitter.DISC_LIGHT if primed else A.ICE,14)
	elif info.get("mine_hold",0.) > 0. and info.mine_count:
		bar(size*.5+Vector2(-48,39),96,info.mine_hold,HOT)
		caption(size*.5+Vector2(0,72),"DETONATE ALL",HOT,14)
	elif info.get("lock_progress",0.) > 0.:
		bar(size*.5+Vector2(-48,39),96,info.lock_progress,A.ICE)
		caption(size*.5+Vector2(0,72),"TRACK TARGET",A.ICE,14)
	elif info.get("tag_time",0.) > 0.:
		var marks := "%d MARKED    /    NEXT EXPIRES IN " % info.tag_count if info.tag_count > 1 else "MARKED    /    "
		caption(size*.5+Vector2(0,72),marks+"%.1fs"%tenths(info.tag_time),L,14)
	elif info.weapon in ["Rocket launcher","Demolisher"] and not info.get("cannon",false) and info.cd2 > 0:
		caption(size*.5+Vector2(0,72),"MINIGUN REBUILDING   /   %.1fs"%tenths(info.cd2),HOT,14)
	elif info.get("pickup",false):
		caption(size*.5+Vector2(0,72),key("slot_2")+"   PICK UP SENTRY   /   %d ROUNDS"%info.sentry_ammo,L,14)
	elif info.get("sentry_ammo",-1) == 0:
		caption(size*.5+Vector2(0,72),"SENTRY OUT OF AMMO",HOT,14)
	if info.weapon == "Rocket launcher" and info.salvo and game.equipped_slot == 1:
		draw_salvo(info)
	elif info.get("fan",0) and game.equipped_slot != 3:
		# Keep the moving coin and the nameplate above the target clear.
		var slots := size*.5+Vector2(-48,39)
		for i in info.capacity:
			var at := slots+Vector2(i*16,0)
			draw_rect(Rect2(at-Vector2.ONE,Vector2(15,7)),BG)
			draw_rect(Rect2(at,Vector2(13,5)),Emitter.DISC_LIGHT if i < info.fan else Color(DIM,.35))
		if info.fan == info.ammo: caption(size*.5+Vector2(0,69),"RELEASE",L,13)
	elif info.charge > 0 and info.weapon != "Sniper" and game.equipped_slot != 3:
		bar(size*.5+Vector2(-48,39),96,info.charge,L if info.charge == 1 else A.ICE)
		if info.charge == 1:
			var prompt := "FULL SPEED" if info.weapon == "Minigun" else "RELEASE"
			caption(size*.5+Vector2(0,-51),prompt,L,13)
	var alerts := []
	if p.has("burning"):
		var fire := Color("ff873d")
		var hint := "DO NOT BOOST" if game.pilot.boost_lethal else "%s  BOOST TO EXTINGUISH"%key("boost")
		var warning := Vector2(size.x*.5,size.y*.29)
		caption(warning,"ON FIRE   %.1fs    /    %s"%[tenths(p.burning),hint],fire,17)
		bar(warning+Vector2(-110,18),220,p.burning/10.,fire)
	if game.team_state.get("scanned",false):
		caption(Vector2(size.x*.5,size.y*.21),"MARKED FOR DEATH" if game.team_state.get("marked") else "REVEALED   /   ENEMY BEACON",HOT,20)
	if info.warning and info.warning not in ["Lock","Missile"]: alerts.append(info.warning.to_upper())
	if p.casting == "Lock": alerts.append("%s    %.1fs"%[p.casting.to_upper(),ceilf(p.windup*10.)/10.])
	for pair in [["recovery","NO REGEN"],["shield","PULSE / ROCKET / MELEE"],["blind","SMOKE"]]:
		var duration: float = p.get(pair[0],info.get(pair[0],0))
		if duration>0:
			var label: String = pair[1]
			alerts.append("%s   %.1fs"%[label,ceilf(duration*10.)/10.])
	for i in alerts.size():
		caption(Vector2(size.x-158,right_y+16),alerts[i],HOT if i==0 else W,15)
		right_y += 32.

static func damage_color(multiplier: float) -> Color:
	if multiplier == Combat.SUPER_CRIT_MULTIPLIER: return Color("c375ff")
	if multiplier == Combat.CRITICAL_MULTIPLIER: return Color("ff4949")
	if multiplier == Combat.MINI_CRIT_MULTIPLIER: return Color("ffde39")
	return W

func feedback(info: Dictionary, view, on_coin := false):
	var center := size/2
	if view.options.numbers:
		for pop in view.popups:
			var pos: Vector2 = pop.at + Vector2((1 if pop.lane%2 == 0 else -1)*(51+19*floori(pop.lane/2.)), -14)
			if not view.options.reduced: pos.y -= 67*pop.age
			pos = pos.clamp(Vector2(52,42),size-Vector2(52,42))
			var px := 31 if pop.multiplier > 1. else 23
			if not view.options.reduced: px += roundi(9*(1-smoothstep(0,.14,pop.age)))
			var text := String.num(pop.amount,2)
			var alpha := 1-smoothstep(.43,.72,pop.age)
			var ink := damage_color(pop.multiplier)
			pos.x -= bold.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x*.5
			draw_string_outline(bold,pos,text,HORIZONTAL_ALIGNMENT_LEFT,-1,px,6,Color(A.INK,alpha))
			word(pos,text,px,Color(ink,alpha),true)
	if view.marker>0:
		var factor: float = info.get("hit_multiplier",1.)
		var tint := A.ICE if info.hit == "PROTECTED" else damage_color(factor)
		if factor > 1.:
			draw_arc(center,21,0,TAU,40,tint,2,true)
		var inner := 22. if on_coin else 7.
		for i in 4:
			var ray := Vector2.RIGHT.rotated(PI/4+i*PI/2)
			draw_line(center+ray*inner,center+ray*(inner+11.),A.INK,5,true)
			draw_line(center+ray*inner,center+ray*(inner+11.),tint,3,true)
		var label: String = info.hit
		if factor > 1.:
			label = Combat.crit_label(factor)
			if info.get("airshot_hit",false): label = "AIRSHOT   /   "+label
			if info.hit == "ELIMINATION": label += "   /   ELIMINATION"
		caption(center+Vector2(0,59),label,tint)
	if view.injury>0 and info.received == "BURN":
		if view.options.numbers: caption(center+Vector2(0,112),"BURN   −%s"%str(snappedf(info.loss,.1)),HOT,14)
	elif view.injury>0 and info.loss <= 0:
		caption(center+Vector2(0,112),"BLOCKED",A.ICE,14)
	elif view.injury>0 and not info.incoming.is_zero_approx():
		var ray := damage_direction(info.incoming,game.camera.rotation.y)
		var opacity := smoothstep(0.,.28,view.injury)
		var tint := Color(HOT if view.options.dim else Color("ff613f"),opacity)
		var outline := Color(A.INK,opacity)
		var side := ray.orthogonal()*10
		var arrow := PackedVector2Array([center+ray*29-side,center+ray*39,center+ray*29+side])
		draw_polyline(arrow,outline,9,true)
		draw_polyline(arrow,tint,5,true)
		if not view.options.dim:
			draw_arc(center,46,ray.angle()-.32,ray.angle()+.32,16,tint,3,true)
		var altitude := "ABOVE" if info.incoming.y>0.17 else ("BELOW" if info.incoming.y< -0.17 else "LEVEL")
		var horizontal := ("LEFT" if ray.x<0 else "RIGHT") if absf(ray.x)>absf(ray.y) else ("REAR" if ray.y>0 else "FRONT")
		if Vector2(info.incoming.x,info.incoming.z).is_zero_approx(): horizontal = "DIRECTLY"
		var message := "%s    %s   /   %s"%[info.received,horizontal,altitude]
		if view.options.numbers: message += "   −%d"%ceili(info.loss)
		caption(center+Vector2(0,100),message,HOT,14)

# A compass around the reticle should turn with yaw even when looking steeply up or down.
static func damage_direction(incoming: Vector3, yaw: float) -> Vector2:
	var bearing := Vector2(incoming.x,incoming.z)
	if bearing.is_zero_approx(): return Vector2.UP if incoming.y > 0 else Vector2.DOWN
	return bearing.normalized().rotated(yaw)

var flight_path := preload("res://swing_forecast.gd").new()

func forecast_reach(body: Pilot, id: int, target: Dictionary, info: Dictionary):
	if id in info.obscured or not target.has("position"): return
	if not game.camera.is_position_in_frustum(target.position) or body.ray(game.camera.position,target.position): return
	flight_path.consider(body,target.position,target.get("velocity",Vector3.ZERO),Combat.TWIN_FANG.reach)

func draw_forecast(body: Pilot):
	if flight_path.refresh(body) and body.fang_selected:
		var state: Dictionary = game.team_state
		var id := multiplayer.get_unique_id()
		if state.get("players",{}).has(id) and not state.me.blind:
			for key in state.players:
				var other: Dictionary = state.players[key]
				if not other.online or other.team == state.players[id].team: continue
				if other.alive: forecast_reach(body,key,other,state.me)
				if other.has("clone"): forecast_reach(body,-key,other.clone,state.me)
	var prev := Vector2.INF
	var camera: Camera3D = game.camera
	for i in flight_path.points.size():
		var at: Vector3 = flight_path.points[i]
		if camera.is_position_behind(at) or camera.position.distance_squared_to(at) < 1.:
			prev = Vector2.INF
			continue
		var point := camera.unproject_position(at)
		var tint := Color("70ecff",.78-i*.005)
		if prev.is_finite() and (flight_path.taut[i] or i%4<2): draw_line(prev,point,tint,2.,true)
		if (i+1)%15 == 0: draw_circle(point,3.,tint)
		if flight_path.intercept == i:
			draw_arc(point,13.,0,TAU,24,L,2.,true)
			caption(point+Vector2(0,-21),"REACH   %.2f s"%((i+1)*Pilot.DT),L,13)
		prev = point
	if prev.is_finite() and flight_path.impact:
		var alert := [A.ICE,HOT,Color("ff5046")][flight_path.impact-1] as Color
		draw_arc(prev,9.,0,TAU,20,alert,2.,true)
		if flight_path.impact == 3:
			draw_line(prev-Vector2(6,6),prev+Vector2(6,6),alert,2.)
			draw_line(prev-Vector2(-6,6),prev+Vector2(-6,6),alert,2.)
	if body.tethered:
		caption(size*.5+Vector2(0,98),"%.1f m   /   %s"%[body.rope_length,"REEL" if body.motion_flags & Pilot.REEL else "HOLD"],A.ICE,13)
