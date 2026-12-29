extends Node

const Combat = preload("res://team_combat.gd")
const PROJECTILE_RADIUS = Combat.PROJECTILE_RADIUS
const Suit = preload("res://flight_suit.gd")
const PREFS = "user://comfort.cfg"
const DEFAULTS = {"scope":4,"fov":78,"steady":true,"dim":false,"numbers":true,
	"master":100,"voice":100,"pilots":80,"music":40,"weapon":true,"minimal":false,"wind":50,"cues":80,"reduced":false}
var preview := false
var options := DEFAULTS.duplicate()
var game
var sheet := preload("res://flight_panel.gd").new()
var open := false
var suits := {}
var hill_ring: MeshInstance3D
var flags := []
var capture_zones := []
var flag_holders := [0,0]
var flag_returns := [0.,0.]
var clouds := []
var beacons := []
var orbs := []
# Active models follow snapshot order. Storage follows model type, so a
# disappearing coin never invalidates the grenades or mines behind it.
var round_pools := {"Mine":[],"Grenade":[],"Disc":[],"Missile":[],"Ball":[]}
var round_counts := {}
var floor_mine_basis := Basis(Vector3.BACK,PI*.5)*Basis.from_scale(Vector3(.65,1.75,1.75))
var domes := []
var dome_mesh: SphereMesh
var displayed_domes := PackedVector4Array()
var haze := MeshInstance3D.new()
var flash := preload("res://flash_view.gd").new()
const Damage = Combat.Damage
var popups := []
var last_damage := 0
const DEATH_FEED_LIMIT := 4
const DEATH_FEED_SECONDS := 5.
var death_feed: Array[Dictionary] = []
var charge_action: StringName = &""
var guarding := false
var decoys := {}
var marker := 0.0
var injury := 0.0
var thrust := 0.0
var impulse := 0.0
var last := {}
var last_ground := false
var drop := 0.0
const MELEE_RECOVERY := preload("res://team_combat.gd").MELEE_TICKS * preload("res://pilot.gd").DT
var melee_delay := 0.0
var active := false
var aim_latched := false
var scoped := false
var emitter := preload("res://flight_emitter.gd").new()
var legs := preload("res://flight_legs.gd").new()
var follow_slot := 0
var cycle := false

var timed := Node3D.new()
const Graphics = preload("res://graphics.gd")
const Billow = preload("res://billow.gd")
const Beacon = preload("res://beacon_view.gd")
const Assets = preload("res://assets.gd")
var banks := Node3D.new()
var post := MeshInstance3D.new()
var filter := ShaderMaterial.new()
var aiming_weapon := false
var climate := -1
var combat_effects_ready := false
var fx := preload("res://flight_fx.gd").new()

func look_scale() -> float:
	if active and game.equipped_slot == 1 and aiming_weapon and game.team_state.get("me",{}).get("weapon") == "Marksman rifle": return .56
	return 0.75 / options.scope if scoped else 1.0

func setup(main):
	game = main
	# Cover the world and radar even when chat or a menu opens above the flash.
	game.hud.radar.add_sibling(flash)
	game.hud.add_child(sheet)
	sheet.setup(self)
	add_child(timed)
	add_child(banks)
	add_child(fx)
	fx.gunshot.connect(game.sounds.gunshot)
	fx.ability_cue.connect(game.sounds.ability)
	fx.ability_cue.connect(func(kind, _at, own):
		if own and kind == "Launch" and game.equipped_slot == 1: emitter.kick = 1.)
	fx.explosion.connect(func(at: Vector3, kind: String):
		if kind == "Hammer": game.sounds.ability("hammer-impact",at,false)
		pulse(at,fx.TINT.get(kind,fx.ICE),false,preload("res://team_combat.gd").BLAST_RADIUS[kind]))
	haze.mesh = QuadMesh.new()
	haze.mesh.size = Vector2(2,2)
	haze.material_override = ShaderMaterial.new()
	haze.material_override.shader = preload("res://haze.gdshader")
	haze.material_override.render_priority = 120
	haze.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	haze.extra_cull_margin = 100
	haze.hide()
	game.camera.add_child(haze)
	post.mesh = QuadMesh.new()
	post.mesh.size = Vector2(2,2)
	post.extra_cull_margin = 10
	post.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	filter.render_priority = -120
	post.material_override = filter
	game.camera.add_child(post)
	Graphics.profile.changed.connect(update_ink)
	update_ink()
	game.camera.add_child(emitter)
	add_child(legs)
	var cfg := ConfigFile.new()
	if cfg.load(PREFS) == OK:
		for key in DEFAULTS:
			var value = cfg.get_value("comfort",key,DEFAULTS[key])
			if typeof(value) == typeof(DEFAULTS[key]): options[key] = value
		options.fov = clampi(options.fov,60,110)
		options.scope = clampi(options.scope,2,10)
		for key in ["master","voice","wind","cues","music","pilots"]:
			options[key] = clampi(options[key],0,100)
	apply()

# Draw once with the arena's actual lighting and render settings. A separate
# viewport can leave shader variants to compile on the first shot.
func warm_combat_effects():
	combat_effects_ready = true
	var stage := Node3D.new()
	game.camera.add_child(stage)
	stage.position.z = 8.
	fx.warm_batches(stage)
	stage.add_child(Beacon.new())
	# A scan can also reveal a pilot in the open or behind cover.
	for shader in [preload("res://beacon_outline.gdshader"),preload("res://rim.gdshader")]:
		var sample := MeshInstance3D.new()
		sample.mesh = fx.pellets.mesh
		sample.material_override = ShaderMaterial.new()
		sample.material_override.shader = shader
		stage.add_child(sample)
	# Submit the samples for rendering but keep all vertices behind the camera.
	for part in stage.find_children("*","GeometryInstance3D",true,false):
		part.extra_cull_margin = 14.
		part.ignore_occlusion_culling = true
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	RenderingServer.frame_post_draw.connect(stage.queue_free,CONNECT_ONE_SHOT)

func apply():
	update_ink()
	if not scoped: game.camera.fov = field_of_view()
	AudioServer.set_bus_mute(0,options.master == 0)
	AudioServer.set_bus_volume_db(0,linear_to_db(maxf(.0001,pow(options.master/100.,2))))
	game.chat.voice_gain = pow(options.voice/100.,2)
	game.sounds.wind_gain = options.wind/100.0
	game.sounds.cue_gain = options.cues/100.0
	game.sounds.pilot_gain = options.pilots/100.0
	game.sounds.music_gain = options.music/100.0

func persist():
	apply()
	var cfg := ConfigFile.new()
	for key in options: cfg.set_value("comfort",key,options[key])
	if cfg.save(PREFS) != OK: game.tell("Comfort settings could not be saved")

func toggle_fov():
	preview = not preview
	apply()

func field_of_view() -> float:
	if preview: return 95. if options.fov != 95 else 78.
	return options.fov

func toggle():
	if game.bindings.visible or game.pad_keyboard.visible: return
	open = not open
	game.show_menu(false)
	if open:
		sheet.show_sheet()
	else:
		sheet.hide()
	game.hud.queue_redraw()

func clear():
	game.sounds.reset_pilot()
	sheet.start_pending_until = 0
	for flag in flags: flag.queue_free()
	flags.clear()
	for zone in capture_zones: zone.queue_free()
	capture_zones.clear()
	flag_holders.fill(0)
	flag_returns.fill(0.)
	popups.clear()
	last_damage = 0
	death_feed.clear()
	charge_action = &""
	guarding = false
	for model in decoys.values(): model.queue_free()
	decoys.clear()
	scoped = false
	fx.reset()
	if open: toggle()
	for model in suits.values(): model.queue_free()
	if imprint_suit: imprint_suit.hide()
	for node in domes + clouds + timed.get_children(): node.queue_free()
	for pool in round_pools.values():
		for model in pool: model.queue_free()
		pool.clear()
	round_counts.clear()
	for beacon in beacons: beacon.hide()
	suits.clear()
	orbs.clear()
	domes.clear()
	displayed_domes = PackedVector4Array()
	clouds.clear()
	haze.hide()
	flash.clear()
	emitter.hide()
	emitter.kick = 0
	melee_delay = 0
	fire_held = false
	thrust = 0
	follow_slot = 0
	cycle = false
	last.clear()
	marker = 0
	injury = 0
	active = false

var fire_held := false

func _notification(what: int):
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		fire_held = false

func mirage() -> bool:
	return active and game.equipped_slot == 2 and game.team_state.get("me",{}).get("weapon") == "Mirage"

func launcher() -> bool:
	return active and game.equipped_slot == 1 and game.team_state.get("me",{}).get("weapon","") == "Rocket launcher"

func katana() -> bool:
	return active and game.equipped_slot == 1 and game.team_state.get("me",{}).get("weapon","") == "Katana"

func twin_fang() -> bool:
	return active and game.equipped_slot == 1 and game.team_state.get("me",{}).get("weapon","") == "Twin Fang"

func cancel_charge():
	if guarding:
		guarding = false
		game.team_action("unguard")
	if charge_action != &"":
		charge_action = &""
		game.team_action("cancel_charge")

func rebuilding_minigun() -> bool:
	var info: Dictionary = game.team_state.get("me",{})
	return info.get("weapon","") in ["Rocket launcher","Demolisher"] and not info.get("cannon",false) and info.get("cd2",0.) > 0.

func select_slot(slot: int):
	if game.pilot.hammer or (slot == 2 and rebuilding_minigun()): return
	cancel_charge()
	game.equipped_slot = slot
	aim_latched = false
	fire_held = false
	if active and slot != 3:
		game.team_action("slot_%d" % slot)

func melee_cooldown() -> float:
	return maxf(melee_delay,game.team_state.get("me",{}).get("melee_cd",0))

func strike():
	if not game.solo and not game.connected: return
	var state: Dictionary = game.team_state
	if active:
		var mine: Dictionary = state.players.get(multiplayer.get_unique_id(),{})
		if not mine.get("alive",false) or state.phase in ["result","break"]: return
		if melee_cooldown() > 0: return
		game.team_action("melee")
	elif not game.solo or melee_delay > 0:
		return
	melee_delay = MELEE_RECOVERY

func revolver() -> bool:
	return active and game.equipped_slot == 2 and game.team_state.get("me",{}).get("weapon","") == "Revolver"

func overcharged() -> bool:
	return active and game.pilot.armored

func _input(event: InputEvent):
	if game == null: return
	if event.is_action_released("fire"): fire_held = false
	if game.panel.selector.visible or game.chat.editing: return
	if game.chat.choosing_call(event): return
	if game.mouse_free and event is InputEventMouse: return
	if game.spectating and not game.menu and not open:
		if event.is_action_pressed("fire"): cycle = true
		return
	if guarding and event.is_action_released("aim"):
		guarding = false
		game.team_action("unguard")
		return
	if charge_action != &"" and event.is_action_released(charge_action):
		charge_action = &""
		game.team_action("cancel_charge" if game.menu or open else "release_charge")
		return
	if open:
		if event.is_action_pressed("ui_cancel"):
			get_viewport().set_input_as_handled()
			toggle()
		return
	if game.practice_mode and game.teams.phase == "result": return
	if game.menu or game.pilot.controlling_rocket() or not event.is_pressed() or event.is_echo(): return
	if game.pilot.hammer:
		if event.is_action_pressed("ability"):
			get_viewport().set_input_as_handled()
			game.team_action("throw_hammer")
		elif event.is_action_pressed("aim"):
			get_viewport().set_input_as_handled()
			game.team_action("super_jump")
		elif event.is_action_pressed("fire"):
			get_viewport().set_input_as_handled()
			game.team_action("fire")
		return
	for slot in range(1,4):
		if event.is_action_pressed("slot_%d" % slot):
			select_slot(slot)
			return
	if event is InputEventMouseButton and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		var step := 1 if event.button_index == MOUSE_BUTTON_WHEEL_DOWN else -1
		if scoped:
			options.scope = clampi(options.scope-step,2,10)
			persist()
		else:
			var next := wrapi(game.equipped_slot + step,1,4)
			if next == 2 and rebuilding_minigun(): next += step
			select_slot(next)
		return
	if event.is_action_pressed("fire") and follow_slot:
		cycle = true
		return
	if overcharged():
		if event.is_action_pressed("ability"):
			get_viewport().set_input_as_handled()
			game.team_action("ability")
			return
		if game.equipped_slot != 3 and event.is_action_pressed("aim"):
			get_viewport().set_input_as_handled()
			return
	if game.equipped_slot == 3:
		if event.is_action_pressed("ability"):
			get_viewport().set_input_as_handled()
			strike()
		return
	if launcher() and event.is_action_pressed("aim"):
		get_viewport().set_input_as_handled()
		return
	if twin_fang():
		if event.is_action_pressed("reload"): return
		if event.is_action_pressed("aim"):
			get_viewport().set_input_as_handled()
			game.team_action("catch")
			return
		if event.is_action_pressed("ability"):
			get_viewport().set_input_as_handled()
			game.team_action("ability",{"x":roundi(Input.get_axis("left","right")*100.)})
			return
	if katana():
		if event.is_action_pressed("aim"):
			cancel_charge()
			guarding = true
			game.team_action("guard")
			return
		if event.is_action_pressed("reload"):
			return
	if mirage() and event.is_action_pressed("aim"):
		get_viewport().set_input_as_handled()
		if game.team_state.me.clone: game.team_action("body_switch")
		return
	if revolver() and event.is_action_pressed("aim"):
		get_viewport().set_input_as_handled()
		if game.team_state.me.skin == "Frontier":
			charge_action = &"aim"
			game.team_action("charge")
		else:
			var move := Input.get_vector("left","right","forward","back")
			game.team_action("sidearm_alt",{"x":roundi(move.x*100),"y":roundi(move.y*100)})
		return
	if event.is_action_pressed("aim") and game.bindings.toggle_aim:
		aim_latched = not aim_latched
	if not active: return
	var action := ""
	if event.is_action_pressed("fire") and charge_action == &"aim": return
	if event.is_action_pressed("fire") and game.team_state.me.weapon in ["Katana","Shotgun","Rocket launcher"]:
		if guarding: return
		action = "charge"
		charge_action = &"fire"
		fire_held = false
	elif event.is_action_pressed("ability"):
		if game.equipped_slot == 1 and game.team_state.me.weapon == "Demolisher":
			charge_action = &"ability"
			action = "charge"
		else: action = "ability"
	elif event.is_action_pressed("reload") or event.is_action_pressed("reset") and game.bindings.using_pad: action = "reload"
	elif event.is_action_pressed("fire"):
		action = "fire"
		fire_held = true
	elif event.is_action_pressed("practice"): action = "practice"
	if action != "":
		if action in ["fire","reload"] and charge_action != &"ability": charge_action = &""
		get_viewport().set_input_as_handled()
		game.team_action(action)

func update_ink():
	var q := Graphics.profile.values
	# Only bloom and screen-space reflections sample lower mip levels.
	var mipmaps: bool = q.reflections==2 or (q.glow>0 and not options.dim)
	filter.shader = preload("res://district/ink.gdshader") if mipmaps else preload("res://district/ink_linear.gdshader")
	post.visible = q.detail>0 or q.glow>0 or q.reflections==2
	filter.set_shader_parameter("use_ink",q.detail>0 and not options.reduced)
	filter.set_shader_parameter("use_occlusion",q.detail==2)
	filter.set_shader_parameter("use_reflections",q.reflections==2)
	filter.set_shader_parameter("use_bloom",q.glow>0 and not options.dim)
	filter.set_shader_parameter("ink_strength",.21 if game.arena_id==6 else .53)
	filter.set_shader_parameter("reflectivity",[.16,.54,.0,.15,.0,.046,.33,.0,.28,.71][game.arena_id])

func _process(dt: float):
	if game == null or game.dedicated: return
	if fx.active:
		if not combat_effects_ready and not game.arena.pending and not get_viewport().disable_3d:
			warm_combat_effects()
		banks.visible = bool(Graphics.profile.values.clouds) and not game.arena.pending and not game.arena.district
		var key: int = game.arena_id*4 + int(options.dim or options.reduced)*2 + int(banks.visible)
		if climate != key:
			climate = key
			update_ink()
			if banks.visible:
				Billow.atmosphere(banks,game.Catalog.climate(game.arena_id),options.dim or options.reduced)
	refresh(dt)
	var silent: bool = game.in_lobby or ((game.menu or open) and (game.local_room or game.solo))
	game.sounds.sustained_mix({} if silent else game.team_state,multiplayer.get_unique_id(),dt)
	fx.finish(dt)

func present_hill(state: Dictionary):
	var live: bool = state.get("active",false) and state.phase == "live" and state.settings.mode == "hill"
	if hill_ring: hill_ring.visible = live
	if not live: return
	if not hill_ring:
		hill_ring = MeshInstance3D.new()
		var ring := CylinderMesh.new()
		ring.top_radius = game.TeamMatch.HILL_RADIUS
		ring.bottom_radius = ring.top_radius
		ring.height = 8
		ring.cap_top = false
		ring.cap_bottom = false
		hill_ring.mesh = ring
		hill_ring.position.y = 4
		var paint := StandardMaterial3D.new()
		paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		paint.cull_mode = BaseMaterial3D.CULL_DISABLED
		paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		hill_ring.material_override = paint
		add_child(hill_ring)
	var tint: Color = Suit.COLORS[state.hill_owner] if state.hill_owner >= 0 else (Color.ORANGE_RED if state.hill_owner == -2 else Color.GOLD)
	hill_ring.material_override.albedo_color = Color(tint,.19)

func _capture_zone(team: int) -> Node3D:
	var zone := Node3D.new()
	zone.name = game.TeamMatch.TEAM_NAMES[team] + "CaptureZone"
	add_child(zone)
	zone.position = game.TeamMatch.BASES[team]
	zone.position.y = game.TeamMatch.DECK_Y
	var radius: float = game.TeamMatch.CAPTURE_RADIUS
	var height: float = game.TeamMatch.CAPTURE_HEIGHT
	var tint: Color = Suit.COLORS[team]
	var paint := StandardMaterial3D.new()
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.albedo_color = tint
	# Two open hoops frame the full scoring volume without blocking sightlines.
	for high in [false,true]:
		var hoop := MeshInstance3D.new()
		hoop.name = "Top" if high else "Rim"
		var ring := TorusMesh.new()
		var width := .045 if high else .16
		ring.outer_radius = radius+width
		ring.inner_radius = radius-width
		hoop.mesh = ring
		hoop.material_override = paint
		hoop.position.y = height if high else .05
		hoop.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		zone.add_child(hoop)
	var field := MeshInstance3D.new()
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = radius
	cylinder.bottom_radius = radius
	cylinder.height = height
	cylinder.cap_top = false
	field.mesh = cylinder
	field.position.y = height*.5+.025
	var glass := paint.duplicate() as StandardMaterial3D
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.cull_mode = BaseMaterial3D.CULL_DISABLED
	glass.albedo_color = Color(tint,.12)
	field.material_override = glass
	field.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	zone.add_child(field)
	var label := Label3D.new()
	label.name = "Objective"
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.position.y = height + 1.25
	label.pixel_size = .022
	label.font_size = 64
	label.outline_size = 14
	label.modulate = tint
	zone.add_child(label)
	return zone

func present_flags(state: Dictionary, dt: float):
	var capture: bool = state.get("active",false) and state.phase == "live" and state.settings.mode == "ctf"
	for flag in flags: flag.visible = capture
	for zone in capture_zones: zone.visible = capture
	if not capture:
		flag_holders.fill(0)
		flag_returns.fill(0.)
		return
	for team in 2:
		if flags.size() <= team:
			capture_zones.append(_capture_zone(team))
			var flag := Node3D.new()
			add_child(flag)
			flags.append(flag)
			var hammer := Assets.equipment("hammer")
			hammer.scale = Vector3.ONE*3.6
			hammer.position.y = 2.37
			flag.add_child(hammer)
		var label: Label3D = capture_zones[team].get_node("Objective")
		var home: bool = state.players.get(multiplayer.get_unique_id(),{}).get("team",-1) == team
		var locked: bool = game.TeamMatch.capture_locked(state,team)
		var tint: Color = Color("ff5353") if home and locked else Suit.COLORS[team]
		label.text = game.TeamMatch.TEAM_NAMES[team].to_upper()+"  /  BASE"
		if home: label.text = "HOME  /  LOCKED" if locked else "HOME  /  CAPTURE"
		label.modulate = tint
		capture_zones[team].get_node("Rim").material_override.albedo_color = tint
		var holder: int = state.carriers[team]
		var previous: int = flag_holders[team]
		if holder:
			flag_returns[team] = 0.
		elif previous:
			# A living carrier scoring also clears possession. Announce only a
			# verified death or disconnect, never a score or an unknown history.
			var pilot: Dictionary = state.players.get(previous,{})
			if not pilot.get("online",false) or not pilot.get("alive",false):
				flag_returns[team] = 2.
		else:
			flag_returns[team] = maxf(0.,flag_returns[team]-dt)
		flag_holders[team] = holder
		flags[team].position = state.players.get(holder,{}).get("position",game.TeamMatch.BASES[team])
		var loose: Dictionary = state.get("hammers",{}).get(team,{})
		flags[team].rotation = Vector3(0,game.yaw,0)
		flags[team].scale = Vector3.ONE
		if loose:
			flags[team].position = loose.position + Vector3.UP*.9
			if not loose.landed:
				flags[team].scale = Vector3.ONE*.55
				flags[team].rotation.x = loose.ticks*.32
				flags[team].position = loose.position - flags[team].transform.basis.y*1.9
		flags[team].visible = holder != multiplayer.get_unique_id()

var far_distance_squared := INF

func suit_for(key: int, p: Dictionary) -> Suit:
	if key in suits and (suits[key].role!=p.role or suits[key].team!=p.team):
		suits[key].queue_free()
		suits.erase(key)
	if key not in suits:
		suits[key] = Suit.new(p)
		add_child(suits[key])
	# Switch below about ten pixels per standing pilot, with hysteresis
	# to avoid swapping meshes repeatedly at the boundary.
	var limit: float = far_distance_squared*(.7 if suits[key].distant else 1.)
	suits[key].detail(game.camera.position.distance_squared_to(p.position)>limit)
	return suits[key]

func present_observed_pilots(state: Dictionary, dt: float):
	for key in suits.keys():
		if key not in state.players or not state.players[key].online:
			suits[key].queue_free()
			suits.erase(key)
	for key in state.players:
		if key == multiplayer.get_unique_id(): continue
		var p: Dictionary = state.players[key]
		if not p.online: continue
		var suit := suit_for(key,p)
		suit.visible = p.alive and p.slot_id != follow_slot and game.camera.position.distance_to(p.position) > 1.5
		suit.pose(p,dt,false,options.dim)

func add_death(entry: Dictionary):
	var row := entry.duplicate()
	game.hud.layout_death(row)
	row.remaining = DEATH_FEED_SECONDS
	death_feed.push_front(row)
	if death_feed.size() > DEATH_FEED_LIMIT: death_feed.pop_back()

func refresh(dt: float):
	for row in death_feed: row.remaining -= dt
	while death_feed and death_feed.back().remaining <= 0: death_feed.pop_back()
	if open: sheet.refresh()
	var state: Dictionary = game.team_state
	var pilot = game.pilot
	var speed: float = pilot.velocity.length()*pilot.motion_rate
	var paused: bool = game.menu or open or game.chat.editing
	var roster: Dictionary = state.get("players",{})
	legs.visible = not pilot.controlling_rocket() and not paused and not follow_slot and (
		not state.get("active",false) or roster.get(multiplayer.get_unique_id(),{}).get("alive",false))
	if legs.visible:
		legs.paint(game.active_role)
		var before := cos(legs.phase)
		legs.present(dt,pilot,game.camera.position,game.yaw)
		if last_ground and pilot.ground and speed > 1. and before*cos(legs.phase) < 0.:
			game.sounds.step(pilot)
	melee_delay = maxf(0,melee_delay-dt)
	game.sounds.flight(0 if paused else speed,pilot.deployed,dt)
	if not paused and not game.in_lobby and not game.spectating and not pilot.disabled:
		game.sounds.movement(pilot,dt)
	else:
		game.sounds.stop_reel()
	if not paused and pilot.ground and not last_ground and drop > 3.0:
		game.sounds.play("landing")
		if drop > 15. and game.active_role == "Operator": game.sounds.effort("exhale")
		impulse = 0.12
	last_ground = pilot.ground
	drop = -pilot.velocity.y
	thrust = maxf(0,thrust-dt*4)
	impulse = maxf(0,impulse-dt)
	game.camera.v_offset = 0 if options.steady or options.reduced else 0.18*impulse*sin(impulse*41)
	if active and not state.get("armed",false):
		var keep_open := open
		clear()
		if keep_open: toggle()
	active = state.get("armed",false)
	present_hill(state)
	present_flags(state,dt)
	if game.in_lobby: return
	show_barriers(state.get("barriers",PackedVector4Array()))
	if roster.size()>1:
		var pixels: float = game.camera.get_camera_projection().y.y*get_window().size.y*.5
		far_distance_squared = (pixels/5.)*(pixels/5.)
	if game.spectating:
		flash.clear()
		legs.hide()
		emitter.hide()
		observe(roster,{"alive":false,"team":-1})
		present_observed_pilots(state,dt)
		present_decoys(state,dt)
		# Spectators use the scoreboard colors for teams 1 and 2.
		present_beacons(state.get("beacons",[]),0)
		return
	var utility: bool = game.equipped_slot == 3
	if paused or utility or follow_slot:
		cancel_charge()
		aim_latched = false
		fire_held = false
	if overcharged() or katana() or twin_fang() or launcher() or revolver() or mirage(): aim_latched = false
	var aiming: bool = not mirage() and not revolver() and not launcher() and not katana() and not twin_fang() and not overcharged() and not utility and not follow_slot and not paused and (aim_latched if game.bindings.toggle_aim else Input.is_action_pressed("aim"))
	aiming_weapon = aiming or (utility and Input.is_action_pressed("aim"))
	var was_scoped := scoped
	scoped = game.equipped_slot == 1 and aiming and active and state.me.get("reload",0) <= 0 and state.me.get("weapon","") == "Sniper" and roster.get(multiplayer.get_unique_id(),{}).get("alive",false)
	if scoped != was_scoped and active:
		game.team_action("scope" if scoped else "unscope")
	var target_fov: float = field_of_view()*(0.69 if aiming else 1.0)
	if aiming and active and state.me.get("weapon") == "Marksman rifle":
		target_fov = rad_to_deg(2*atan(tan(deg_to_rad(field_of_view())*.5)/1.8))
	if scoped:
		target_fov = rad_to_deg(2*atan(tan(deg_to_rad(field_of_view())*.5)/options.scope))
		legs.hide()
	game.camera.fov = lerpf(game.camera.fov,target_fov,1-exp(-25*dt))
	if not active:
		emitter.visible = not paused and options.weapon and not options.minimal
		if emitter.visible:
			present_emitter(dt,{})
		return
	var id := multiplayer.get_unique_id()
	if not id in state.players: return
	var mine: Dictionary = state.players[id]
	var info: Dictionary = state.me
	if info.is_empty(): return
	observe(state.players,mine)
	if not mine.alive or info.weapon not in ["Shotgun","Revolver","Katana","Rocket launcher","Demolisher"]: charge_action = &""
	if not mine.alive or not katana(): guarding = false
	damage_feedback(info,dt)
	emitter.visible = mine.alive and not pilot.controlling_rocket() and not scoped and not paused and options.weapon and not options.minimal and info.blind <= 0
	if emitter.visible: present_emitter(dt,info)
	marker = maxf(0,marker-dt)
	injury = maxf(0,injury-dt)
	var blade: bool = mine.alive and (katana() or twin_fang())
	if blade and not last.get("blade",false): game.sounds.play("draw")
	if not last.is_empty():
		game.sounds.combat_feedback(mine.kills-last.kills,info.get("headshot_seq",0)>last.headshot_seq,mine.alive)
		if info.hit_seq > last.hit_seq:
			game.sounds.play({"MINI CRIT":"CRITICAL","CRIT":"CRITICAL","SUPER CRIT":"CRITICAL","BURN":"HIT"}.get(info.hit,info.hit))
			marker = 0.46
		if info.incoming_seq > last.incoming_seq:
			if info.received == "PROTECTED": game.sounds.play("PROTECTED")
			elif info.loss > 0:
				game.sounds.play("boxer" if info.get("contact",false) and game.sounds.clips.has("boxer") else "damage")
				if mine.role == "Hacker": game.sounds.effort("effort")
			injury = 0.85
		if (info.warning and last.warning != info.warning) or (state.get("scanned",false) and not last.scanned):
			game.sounds.play("alert")
	last = {"hit_seq":info.hit_seq,"incoming_seq":info.incoming_seq,"warning":info.warning,
		"kills":mine.kills,"headshot_seq":info.get("headshot_seq",0),"blade":blade,"scanned":state.get("scanned",false),
		"pulse_seq":mine.pulse_seq}
	var vision: Dictionary = info.get("vision",{}).get(follow_slot,info)
	var exposed: bool = (mine.alive or follow_slot != 0) and state.phase not in ["break","result"]
	flash.present(vision.get("flash",0.) if exposed else 0.,dt,options.dim or options.reduced,paused)
	for key in suits.keys():
		if key not in state.players or not state.players[key].online:
			fx.seen.erase(key)
			suits[key].queue_free()
			suits.erase(key)
	for key in state.players:
		var p = state.players[key]
		if p.online: fx.combat(key,p,key==id,key in vision.obscured)
		if key==id or not p.online: continue
		var suit := suit_for(key,p)
		suit.visible = p.alive and p.slot_id != follow_slot
		if key in vision.smoked:
			suit.hide()
		var opacity: float = 1.0 if p.team == mine.team else state.outlines.get(key,0.0)
		var clear_view: bool = suit.visible and key not in vision.obscured and not vision.blind
		var scanned: bool = key in state.contacts
		var outline: bool = clear_view and opacity > 0 and (scanned or not options.reduced)
		# This ray only selects visual effects. Preserve the separate armour
		# check during a flash and all authoritative combat visibility tests.
		var armor: bool = p.armor>0 and suit.visible and key not in vision.obscured
		var test_cover: bool = outline or armor or (clear_view and (scanned or p.has("burning")))
		var occluded: bool = test_cover and not game.pilot.ray(game.camera.position,p.position).is_empty()
		if outline and occluded:
			suit.outline.set_shader_parameter("enemy",p.team != mine.team)
			suit.outline.set_shader_parameter("opacity",opacity)
		suit.pose(p,dt,outline and occluded,options.dim,clear_view and scanned and not occluded)
		if clear_view and not occluded and p.has("burning"):
			fx.embers(suit.position,p.burning)
		if armor and not occluded:
			fx.armor_field(suit.position,p.armor)
		if p.pulse_seq > suit.pulse_seq:
			suit.pulse_seq = p.pulse_seq
			suit.flare = 0.15
			if key not in vision.smoked: pulse(p.pulse_origin,Suit.COLORS[p.team])
		if p.redirect_seq > suit.redirect_seq:
			suit.redirect_seq = p.redirect_seq
			if not options.reduced and key not in vision.obscured: trail(p.position,p.velocity)
	present_beacons(state.beacons,mine.team)
	present_decoys(state,dt)
	volumes(clouds,state.clouds,mine.team,true)
	volumes(orbs,state.orbs,mine.team,false)
	show_imprint(state.me.get("imprint",{}),mine.team)

	haze.visible = vision.blind>0
	if haze.visible:
		if not haze.material_override.get_shader_parameter("field"):
			haze.material_override.set_shader_parameter("field",Billow.noise_field())
		haze.material_override.set_shader_parameter("amount",clampf(vision.blind,0,1))

func present_beacons(sources: Array, team: int):
	for i in range(sources.size(),beacons.size()): beacons[i].hide()
	for i in sources.size():
		if i == beacons.size():
			var beacon := Beacon.new()
			beacons.append(beacon)
			add_child(beacon)
		var data: Dictionary = sources[i]
		beacons[i].show()
		beacons[i].present(data,data.team == team,options.reduced or options.dim)

func damage_feedback(info: Dictionary, dt: float):
	for i in range(popups.size()-1,-1,-1):
		popups[i].age += dt
		if popups[i].age >= .72: popups.remove_at(i)
	for hit in info.damage:
		if hit[Damage.SEQ] <= last_damage: continue
		last_damage = hit[Damage.SEQ]
		if not options.numbers: continue
		var pos: Vector3 = hit[Damage.POSITION]
		var screen := get_viewport().get_visible_rect().size*.5
		if hit[Damage.TARGET] not in info.obscured and not game.camera.is_position_behind(pos):
			screen = game.camera.unproject_position(pos)
		var lane := 0
		for entry in popups:
			if entry.target == hit[Damage.TARGET]: lane = (entry.lane+1)%4
		popups.append({"at":screen,"target":hit[Damage.TARGET],"lane":lane,
			"amount":hit[Damage.AMOUNT],"multiplier":hit[Damage.MULTIPLIER],"age":0.0})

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

func present_decoys(state: Dictionary, dt: float):
	var visible_decoys := {}
	for key in state.players:
		var data: Dictionary = state.players[key].get("clone",{})
		if not data: continue
		if key not in decoys:
			decoys[key] = Suit.new(data)
			add_child(decoys[key])
		var suit: Suit = decoys[key]
		visible_decoys[key] = true
		var own: bool = key == multiplayer.get_unique_id()
		var hidden := false
		for cloud in state.clouds:
			if cloud.own or own: continue
			var near := Geometry3D.get_closest_point_to_segment(cloud.position,game.camera.position,data.position)
			if near.distance_to(cloud.position) < cloud.radius:
				hidden = true
				break
		suit.visible = not hidden
		var outline: bool = own and not game.pilot.ray(game.camera.position,data.position).is_empty()
		if outline:
			suit.outline.set_shader_parameter("enemy",false)
			suit.outline.set_shader_parameter("opacity",1.)
		suit.pose(data,dt,outline,options.dim)
	for cloud in state.clouds:
		if not cloud.has("decoy"): continue
		var d: Dictionary = cloud.decoy
		# Smoke cooldown outlasts the decoy. Two pilots can deploy at the same point.
		var key = d.get("owner",cloud.position)
		var axis: Vector3 = d.velocity.normalized()
		var data := {"role":"Hacker","team":cloud.team,"position":d.position,"velocity":d.velocity,
			"axis":axis,"yaw":atan2(-axis.x,-axis.z),"deployed":d.flying,"ground":not d.flying and not d.get("jumping",false),
			"pulse_seq":0,"redirect_seq":0,"freeze":0,"armor":0,"shield":0,"recovery":0}
		if key not in decoys:
			decoys[key] = Suit.new(data)
			add_child(decoys[key])
		visible_decoys[key] = true
		decoys[key].pose(data,dt,false,options.reduced)
	for key in decoys.keys():
		if not key in visible_decoys:
			if key is int: fx.seen.erase(-key)
			decoys[key].queue_free()
			decoys.erase(key)

# Match the camera's render time, keeping the model and marker in world space.
func coin_position(coin: Dictionary, fraction := -1.) -> Vector3:
	if not coin.has("previous"): return coin.position
	if fraction < 0.: fraction = game.view_fraction
	if coin.has("motion_tick"):
		# Guests predict their own movement between snapshots. Advance the coin
		# to the same tick using only its last known position and velocity.
		var ticks := clampi(game.prediction.tick-coin.motion_tick,0,game.Stream.WINDOW)
		if ticks > 0:
			var before := Combat.disc_travel(coin.velocity,ticks-1)
			var after := Combat.disc_travel(coin.velocity,ticks)
			var end: Vector3 = coin.position + before.lerp(after,fraction)
			var wall: Dictionary = game.pilot.ray(coin.position,end)
			return wall.position if wall else end
	return coin.previous.lerp(coin.position,fraction)

func gold_ring(coin: Dictionary, point: Vector3) -> bool:
	if not coin.own: return false
	var aim: Vector3 = game.camera.global_position.direction_to(point)
	if not Combat.disc_angle(aim,coin.line,coin.get("fan_hit",false)): return false
	# A turn can carry the live coin overhead before the rendered frame
	# catches up. The server always checks the overhead limit at both times.
	if game.view_fraction >= 1.: return true
	var eye: Vector3 = game.pilot.position+game.pilot.eye_offset
	return Combat.disc_angle(eye.direction_to(coin_position(coin,1.)),coin.line,true)

var imprint_suit: Suit
var imprint_paint := StandardMaterial3D.new()

func show_imprint(image: Dictionary, team: int):
	if not image.get("active",false):
		if imprint_suit: imprint_suit.hide()
		return
	if not imprint_suit:
		imprint_suit = Suit.new({"role":"Rogue","team":1-team,"position":image.at,"pulse_seq":0,"redirect_seq":0})
		add_child(imprint_suit)
		imprint_suit.equip("revolver","Flashpoint")
		imprint_paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		imprint_paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		for mesh in imprint_suit.find_children("*","MeshInstance3D",true,false): mesh.material_override = imprint_paint
	imprint_suit.visible = true
	imprint_suit.position = image.at
	imprint_suit.rotation.y = image.yaw
	imprint_paint.albedo_color = Color(.84,.92,1.,image.time*.012)

func show_barriers(barriers: PackedVector4Array):
	# Most snapshots repeat the same positions and health. Keep those meshes idle.
	if barriers == displayed_domes: return
	displayed_domes = barriers
	if not dome_mesh and not barriers.is_empty():
		dome_mesh = SphereMesh.new()
		dome_mesh.is_hemisphere = true
		dome_mesh.radius = Combat.Autocannon.RADIUS
		dome_mesh.height = Combat.Autocannon.RADIUS
		dome_mesh.radial_segments = 64
		dome_mesh.rings = 31
	for i in barriers.size():
		var item := barriers[i]
		if i == domes.size():
			var dome := MeshInstance3D.new()
			var material := ShaderMaterial.new()
			material.shader = preload("res://barrier.gdshader")
			dome.mesh = dome_mesh
			dome.material_override = material
			dome.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(dome)
			domes.append(dome)
		var model: MeshInstance3D = domes[i]
		model.position = Vector3(item.x,item.y,item.z)
		model.material_override.set_shader_parameter("tint",Suit.COLORS[int(item.w < 0.)])
		model.material_override.set_shader_parameter("stability",absf(item.w)/Combat.Autocannon.HP)
	while domes.size() > barriers.size(): domes.pop_back().queue_free()

func volumes(models: Array, state: Array, team: int, cloud: bool):
	if not fx.active or (not state and not models): return
	if cloud:
		for i in state.size():
			if i==models.size():
				var billow := Billow.new()
				add_child(billow)
				models.append(billow)
			var item: Dictionary = state[i]
			var model: Billow = models[i]
			model.position = item.position
			# The outer fringe extends around the opaque gameplay radius.
			model.scale = Vector3.ONE*item.radius*1.17
			var own: bool = item.get("owner_slot",0) == follow_slot if follow_slot else item.own
			if own: model.configure(Color("9b76df"),1.8,.08,false,true)
			else: model.configure(Color("65739c") if item.team == team else Color("484b70"),26.,.08,true)
		while models.size()>state.size(): models.pop_back().queue_free()
		return

	var used := {}
	models.clear()
	for item: Dictionary in state:
		var color: Color = Suit.COLORS[item.team]
		if item.kind=="Pellet":
			fx.pellet(item.position,color,item.trail)
			continue
		if item.kind=="Wave":
			fx.blade_wave(item.position,item.velocity.normalized(),item.axis)
			continue
		var kind: String = item.kind if round_pools.has(item.kind) else "Ball"
		var pool: Array = round_pools[kind]
		var slot: int = used.get(kind,0)
		used[kind] = slot+1
		if slot==pool.size():
			var fresh: Node3D
			match kind:
				"Mine","Grenade": fresh = pill_model(kind)
				"Disc": fresh = disc_model()
				"Missile": fresh = missile_model()
				_: fresh = sphere(1,Color.WHITE)
			add_child(fresh)
			pool.append(fresh)
		var model = pool[slot]
		models.append(model)
		if kind=="Disc":
			model.position = coin_position(item)
			if item.has("rest_normal"):
				model.basis = Basis(Quaternion(Vector3.UP,item.rest_normal))
			else:
				model.basis = Basis(Vector3.UP,item.yaw)*Basis(Vector3.RIGHT,PI*.5+item.age*TAU*2.5)
			model.visible = game.camera.global_position.distance_squared_to(model.position) > .25
			continue
		model.position = item.position
		if kind=="Grenade" or kind=="Mine":
			# A stopped round entering a reused slot has no previous flight pose.
			if not model.visible: model.basis = Basis.IDENTITY
			model.visible = true
			var tint: Color = Color("43e8f6") if item.kind == "Mine" else color
			if item.kind == "Mine":
				var lamp: MeshInstance3D = model.get_meta("sensor")
				lamp.visible = item.landed
				if item.landed:
					# Turn the cartridge upright and spread out its six feet.
					if item.normal == Vector3.UP: model.basis = floor_mine_basis
					else: model.basis = Basis(Quaternion(Vector3.UP,item.normal))*Basis(Vector3.BACK,PI*.5)*Basis.from_scale(Vector3(.65,1.75,1.75))
					tint = Color("ff4b27") if item.team != team else Color("36f5ff")
					lamp.material_override.albedo_color = tint if item.armed else Color("ffc138")
					if item.armed: fx.glow(item.position+item.normal*.18,.11,tint,1.)
					continue
			var direction: Vector3 = item.velocity.normalized()
			if direction.length_squared() > .9:
				model.basis = Basis.looking_at(direction,Vector3.RIGHT if absf(direction.y) > .99 else Vector3.UP)*Basis(Vector3.RIGHT,item.spin)*Basis(Vector3.UP,-PI/2)
			fx.path_tracer(item.trail,item.position,tint,.85)
			continue
		var missile := kind=="Missile"
		model.visible = item.kind!="Sentry" or game.camera.position.distance_squared_to(item.position) > .36
		if not model.visible: continue
		if missile:
			var axis: Vector3 = item.velocity.normalized()
			if axis.length_squared() > 0.9:
				model.look_at(item.position+axis,Vector3.RIGHT if absf(axis.y) > .99 else Vector3.UP)
		else:
			model.scale = Vector3.ONE*float(PROJECTILE_RADIUS.get(item.kind,.32))
			model.material_override.albedo_color = color
		var tint: Color = fx.TINT.get(item.kind,fx.ICE)
		if item.kind == "Sentry":
			var tail: Vector3 = item.trail[0]
			if game.camera.position.distance_squared_to(tail) < .36:
				tail += item.velocity.normalized()*.75
			fx.tracer(tail,item.position,tint,1.,.038)
			continue
		fx.path_tracer(item.trail,item.position,tint,1.)
		if missile or item.kind == "Rocket": fx.exhaust(item.position,item.velocity,tint)
	for kind in round_counts:
		for slot in range(used.get(kind,0),round_counts[kind]):
			round_pools[kind][slot].hide()
	round_counts = used

func pill_model(kind: String) -> Node3D:
	var model := Assets.equipment("web" if kind == "Mine" else "grenade")
	if kind == "Mine":
		var lamp := sphere(.066,Color.WHITE)
		lamp.position.x = .23
		model.add_child(lamp)
		model.set_meta("sensor",lamp)
	return model

func disc_model() -> Node3D:
	var coin := Node3D.new()
	var radius := Combat.DISC_RADIUS
	var stamp := Assets.equipment("coin")
	stamp.scale = Vector3.ONE*radius/.026
	stamp.rotation.x = -PI/2
	coin.add_child(stamp)
	return coin

func missile_model(radius: float = PROJECTILE_RADIUS.Missile) -> Node3D:
	var rocket := Node3D.new()
	var stripe := GradientTexture2D.new()
	stripe.gradient = Gradient.new()
	stripe.gradient.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	stripe.gradient.offsets = PackedFloat32Array([0,.24,.28,.63,.7,.83,.91])
	stripe.gradient.colors = PackedColorArray([Color("ff4625"),Color("392d41"),Color("fff6d5"),
		Color("ff4625"),Color("fff6d5"),Color("383047"),Color("ffad31")])
	stripe.fill_to = Vector2.DOWN
	var hull := sphere(radius,Color.WHITE)
	hull.scale.y = 4.0
	hull.rotation.x = -PI/2
	hull.material_override.albedo_texture = stripe
	rocket.add_child(hull)
	for i in 2:
		var fins := sphere(.45,Color("ff5428"))
		fins.scale = Vector3(1,.09,.72)
		fins.rotation.z = i*PI/2
		fins.position.z = .62
		rocket.add_child(fins)
	var flame := sphere(.19,Color("fff893"))
	flame.position.z = 1.12
	flame.scale.z = 2.3
	rocket.add_child(flame)
	return rocket

func present_emitter(dt: float, info: Dictionary):
	var pilot = game.pilot
	if game.equipped_slot == 3:
		info = {"slot":3,"reload":0,"weapon":"Grapple","skin":info.get("skin",""),"strike_time":MELEE_RECOVERY-melee_delay,"ammo":1,"capacity":1}
	emitter.present(dt,info,options,game.camera.fov,boost_color(),pilot.hp,pilot.velocity,game.equipped_slot,pilot.boost_lethal,game.active_role,aiming_weapon)

func front_boost() -> bool:
	return game.front_boost() if game.has_method("front_boost") else game.pilot.forward_blast

func boost_color() -> Color:
	return Color("ffac54") if front_boost() else Color("6dfbff")

func pulse(at: Vector3, color: Color, own := false, radius := 9.0):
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
	blast.scale = Vector3.ONE * (radius / 3.0)
	if Graphics.profile.values.smoke and not options.reduced and timed.get_child_count() <= 5 and game.camera.position.distance_squared_to(at)<6400:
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
		if (game.spectating or p.team == mine.team) and p.online and p.alive:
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
		game.camera.position = target.position + Vector3.UP*(.6 - (game.Pilot.CROUCH_DROP if target.get("crouched",false) else 0.))
		game.camera.rotation = Vector3(target.get("pitch",-0.16),target.yaw,0)
	cycle = false

func restore_camera():
	game.camera.position = game.pilot.position + game.pilot.eye_offset
	game.camera.rotation = Vector3(game.pitch,game.yaw,0)
