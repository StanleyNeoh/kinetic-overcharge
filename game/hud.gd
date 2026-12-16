extends Control

const Pilot = preload("res://pilot.gd")
const A = preload("res://arena.gd")
const L = A.LIME
const W = Color.WHITE
const DIM = Color("b0c2d6")
const BG = Color("101929ec")
var game
var help := true
var font := ThemeDB.fallback_font
var bold := FontVariation.new()

func _ready():
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	bold.base_font = font
	bold.variation_embolden = 0.8

func word(at: Vector2, text: String, px := 15, color := W, heavy := false):
	draw_string(bold if heavy else font,at,text,HORIZONTAL_ALIGNMENT_LEFT,-1,px,color)

func bar(at: Vector2, w: float, pct: float, color: Color):
	draw_rect(Rect2(at,Vector2(w,5)),Color("40506a"))
	draw_rect(Rect2(at,Vector2(w*clampf(pct,0,1),5)),color)

const SUIT = preload("res://flight_suit.gd")
const HOT = Color("ffa579")
const ABILITIES = {"Hacker":["Stall","EMP"],"Operator":["Overcharge","Lock-on"],"Rogue":["Redirect","Smoke"]}

func caption(at: Vector2, text: String, color := W, px := 15):
	var extent := bold.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,px)
	draw_rect(Rect2(at-Vector2(extent.x/2+10,extent.y/2+4),extent+Vector2(20,8)),BG)
	word(at-Vector2(extent.x/2,-px*0.36),text,px,color,true)

func _draw():
	if not game: return
	var view = game.team_view
	var x := size.x
	var y := size.y
	var center := size/2
	if view.open:
		draw_rect(Rect2(Vector2.ZERO,size),Color("071023c8"))
		return
	if game.menu:
		draw_rect(Rect2(Vector2.ZERO,size),Color("071023c8"))
		return
	var minimal: bool = view.options.minimal
	# Peripheral streaks sell a rear pulse even when its origin is behind the camera.
	if view.thrust > 0 and not minimal and not view.options.reduced:
		var color := Color(view.boost_color(),view.thrust*(0.24 if view.options.dim else 0.62))
		for i in 32:
			var ray := Vector2.RIGHT.rotated(i*TAU/32)*size*0.5
			var reach: float = 0.72+0.14*sin(17*i)+0.4*(1-view.thrust)
			draw_line(center+ray*reach,center+ray*(reach+0.24),color,2,true)
	var active: bool = game.team_state.get("active",false)
	if active:
		match_info(game.team_state,view)
	else:
		course_info(minimal)
	var p = game.pilot
	var base := Vector2(26,y-100)
	draw_rect(Rect2(base,Vector2(267,74)),BG)
	word(base+Vector2(17,32),"%03d"%ceili(p.hp),25,W,true)
	word(base+Vector2(82,29),"HP   /   "+("IMPACT OFF" if p.safe else "IMPACT ON"),13,DIM)
	bar(base+Vector2(17,47),231,p.hp/100,L if p.hp>30 else A.ORANGE)
	if p.heal>0: bar(base+Vector2(17,58),231,1-p.heal/Pilot.HEAL_DELAY,A.ICE)
	if not minimal:
		base = Vector2(x-293,y-100)
		draw_rect(Rect2(base,Vector2(267,74)),BG)
		var fatal: bool = p.hp <= p.boost_cost
		var tint: Color = HOT if fatal else view.boost_color()
		draw_rect(Rect2(base,Vector2(4,74)),tint)
		word(base+Vector2(17,27),"FRONT BLAST" if view.front_boost() else key("boost")+"   /   BOOST",16,W,true)
		word(base+Vector2(169,26),"FREE" if not p.boost_cost else ("LETHAL" if fatal else "-%d HP" % p.boost_cost),15,tint,true)
		word(base+Vector2(17,52),"PUSH BACK" if view.front_boost() else "PUSH FORWARD",13,tint,true)
		for i in 10:
			var charge := Rect2(base+Vector2(165+i*8,41),Vector2(6,13))
			draw_rect(charge,tint if p.hp > i*p.boost_cost else Color("40506a"))
		base = Vector2(x/2-110,y-86)
		draw_rect(Rect2(base,Vector2(220,60)),BG)
		word(base+Vector2(15,39),"%02d"%roundi(p.velocity.length()),30,W,true)
		word(base+Vector2(63,39),"m/s",15,DIM)
		var state := "GLIDE" if p.deployed else "FREE FALL"
		if p.ground: state = "SLIDE" if p.slide else "GROUND"
		elif p.wall!=Vector3.ZERO: state = "WALL RUN"
		word(base+Vector2(114,25),state,14,L,true)
		word(base+Vector2(114,46),"WING LOCK" if game.bindings.steering_active() else "FREE LOOK",12,A.ICE,true)
	if not view.follow_slot:
		if game.equipped_slot == 3:
			tool_info(p)
		elif p.tethered:
			caption(Vector2(x/2,y-119),key("slot_3")+"   TETHERED   /   Return to detach",A.ICE,13)
		elif not active and not minimal:
			caption(Vector2(x-160,y-132),"%s   /   %s     Esc   Controls" % [key("slot_3"),"Grapple" if game.using_grapple() else "Launcher"],A.ICE,14)
	if p.outside>0: caption(Vector2(x/2,149),"RETURN   /   %.1f"%(3-p.outside),HOT,20)
	elif game.notice>0: caption(Vector2(x/2,128 if active else 49),game.message.left(75),L)
	if not minimal and help:
		if active: combat_keys()
		else: course_keys()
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
	else:
		for radius in [24,28]: draw_arc(center,radius,0.3,PI-0.3,45,W,1,true)
	if not minimal and p.velocity.length()>4: flight_path(p.velocity)

func tool_info(p):
	var melee: bool = (game.solo and game.trial_index < 0) or game.team_state.get("active",false)
	var height := 154 if melee else 126
	var at := size-Vector2(302,117+height)
	var hook: bool = game.using_grapple()
	var tint := Color("da9eff") if hook else L
	draw_rect(Rect2(at,Vector2(276,height)),BG)
	draw_rect(Rect2(at,Vector2(4,height)),tint)
	word(at+Vector2(15,25),key("slot_3")+"   /   "+("GRAPPLE" if hook else "LAUNCHER"),16,W,true)
	if hook:
		var status := "TETHERED" if p.tethered else ("IN FLIGHT" if p.hook_flying else "READY")
		word(at+Vector2(183,25),status,13,tint,true)
		word(at+Vector2(15,48),key("fire")+"   Hold on terrain or players",14,W)
		word(at+Vector2(15,70),key("aim")+"   Reel   /   Release "+key("fire")+" to drop",13,A.ICE)
		word(at+Vector2(15,92),"Swap to keep. Return + click to drop.",13,DIM)
	else:
		word(at+Vector2(201,25),"%d / %d"%[p.tool_ammo,Pilot.TOOL_CAPACITY],15,tint,true)
		var status := "RELOAD   %.1fs"%p.tool_reload if p.tool_reload>0 else key("reload")+"   Reload"
		word(at+Vector2(15,48),key("fire")+"   Launch     /     "+status,14,W)
		word(at+Vector2(15,70),"Blast nearby surfaces to move",14,A.ICE)
		bar(at+Vector2(15,85),244,float(p.tool_ammo)/Pilot.TOOL_CAPACITY,tint)
	if melee:
		var cd: float = game.team_view.melee_cooldown()
		var label := "Practice melee" if not game.team_state.get("active",false) else "Melee"
		word(at+Vector2(15,117),key("ability")+"   "+label,14,W,true)
		word(at+Vector2(201,117),"%.1fs"%(ceilf(cd*10)/10) if cd>0 else "READY",13,tint,true)
	var footer := "Esc   /   Controls   /   Change tool"
	if game.trial_index >= 0: footer = "Esc   /   Controls   /   Restart trial"
	word(at+Vector2(15,height-12),footer,13,DIM)

func course_info(minimal: bool):
	var x := size.x
	var p = game.pilot
	if game.trial_index >= 0:
		trial_info()
		return
	if minimal: return
	draw_rect(Rect2(26,25,280,62),BG)
	draw_rect(Rect2(26,25,5,62),L)
	word(Vector2(46,50),"KINETIC   /   "+A.Catalog.NAMES[game.arena_id].to_upper(),17,W,true)
	var mode := "SOLO    /    " + str(p.tuning).to_upper() if game.solo else "FREE PURSUIT"
	if game.tag:
		mode = ("CHASE" if game.hunter==game.multiplayer.get_unique_id() else "EVADE")+"    /    TAGS 2 m   %02d"%game.count
	word(Vector2(46,73),mode,13,L,true)
	draw_rect(Rect2(x-294,25,268,62),BG)
	word(Vector2(x-277,49),"GATES    %02d / %02d"%[game.gate,game.arena.points.size()],14,L,true)
	if game.assisted: word(Vector2(x-161,46),"ASSISTED",12,A.ORANGE,true)
	word(Vector2(x-277,72),"BEST    "+("%.2f"%game.best if game.best else "--.--"),13,DIM)
	word(Vector2(x-161,67),"%06.2f"%game.clock,27,W,true)
	if game.gate<game.arena.points.size():
		marker(game.arena.points[game.gate],L,"%02d"%(game.gate+1))
	if game.have_other:
		marker(game.opponent.position,A.ICE,"P2")
	if game.notice<=0:
		var shortcut := "Esc   Menu & class     /     Tab   Settings" if game.solo else "Esc   Menu & class     /     Tab   Teams & settings"
		caption(Vector2(x/2,51),shortcut,L)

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
	var bindings = game.bindings
	var retry: String = bindings.describe_pad(bindings.pad.reset) if bindings.using_pad else key("reset")
	if complete:
		var result := "NEW BEST" if game.trial_record else "FINISH"
		if assisted: result = "ASSISTED FINISH"
		caption(Vector2(x/2,123),"%s    /    %.2f s" % [result,game.clock],L,22)
		caption(Vector2(x/2,162),retry+"   Retry     /     Esc   Menu")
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
	draw_rect(Rect2(26,y-371,337,253),BG)
	var keys: Array = game.bindings.help_keys()
	var jump := "Jump / hold to hop"
	if game.pilot.deployed: jump = "Hold free look" if game.bindings.steering else "Hold wing lock"
	var labels := ["Move",jump,"Sprint / tap wings" if game.pilot.ground else "Tap wings","Toggle wing lock",
		"Crouch / slide","Glide brake","Forward boost","Slots / wheel","Use tool / zoom","Reset / training",
		"Tag / swap","FOV / help / menu"]
	if game.trial_index >= 0:
		keys[9] = key("reset")
		labels[9] = "Retry trial"
		keys[10] = key("training")
		labels[10] = "Training (assisted)"
	if game.equipped_slot == 3:
		labels[8] = "Hook / reel" if game.using_grapple() else "Launch"
		if not game.using_grapple(): keys[8] = key("fire")
	for i in keys.size():
		word(Vector2(42,y-349+i*19),keys[i],12,L,true)
		word(Vector2(216,y-349+i*19),labels[i],13,W)

func key(action: String) -> String:
	return game.bindings.describe(game.bindings.layout[action])

func combat_keys():
	var at := Vector2(26,size.y-281)
	draw_rect(Rect2(at,Vector2(288,159)),BG)
	var lines := [
		[key("fire")+" / "+key("aim"),"Fire / "+("Tap zoom" if game.bindings.toggle_aim else "Hold zoom")],
		[key("slot_1")+" / "+key("slot_2")+" / "+key("slot_3"),"Slots / wheel"],
		[key("reload")+" / "+key("ability"),"Reload / Melee" if game.equipped_slot == 3 else "Reload / Ability"],
		[key("boost"),"Forward boost"],[key("practice"),"Practice hit"],["Tab  /  "+key("help"),"Roster  /  Hide keys"]]
	if game.practice_mode == "bots":
		lines[4] = ["Esc","Pause match"]
	elif game.practice_mode == "solo":
		lines[4] = ["Esc" if game.bindings.using_pad else key("reset"),"Reset training"]
	if game.equipped_slot == 3:
		if game.using_grapple():
			lines[0][1] = "Hook / reel"
			lines[2] = [key("ability"),"Melee"]
		else:
			lines[0] = [key("fire"),"Launch"]
	for i in lines.size():
		word(at+Vector2(13,23+i*24),lines[i][0],14,L,true)
		word(at+Vector2(122,23+i*24),lines[i][1],14,W)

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

func match_info(state: Dictionary, view):
	var id := multiplayer.get_unique_id()
	if id not in state.players: return
	var mine: Dictionary = state.players[id]
	var info: Dictionary = state.me
	if info.is_empty(): return
	var x := size.x/2
	var y := size.y
	var mode := "LTS" if state.settings.mode=="lts" else "ELIMINATION"
	var seconds := ceili(state.timer)
	var title := "SANDBOX" if state.phase=="sandbox" else "%s    %02d:%02d"%[mode,int(seconds/60),seconds%60]
	if game.practice_mode == "solo": title = "SOLO TRAINING"
	if game.practice_mode == "bots": title = "BOTS    /    " + title
	if state.phase=="sudden": title = "SUDDEN DEATH"
	caption(Vector2(x,39),title,L,19)
	caption(Vector2(x,75),"TEAM %d   /   %s    •    Tab   Roster"%[mine.team+1,mine.role.to_upper()],W)
	for team in 2:
		var base := Vector2(26 if team==0 else size.x-363,23)
		var tint: Color = SUIT.COLORS[team]
		draw_rect(Rect2(base,Vector2(337,69)),BG)
		symbol(base+Vector2(23,22),team)
		var score := "TEAM %d    /    "%(team+1)
		var detail := "%d alive    •    %d reserved    •    %d available"%[state.living[team],state.reserved[team],state.pool[team]]
		if state.phase=="sandbox":
			score += "%d alive"%state.living[team]
			detail = "Practice   /   Unlimited returns"
		elif mode=="LTS": score += "%d effective lives"%state.effective[team]
		else:
			score += "%d rounds won"%state.wins[team]
			detail = "%d alive    /    First to five"%state.living[team]
		word(base+Vector2(43,29),score,17,tint,true)
		word(base+Vector2(17,55),detail,15,W)
	var labels: Array[Rect2] = []
	for other in view.suits:
		if not other in state.players or other in info.obscured: continue
		var suit = view.suits[other]
		if not suit.visible: continue
		var p = state.players[other]
		if view.options.reduced and game.pilot.ray(game.camera.position,suit.position): continue
		if game.camera.is_position_behind(suit.position): continue
		var pos: Vector2 = game.camera.unproject_position(suit.position+Vector3.UP)
		if pos.y<114 or pos.y>y-120 or absf(pos.x-x)>x-84: continue
		var tag := "      %d   /   %s"%( [p.slot_id,p.role] )
		if game.practice_mode == "solo": tag += "  TARGET"
		if p.armor>0: tag += "  ARMOR"
		elif p.freeze>0: tag += "  STALL"
		elif p.shield>0: tag += "  SHIELD"
		elif p.recovery>0: tag += "  VENT"
		elif p.casting: tag += "  "+str(p.casting).to_upper()
		pos.y -= 16
		var width := bold.get_string_size(tag,HORIZONTAL_ALIGNMENT_LEFT,-1,13).x
		var bounds := Rect2(pos-Vector2(width/2+10,14),Vector2(width+20,28))
		for previous in labels:
			if bounds.intersects(previous):
				bounds.position.y = previous.position.y - 30
		labels.append(bounds)
		pos = bounds.get_center()
		caption(pos,tag,SUIT.COLORS[p.team],13)
		symbol(pos-Vector2(width/2-5,0),p.team)
	if state.phase in ["result","break"]:
		caption(Vector2(x,y*0.33),state.result,L,24)
		caption(Vector2(x,y*0.33+42),"Tab   /   Rematch" if state.phase=="result" else "Tab   /   Change class     %.1fs"%state.timer)
	elif not mine.alive:
		var spectator := "SPECTATING"
		if view.get("follow_slot") and view.follow_slot>0:
			spectator = "FOLLOWING #%d   •   Fire to cycle"%view.follow_slot
		if mine.respawn>0: spectator = "RETURN   %.1fs   /   Tab   Change class"%mine.respawn
		caption(Vector2(x,y*0.33),spectator,HOT,19)
	if mine.alive:
		loadout(mine,info,state.settings.abilities,view.options.minimal)
	feedback(info,view)

func symbol(at: Vector2, team: int):
	if team==0: draw_colored_polygon([at+Vector2.UP*8,at+Vector2(7,6),at+Vector2(-7,6)],SUIT.COLORS[team])
	else: draw_rect(Rect2(at-Vector2.ONE*6,Vector2.ONE*12),SUIT.COLORS[team])

func loadout(p: Dictionary, info: Dictionary, enabled: bool, minimal: bool):
	var at := size-Vector2(293,276)
	if not minimal and game.equipped_slot != 3:
		draw_rect(Rect2(at,Vector2(267,159)),BG)
		word(at+Vector2(14,25),"%d   /   %s"%( [info.slot+1,info.weapon] ),16,W,true)
		word(at+Vector2(189,25),"%d / %d"%[info.ammo,info.capacity],15,L,true)
		var status := "READY"
		if info.reload>0: status = "RELOAD   %.1fs"%info.reload
		elif info.ammo==0: status = key("reload")+"   /   RELOAD"
		elif info.cooldown>0: status = "RECOVER   %.1fs"%info.cooldown
		word(at+Vector2(14,48),status,14,DIM)
		draw_line(at+Vector2(14,60),at+Vector2(253,60),Color("40506a"))
		for i in 2:
			var cd: float = [info.cd1,info.cd2][i]
			var label := "READY" if cd<=0 else "%.1fs"%cd
			if not enabled or p.emp>0: label = "OFF"
			elif p.role=="Rogue" and info.charges==0: label = "EMPTY"
			elif p.freeze>0 and p.role=="Rogue" and i==0: label = "HELD"
			var offset := at+Vector2(14,83+i*25)
			var prefix := key("ability") if i == info.slot else key("slot_%d"%(i+1))
			var ability: String = ABILITIES[p.role][i]
			if p.role == "Operator" and i == 0 and p.armor > 0:
				ability = "Lightning"
				if enabled and p.emp <= 0: label = "x %d"%info.lightning
			word(offset,prefix+"   "+ability,15,W if i == info.slot else DIM)
			word(offset+Vector2(175,0),label,14,L if label=="READY" else DIM,true)
		var extra := key("slot_3")+"   /   "+("Grapple" if game.using_grapple() else "Launcher")+"    Esc   Controls"
		if p.role=="Rogue": extra = "%d charges    +1 in %.1fs"%[info.charges,info.recharge] if info.charges<3 else "3 charges"
		word(at+Vector2(14,140),extra,14,A.ICE,true)
	var alerts := []
	if info.warning: alerts.append(info.warning.to_upper())
	if p.casting: alerts.append("%s    %.1fs"%[p.casting.to_upper(),p.windup])
	for pair in [["freeze","STALLED"],["emp","EMP"],["armor","ARMOR"],["recovery","VENTING"],["shield","PULSE SHIELD"],["hidden","CONCEALED"],["stall_immunity","STALL IMMUNE"],["emp_immunity","EMP IMMUNE"],["blind","SMOKE"]]:
		var duration: float = p.get(pair[0],info.get(pair[0],0))
		if duration>0:
			var label: String = pair[1]
			if pair[0]=="armor" and duration<=0.5: label = "ARMOR ENDING"
			alerts.append("%s   %.1fs"%[label,duration])
	for i in alerts.size(): caption(Vector2(size.x-158,121+32*i),alerts[i],HOT if i==0 else W,15)

func feedback(info: Dictionary, view):
	var center := size/2
	if view.marker>0:
		var tint := A.ICE if info.hit=="PROTECTED" else (W if info.hit=="HIT" else HOT)
		for i in 4:
			var ray := Vector2.RIGHT.rotated(PI/4+i*PI/2)
			draw_line(center+ray*7,center+ray*18,A.INK,5,true)
			draw_line(center+ray*7,center+ray*18,tint,3,true)
		caption(center+Vector2(0,59),info.hit+("   %d"%info.amount if view.options.numbers else ""),tint)
	if view.injury>0:
		var local: Vector3 = game.camera.basis.inverse()*info.incoming
		var ray := Vector2(local.x,local.z).normalized()
		if ray.is_zero_approx(): ray = Vector2.UP
		var hit := center+ray*86
		if not view.options.dim:
			draw_arc(center,90,ray.angle()-0.25,ray.angle()+0.25,24,Color(HOT,view.injury),7,true)
		var altitude := "ABOVE" if info.incoming.y>0.17 else ("BELOW" if info.incoming.y< -0.17 else "LEVEL")
		var horizontal := ("LEFT" if local.x<0 else "RIGHT") if absf(local.x)>absf(local.z) else ("REAR" if local.z>0 else "FRONT")
		var message := "%s    %s   /   %s"%[info.received,horizontal,altitude]
		if view.options.numbers: message += "   −%d"%info.loss
		caption(hit+ray*32,message,HOT,14)
