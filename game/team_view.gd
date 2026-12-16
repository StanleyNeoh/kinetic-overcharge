extends Node

const Suit = preload("res://flight_suit.gd")
const PREFS = "user://comfort.cfg"
const DEFAULTS = {"fov":78,"steady":true,"level":true,"dim":false,"numbers":false,
	"minimal":false,"wind":50,"cues":80,"reduced":false}
var options := DEFAULTS.duplicate()
var game
var sheet := preload("res://flight_panel.gd").new()
var open := false
var suits := {}
var clouds := []
var orbs := []
var haze := MeshInstance3D.new()
var marker := 0.0
var injury := 0.0
var thrust := 0.0
var impulse := 0.0
var last := {}
var last_ground := false
var drop := 0.0
var shot_delay := 0.0
const MELEE_RECOVERY := preload("res://team_combat.gd").MELEE_TICKS * preload("res://pilot.gd").DT
var melee_delay := 0.0
var active := false
var aim_latched := false
var emitter := preload("res://flight_emitter.gd").new()
var legs := preload("res://flight_legs.gd").new()
var follow_slot := 0
var cycle := false
var timed := Node3D.new()
const Billow = preload("res://billow.gd")
var banks := Node3D.new()
var climate := -1
var fx := preload("res://flight_fx.gd").new()

func setup(main):
	game = main
	game.hud.add_child(sheet)
	sheet.setup(self)
	add_child(timed)
	add_child(banks)
	add_child(fx)
	haze.mesh = QuadMesh.new()
	haze.mesh.size = Vector2(2,2)
	haze.material_override = ShaderMaterial.new()
	haze.material_override.shader = preload("res://haze.gdshader")
	haze.material_override.render_priority = 120
	haze.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	haze.extra_cull_margin = 100
	haze.hide()
	game.camera.add_child(haze)
	game.camera.add_child(emitter)
	add_child(legs)
	var cfg := ConfigFile.new()
	if cfg.load(PREFS) == OK:
		for key in DEFAULTS:
			var value = cfg.get_value("comfort",key,DEFAULTS[key])
			if typeof(value) == typeof(DEFAULTS[key]): options[key] = value
		options.fov = clampi(options.fov,60,110)
		options.wind = clampi(options.wind,0,100)
		options.cues = clampi(options.cues,0,100)
	apply()

func apply():
	game.camera.fov = options.fov
	game.sounds.wind_gain = options.wind/100.0
	game.sounds.cue_gain = options.cues/100.0

func persist():
	apply()
	var cfg := ConfigFile.new()
	for key in options: cfg.set_value("comfort",key,options[key])
	if cfg.save(PREFS) != OK: game.tell("Comfort settings could not be saved")

func toggle_fov():
	options.fov = 95 if options.fov == 78 else 78
	persist()

func toggle():
	if game.bindings.visible or game.pad_keyboard.visible: return
	open = not open
	game.show_menu(false)
	if open:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		sheet.show_sheet()
	else:
		sheet.hide()
	game.hud.queue_redraw()

func clear():
	fx.reset()
	if open: toggle()
	for model in suits.values(): model.queue_free()
	for node in clouds + orbs + timed.get_children(): node.queue_free()
	suits.clear()
	orbs.clear()
	clouds.clear()
	haze.hide()
	emitter.hide()
	emitter.kick = 0
	melee_delay = 0
	shot_delay = 0
	thrust = 0
	follow_slot = 0
	cycle = false
	last.clear()
	marker = 0
	injury = 0
	active = false

var fire_held := false

func select_slot(slot: int):
	if game.pilot.utility_only: slot = 3
	game.equipped_slot = slot
	aim_latched = false
	fire_held = false
	if active and slot != 3:
		game.team_action("slot_%d" % slot)

func melee_cooldown() -> float:
	return maxf(melee_delay,game.team_state.get("me",{}).get("melee_cd",0))

func strike():
	var state: Dictionary = game.team_state
	if state.get("active",false):
		var mine: Dictionary = state.players.get(multiplayer.get_unique_id(),{})
		if not mine.get("alive",false) or state.phase in ["result","break"]: return
		if melee_cooldown() > 0: return
		game.team_action("melee")
	elif not game.solo or melee_delay > 0:
		return
	melee_delay = MELEE_RECOVERY

func _input(event: InputEvent):
	if event.is_action_released("fire"): fire_held = false
	if game == null: return
	if open:
		if event.is_action_pressed("ui_cancel"):
			get_viewport().set_input_as_handled()
			toggle()
		return
	if game.practice_mode and game.teams.phase == "result": return
	if game.menu or not event.is_pressed() or event.is_echo(): return
	for slot in range(1,4):
		if event.is_action_pressed("slot_%d" % slot):
			select_slot(slot)
			return
	if event is InputEventMouseButton and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		var step := 1 if event.button_index == MOUSE_BUTTON_WHEEL_DOWN else -1
		select_slot(wrapi(game.equipped_slot + step,1,4))
		return
	if event.is_action_pressed("fire") and follow_slot:
		cycle = true
		return
	if game.equipped_slot == 3:
		if event.is_action_pressed("ability"):
			get_viewport().set_input_as_handled()
			strike()
		return
	if event.is_action_pressed("aim") and game.bindings.toggle_aim:
		aim_latched = not aim_latched
	if not active: return
	var action := ""
	if event.is_action_pressed("ability"): action = "ability"
	elif event.is_action_pressed("reload") or event.is_action_pressed("reset") and game.bindings.using_pad: action = "reload"
	elif event.is_action_pressed("fire"):
		action = "fire"
		fire_held = true
	elif event.is_action_pressed("rear_blast"): action = "ability1"
	elif event.is_action_pressed("forward_blast"): action = "ability2"
	elif event.is_action_pressed("practice"): action = "practice"
	if action != "":
		get_viewport().set_input_as_handled()
		game.team_action(action)
		if action=="fire": shot_delay = 0.1

func _process(dt: float):
	if game == null or game.dedicated: return
	if fx.active:
		var key: int = game.arena_id*2 + int(options.dim or options.reduced)
		if climate != key:
			climate = key
			Billow.atmosphere(banks,game.arena_id,options.dim or options.reduced)
			haze.material_override.set_shader_parameter("field",Billow.field)
	refresh(dt)
	fx.finish(dt)

func refresh(dt: float):
	if open: sheet.refresh()
	var state: Dictionary = game.team_state
	var pilot = game.pilot
	var speed: float = pilot.velocity.length()
	var paused: bool = game.menu or open
	var roster: Dictionary = state.get("players",{})
	legs.visible = not paused and not follow_slot and (
		not state.get("active",false) or roster.get(multiplayer.get_unique_id(),{}).get("alive",false))
	if legs.visible:
		legs.paint(game.active_role)
		legs.present(dt,pilot,game.camera.position,game.yaw)
	melee_delay = maxf(0,melee_delay-dt)
	game.sounds.flight(0 if paused else speed,pilot.deployed)
	if pilot.ground and not last_ground and drop > 3.0:
		game.sounds.play("landing")
		impulse = 0.12
	last_ground = pilot.ground
	drop = -pilot.velocity.y
	thrust = maxf(0,thrust-dt*4)
	impulse = maxf(0,impulse-dt)
	game.camera.v_offset = 0 if options.steady or options.reduced else 0.18*impulse*sin(impulse*41)
	game.camera.rotation.z = 0 if options.level else pilot.wall.dot(game.camera.basis.x)*0.055
	if active and not state.get("active",false):
		var keep_open := open
		clear()
		if keep_open: toggle()
	active = state.get("active",false)
	var utility: bool = game.equipped_slot == 3
	if paused or utility or follow_slot:
		aim_latched = false
		fire_held = false
	var aiming: bool = not utility and not follow_slot and not paused and (aim_latched if game.bindings.toggle_aim else Input.is_action_pressed("aim"))
	game.camera.fov = lerpf(game.camera.fov,options.fov*(0.69 if aiming else 1.0),1-exp(-25*dt))
	if not active:
		emitter.visible = not paused and not options.minimal
		if emitter.visible:
			present_emitter(dt,{})
		return
	var id := multiplayer.get_unique_id()
	if not id in state.players: return
	var mine: Dictionary = state.players[id]
	var info: Dictionary = state.me
	if info.is_empty(): return
	observe(state.players,mine)
	emitter.visible = mine.alive and not paused and not options.minimal and info.blind <= 0
	if emitter.visible: present_emitter(dt,info)
	shot_delay -= dt
	if state.phase != "result" and fire_held and not utility and not paused and Input.is_action_pressed("fire") and shot_delay<=0 and mine.alive and info.cooldown<=0 and info.reload<=0 and info.ammo>0:
		game.team_action("fire")
		shot_delay = 0.1
	marker = maxf(0,marker-dt)
	injury = maxf(0,injury-dt)
	if not last.is_empty():
		if info.hit_seq > last.hit_seq:
			game.sounds.play(info.hit)
			marker = 0.46
		if info.incoming_seq > last.incoming_seq:
			game.sounds.play("PROTECTED" if info.received=="PROTECTED" else "impact")
			injury = 0.85
		if info.warning and last.warning != info.warning: game.sounds.play("alert")
		if info.ammo < last.ammo and last.slot == info.slot: game.sounds.play("fire")
		if mine.armor > last.armor: game.sounds.play("armor")
	last = {"hit_seq":info.hit_seq,"incoming_seq":info.incoming_seq,"warning":info.warning,
		"ammo":info.ammo,"slot":info.slot,"armor":mine.armor,"pulse_seq":mine.pulse_seq}
	for key in suits.keys():
		if key not in state.players or not state.players[key].online:
			fx.seen.erase(key)
			suits[key].queue_free()
			suits.erase(key)
	for key in state.players:
		var p = state.players[key]
		if p.online: fx.combat(key,p,key==id,key in info.obscured)
		if key==id or not p.online: continue
		if key in suits and (suits[key].role!=p.role or suits[key].team!=p.team):
			suits[key].queue_free()
			suits.erase(key)
		if not key in suits:
			var model := Suit.new(p)
			add_child(model)
			suits[key] = model
		var suit: Suit = suits[key]
		suit.visible = p.alive and p.slot_id != follow_slot
		suit.pose(p,dt,not options.reduced and key not in info.obscured,options.dim)
		if p.pulse_seq > suit.pulse_seq:
			suit.pulse_seq = p.pulse_seq
			suit.flare = 0.15
			pulse(p.pulse_origin,Suit.COLORS[p.team])
		if p.redirect_seq > suit.redirect_seq:
			suit.redirect_seq = p.redirect_seq
			if not options.reduced and key not in info.obscured: trail(p.position,p.velocity)
	volumes(clouds,state.clouds,mine.team,true)
	volumes(orbs,state.orbs,mine.team,false)
	haze.visible = info.blind>0
	if haze.visible: haze.material_override.set_shader_parameter("amount",clampf(info.blind,0,1))

func sphere(radius: float, tint: Color) -> MeshInstance3D:
	var ball := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius*2
	ball.mesh = mesh
	var paint := StandardMaterial3D.new()
	paint.albedo_color = tint
	paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ball.material_override = paint
	ball.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return ball

func volumes(models: Array, state: Array, team: int, cloud: bool):
	if not fx.active: return
	while models.size()>state.size(): models.pop_back().queue_free()
	for i in state.size():
		var item = state[i]
		if i>=models.size():
			var ball := Billow.new() if cloud else sphere(1,Color.WHITE)
			add_child(ball)
			models.append(ball)
		var model = models[i]
		model.position = item.position
		var color: Color = Suit.COLORS[item.team]
		if cloud:
			model.scale = Vector3.ONE*item.radius
			if item.team == team:
				model.configure(Color("b3ccff"),.36,.08)
			else:
				# The outer, low-density fringe extends around the gameplay radius.
				model.scale *= 1.17
				model.configure(Color("484b70"),12.,.08,true)
		else:
			model.scale = Vector3.ONE*0.19
			model.material_override.albedo_color = color
			fx.exhaust(item.position,item.velocity,fx.TINT.get(item.kind,fx.ICE))

func present_emitter(dt: float, info: Dictionary):
	var pilot = game.pilot
	if game.equipped_slot == 3:
		var hook: bool = game.using_grapple()
		info = {"slot":3 if hook else 2,"reload":0 if hook else pilot.tool_reload,
			"strike_time":MELEE_RECOVERY-melee_delay,
			"ammo":1 if hook else pilot.tool_ammo,"capacity":1 if hook else pilot.TOOL_CAPACITY}
	emitter.present(dt,info,options,game.camera.fov,boost_color(),pilot.hp if pilot.boost_cost else INF,pilot.velocity,game.equipped_slot)

func front_boost() -> bool:
	return game.front_boost() if game.has_method("front_boost") else game.pilot.forward_blast

func boost_color() -> Color:
	return Color("ffac54") if front_boost() else Color("6dfbff")

func pulse(at: Vector3, color: Color, own := false):
	if own:
		impulse = 0.16
		emitter.kick = 1
		thrust = 1
	else:
		game.sounds.remote_pulse(at)
	if DisplayServer.get_name() == "headless": return
	if timed.get_child_count() >= 32: return
	var blast := preload("res://pulse_burst.gd").new(color,options.dim,options.reduced)
	timed.add_child(blast)
	blast.global_position = at
	if not options.reduced and timed.get_child_count() <= 5 and game.camera.position.distance_squared_to(at)<6400:
		var vapour := Billow.new()
		blast.add_child(vapour)
		vapour.configure(color.lerp(Color("b2c3d5"),.75),.65,.31)
		vapour.scale = Vector3.ONE*.6
		var tween := vapour.create_tween().set_parallel()
		tween.tween_property(vapour,"scale",Vector3(3.2,2.4,3.2),.63).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_property(vapour,"position",Vector3.UP*.8,.63)
		tween.tween_property(vapour.material_override,"shader_parameter/density",0.,.63)

func trail(at: Vector3, velocity: Vector3):
	if not fx.active or velocity.is_zero_approx() or timed.get_child_count() >= 26: return
	for i in 6:
		var mote := sphere(0.12,Color("c699ff"))
		timed.add_child(mote)
		mote.position = at-velocity.normalized()*i*0.52
		var tween := mote.create_tween()
		tween.tween_property(mote,"scale",Vector3.ONE*0.02,0.42-i*0.05)
		tween.tween_callback(mote.queue_free)

func observe(players: Dictionary, mine: Dictionary):
	if mine.alive:
		if follow_slot: restore_camera()
		follow_slot = 0
		cycle = false
		return
	var available := {}
	for p in players.values():
		if p.team == mine.team and p.online and p.alive:
			available[p.slot_id] = p
	if available.is_empty():
		if follow_slot: restore_camera()
		follow_slot = 0
	else:
		var slots := available.keys()
		slots.sort()
		if cycle or not available.has(follow_slot):
			follow_slot = slots[(slots.find(follow_slot)+1)%slots.size()]
		var target: Dictionary = available[follow_slot]
		game.camera.position = target.position + Vector3.UP*(0.15 if target.slide else 0.6)
		game.camera.rotation = Vector3(target.get("pitch",-0.16),target.yaw,0)
	cycle = false

func restore_camera():
	game.camera.position = game.pilot.position + Vector3.UP*(0.15 if game.pilot.slide else 0.6)
	game.camera.rotation = Vector3(game.pitch,game.yaw,0)
