extends RefCounted

const Menu = preload("res://practice_menu.gd")
const Pilot = preload("res://pilot.gd")
const Arena = preload("res://arena.gd")
const Record = preload("res://practice_record.gd")
var game
var map: int
var options: Dictionary
var saved_modifier: int
var saved_arena: int
var targets := preload("res://training_targets.gd").new()
var course := preload("res://combat_courses.gd").new()
var section := 0
var point := 0
var ticks := 0
var limit := 0
var retries := 0
var speed := 0.
var kills := 0
var stats := {"airshots":0,"hits":0,"shots":0,"streak":0,"peak":0,"damage":0.}
var longest := 0.
var splits := []
var record: Record
var best := 0.
var previous := []
var finished := false
var stage := -1
var gate: MeshInstance3D
var recalled := false
var leg_start := 0
var message := ""
var message_until := 0
var fault := false

func fire_label() -> String:
	return "Return fire on" if options.get("return_fire",false) else "Passive targets"

func title() -> String:
	return Menu.MAPS[map].to_upper()

func setup(main,index: int,settings: Dictionary):
	game = main
	map = index
	options = settings
	if map:
		record = Record.new(map,options,game.practice_tuning)
		best = record.best
		previous = record.splits
	saved_modifier = game.modifier_id
	saved_arena = game.arena_id
	game.modifier_id = options.get("modifiers",0) if map == 0 else Pilot.Modifier.STANDARD
	game.arena_id = 0
	game.arena.free()
	var a := Arena.new()
	game.arena = a
	a.training_course = map != 0
	a.training_world = map == 0
	# Use the arena palette without loading its multiplayer layout.
	a.arena_id = [0,2,5,6,4,9,1,5,8][map]
	game.add_child(a)
	game.practice_mode = "solo"
	game.configure_pilot(game.pilot)
	var start := Vector3(0,.903,42)
	if map >= 4:
		course.build(a,map-4,options.difficulty)
		start = course.legs[0].start+Vector3.UP*.903
		game.pilot.channels = course.channels
		gate = MeshInstance3D.new()
		var hoop := TorusMesh.new()
		hoop.inner_radius = radius()-.25
		hoop.outer_radius = radius()
		gate.mesh = hoop
		var material := StandardMaterial3D.new()
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		gate.material_override = material
		a.add_child(gate)
	elif map:
		game.pilot.channels = []
		start = Vector3(0,.903,0)
		limit = record.limit
		build_room(a)
		if map==1 and options.drill==5: start.y += 18
	game.roster[1] = game.pilot
	game.pilot.tool_id = 1
	var teams = game.teams
	teams.join(1,game.pilot,"")
	teams.players[1].next = game.inventory.role
	teams.players[1].loadout = game.inventory.loadout.duplicate()
	teams.players[1].range_stats = stats
	teams.players[1].practice_spawn = start
	teams.settings.contact = false
	teams.action(1,"sandbox",{})
	targets.game = game
	if map == 0:
		targets.free_world(options)
	else:
		var count: int = 3 if map>=4 else [0,3,[1,1,3,1,1,5][options.drill],4][map]
		for i in count:
			var role: String = "Operator" if map == 3 else game.inventory.ROLES[i%3]
			targets.add(i+2,role)
		if map>=4: encounter()
		else: drill()
	game.apply_team_state(game.view_for(1))

func build_room(a):
	a.box(Vector3(0,-1,0),Vector3(132,2,132),a.SHADE)
	for i in 16:
		var turn := TAU*i/16.
		var dir := Vector3.BACK.rotated(Vector3.UP,turn)
		a.box(dir*62+Vector3.UP*9,Vector3(25,18,1),a.DARK,true,Vector3.UP*turn)
		a.box(dir*61+Vector3.UP*6,Vector3(24,.35,1),a.ICE,false,Vector3.UP*turn)
		a.box(dir*30+Vector3.UP*.02,Vector3(.16,.04,55),a.WHITE,false,Vector3.UP*turn)
		if map == 3 and i%4==2: a.box(dir*9+Vector3.UP*2,Vector3(6,4,2),a.BLUE,true,Vector3.UP*turn)
	if map == 1:
		a.box(Vector3(0,17,5),Vector3(16,2,14),a.BLUE)
		a.box(Vector3(0,17,-57),Vector3(45,7,1),a.DARK)
		a.label(Vector3(0,17,-56),"AIRSHOT   /   ACADEMY",a.LIME,.025)
		for i in 3:
			a.box(Vector3((i-1)*12,.03,-24-i*12),Vector3(11,.06,3),a.ORANGE,false)
	elif map==2:
		for i in 8:
			var turn := TAU*i/8.
			a.label(Vector3.BACK.rotated(Vector3.UP,turn)*60+Vector3.UP*10,"%03d°"%(i*45),a.WHITE,.04,turn+PI)
	a.finish_practice()

func drill():
	stage = mini(4,int(ticks/720)) if options.drill==0 else options.drill-1
	for id in game.bots: spawn_drill(id)

func spawn_drill(id: int):
	var i := id-2
	var turn := (i*PI*.5 if map==3 else (i+ticks*.017)*2.4)
	var forward := Vector3.FORWARD.rotated(Vector3.UP,turn)
	var base := Vector3.UP*.903
	if map==1:
		base += Vector3((i-1)*12,0,-24-i*12)
		if stage>=2: base.y += 8+i*4
		targets.place(id,4 if stage==2 or (stage>=3 and i%2) else 5,base,Vector3.RIGHT if i%2 else Vector3.LEFT,8.+stage*4,40.)
		targets.paths[id].time = i*.68
		targets.speed = .65+stage*.24
	elif map==2:
		var kind: int = [0,2,1,0,0,3][options.drill]
		targets.place(id,kind,base+forward*(45 if options.drill==3 else 17+i*3),forward.cross(Vector3.UP),6.,100. if options.drill==1 else 20.)
	else:
		targets.place(id,1,base+forward*30,forward.cross(Vector3.UP),9.)

func radius() -> float:
	return [7.,5.5,4.][options.difficulty]

func encounter():
	var leg: Dictionary = course.legs[section]
	point = 0
	leg_start = ticks
	recalled = false
	targets.age = 0
	targets.speed = [.65,1.,1.4][options.difficulty]
	var axis: Vector3 = leg.basis.x
	var forward: Vector3 = -leg.basis.z
	for id in game.bots:
		var i: int = id-2
		var kind: int = [1,2,3,5,4,8][(section+i)%6]
		var base: Vector3 = leg.end+Vector3.UP*.903+axis*(i-1)*6+forward*(i*4-4)
		if i==0 and leg.name in ["Vault","Windows","Ambush","Breach","Tunnel","Siege","Chase","Escape"]:
			base = leg.start+forward*25+axis*3+Vector3.UP*.903
			kind = 9 if leg.name=="Chase" else 2
		elif i==0:
			base = leg.path[0]+Vector3.UP*3
			kind = 4 if section%2 else 5
			if leg.name in ["Slalom","Bridge","Tower","Shaft","Ascent"]:
				base = leg.start+forward*27+Vector3.UP*5
				kind = 4
		if kind==4: base.y += 5
		targets.place(id,kind,base,forward if kind==9 else axis,4.,[20.,40.,65.][options.difficulty])
		if i==2 and leg.name in ["Ambush","Breach","Siege","Chase","Escape","Tower","Hairpin"]:
			# Reserve a defender until the approach is crossed. It still locks the exit.
			var defender: Dictionary = game.teams.players[id]
			defender.body.disabled = true
			defender.alive = false
			targets.paths[id].dead = true
	update_gate()

func remaining() -> int:
	var count := 0
	for id in game.bots:
		if map>=4:
			if not targets.paths[id].eliminated: count += 1
		elif game.teams.players[id].alive: count += 1
	return count

func update_gate():
	var leg: Dictionary = course.legs[section]
	gate.position = leg.path[point]
	var from: Vector3 = leg.start if point==0 else leg.path[point-1]
	gate.look_at(from)
	gate.rotate_object_local(Vector3.RIGHT,PI/2)
	gate.material_override.albedo_color = Arena.ICE if point<leg.path.size()-1 else (Arena.ORANGE if remaining() else Arena.LIME)

func prepare() -> Dictionary:
	if finished: return targets.inputs
	ticks += 1
	var me: Dictionary = game.teams.players[1]
	if map==0:
		if options.ammo:
			me.ammo = game.teams.combat.full_ammo(me.role,me.loadout)
			me.reload = 0
		if options.instant:
			me.armor_cd = 0
			me.sentry_cd = 0
			me.missile = 0
			me.charges = game.teams.combat.BLADE_CHARGES
			me.recharge = 0
			me.guard_meter = game.teams.combat.GUARD_TICKS
			me.redirect = 0
			me.beacon_cd = 0
			me.smoke_cd = 0
			me.mirage_cd = 0
			me.mine_cd = 0
			me.mark_cd = 0
			me.barrier_cd = 0
			me.coins = game.teams.combat.DISC_CAPACITY
			me.disc_cd = 0
			me.recovery = 0
		if options.god: game.pilot.hp = 100
	if map==1 and not options.drill and stage!=mini(4,int(ticks/720)): drill()
	if map==2 and options.drill==5: targets.speed = 1.+2.*ticks/limit
	if map>=4: fault = course.animate(section,ticks/60.,game.pilot.position)
	var level: int = maxi(1,options.difficulty) if map>=4 and options.get("return_fire",false) else 0
	var wave := 0
	if map==3:
		level = options.difficulty+1
		wave = int(ticks/600)
	targets.prepare(level,wave)
	return targets.inputs

func observe(start: Vector3):
	if finished: return
	var me: Dictionary = game.teams.players[1]
	speed = maxf(speed,game.pilot.velocity.length())
	for id in targets.paths:
		var path: Dictionary = targets.paths[id]
		var p: Dictionary = game.teams.players[id]
		if not p.alive and not path.dead:
			if p.attacker==1:
				path.eliminated = true
				kills += 1
				longest = maxf(longest,game.pilot.position.distance_to(p.body.position))
			elif map>=4:
				game.teams._spawn(p)
				p.body.hp = path.health
				continue
			path.dead = true
			if map>=4: p.respawn = 0
			elif map: p.respawn = 35
		if map in [1,2,3] and (p.respawn==1 or (map==2 and options.drill==4 and path.time>1.1)): spawn_drill(id)
	if map==0 and options.god:
		if not me.alive: game.teams._spawn(me)
		game.pilot.hp = 100
	if map>=4:
		advance(start,me)
	elif map and (ticks>=limit or (map==3 and not me.alive)):
		finish()

func advance(start: Vector3,me: Dictionary):
	var leg: Dictionary = course.legs[section]
	var p: Vector3 = game.pilot.position
	if fault or not me.alive or p.y<minf(leg.start.y,leg.end.y)-29 or p.distance_to(leg.start)>155:
		retries += 1
		var interval: int = [1,2,4][options.difficulty] if options.scored else 1
		section -= section%interval
		splits.resize(section)
		leg = course.legs[section]
		me.practice_spawn = leg.start+Vector3.UP*.903
		game.teams._spawn(me)
		game.yaw = leg.basis.get_euler().y
		game.pitch = -.05
		game.equip(me.role)
		encounter()
		return
	var exit_gate: bool = point==leg.path.size()-1
	var missed := remaining()
	if exit_gate:
		gate.material_override.albedo_color = Arena.ORANGE if missed else Arena.LIME
		if missed and not recalled and p.distance_to(gate.position)<13:
			recalled = true
			for id in game.bots:
				var path: Dictionary = targets.paths[id]
				path.base = leg.end+Vector3.UP*.903+leg.basis.x*(id-3)*5-leg.basis.z*5
				path.kind = 0
				path.last = path.base
			return
		if missed: return
	var nearest := Geometry3D.get_closest_point_to_segment(gate.position,start,p)
	if nearest.distance_to(gate.position)>radius(): return
	game.sounds.play("gate")
	point += 1
	if not exit_gate:
		for id in game.bots:
			var path: Dictionary = targets.paths[id]
			if path.dead and not path.eliminated: targets.place(id,path.kind,path.base,path.axis,path.span,path.health)
		update_gate()
		return
	splits.append(ticks)
	message = "Split %.2f s"%((ticks-leg_start)/60.)
	if section<previous.size(): message += "    PB  %+.2f s"%((ticks-previous[section])/60.)
	message_until = ticks+150
	section += 1
	if section==course.legs.size(): finish()
	else: encounter()

func finish():
	if finished: return
	finished = true
	if map >= 4 or (map == 3 and ticks >= limit): game.sounds.speak("objective",3)
	var value := ticks/60. if map>=3 else float(kills)
	var improved := value>0 and (not best or (value<best if map>=4 else value>best))
	var accuracy := "%d/%d (%d%%)"%[stats.hits,stats.shots,roundi(100.*stats.hits/stats.shots)] if stats.shots else "No shots"
	var summary := "Time   %.2f s      Kills   %d      Hits   %s      Airshots   %d\n"%[ticks/60.,kills,accuracy,stats.airshots]
	summary += "Peak   %.1f m/s      Retries   %d      Damage   %d      Longest kill   %.1f m\n"%[speed,retries,stats.damage,longest]
	if map>=4:
		var pace := value/section
		var medal := "Platinum" if pace<7 else ("Gold" if pace<12 else ("Silver" if pace<20 else "Bronze"))
		summary += "\n"+Menu.DIFFICULTIES[options.difficulty]+"    /    "+fire_label()+"    /    "+medal+("    /    Flawless" if retries==0 else "")+"\n"
		for i in splits.size():
			summary += "%02d   %.2f s     "%[i+1,(splits[i]-(splits[i-1] if i else 0))/60.]
			if i%4==3: summary += "\n"
	elif map==1: summary += "Best airshot streak   %d"%stats.peak
	elif map==3: summary += "Survived" if ticks>=limit else "Eliminated"
	if options.scored:
		summary += "\nPrevious best    /    All classes    /    "+record.best_text()
		if not record.readable:
			summary += "     /     Records unreadable. Score not saved."
		elif improved:
			summary += "     /     New record" if record.save(value,splits) else "     /     Save failed. Run again to retry."
	else: summary += "\nPractice    /    Unranked"
	game.training_menu.call_deferred(summary)

func target_detail() -> String:
	return "%d active targets    /    Kills  %d    /    Airshots  %d"%[remaining(),kills,stats.airshots]

func field_hint(size: Vector2) -> Dictionary:
	if map or game.bots.is_empty() or (not kills and ticks < 300): return {}
	if game.pilot.position.z >= 136: return {}
	var camera: Camera3D = game.camera
	var point := Vector3(0,22,136)
	var local := camera.to_local(point)
	var right := local.x >= 0
	var at := Vector2(size.x-134 if right else 134.,size.y*.53)
	if camera.is_position_in_frustum(point):
		var screen := camera.unproject_position(point)
		if screen.x >= 135 and screen.x <= size.x-135:
			screen.y = clampf(screen.y,126.,size.y-150.)
			if screen.x < 345: screen.y = maxf(screen.y,344.)
			return {"at":screen,"text":"Target field    /    %d m"%roundi(camera.position.distance_to(point))}
	return {"at":at,"text":"Turn right    >    Target field" if right else "Turn left    <    Target field"}

func draw_guide(hud):
	var x: float = hud.size.x*.5
	var header := title()
	var detail := "%d targets    /    %d kills    /    %d airshots"%[remaining(),kills,stats.airshots]
	if map>=4 and not finished:
		var leg: Dictionary = course.legs[section]
		header += "    %02d / %02d    %s    %.2f s"%[section+1,course.legs.size(),leg.name,ticks/60.]
		detail = "%s   /   %d of 3   /   "%[fire_label(),3-remaining()]
		detail += "Pass cyan gate" if point<leg.path.size()-1 else ("Clear targets" if remaining() else "Cross exit")
		if best and ticks>=message_until: detail += "     PB %.2f s"%best
		if ticks<message_until: detail += "     "+message
		var distance: float = game.pilot.position.distance_to(gate.position)
		detail += "    /    %d m"%distance
		if game.pilot.tethered:
			var length: float = game.pilot.rope_length
			detail += "    /    Line %.1f m"%length
			var minimum := Pilot.Utility.MIN_LENGTH
			if length <= minimum: detail += "  ·  Rehook"
			elif length < minimum + Pilot.Utility.REEL_EASE_DISTANCE: detail += "  ·  Easing"
		if not game.camera.is_position_in_frustum(gate.position):
			hud.marker(gate.position,gate.material_override.albedo_color,"%dm"%distance)
		if point==leg.path.size()-1:
			for id in game.bots:
				var p: Dictionary = game.teams.players[id]
				if p.alive and not game.camera.is_position_in_frustum(p.body.position):
					hud.marker(p.body.position,Arena.ORANGE,"#%d"%(id-1))
	elif map:
		header += "    %.1f s"%((limit-ticks)/60.)
		if map==1: detail += "    /    "+Menu.DRILLS[1][stage+1]
		if map==3: detail = "Survive    /    Wave %d"%(1+int(ticks/600))
	else:
		detail = target_detail()
		var cue := field_hint(hud.size)
		if cue: hud.caption(cue.at,cue.text,Arena.ICE,14)
	var gun: Dictionary = game.teams.combat._owned(game.teams.players[1],"Sentry")
	if gun and not game.pilot.controlling_rocket() and not game.camera.is_position_in_frustum(gun.position):
		hud.marker(gun.position,Arena.ICE,"Sentry %d m"%roundi(game.pilot.position.distance_to(gun.position)))
	hud.caption(Vector2(x,39),header,Arena.LIME,19)
	hud.caption(Vector2(x,75),detail,Arena.WHITE)
