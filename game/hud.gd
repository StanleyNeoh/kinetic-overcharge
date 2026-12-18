extends Control

const Pilot = preload("res://pilot.gd")
const Combat = preload("res://team_combat.gd")
const A = preload("res://arena.gd")
const L = A.LIME
const W = Color.WHITE
const DIM = Color("b0c2d6")
const BG = Color("101929ec")
var game
var help := true
var radar := preload("res://minimap.gd").new()
var font := ThemeDB.fallback_font
var bold := FontVariation.new()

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
const ABILITIES = {"Hacker":["Beacon","Stall"],"Operator":["Lock-on","Overcharge"],"Rogue":["Smoke decoy","Dash slash"]}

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
	var x := size.x
	var y := size.y
	var center := size/2
	if view.open:
		draw_rect(Rect2(Vector2.ZERO,size),Color("071023c8"))
		return
	if game.menu:
		draw_rect(Rect2(Vector2.ZERO,size),Color("071023c8"))
		return
	if game.link_rtt >= 150:
		caption(Vector2(x-115,y*.5),"HIGH PING   %d ms"%game.link_rtt,HOT,13)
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
	if view.scoped: draw_scope(center,view.options.scope)
	var hints: bool = help and not minimal and not view.scoped and not game.tutorial and not game.chat.editing and not game.chat.history.visible and not game.chat.indicator.visible
	if active:
		var legend := combat_keys() if hints else Rect2()
		match_info(game.team_state,view,[],legend)
	else:
		course_info(minimal)
	var p = game.pilot
	var base := Vector2(26,y-100)
	draw_rect(Rect2(base,Vector2(267,74)),BG)
	word(base+Vector2(17,32),"%03d"%maxi(0,ceili(p.hp)),25,W,true)
	if p.boost_lethal:
		word(base+Vector2(82,29),"HP   /   BOOST LETHAL",14,HOT,true)
	else:
		word(base+Vector2(82,29),"HP   /   "+("IMPACT OFF" if p.safe else "IMPACT ON"),13,DIM)
	bar(base+Vector2(17,47),231,p.hp/100,L if p.hp>30 else A.ORANGE)
	if p.heal>0: bar(base+Vector2(17,58),231,1-p.heal/Pilot.HEAL_DELAY,A.ICE)
	if not minimal:
		var boost := "FRONT BLAST" if view.front_boost() else key("boost")+"   /   BOOST"
		var cost_x := maxf(169,29+bold.get_string_size(boost,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x)
		base = Vector2(x-cost_x-124,y-100)
		draw_rect(Rect2(base,Vector2(cost_x+98,74)),BG)
		var fatal: bool = p.boost_lethal
		var tint: Color = HOT if fatal else view.boost_color()
		draw_rect(Rect2(base,Vector2(4,74)),tint)
		word(base+Vector2(17,27),boost,16,W,true)
		var cost := ("-%.1f HP" if p.armored else "-%d HP") % p.boost_cost
		word(base+Vector2(cost_x,26),"FREE" if not p.boost_cost else ("LETHAL" if fatal else cost),15,tint,true)
		word(base+Vector2(17,52),"PUSH BACK" if view.front_boost() else "PUSH FORWARD",13,tint,true)
		var uses: int = p.safe_boosts()
		word(base+Vector2(cost_x,52),"UNLIMITED" if uses < 0 else "%d SAFE"%uses,13,tint,true)
		base = Vector2(x/2-110,y-86)
		draw_rect(Rect2(base,Vector2(220,60)),BG)
		word(base+Vector2(15,39),"%02d"%roundi(p.velocity.length()*p.motion_rate),30,W,true)
		word(base+Vector2(80,39),"m/s",15,DIM)
		var state := "RISING" if p.velocity.y > 0. else "FREE FALL"
		if p.deployed: state = "AIR BRAKE" if p.motion_flags & Pilot.BRAKE else "GLIDE"
		if p.ground: state = "SPRINT" if p.sprinting else "GROUND"
		if p.crouched: state = "CROUCH"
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
		elif not active and not minimal:
			caption(Vector2(x-160,y-132),key("slot_3")+"   /   Grapple",A.ICE,14)
	if p.outside > 0 and not p.boundary_expired(): caption(Vector2(x/2,149),"RETURN   /   %.1f"%tenths(3-p.outside),HOT,20)
	elif game.notice>0: caption(Vector2(x/2,128 if active else 49),game.message.left(75),L)
	if view.scoped: return
	if hints and not active: course_keys()
	var spread: float = 0 if view.options.reduced else view.thrust*11
	for side in [-1,1]:
		var start := center+Vector2(side*(8+spread),0)
		draw_line(start,start+Vector2(side*9,0),BG,5,true)
		draw_line(start,start+Vector2(side*9,0),W,2,true)
	if not minimal:
		var direction := 1 if view.front_boost() else -1
		var tip := center+Vector2(0,-18+direction*(4+spread))
		var tail := Vector2(7,-direction*5)
		var arrow := PackedVector2Array([tip+tail,tip,tip+Vector2(-tail.x,tail.y)])
		draw_polyline(arrow,A.INK,5,true)
		draw_polyline(arrow,view.boost_color(),2.5,true)
	draw_circle(center,4,A.INK)
	draw_circle(center,2.4,W)
	draw_arc(center,26,0.3,PI-0.3,45,BG,5,true)
	if p.deployed:
		draw_arc(center,26,0.3,0.301+(PI-0.6)*p.alignment(),45,L,3,true)
		if not minimal and p.velocity.length()*p.motion_rate>4: flight_path(p.velocity)
	else:
		for radius in [24,28]: draw_arc(center,radius,0.3,PI-0.3,45,W,1,true)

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
	var melee: bool = (game.solo and game.trial_index < 0) or game.team_state.get("active",false)
	var height := 154 if melee else 126
	var at := size-Vector2(302,117+height)
	var tint := Color("da9eff")
	draw_rect(Rect2(at,Vector2(276,height)),BG)
	draw_rect(Rect2(at,Vector2(4,height)),tint)
	word(at+Vector2(15,25),key("slot_3")+"   /   "+"GRAPPLE",16,W,true)
	var status := "TETHERED" if p.tethered else ("IN FLIGHT" if p.hook_flying else "READY")
	word(at+Vector2(183,25),status,13,tint,true)
	word(at+Vector2(15,48),key("fire")+"   Hold on terrain or players",14,W)
	word(at+Vector2(15,70),key("aim")+"   Reel   /   Release "+key("fire")+" to drop",13,A.ICE)
	word(at+Vector2(15,92),"Swap to keep. Return + click to drop.",13,DIM)
	if melee:
		var cd: float = game.team_view.melee_cooldown()
		var label := "Practice melee" if not game.team_state.get("active",false) else "Melee"
		if game.team_view.overcharged():
			label = "End armor"
			cd = 0.
		word(at+Vector2(15,117),key("ability")+"   "+label,14,W,true)
		word(at+Vector2(201,117),"%.1fs"%(ceilf(cd*10)/10) if cd>0 else "READY",13,tint,true)
	var footer := key("menu")+"   /   Settings"
	if game.trial_index >= 0: footer += "   /   Restart trial"
	word(at+Vector2(15,height-12),footer,13,DIM)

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
	draw_rect(Rect2(26,25,280,62),BG)
	draw_rect(Rect2(26,25,5,62),L)
	word(Vector2(46,50),"KINETIC   /   "+A.Catalog.title(game.arena_id).to_upper(),17,W,true)
	var mode := "SOLO    /    " + str(p.tuning).to_upper() if game.solo else "FREE PURSUIT"
	word(Vector2(46,73),mode,13,L,true)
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
		var shortcut := "%s   Menu & class     /     %s   %s" % [key("menu"),key("roster"),"Settings" if game.solo else "Teams & settings"]
		caption(Vector2(x/2,51),shortcut,L)

func standings(x: float):
	var runs: Dictionary = game.team_state.get("race",{})
	if runs.size() > 1:
		var order := runs.keys()
		order.sort_custom(func(a,b): return (runs[a].best if runs[a].best else INF) < (runs[b].best if runs[b].best else INF))
		draw_rect(Rect2(x-265,95,239,30+order.size()*23),BG)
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
	word(Vector2(45,50),game.trial_names[game.trial_index].to_upper(),17,W,true)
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

func course_keys():
	var y := size.y
	var keys: Array = game.bindings.help_keys()
	var jump := "Release to fold" if game.pilot.deployed else "Jump / hold to glide"
	var labels := ["Move",jump,"Sprint",
		"Crouch","Glide brake","Forward boost","Slots / wheel","Use tool / zoom","Reset / training",
		"Tag / swap","FOV / help / menu"]
	if game.trial_index >= 0:
		keys[8] = key("reset")
		labels[8] = "Retry trial"
		keys[9] = key("match_chat") if game.chat.in_game() else key("training")
		labels[9] = "Match chat" if game.chat.in_game() else "Training (assisted)"
	if game.equipped_slot == 3:
		labels[7] = "Hook / reel"
	if game.bindings.using_pad:
		keys = game.bindings.help_keys()
		labels[6] = "D-pad slots"
		labels[8] = "Retry trial" if game.trial_index >= 0 else "Reset"
		labels[9] = "Ability"
		labels[10] = "Help / menu"
	var label_x := 216.
	for text in keys:
		label_x = maxf(label_x,54+bold.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x)
	draw_rect(Rect2(26,y-371,label_x+121,253),BG)
	for i in keys.size():
		word(Vector2(42,y-349+i*19),keys[i],12,L,true)
		word(Vector2(label_x,y-349+i*19),labels[i],13,W)

func key(action: String) -> String:
	return game.bindings.prompt(action)

func combat_keys() -> Rect2:
	var at := Vector2(26,size.y-281)
	var lines := [
		[key("fire")+" / "+key("aim"),"Fire / "+("Tap zoom" if game.bindings.toggle_aim else "Hold zoom")],
		[key("slot_1")+" / "+key("slot_2")+" / "+key("slot_3"),"Slots / wheel"],
		[key("reload")+" / "+key("ability"),"Reload / Melee" if game.equipped_slot == 3 else "Reload / Ability"],
		[key("boost"),"Forward boost"],[key("practice"),"Practice hit"],[key("roster")+"  /  "+key("help"),"Roster  /  Hide keys"]]
	if game.bindings.using_pad:
		lines[1] = [key("slot_1")+"/"+key("slot_2")+"/"+key("slot_3"),"Slots"]
		lines[4] = [key("menu"),"Menu / restart" if game.practice_mode == "solo" else "Menu"]
	elif game.chat.in_game():
		lines[4] = [key("push_to_talk")+" / "+key("match_voice"),"Team / Match voice"]
	elif game.practice_mode == "bots" or game.team_state.get("phase","") != "sandbox":
		lines[4] = [key("menu"),"Pause match"]
	elif game.practice_mode == "solo":
		lines[4] = [key("reset"),"Reset training"]
	if game.equipped_slot == 3:
		lines[0][1] = "Hook / reel"
		lines[2] = [key("ability"),"Melee"]
	if game.team_view.launcher(): lines[0][1] = "Fire / Detonate"
	if game.team_view.katana():
		lines[0][1] = "Slash / Block"
		lines[2] = [key("ability"),"Dash slash"]
	if game.team_view.overcharged():
		if game.equipped_slot != 3: lines[0] = [key("fire"),"Blue flame"]
		lines[2] = [key("ability"),"End armor"]
	var label_x := 122.
	for line in lines:
		label_x = maxf(label_x,25+bold.get_string_size(line[0],HORIZONTAL_ALIGNMENT_LEFT,-1,14).x)
	var bounds := Rect2(at,Vector2(label_x+166,159))
	draw_rect(bounds,BG)
	for i in lines.size():
		word(at+Vector2(13,23+i*24),lines[i][0],14,L,true)
		word(at+Vector2(label_x,23+i*24),lines[i][1],14,W)
	return bounds

func flight_path(velocity: Vector3):
	var local: Vector3 = game.camera.basis.inverse()*velocity.normalized()
	var pos: Vector2
	var center := size/2
	if local.z < -0.001:
		pos = game.camera.unproject_position(game.camera.position+velocity)
	else:
		var drift := Vector2(local.x,-local.y)
		pos = center + (Vector2.DOWN if drift.length()<0.04 else drift.normalized())*size.length()
	var bounded := pos.clamp(Vector2(21,111),size-Vector2(21,115))
	for width in [5,2]:
		var tint := A.INK if width==5 else A.ICE
		draw_arc(bounded,8,0,TAU,24,tint,width,true)
		for s in [-1,1]: draw_line(bounded+Vector2(8*s,0),bounded+Vector2(17*s,0),tint,width,true)
		draw_line(bounded+Vector2(0,-8),bounded+Vector2(0,-15),tint,width,true)
	if local.z>=0:
		caption(bounded+Vector2(0,24),"AFT",A.ICE,12)

func marker(at: Vector3, color: Color, title: String):
	var pos: Vector2 = game.camera.unproject_position(at)
	if game.camera.is_position_behind(at):
		pos.x = 12 if game.camera.to_local(at).x<0 else size.x-12
		pos.y = size.y/2
	pos.y -= 42
	pos = pos.clamp(Vector2(35,116),size-Vector2(35,136))
	draw_rect(Rect2(pos-Vector2(21,14),Vector2(42,25)),BG)
	word(pos+Vector2(-10,5),title,14,color,true)

static func tenths(seconds: float) -> float:
	return ceilf(seconds*10.)/10.

func scan_arrows(state: Dictionary, mine: Dictionary):
	var left := INF
	for b in state.beacons:
		if b.own: left = minf(left,b.time)
	if left < INF:
		caption(Vector2(26+radar.size.x*.5,radar.position.y+radar.size.y+16),"BEACON   %.1fs"%tenths(left),A.ICE,13)
	if mine.role != "Hacker": return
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
		var amplified: bool = id in state.amplified
		draw_polyline(points,Color("ff2648") if amplified else Color("ff805a"),4,true)
		if offscreen or id in state.me.obscured:
			caption(anchor-direction*23,"%d m"%roundi(offset.length()),HOT,12)
		elif amplified:
			caption(anchor-direction*23,str(state.amplified[id])+"×",Color("ff5267"),16)

# A near miss can suggest where to aim. Only the host can mark a target ready.
func stall_hint(state: Dictionary, view, mine: Dictionary) -> int:
	if mine.role != "Hacker" or not mine.alive or mine.casting or not state.settings.abilities: return 0
	if state.me.slot != 1 or game.equipped_slot != 2 or state.me.blind or state.phase in ["result","break"]: return 0
	if state.me.ready_target: return state.me.ready_target
	var cursor := size*.5
	var best := size.y*.075
	var target := 0
	for id in state.contacts:
		if id in state.me.obscured or not view.suits.has(id): continue
		var suit = view.suits[id]
		if not suit.visible or state.players[id].armor or game.camera.is_position_behind(suit.position): continue
		var head: Vector3 = suit.spine.global_position+Vector3.UP*.6
		var top: Vector2 = game.camera.unproject_position(head)
		var feet: Vector2 = game.camera.unproject_position(suit.position-Vector3.UP*.9)
		var nearest := Geometry2D.get_closest_point_to_segment(cursor,top,feet)
		var distance := cursor.distance_to(nearest)
		if distance >= best or game.pilot.ray(game.camera.position,head): continue
		if game.pilot.ray(game.camera.position,suit.position): continue
		best = distance
		target = id
	return target

# Project the same head-to-chest capsule used by the host.
func stall_bounds(head: Vector3) -> Rect2:
	var camera: Camera3D = game.camera
	var top := camera.unproject_position(head)
	var chest := camera.unproject_position(head+Combat.STALL_CHEST_OFFSET)
	var edge := camera.unproject_position(head+camera.global_basis.x*Combat.STALL_RADIUS)
	return Rect2(top,Vector2.ZERO).expand(chest).grow(top.distance_to(edge))

func stall_box(box: Rect2, ready: bool):
	var tint := L if ready else Color("ffbf52")
	var center := box.get_center()
	var radius := box.size.x*.5
	var stroke := minf(2.,radius*.25)
	draw_rect(box,A.INK,false,stroke*2.)
	draw_rect(box,tint,false,stroke)
	var side := -1. if center.x < size.x*.5-radius-10. else 1.
	var label := key("ability")+"  STALL" if ready else "AIM HERE"
	var width := bold.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x
	caption(center+Vector2(side*(radius+16+width*.5),0),label,tint,14)

# The private recap and the outcome replace all aiming, movement and hit cues.
func recap_lines(state: Dictionary, view) -> Array[String]:
	var id := multiplayer.get_unique_id()
	var mine: Dictionary = state.players.get(id,{})
	if mine.is_empty() or (mine.alive and state.phase not in ["result","break"]): return []
	var title := "ELIMINATED"
	var roster := key("roster")
	var action := roster + "   /   Change class"
	if state.phase == "result":
		var mode: String = state.final_mode
		var score: Array = state.final_score
		var unit: String = {"ctf":"captures","lts":"lives","elimination":"rounds"}[mode]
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
					action = "Following %s   /   %s   /   %s to cycle" % [game.pilot_name(peer,ally.slot_id),ally.role,key("fire")]
					break
	var detail := ""
	if not mine.alive:
		var death: Dictionary = state.me.get("death",{})
		detail = "0 HP"
		if death.has("source"):
			var source: String = "Self" if death.source == id else game.pilot_name(death.source,death.slot)
			detail += "    /    " + source
		if death.has("cause"): detail += "    /    " + death.cause
		if death.get("critical",false): detail += "  •  Critical"
		if death.get("overkill",0) > 0: detail += "  •  %d overkill" % death.overkill
	if state.phase == "result" and state.get("end_reason",""):
		action = state.end_reason + "   /   " + action
	return [title,detail,action]

func match_info(state: Dictionary, view, recap: Array[String] = [], legend := Rect2()):
	var id := multiplayer.get_unique_id()
	if id not in state.players: return
	var mine: Dictionary = state.players[id]
	var info: Dictionary = state.me
	if info.is_empty(): return
	var x := size.x/2
	var y := size.y
	var mode_id: String = state.get("final_mode",state.settings.mode)
	var mode: String = {"lts":"LTS","elimination":"ELIMINATION","ctf":"CAPTURE THE FLAG"}[mode_id]
	var seconds := ceili(state.timer)
	var title := "SANDBOX" if state.phase=="sandbox" else "%s    %02d:%02d"%[mode,int(seconds/60),seconds%60]
	if game.practice_mode == "solo": title = "SOLO TRAINING"
	if game.practice_mode == "bots": title = "BOTS    /    " + title
	if state.phase=="sudden": title = "SUDDEN DEATH"
	if game.training: game.training.draw_guide(self)
	elif game.tutorial: game.tutorial.draw_guide(self)
	else: caption(Vector2(x,39),title,L,19)
	var roster_prompt := key("roster")+"   Roster"
	if not game.tutorial and not game.training: caption(Vector2(x,83 if not recap.is_empty() else 75),"%s   /   %s    •    %s"%[game.TeamMatch.TEAM_NAMES[mine.team].to_upper(),mine.role.to_upper(),roster_prompt],W)
	for team in (0 if game.tutorial or game.training else 2):
		var base := Vector2(26 if team==0 else size.x-363,23)
		var tint: Color = SUIT.COLORS[team]
		draw_rect(Rect2(base,Vector2(337,69)),BG)
		symbol(base+Vector2(23,22),team)
		var score: String = game.TeamMatch.TEAM_NAMES[team].to_upper()+"    /    "
		var detail := "%d alive    •    %d reserved    •    %d available"%[state.living[team],state.reserved[team],state.pool[team]]
		if state.phase == "result":
			var unit: String = {"ctf":"captures","lts":"team lives","elimination":"rounds won"}[mode_id]
			if state.final_score[team] == 1: unit = {"ctf":"capture","lts":"team life","elimination":"round won"}[mode_id]
			score += "%d %s" % [state.final_score[team],unit]
			detail = "Final score"
		elif state.phase=="sandbox":
			score += "%d alive"%state.living[team]
			detail = "Practice   /   Unlimited respawns"
		elif mode_id == "ctf":
			score += "%d / 3 captures"%state.wins[team]
			detail = "Flag at base" if not state.carriers[team] else "Flag stolen"
			if view.flag_returns[team] > 0 and not state.carriers[team]: detail = "Flag returned"
			if state.carriers[team] == multiplayer.get_unique_id():
				detail = "Carrying flag   /   Recover yours first" if state.carriers[1-team] else "Carrying flag   /   Return to base"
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
	scan_arrows(state,mine)
	var hint := stall_hint(state,view,mine)
	var labels: Array[Rect2] = []
	var pilots: Array[Rect2] = []
	var incoming: bool = info.warning in ["Lock","Missile"]
	var distant := []
	for other in view.suits:
		if not other in state.players or other in info.obscured: continue
		var suit = view.suits[other]
		if not suit.visible: continue
		var p = state.players[other]
		if (p.team != mine.team or view.options.reduced) and game.pilot.ray(game.camera.position,suit.position): continue
		if game.camera.is_position_behind(suit.position): continue
		var pos: Vector2 = game.camera.unproject_position(suit.position+Vector3.UP)
		if pos.y<114 or pos.y>y-120 or absf(pos.x-x)>x-84: continue
		if incoming:
			var radius := maxf(12.,pos.distance_to(game.camera.unproject_position(suit.position)))
			pilots.append(Rect2(pos-Vector2(radius,0),Vector2(radius*2,radius*2)))
		var winding: bool = mine.casting in ["Lock","Stall"] and mine.target == other
		var ready: bool = info.ready_target == other and game.equipped_slot == info.slot+1
		if mine.alive and state.phase not in ["result","break"] and (ready or winding or hint == other):
			var center: Vector2 = game.camera.unproject_position(suit.position)
			var pixels_per_meter := center.distance_to(pos)
			var radius := clampf(pixels_per_meter+10,32,82)
			var missile: bool = mine.role == "Operator"
			var skill := "MISSILE" if missile else "STALL"
			var box := Rect2()
			if not missile:
				box = stall_bounds(suit.spine.global_position+Vector3.UP*.6)
				center = box.get_center()
				radius = clampf(box.size.y*.5,14.,64.)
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
					caption(center+Vector2(0,ring+18),"FROZEN   /   KEEP AIM",tint,15)
			elif not missile:
				stall_box(box,ready)
				pos.y = minf(pos.y,box.position.y-4.)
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
		var tag := "      %s   /   %s"%[game.pilot_name(other,p.slot_id),p.role]
		if game.practice_mode == "solo": tag += "  TARGET"
		if p.armor>0: tag += "  ARMOR"
		elif p.freeze>0: tag += "  FROZEN"
		elif p.slow>0 and not winding: tag += "  STALL %d%%"%floori(p.slow*100)
		elif p.shield>0: tag += "  SHIELD"
		elif p.recovery>0: tag += "  VENT"
		elif p.casting: tag += "  "+str(p.casting).to_upper()
		pos.y -= 16
		var width := bold.get_string_size(tag,HORIZONTAL_ALIGNMENT_LEFT,-1,13).x
		var bounds := Rect2(pos-Vector2(width/2+10,14),Vector2(width+20,28))
		var hp: Vector2 = info.health.get(other,Vector2.ZERO)
		var show_health: bool = mine.alive and hp.y > 0 and game.pilot.ray(game.camera.position,suit.position).is_empty()
		if game.training and not (ready or winding or hint == other or show_health):
			var center: Vector2 = game.camera.unproject_position(suit.position+Vector3.UP*1.5)
			draw_colored_polygon(PackedVector2Array([center+Vector2(-5,-6),center+Vector2(5,-6),center]),HOT)
			continue
		if not (ready or winding or hint == other or show_health) and p.team != mine.team and game.camera.position.distance_to(suit.position) > 60:
			var group := distant.find_custom(func(item): return item.at.distance_to(pos)<55)
			if group >= 0: distant[group].count += 1
			else: distant.append({"at":pos,"count":1,"label":tag.strip_edges(),"team":p.team})
			continue
		if show_health:
			bounds.position.y -= 20
			bounds.size.y += 20
		for previous in labels:
			if bounds.intersects(previous):
				bounds.position.y = previous.position.y - bounds.size.y - 2
		# A projected name under the control legend would obscure both labels.
		if legend.intersects(bounds): continue
		labels.append(bounds)
		pos = Vector2(bounds.get_center().x,bounds.end.y-14)
		if show_health:
			var at := bounds.position
			var span := bounds.size.x-65.
			var tint := Color("ff674e") if hp.x <= 30 else Color("ffbc62")
			draw_rect(Rect2(at,Vector2(bounds.size.x,21)),Color(BG,hp.y*.94))
			draw_rect(Rect2(at+Vector2(9,9),Vector2(span,5)),Color(DIM,hp.y*.32))
			draw_rect(Rect2(at+Vector2(9,9),Vector2(span*hp.x/100.,5)),Color(tint,hp.y))
			word(at+Vector2(span+16,15),"%d HP"%int(hp.x),12,Color(W,hp.y),true)
		caption(pos,tag,SUIT.COLORS[p.team],13)
		symbol(pos-Vector2(width/2-5,0),p.team)
	for group in distant:
		var text: String = group.label if group.count == 1 else "%d enemies"%group.count
		var at: Vector2 = group.at
		var extent := bold.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,13)
		if legend.intersects(Rect2(at-extent*.5,extent).grow(10)): continue
		if labels.any(func(rect): return rect.grow(24).has_point(at)): continue
		if incoming: pilots.append(Rect2(at-extent*.5,extent).grow(10))
		caption(at,text,SUIT.COLORS[group.team],13)
	loadout(mine,info,state.settings.abilities,view.options.minimal)
	if incoming:
		pilots.append_array(labels)
		var warning := "MISSILE INBOUND" if info.warning == "Missile" else "MISSILE LOCK"
		caption(missile_anchor(warning,pilots),warning,Color("ff6248"),23)
	feedback(info,view)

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

static func spread_radius(height: float, vertical_fov: float) -> float:
	return height*.5*tan(Combat.CANNON_SPREAD)/tan(deg_to_rad(vertical_fov*.5))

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
	if minimal and game.equipped_slot != 3:
		var ammo := "" if info.weapon == "Katana" else "   %d / %d"%[info.ammo,info.capacity]
		caption(size-Vector2(156,64),info.weapon+ammo,W,15)
	if not minimal and game.equipped_slot != 3:
		# Give long bindings room while keeping the ammo and status column anchored.
		var extra_width := 0.
		for action in ["fire","aim","reload","ability","slot_1","slot_2","slot_3"]:
			extra_width = maxf(extra_width,bold.get_string_size(key(action),HORIZONTAL_ALIGNMENT_LEFT,-1,15).x-22)
		var at := size-Vector2(293+extra_width,276)
		draw_rect(Rect2(at,Vector2(267+extra_width,159)),BG)
		word(at+Vector2(14,25),"%d   /   %s"%( [info.slot+1,info.weapon] ),16,W,true)
		word(at+Vector2(189+extra_width,25),"BLADE" if info.weapon == "Katana" else "%d / %d"%[info.ammo,info.capacity],15,L,true)
		var status := "READY"
		if info.weapon == "Rocket launcher" and Input.is_action_pressed("aim") and game.equipped_slot == 1 and not info.reload:
			status = "DETONATE ON LAUNCH"
		elif info.weapon == "Rocket launcher" and game.pilot.rockets:
			status = key("aim")+"   DETONATE"
			if info.reload>0: status += "   /   RELOAD %.1fs"%tenths(info.reload)
		elif info.reload>0: status = "RELOAD   %.1fs"%tenths(info.reload)
		elif p.armor and not info.ammo: status = key("ability")+" END ARMOR TO RELOAD"
		elif info.weapon in ["Laser gun","Flamethrower"]: status = "HOLD TO FIRE"
		elif info.ammo==0: status = key("reload")+"   /   RELOAD"
		elif info.weapon == "Rocket launcher" and info.salvo: status = "SALVO"
		elif info.weapon == "Sniper" and info.charge>0: status = key("fire")+"   FIRE" if info.charge == 1 else "CHARGING"
		elif info.weapon == "Autocannon" and info.charge == 1: status = "RELEASE   /   5 SHOTS"
		elif info.weapon == "Katana" and info.charge == 1: status = "RELEASE   /   ENERGY WAVE"
		elif info.charge>0: status = "CHARGED   /   RELEASE" if info.charge >= 1 else "CHARGING   %d%%"%roundi(info.charge*100)
		elif info.weapon == "Katana" and info.blade.guard: status = "DEFLECTED" if info.blade.parry else "BLOCKING"
		elif info.cooldown>0: status = "RECOVER   %.1fs"%tenths(info.cooldown)
		elif info.weapon == "Autocannon": status = key("fire")+"   TAP / HOLD FOR SPREAD"
		elif info.weapon == "Rocket launcher": status = key("fire")+"   TAP / HOLD FOR SALVO"
		elif info.weapon == "Katana": status = key("fire")+"   TAP / HOLD TO CHARGE"
		elif info.weapon == "Sniper": status = key("aim")+"   SCOPE TO CHARGE"
		word(at+Vector2(14,48),status,14,DIM)
		draw_line(at+Vector2(14,60),at+Vector2(253,60),Color("40506a"))
		for i in 2:
			var cd: float = [info.cd1,info.cd2][i]
			var label := "READY" if cd<=0 else "%.1fs"%tenths(cd)
			if not enabled: label = "OFF"
			elif p.role == "Operator" and i == 0 and not info.slot and info.reload > 0: label = "RELOAD"
			elif p.role=="Rogue" and info.charges==0: label = "EMPTY"
			elif p.freeze>0 and p.role=="Rogue" and i==1: label = "HELD"
			elif cd<=0 and i == info.slot and ((p.role == "Hacker" and i == 1) or (p.role == "Operator" and i == 0)):
				label = "TRACK" if p.casting=="Stall" else "LOCK" if p.windup else ("READY" if info.ready_target else "AIM HIGH" if p.role == "Hacker" else "AIM")
			var offset := at+Vector2(14,83+i*25)
			var prefix := key("ability") if i == info.slot else key("slot_%d"%(i+1))
			var ability: String = ABILITIES[p.role][i]
			if p.role == "Operator" and i == 1 and not p.armor:
				ability += "  %d HP"%Pilot.ARMOR_MIN_HP
				if enabled and cd <= 0 and game.pilot.hp < Pilot.ARMOR_MIN_HP: label = "LOW HP"
			if p.role == "Hacker" and i == 0: ability += "  %d/3"%info.beacon_slots
			if p.armor > 0:
				prefix = key("ability") if i == 0 else key("fire")
				ability = "End armor" if i == 0 else "Blue flame"
				label = "%.1fs"%tenths(p.armor) if i == 0 else "%d m"%Combat.BLUE_REACH
			word(offset,prefix+"   "+ability,15,W if i == info.slot or p.armor else DIM)
			word(offset+Vector2(175+extra_width,0),label,14,L if label=="READY" else DIM,true)
		var extra := key("slot_3")+"   /   "+"Grapple"
		if p.role=="Hacker" and info.beacon_recharge>0: extra = "+1 beacon    /    %.1fs"%tenths(info.beacon_recharge)
		if p.role=="Hacker" and info.slot == 0 and enabled and info.beacon_slots > 0:
			extra = key("ability")+"   TAP PLACE / HOLD CHARGE"
			if game.team_view.beacon_pressed:
				extra = "RELEASE TO PLACE" if info.beacon_speed == 0 else "THROW   %.1f m/s   /   30s"%info.beacon_speed
		if p.role=="Rogue":
			extra = "Shared   %d/3"%info.charges
			if enabled and not info.slot and info.charges:
				extra += "   Smoke all   %d m / %d s"%[Combat.smoke_radius(info.charges),Combat.smoke_ticks(info.charges)/60]
			elif info.charges < 3: extra += "  +1 in %.1fs"%tenths(info.recharge)
		word(at+Vector2(14,140),extra,14,A.ICE,true)
	if game.team_view.katana() and info.blade.guard:
		caption(size*.5+Vector2(0,56),"DEFLECTED" if info.blade.parry else "BLOCKING",A.ICE,14)
	if info.weapon == "Rocket launcher" and info.salvo and game.equipped_slot == 1:
		draw_salvo(info)
	elif info.charge > 0 and info.weapon != "Sniper" and game.equipped_slot != 3:
		bar(size*.5+Vector2(-48,39),96,info.charge,L if info.charge == 1 else A.ICE)
		if info.weapon == "Autocannon":
			var radius := spread_radius(size.y,game.camera.fov)
			for axis in [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN]:
				var point: Vector2 = size*.5+axis*radius
				draw_circle(point,2.,BG)
				draw_circle(point,1.2,L if info.charge == 1 else A.ICE)
		if info.charge == 1: caption(size*.5+Vector2(0,-51),"RELEASE",L,13)
	var alerts := []
	if p.has("burning"):
		var fire := Color("ff873d")
		var hint := "DO NOT BOOST" if game.pilot.boost_lethal else "%s  BOOST TO EXTINGUISH"%key("boost")
		var warning := Vector2(size.x*.5,size.y*.29)
		caption(warning,"ON FIRE   %.1fs    /    %s"%[tenths(p.burning),hint],fire,17)
		bar(warning+Vector2(-110,18),220,p.burning/10.,fire)
	if game.team_state.get("scanned",false):
		var factor: float = game.team_state.beacon_multiplier
		var danger := Color("ffab52").lerp(Color("ff435b"),(factor-1.5)/1.5)
		if not game.team_view.options.dim:
			draw_rect(Rect2(Vector2.ZERO,size),Color(danger,.035*factor))
		caption(Vector2(size.x*.5,size.y*.21),"ENEMY BEACON   /   %s× BODY DAMAGE"%factor,danger,24)
	if info.warning and info.warning not in ["Lock","Missile"]: alerts.append(info.warning.to_upper())
	if p.slow > 0:
		var status := "FROZEN" if p.freeze else ("TIME SLOW" if p.tracked else "RECOVERING")
		var center := Vector2(size.x*.5,size.y*.68)
		caption(center,"%s   %d%%"%[status,floori(p.slow*100)],A.ICE,16)
		bar(center+Vector2(-86,15),172,p.slow,A.ICE)
	if p.casting == "Lock": alerts.append("%s    %.1fs"%[p.casting.to_upper(),ceilf(p.windup*10.)/10.])
	for pair in [["recovery","NO REGEN"],["shield","PULSE / ROCKET / MELEE"],["hidden","CONCEALED"],["blind","SMOKE"]]:
		var duration: float = p.get(pair[0],info.get(pair[0],0))
		if duration>0:
			var label: String = pair[1]
			alerts.append("%s   %.1fs"%[label,ceilf(duration*10.)/10.])
	for i in alerts.size(): caption(Vector2(size.x-158,121+32*i),alerts[i],HOT if i==0 else W,15)

func feedback(info: Dictionary, view):
	var center := size/2
	if view.options.numbers:
		for pop in view.popups:
			var pos: Vector2 = pop.at + Vector2((1 if pop.lane%2 == 0 else -1)*(51+19*floori(pop.lane/2.)), -14)
			if not view.options.reduced: pos.y -= 67*pop.age
			pos = pos.clamp(Vector2(52,42),size-Vector2(52,42))
			var px := 31 if pop.critical else 23
			if not view.options.reduced: px += roundi(9*(1-smoothstep(0,.14,pop.age)))
			var text := str(pop.amount)
			if pop.multiplier > 1.:
				caption(Vector2(clampf(pos.x,80,size.x-80),pos.y+17),"BEACON ×%s"%pop.multiplier,A.ICE,12)
			var alpha := 1-smoothstep(.43,.72,pop.age)
			var ink := Color("ffbd32") if pop.critical else (A.ICE if pop.multiplier > 1. else Color.WHITE)
			pos.x -= bold.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x*.5
			draw_string_outline(bold,pos,text,HORIZONTAL_ALIGNMENT_LEFT,-1,px,6,Color(A.INK,alpha))
			word(pos,text,px,Color(ink,alpha),true)
	if view.marker>0:
		var tint := A.ICE if info.hit=="PROTECTED" else (W if info.hit=="HIT" else HOT)
		if view.critical_marker > 0:
			tint = Color("ffbd32")
			draw_arc(center,21,0,TAU,40,tint,2,true)
		for i in 4:
			var ray := Vector2.RIGHT.rotated(PI/4+i*PI/2)
			draw_line(center+ray*7,center+ray*18,A.INK,5,true)
			draw_line(center+ray*7,center+ray*18,tint,3,true)
		var label: String = info.hit
		if info.get("airshot_hit",false):
			label = "AIRSHOT   /   ELIMINATION" if info.hit == "ELIMINATION" else "AIRSHOT"
		elif view.critical_marker > 0:
			label = "HEADSHOT   /   ELIMINATION" if info.hit == "ELIMINATION" else "HEADSHOT"
		caption(center+Vector2(0,59),label,tint)
	if view.injury>0 and info.received == "BURN":
		if view.options.numbers: caption(center+Vector2(0,112),"BURN   −%s"%str(snappedf(info.loss,.1)),HOT,14)
	elif view.injury>0 and info.loss <= 0:
		caption(center+Vector2(0,112),"BLOCKED",A.ICE,14)
	elif view.injury>0 and not info.incoming.is_zero_approx():
		var local: Vector3 = game.camera.basis.inverse()*info.incoming
		var ray := Vector2(local.x,local.z).normalized()
		if ray.is_zero_approx(): ray = Vector2.UP
		var hit := center+ray*86
		if not view.options.dim:
			draw_arc(center,90,ray.angle()-0.25,ray.angle()+0.25,24,Color(HOT,view.injury),7,true)
		var altitude := "ABOVE" if info.incoming.y>0.17 else ("BELOW" if info.incoming.y< -0.17 else "LEVEL")
		var horizontal := ("LEFT" if local.x<0 else "RIGHT") if absf(local.x)>absf(local.z) else ("REAR" if local.z>0 else "FRONT")
		var message := "%s    %s   /   %s"%[info.received,horizontal,altitude]
		if view.options.numbers: message += "   −%d"%ceili(info.loss)
		caption(hit+ray*32,message,HOT,14)
