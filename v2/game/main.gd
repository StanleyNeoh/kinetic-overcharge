extends Node3D
const ChaseSuit = preload("res://flight_suit.gd")

const Arena = preload("res://arena.gd")
const Pilot = preload("res://pilot.gd")
const Hud = preload("res://hud.gd")
const PORT = 39126
const VERSION = "ko-v2-10"
const ToolView = preload("res://tool_view.gd")
var tool_view := ToolView.new()
var arena := Arena.new()
var pilot := Pilot.new()
const Catalog = preload("res://arena_catalog.gd")
var arena_id := 0
var modifier_id := 0:
	set(value):
		if value < 0 or (value & ~Pilot.MODIFIER_MASK) != 0: return
		teams.settings.friendly = bool(value & Pilot.Modifier.FRIENDLY_FIRE)
		teams.settings.impact = not (value & Pilot.Modifier.NO_IMPACT)
		pilot.safe = not teams.settings.impact
		for body in roster.values():
			body.modifier_id = value
			body.safe = pilot.safe
		modifier_id = value
		pilot.modifier_id = value
var local_arena := -1
var local_modifier := 0
var camera := Camera3D.new()
var hud := Hud.new()
var sounds := preload("res://effects.gd").new()
var rocket_aim := Vector2.ZERO
var rocket_spent := false
var yaw := 0.0
var pitch := -0.16
var trial_index := -1
var trial_record := false
var trial_path := "user://trials_v1.cfg"
var gate := 0
var clock := 0.0
var running := false
var best := 0.0
var assisted := false
var message := ""
var notice := 0.0
var practice_tuning := "baseline"
var solo := true
var practice_mode := ""
var tutorial
var training
var bots := {}
var bot_roster := preload("res://bot_roster.gd").new()
var parked_bots := []
var dedicated := false
var connected := false
var room := ""
var roster := {}
var pending := {}
const JOIN_MS := 3000
var inbox := {}
const Stream = preload("res://movement_stream.gd")
var link_rtt := 0
var prediction := Stream.new()
var opponent := Node3D.new()
var other_pos := Vector3.ZERO
var have_other := false
var tag := false
var hunter := 0
var touching := false
var count := 0
var events := []
var chase_ticks := 0

func record_event(kind: String, id: int):
	var slot := roster.keys().find(id) + 1
	chase_event(kind, slot, chase_ticks)
	for peer_id in roster:
		if peer_id != 1 and can_send(peer_id): chase_event.rpc_id(peer_id, kind, slot, chase_ticks)

@rpc("authority","call_remote","reliable")
func chase_event(kind: String, slot: int, ticks: int):
	print("CHASE %.2fs P%d %s" % [ticks*Pilot.DT, slot, kind])
	events.append(kind)
	if events.size() > 256: events.pop_front()

func report_death(victim: Dictionary):
	# Capture callsigns and teams now, before a respawn, rename or disconnect.
	# Send only the public details, once, including to observers.
	var source: int = victim.death.get("source",0)
	var entry := {"victim":pilot_name(victim.id,victim.slot_id),"victim_team":victim.team,
		"cause":victim.death.cause,"self_hit":source == victim.id}
	if source != victim.id and source in teams.players:
		entry.killer = pilot_name(source,victim.death.slot)
		entry.killer_team = teams.players[source].team
	if not dedicated: death_notice(entry)
	for peer in inbox:
		if can_send(peer): death_notice.rpc_id(peer,entry)

@rpc("authority","call_remote","reliable")
func death_notice(entry: Dictionary):
	team_view.add_death(entry)

var remote_wings := false
var remote_crouched := false
var remote_yaw := 0.0
var headings := {}
var last_deaths := 0
var menu := false
var pad_keyboard := preload("res://pad_keyboard.gd").new()
var address := LineEdit.new()
var code := LineEdit.new()
var bindings := preload("res://controls.gd").new()
const RtcRoom = preload("res://rtc_room.gd")
const Signaling = preload("res://rtc_signaling.gd")
var rtc: RtcRoom
var signaling: Signaling
var net_log := preload("res://connection_log.gd").new()
const TeamMatch = preload("res://team_match.gd")
var teams := TeamMatch.new()
var team_state := {}
var team_view
var credentials := {}
var action_budget := {}
var team_bytes := 0
const PART_BYTES := 1100
const MAX_PARTS := 16
const MAX_STATE_BYTES := 262144
const CODEC := FileAccess.COMPRESSION_ZSTD
var last_team_tick := -1
var roster_pending := false
var snapshot_wait := 0
var snapshot_replies := {}
var assembling_tick := -1
var assembling_size := 0
var assembling_count := 0
var fragments := {}
var host_usec := 0
var host_samples := 0
var chat := preload("res://communications.gd").new()
var settings := preload("res://settings.gd").new()
var panel := preload("res://session_menu.gd").new()

var hangar
var inventory := preload("res://inventory.gd").new()
const ROOM_MODES := ["pursuit","sandbox","lts","elimination","ctf","deathmatch","hill","trial"]
const BOT_MODES := ["sandbox"] + TeamMatch.MODES
var lobby_course := 0
var bot_levels := {}
var lobby_bots: int:
	get: return bot_levels.size()
var lobby_roles := {}
var lobby_teams := {}
var spectators := {}
var spectating := false
var race := {}
var local_room := false
var in_lobby := false
var lobby_mode := "sandbox"
var lobby_map := 0
var lobby_size := 0
var lobby_capacity := 4
var lobby_reserves := 0
var lobby_manager := false
var round_tick := 0
var active_role := ""

func sync_spawn_cover(phase: String):
	arena.set_spawn_cover(phase not in ["pursuit","explore","trial"] and not training and not tutorial and not practice_mode)

func _ready():
	teams.phase_changed.connect(func(): sync_spawn_cover(teams.phase))
	teams.pilot_died.connect(report_death)
	# All pilot state travels through the host. Guests never relay to each other.
	multiplayer.server_relay = false
	multiplayer.peer_packet.connect(receive_roster)
	var args := OS.get_cmdline_user_args()
	var home := args.is_empty() and DisplayServer.get_name() != "headless" and get_tree().current_scene == self
	arena.pending = home
	add_child(arena)
	configure_pilot(pilot)
	add_child(sounds)
	add_child(pilot)
	add_child(camera)
	camera.current = true
	camera.fov = 78
	camera.near = 0.05
	camera.position = pilot.position+pilot.eye_offset
	camera.rotation.x = pitch
	add_child(opponent)
	add_child(tool_view)
	opponent.hide()
	hud.name = "HUD"
	add_child(hud)
	hud.game = self
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	setup_menu()
	inventory.restore()
	equip(inventory.role)
	if ResourceLoader.exists("res://team_view.gd"):
		team_view = load("res://team_view.gd").new()
		add_child(team_view)
		team_view.setup(self)
	multiplayer.connected_to_server.connect(register_with_host)
	multiplayer.connection_failed.connect(func(): return_to_menu("Connection failed"))
	multiplayer.server_disconnected.connect(func(): return_to_menu("Host disconnected"))
	multiplayer.peer_connected.connect(func(id):
		if multiplayer.is_server():
			pending[id] = Time.get_ticks_msec()+JOIN_MS
			net_log.event("awaiting_registration","peer=%d timeout_ms=%d" % [id,JOIN_MS]))
	multiplayer.peer_disconnected.connect(depart)
	var signal_url := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--arena="):
			var id := Catalog.parse(arg.trim_prefix("--arena="))
			if id >= 0 and id < Catalog.NAMES.size(): select_arena(id)
			else: push_warning("Unknown arena " + arg)
		if arg.begins_with("--signal="): signal_url = arg.trim_prefix("--signal=")
		if arg.begins_with("--tuning="):
			var requested := arg.trim_prefix("--tuning=")
			if requested in Pilot.TUNING:
				practice_tuning = requested
				pilot.tuning = requested
			else:
				push_warning("Unknown movement preset: " + requested)
		if arg.begins_with("--room="):
			code.text = arg.trim_prefix("--room=")
		if arg.begins_with("--join="):
			address.text = arg.trim_prefix("--join=")
	dedicated = "--server" in OS.get_cmdline_user_args()
	# Browsers require a player gesture before locking the pointer.
	if not OS.has_feature("web"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if "--rtc" in args:
		if dedicated or "--host" in args or "--join="+address.text in args:
			start_rtc(dedicated or "--host" in args,signal_url)
	elif dedicated or "--host" in args:
		host()
	elif "--join="+address.text in OS.get_cmdline_user_args():
		join_room()
	elif home:
		go_home()

func ensure_hangar():
	if not hangar:
		hangar = preload("res://hangar.gd").new()
		hangar.hide()
		hud.add_child(hangar)
		hud.move_child(hangar,0)
		hangar.setup(self)
		# The hangar preview uses its own viewport. Avoid compiling arena
		# shaders behind the opaque menu on the browser's first frame.
		hangar.visibility_changed.connect(func(): get_viewport().disable_3d = hangar.visible)

func go_home():
	offline("",true)
	yaw = 0
	pitch = -0.16
	menu = true
	panel.hide()
	capture_mouse(false)
	ensure_hangar()
	hangar.home()
	get_viewport().disable_3d = true
	hud.radar.hide()
	hud.queue_redraw()

func equip(role: String):
	active_role = role
	equipped_slot = 1
	pending_flight &= ~(Pilot.USE_TOOL | Pilot.RELEASE_TOOL)
	if team_view:
		team_view.aim_latched = false
		team_view.fire_held = false

var chaser: ChaseSuit

func pose_chaser():
	# Pursuit uses the lobby choice without enabling a combat kit. Keep the
	# lightweight position stream and estimate the stride between snapshots.
	var role := "Rogue"
	var team := 1
	for id in team_state.get("players",{}):
		if id == multiplayer.get_unique_id(): continue
		var row: Dictionary = team_state.players[id]
		if not row.online: continue
		role = row.next
		team = row.team
		break
	var velocity := (other_pos-opponent.position)*(.32/Pilot.DT)
	var pose := {"role":role,"team":team,"position":Vector3.ZERO,"yaw":0.,
		"pulse_seq":0,"redirect_seq":0,"freeze":0,"deployed":remote_wings,
		"crouched":remote_crouched,"velocity":velocity,"ground":absf(velocity.y)<.5,
		"axis":velocity.normalized()}
	if not chaser or chaser.role!=role or chaser.team!=team:
		if chaser: chaser.free()
		chaser = ChaseSuit.new(pose)
		opponent.add_child(chaser)
	chaser.pose(pose,Pilot.DT,false,true)

func setup_menu():
	# CLI and development sessions still supply direct connection parameters.
	address.text = "127.0.0.1"
	for field in [address,code]:
		field.hide()
		add_child(field)
	hud.add_child(panel)
	hud.add_child(pad_keyboard)
	pad_keyboard.visibility_changed.connect(hud.queue_redraw)
	hud.add_child(bindings)
	bindings.visibility_changed.connect(hud.queue_redraw)
	bindings.closed.connect(func():
		if settings.editing: settings.open()
		elif hangar and hangar.visible: hangar.home()
		else: show_menu(true))
	panel.setup(self)
	hud.add_child(settings)
	settings.setup(self)
	chat.name = "Communications"
	hud.add_child(chat)
	chat.setup(self)

var web_pointer
var pointer_callback
var mouse_free := false
var capture_hint: Label

func capture_mouse(active: bool):
	if OS.has_feature("web"):
		if not pointer_callback:
			web_pointer = JavaScriptBridge.get_interface("koPointer")
			pointer_callback = JavaScriptBridge.create_callback(pointer_changed)
		if web_pointer:
			web_pointer.setCapture(active,pointer_callback)
			return
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if active else Input.MOUSE_MODE_VISIBLE

func pointer_changed(args: Array):
	mouse_free = args[0]
	if not mouse_free:
		if capture_hint: capture_hint.hide()
		return
	team_view.fire_held = false
	team_view.cancel_charge()
	pending_flight = 0
	pending_boosts.clear()
	if not capture_hint:
		capture_hint = Label.new()
		hud.add_child(capture_hint)
		capture_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
		capture_hint.text = "Click to capture mouse    /    Esc for menu"
		capture_hint.add_theme_font_size_override("font_size",20)
		capture_hint.add_theme_constant_override("outline_size",7)
		capture_hint.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
		capture_hint.position.y = 110
	capture_hint.visible = not bindings.using_pad

func show_menu(open: bool):
	if open and team_view: team_view.fire_held = false
	if tutorial:
		tutorial.pause(open)
		return
	if hangar and hangar.visible:
		menu = true
		capture_mouse(false)
		return
	menu = open
	if open: panel.open()
	else: panel.hide()
	capture_mouse(not open and not (team_view and team_view.open))

func tell(words: String):
	show_notice(words)
	print(words)

func show_notice(words: String):
	message = words
	notice = 3

func _input(event: InputEvent):
	if not dedicated and not bindings.visible and event.is_action_pressed("fullscreen") and not (get_viewport().gui_get_focus_owner() is LineEdit):
		settings.toggle_fullscreen()
		get_viewport().set_input_as_handled()
		return
	if panel.selector.visible: return
	if tutorial and tutorial.handle(event):
		get_viewport().set_input_as_handled()
		return
	if chat.handle(event): return
	if pad_keyboard.visible:
		if event.is_action_pressed("ui_cancel") or event.is_action_pressed("menu"):
			get_viewport().set_input_as_handled()
			pad_keyboard.finish(false)
		return
	var home: bool = hangar and hangar.visible
	if settings.visible or home:
		if not bindings.visible and (event is InputEventJoypadButton or event is InputEventJoypadMotion) and event.is_action_pressed("ui_accept"):
			var target := get_viewport().gui_get_focus_owner()
			if settings.visible and target == settings.callsign:
				get_viewport().set_input_as_handled()
				settings.edit_callsign()
			elif home and target == hangar.code:
				get_viewport().set_input_as_handled()
				pad_keyboard.open(target)
		return
	if in_lobby or bindings.visible or (panel.visible and solo): return
	if team_view and bindings.roster_pressed(event,menu or team_view.open):
		team_view.toggle()
		get_viewport().set_input_as_handled()

func _unhandled_input(event: InputEvent):
	if panel.selector.visible or chat.editing: return
	if settings.visible:
		if event.is_action_pressed("ui_cancel") or event.is_action_pressed("menu"): settings.close()
		return
	if bindings.visible:
		if event.is_action_pressed("ui_cancel"): bindings.close()
		return
	if in_lobby: return
	if team_view and team_view.open: return
	if ((menu or event is InputEventKey) and event.is_action_pressed("ui_cancel")) or event.is_action_pressed("menu"):
		if hangar and hangar.visible: hangar.cancel()
		elif panel.visible: panel.cancel()
		else: show_menu(true)
		return
	if menu or spectating:
		return
	if mouse_free and event is InputEventMouse: return
	if event.is_action_pressed("boost"):
		pending_boosts.append(Pilot.REAR)
	if equipped_slot == 3:
		if event.is_action_pressed("fire"): pending_flight |= Pilot.USE_TOOL
		if event.is_action_released("fire"): pending_flight |= Pilot.RELEASE_TOOL
	if event is InputEventMouseMotion:
		var scale_factor := 0.002 * bindings.mouse_speed / 100.0 * (0.7 if pilot.frozen else 1.0)
		scale_factor *= team_view.look_scale()
		var delta: Vector2 = event.screen_relative*scale_factor
		if bindings.invert_mouse: delta.y *= -1
		if pilot.controlling_rocket():
			turn_rocket(delta)
		else:
			yaw = wrapf(yaw-delta.x,-PI,PI)
			pitch = clampf(pitch-delta.y,-1.56,1.56)
	if practice_mode == "solo" and event.is_action_pressed("reset") and not bindings.using_pad:
		restart_practice()
	if (event.is_action_pressed("tag") or event.is_action_pressed("swap")) and not solo and connected and trial_index < 0 and not pilot.team_mode:
		var swap := event.is_action_pressed("swap")
		if multiplayer.is_server(): change_mode(swap)
		elif can_send(1): request_mode.rpc_id(1,swap)
	if event.is_action_pressed("field_of_view"):
		if team_view: team_view.toggle_fov()
		else: camera.fov = 95 if camera.fov==78 else 78
	if event.is_action_pressed("help"):
		show_menu(true)
		settings.open()
		settings.hide()
		bindings.open()

var equipped_slot := 1
var pending_flight := 0
var wait_for_jump_release := false
var pending_boosts: Array[int] = []

func front_boost() -> bool:
	return pilot.forward_blast

const controls = {"invert":Pilot.INVERT,"jump":Pilot.PRESS,"reset":Pilot.RESET,
	"rear_blast":Pilot.BOOST | Pilot.REAR,"forward_blast":Pilot.BOOST | Pilot.FORWARD}

func turn_rocket(delta: Vector2):
	rocket_aim.x = wrapf(rocket_aim.x-delta.x,-PI,PI)
	rocket_aim.y = clampf(rocket_aim.y-delta.y,-1.56,1.56)

func input_frame() -> Array:
	if chat.editing or spectating or menu or (team_view and team_view.open):
		pending_flight = 0
		pending_boosts.clear()
		return [yaw,pitch,Vector2.ZERO,0]
	var look := Input.get_vector("look_left","look_right","look_up","look_down")
	var turn := look * deg_to_rad(bindings.sensitivity) * Pilot.DT
	turn *= team_view.look_scale()
	if not Input.is_action_pressed("aim"): rocket_spent = false
	elif pilot.remote_index == -2: rocket_spent = true
	if team_view.launcher() and Input.is_action_pressed("aim") and pilot.rockets and not rocket_spent:
		if not pilot.controlling_rocket():
			var direction: Vector3 = pilot.rockets.back()[1].normalized()
			rocket_aim = Vector2(atan2(-direction.x,-direction.z),asin(clampf(direction.y,-1.,1.)))
			team_view.cancel_charge()
		turn_rocket(turn)
		pending_boosts.clear()
		pending_flight = 0
		return [rocket_aim.x,rocket_aim.y,Vector2.ZERO,Pilot.GUIDE]
	yaw = wrapf(yaw - turn.x,-PI,PI)
	pitch = clampf(pitch - turn.y,-1.56,1.56)
	var move := Input.get_vector("left","right","forward","back")
	var flags := pending_flight
	if not pending_boosts.is_empty():
		flags |= Pilot.BOOST | pending_boosts.pop_front()
	pending_flight = 0
	if not Input.is_action_pressed("jump"): wait_for_jump_release = false
	var held := not wait_for_jump_release and Input.is_action_pressed("jump")
	if held: flags |= Pilot.JUMP | Pilot.WING
	var glide := not pilot.hammer and not pilot.ground and not bindings.using_pad and (held or bool(modifier_id & Pilot.Modifier.PERMANENT_WINGS))
	if equipped_slot != 3 and team_view.fire_held and Input.is_action_pressed("fire") and team_state.get("me",{}).get("weapon","") in ["Minigun","Sniper","Mirage","Autocannon","Twin Fang"]:
		flags |= Pilot.AUTO_FIRE
	if equipped_slot == 3:
		flags |= Pilot.UTILITY
		if Input.is_action_pressed("aim"): flags |= Pilot.REEL
	if pilot.ground and Input.is_action_pressed("sprint"):
		flags |= Pilot.SPRINT
	if glide and Input.is_action_pressed("back"):
		flags |= Pilot.BRAKE
		move = Vector2(Input.get_axis("left","right"), -Input.get_action_strength("forward")).limit_length()
	if Input.is_action_pressed("air_brake"): flags |= Pilot.BRAKE
	if pilot.ground and bindings.crouch_active(): flags |= Pilot.CROUCH
	for action in controls:
		if action == "jump" and wait_for_jump_release: continue
		if pilot.team_mode and action == "reset": continue
		# Releasing Confirm on Resume must not also trigger Jump.
		if Input.is_action_just_released("ui_accept") and bindings.pad.get(action) == bindings.pad.ui_accept: continue
		if Input.is_action_just_pressed(action):
			flags |= controls[action]
	if flags & Pilot.RESET:
		yaw = 0
		pitch = -0.16
		reset_course()
	return [yaw,pitch,move,flags]

func select_arena(id: int):
	if not solo or id < 0 or id >= Catalog.NAMES.size(): return
	if id == arena_id and not arena.pending: return
	if practice_mode or trial_index >= 0: offline("")
	load_arena(id)
	pilot.reset()
	reset_course()

func load_arena(id: int):
	if arena_id == id and not arena.pending: return
	arena.free()
	arena_id = id
	arena = Arena.new()
	arena.arena_id = id
	add_child(arena)
	sync_spawn_cover(teams.phase)
	best = 0
	configure_pilot(pilot)

func configure_pilot(body: Pilot):
	body.arena_id = arena_id
	body.modifier_id = modifier_id
	body.channels = arena.custom.get("channels",[])
	body.lower_limit = arena.custom.get("floor",-1.)

func trial_best(index: int) -> float:
	var records := ConfigFile.new()
	if records.load(trial_path) != OK: return 0
	var time = records.get_value(practice_tuning, Catalog.tracks(arena_id)[index].name, 0.0)
	return time if time is float and is_finite(time) and time > 0 else 0.0

func save_trial_best():
	var records := ConfigFile.new()
	if FileAccess.file_exists(trial_path) and records.load(trial_path) != OK:
		tell("Could not read records")
		return
	records.set_value(practice_tuning, Catalog.tracks(arena_id)[trial_index].name, best)
	var tmp := trial_path + ".tmp"
	if records.save(tmp) != OK or DirAccess.rename_absolute(tmp,trial_path) != OK:
		tell("Best time could not be saved")
		return
	trial_record = true

var exploring := false

func solo_loadout():
	if not roster.has(1):
		roster[1] = pilot
		pilot.tool_id = 1
		teams.join(1,pilot,"")
	teams.phase = "trial" if trial_index >= 0 else "explore"
	teams.players[1].next = inventory.role
	teams.players[1].loadout = inventory.loadout.duplicate()
	teams.ready_kit(teams.players[1])
	apply_team_state(view_for(1))

func explore(id: int):
	offline("",true)
	local_arena = arena_id
	local_modifier = modifier_id
	load_arena(id)
	exploring = true
	panel.reset_clues()
	pilot.spawn = Arena.START
	pilot.reset()
	yaw = 0.
	pitch = -.12
	solo_loadout()
	reset_course()
	show_menu(false)

func start_trial(index: int):
	trial_index = index
	best = trial_best(index)
	restart_trial()

func restart_trial():
	if trial_index >= 0:
		reset_course()
		if solo: solo_loadout()
		elif local_room:
			teams.ready_kit(teams.players[1])
			apply_team_state(view_for(1))

func reset_course():
	var default_route := Arena.CLASSIC if arena_id == 0 else 0
	arena.course(default_route if trial_index < 0 else trial_index)
	trial_record = false
	if trial_index >= 0:
		pending_boosts.clear()
		pending_flight = 0
		pilot.forward_blast = false
		pilot.spawn = arena.start_point
		pilot.reset()
		last_deaths = pilot.deaths
		var direction := pilot.spawn.direction_to(arena.points[0])
		yaw = atan2(-direction.x,-direction.z)
		pitch = minf(0,asin(direction.y))

	assisted = modifier_id != Pilot.Modifier.STANDARD
	notice = 0
	gate = 0
	running = false
	clock = 0
	arena.mark_gate(arena.points.size() if exploring else 0)

func course_tick(start: Vector3):
	if exploring:
		if pilot.boundary_expired(): pilot.reset()
		return
	var points: Array = arena.points
	if trial_index >= 0 and gate == points.size(): return
	if (solo or local_room) and pilot.safe and pilot.boundary_expired():
		assisted = true
		pilot.reset()
		if gate > 0: pilot.position = points[gate-1]
		var target: Vector3 = points[gate % points.size()]
		var direction := pilot.position.direction_to(target)
		yaw = atan2(-direction.x, -direction.z)
		pitch = asin(direction.y)
		tell("Checkpoint   /   %02d" % gate)
		return
	if pilot.deaths!=last_deaths:
		last_deaths = pilot.deaths
		reset_course()
		tell("Respawned")
		return
	if gate>=points.size():
		return
	if not running and pilot.position.distance_to(pilot.spawn)>0.01:
		running = true
	if running:
		if pilot.safe: assisted = true
		clock += Pilot.DT
	if arena.crossed_gate(gate, start, pilot.position):
		gate += 1
		sounds.play("gate")
		arena.mark_gate(gate)
		if gate==points.size():
			sounds.speak("objective",3)
			running = false
			tell("Assisted finish" if assisted else "Course complete")
			if not assisted and (best==0 or clock<best):
				best = clock
				if trial_index >= 0: save_trial_best()

var previous_eye := Vector3.ZERO
var view_fraction := 1.0

func rocket_position(fraction: float) -> Vector3:
	var rocket: Array = pilot.rockets[pilot.remote_index]
	return rocket[0]-rocket[1]*Pilot.DT*(1.-fraction)

func follow_rocket(fraction: float):
	var at := rocket_position(fraction)
	var heading: Vector3 = pilot.rockets[pilot.remote_index][1].normalized()
	var basis := Basis.looking_at(heading,Vector3.RIGHT if absf(heading.y) > .9999999 else Vector3.UP)
	var behind := at+basis*Vector3(0,1.35,5.)
	var wall := pilot.ray(at,behind)
	camera.position = wall.position+wall.normal*.15 if wall else behind
	# Keep the crosshair close to the flight path, with the rocket below it.
	camera.basis = basis.rotated(basis.x,-.025)

func _process(dt: float):
	if not dedicated:
		view_fraction = 1.0
		if not in_lobby: prediction.apply_snapshot(pilot)
		if mouse_free: capture_hint.visible = not bindings.using_pad
		if is_physics_processing() and not in_lobby and not menu and not spectating and not team_view.follow_slot:
			# Keep aim current even between simulation steps. Only blend
			# consecutive eye positions, never a respawn or large correction.
			var eye := pilot.position+pilot.eye_offset+prediction.view_offset
			if previous_eye.distance_squared_to(eye) < Pilot.MAX_VIEW_STEP_SQ:
				view_fraction = Engine.get_physics_interpolation_fraction()
			camera.position = previous_eye.lerp(eye,view_fraction)
			camera.rotation = Vector3(pitch,yaw,0)
			if pilot.controlling_rocket(): follow_rocket(Engine.get_physics_interpolation_fraction())
		tool_view.draw_tools(self,dt)

func _physics_process(_dt):
	# Drain guest inputs before deciding which controls to simulate. The
	# scene tree's normal frame poll can otherwise be one physics step late.
	if connected and not in_lobby and inbox and multiplayer.is_server():
		multiplayer.poll()
	if rtc:
		var failure := rtc.poll()
		if failure:
			if local_room:
				cancel_invite(failure)
				return
			return_to_menu(failure)
			return
	if in_lobby:
		notice -= Pilot.DT
		if multiplayer.is_server():
			expire_joins()
			action_budget.clear()
		hud.queue_redraw()
		return
	var start := pilot.position
	previous_eye = start+pilot.eye_offset+prediction.view_offset
	var cmd := input_frame()
	var old_hp := pilot.hp
	var deaths := pilot.deaths
	if local_room and (menu or team_view.open):
		hud.queue_redraw()
		return
	if local_room and trial_index >= 0:
		step_roster(cmd)
		apply_team_state(view_for(1))
	elif practice_mode:
		if menu or team_view.open or teams.phase == "result":
			hud.queue_redraw()
			return
		var commands := {}
		if training:
			commands = training.prepare()
		elif tutorial:
			for id in bots: commands[id] = tutorial.bot(id)
		else:
			commands = bot_roster.commands(teams,bots)
		if tutorial: tutorial.drill.before_tick()
		step_roster(cmd,commands)
		if training: training.observe(start)
		apply_team_state(view_for(1))
		if tutorial: tutorial.observe(cmd)
	elif solo:
		if not menu and not team_view.open:
			if not teams.armed: solo_loadout()
			step_roster(cmd)
			apply_team_state(view_for(1))
	elif multiplayer.is_server() and connected:
		var begin := Time.get_ticks_usec()
		host_tick(cmd)
		host_usec += Time.get_ticks_usec() - begin
		host_samples += 1
		if host_samples >= 60:
			if teams.active:
				print("TEAM pilots=%d host_us_per_tick=%d snapshot_bytes_per_60_ticks=%d" % [roster.size(),host_usec/host_samples,team_bytes])
			host_usec = 0
			host_samples = 0
			team_bytes = 0
	elif connected and not spectating:
		var batch := prediction.predict(pilot,cmd)
		if can_send(1): submit.rpc_id(1,prediction.tick,batch)
		if prediction.tick % 60 == 0 and multiplayer.multiplayer_peer is ENetMultiplayerPeer:
			var peer := multiplayer.multiplayer_peer as ENetMultiplayerPeer
			var server := peer.get_peer(1)
			var rtt := server.get_statistic(ENetPacketPeer.PEER_ROUND_TRIP_TIME)
			link_rtt = rtt
			print("LINK tick=%d rtt_ms=%d corrections=%d" % [prediction.tick, rtt, prediction.corrections])
	if connected and not in_lobby and not multiplayer.is_server() and team_state.get("active",false) and multiplayer.multiplayer_peer is ENetMultiplayerPeer:
		snapshot_wait += 1
		if snapshot_wait % SNAPSHOT_RETRY == 0:
			multiplayer.send_bytes(SNAPSHOT_REQUEST.to_ascii_buffer(),1,MultiplayerPeer.TRANSFER_MODE_RELIABLE)
	if not dedicated:
		if ((solo and not menu) or connected) and pilot.tool_cue:
			sounds.ability(pilot.tool_cue,pilot.position,true)
			team_view.emitter.kick = 1.
		if ((solo and not menu) or connected) and pilot.boosted:
			team_view.pulse(pilot.pulse_origin,team_view.boost_color(),true)
			sounds.play("pulse")
			old_hp -= pilot.boost_cost
		# Team impacts arrive with a deduplicated incoming sequence.
		if not pilot.team_mode and (pilot.took_damage(old_hp) or deaths != pilot.deaths):
			sounds.play("impact")
		if ((solo and not menu) or connected) and not (connected and not local_room and trial_index >= 0) and not pilot.team_mode and not cmd[3] & Pilot.RESET: course_tick(start)
		if deaths != pilot.deaths or cmd[3] & Pilot.RESET: previous_eye = pilot.position+pilot.eye_offset
		camera.position = pilot.position+pilot.eye_offset+prediction.view_offset
		camera.rotation = Vector3(pitch,yaw,0)
		if pilot.controlling_rocket(): follow_rocket(1.)
		opponent.visible = have_other and not team_view.active
		opponent.rotation.y = remote_yaw
		if opponent.visible: pose_chaser()
		opponent.position = opponent.position.lerp(other_pos,0.32)
		notice -= Pilot.DT
		hud.queue_redraw()

func start_training(map: int,options: Dictionary):
	offline("",true)
	training = preload("res://training_run.gd").new()
	training.setup(self,map,options)
	team_view.active = teams.active
	show_menu(false)

func training_menu(summary := ""):
	go_home()
	hangar.select_mode("solo")
	hangar.practice.open(summary)

func start_tutorial():
	offline("",true)
	arena.free()
	arena = Arena.new()
	arena.training_range = true
	add_child(arena)
	configure_pilot(pilot)
	tutorial = preload("res://training_range.gd").new()
	hud.add_child(tutorial)
	tutorial.setup(self)

func start_practice(fight: bool):
	if arena.pending: load_arena(arena_id)
	practice_mode = "bots" if fight else "solo"
	# Keep the opening encounter in the unobstructed lane south of the ring.
	var starts := [Vector3(-4,0.903,44), Vector3(-4,0.903,12),
		Vector3(4,0.903,44), Vector3(4,0.903,12)] if fight else [
		Vector3(0,0.903,42), Vector3(0,0.903,30), Vector3(6,0.903,26)]
	var roles := [inventory.role,"Hacker","Operator","Rogue"]
	for i in starts.size():
		var id := i+1
		var body := pilot if id == 1 else Pilot.new()
		configure_pilot(body)
		if id != 1:
			add_child(body)
			bots[id] = preload("res://practice_bot.gd").new(fight)
			bots[id].seed_value = i
		body.tool_id = id
		roster[id] = body
		teams.join(id,body,"")
		var player: Dictionary = teams.players[id]
		player.next = roles[i]
		if id == 1: player.loadout = inventory.loadout.duplicate()
		player.practice_spawn = starts[i]
		if not fight and id != 1: player.team = 1
		if id != 1: headings[id] = PI
	teams.action(1,"sandbox",{})
	teams.action(1,"settings",{"size":2,"duration":120,"respawns":1})
	if fight:
		bot_roster.equip(teams,bots,"sandbox")
		teams.action(1,"start",{})
	apply_team_state(view_for(1))

func restart_practice():
	if training:
		start_training(training.map,training.options)
		return
	var fight := practice_mode == "bots"
	offline("")
	start_practice(fight)
	wait_for_jump_release = Input.is_action_pressed("jump")

func step_roster(cmd: Array, commands := {}):
	if 1 in roster and not cmd[3] & Pilot.GUIDE: teams.aim(1,cmd[0],cmd[1])
	if teams.armed:
		# The initial press is reliable. Sustain the cadence on the host's physics clock.
		for id in roster:
			if commands.has(id) or id not in teams.players: continue
			var p: Dictionary = teams.players[id]
			if p.body and p.body.hammer: continue
			var weapon: String = teams.combat.weapon_kit(p).name
			if weapon == "Revolver" and p.salvo and p.cooldown <= 1 and id in inbox:
				# A batch can contain aim samples from after this fan round.
				# Match the shot to the coin's clock without changing live facing.
				var stream: Stream = inbox[id]
				var due := stream.motion_tick()+1
				if due < stream.newest and stream.queued.has(due):
					var sample: Array = stream.queued[due]
					if not sample[3] & Pilot.GUIDE:
						p.commands.fan_aim = TeamMatch.aim_direction(sample[0],sample[1])
			# Never turn a held button into a charge or release on a different weapon.
			if not p.armor and weapon not in ["Sniper","Minigun","Mirage","Autocannon","Twin Fang"]: continue
			if p.reload > 1 or (p.cooldown > 1 and p.role != "Operator"): continue
			if p.commands.has("fire"): continue
			var spinning: bool = id != 1 and weapon == "Minigun" and p.charging > 0
			var flags: int = cmd[3] if id == 1 else inbox[id].combat_flags(spinning)
			if flags & Pilot.AUTO_FIRE and not flags & Pilot.UTILITY:
				if teams.action(id,"fire",{}) == "" and id != 1:
					inbox[id].last_auto_tick = inbox[id].next_tick
			elif spinning and inbox[id].holding_fire():
				# A brief gap can sustain the motor, but cannot authorize a shot.
				p.commands.spin = true
		teams.before_tick()
	var pilots := roster.values()
	# Joins normally arrive in tool order. A reconnect can change that.
	var previous := -1
	for body: Pilot in pilots:
		if body.tool_id < previous:
			pilots.sort_custom(func(a,b): return a.tool_id < b.tool_id)
			break
		previous = body.tool_id
	# Sweeps skip their owner. Share one ordered view for this tick.
	var targets := [] if teams.phase == "trial" else pilots
	if teams.armed and teams.phase != "trial":
		for player in teams.players.values():
			if player.mirage:
				if is_same(targets,pilots): targets = pilots.duplicate()
				targets.append(player.mirage.actor.body)
	for body: Pilot in pilots:
		body.defer_motion = true
		body.tool_targets = targets
	if 1 in roster: pilot.step(cmd)
	headings[1] = yaw
	for id in roster:
		if id == 1: continue
		if training and not training.targets.paths[id].physics:
			# Choreographed targets follow the training path instead of gravity.
			var target: Pilot = roster[id]
			target.tool_blasts.clear()
			target.tool_cue = ""
			if not target.disabled: Pilot.Utility.advance_pulses(target)
			continue
		if commands.has(id):
			roster[id].step(commands[id])
			headings[id] = commands[id][0]
			continue
		var stream: Stream = inbox[id]
		stream.advance(roster[id])
	# Resolve shared constraints in stable order, before either endpoint moves.
	for body: Pilot in pilots: body.solve_tether()
	for body: Pilot in pilots: body.finish_motion()
	if teams.armed: teams.after_tick()
	# Include the final capsule contact response in the guest's prediction.
	for body: Pilot in pilots:
		if body.tethered and roster.has(body.anchor_id):
			var endpoint: Pilot = roster[body.anchor_id]
			body.anchor = endpoint.position
			body.anchor_velocity = Vector3.ZERO if endpoint.frozen else endpoint.velocity

func race_tick(starts: Dictionary):
	for id in roster:
		var body: Pilot = roster[id]
		var run: Dictionary = race[id]
		if body.step_event in ["reset","death"]:
			run.gate = 0
			run.ticks = 0
			continue
		if run.gate >= arena.points.size(): continue
		if run.ticks or body.position.distance_to(body.spawn) > 0.1: run.ticks += 1
		if arena.crossed_gate(run.gate,starts[id],body.position):
			run.gate += 1
			if run.gate == arena.points.size() and (not run.best or run.ticks < run.best):
				run.best = run.ticks

func host_tick(cmd: Array):
	chase_ticks += 1
	var starts := {}
	for id in roster: starts[id] = roster[id].position
	expire_joins()
	action_budget.clear()
	var commands := bot_roster.commands(teams,bots)
	step_roster(cmd,commands)
	if teams.phase == "trial": race_tick(starts)
	var shared := {}
	var sending := chase_ticks % 3 == 0
	if not dedicated:
		# Entering or leaving team play can change the host's kit or course
		# in apply_team_state. Build the guest view afterwards on those ticks.
		if sending and (inbox or spectators) and teams.active == team_state.get("active",false):
			shared = broadcast_views()
		apply_team_state(view_for(1,shared))
	if sending:
		var confirm_roster := roster_pending and teams.active and multiplayer.multiplayer_peer is ENetMultiplayerPeer
		roster_pending = false
		for group in [spectators,roster]:
			for id in group:
				if id==1 or not can_send(id): continue
				if not shared: shared = broadcast_views()
				send_team_state(id,view_for(id,shared),confirm_roster)
	if teams.active:
		have_other = false
		if chase_ticks % 2 == 0:
			for id in roster:
				if id==1 or not can_send(id): continue
				var state: Array = inbox[id].snapshot(roster[id])
				team_bytes += var_to_bytes(state).size()
				sync_pilot.rpc_id(id,inbox[id].tick,state)
		return
	var interrupted := false
	for id in roster:
		if roster[id].step_event:
			record_event(roster[id].step_event,id)
			interrupted = true
	if interrupted:
		touching = roster.size()==2 and roster[hunter].position.distance_to(other(hunter).position)<=CATCH_RADIUS
	else:
		check_tag(starts)
	if Engine.get_physics_frames()%2==0:
		for id in roster:
			if id==1: continue
			var remote = other(id)
			if not can_send(id): continue
			sync_state.rpc_id(id,inbox[id].tick,inbox[id].snapshot(roster[id]),remote.position if remote else Vector3.ZERO,remote!=null,tag,hunter,count,remote.deployed if remote else false,headings.get(roster.find_key(remote),0.0),remote.crouched if remote else false)
	if not dedicated and not spectating:
		have_other = roster.size()==2
		if have_other:
			other_pos = other(1).position
			remote_wings = other(1).deployed
			remote_crouched = other(1).crouched
			remote_yaw = headings.get(roster.find_key(other(1)),0.0)

func return_to_menu(reason: String):
	# A disconnect invalidates the settings opener. Closing a binding dialog
	# must not reopen the preferences over the recovery menu.
	settings.editing = false
	settings.opener = null
	settings.hide()
	if hangar and (hangar.visible or (rtc and not rtc.hosting and hangar.mode == "join")):
		# Hangar.failed() returns home with an empty reason. Record it before teardown.
		finish_connection(reason)
		if pad_keyboard.visible: pad_keyboard.finish(false)
		if bindings.visible: bindings.close()
		hangar.failed(reason)
		return
	offline(reason)
	if pad_keyboard.visible: pad_keyboard.finish(false)
	if bindings.visible: bindings.close()
	show_menu(true)

func offline(reason: String, defer_world := false):
	finish_connection(reason)
	exploring = false
	link_rtt = 0
	pilot_names.clear()
	rename_after.clear()
	var restore := training != null or tutorial != null
	if training:
		modifier_id = training.saved_modifier
		arena_id = training.saved_arena
		training = null
	if tutorial:
		modifier_id = tutorial.saved_modifier
		tutorial.hide()
		tutorial.queue_free()
		tutorial = null
	chat.reset()
	chat.muted.clear()
	local_room = false
	race.clear()
	lobby_course = 0
	lobby_roles.clear()
	lobby_teams.clear()
	spectating = false
	for seat in spectators.values():
		if seat.body != pilot: seat.body.queue_free()
	spectators.clear()
	bot_levels.clear()
	in_lobby = false
	round_tick = 0
	wait_for_jump_release = false
	practice_mode = ""
	bots.clear()
	bot_roster.reset()
	parked_bots.clear()
	pending_boosts.clear()
	pending_flight = 0
	if trial_index >= 0: best = 0
	trial_index = -1
	equip(inventory.role)
	if team_view: team_view.clear()
	teams.clear()
	arena.set_spawn_cover(false)
	teams.settings.friendly = bool(modifier_id & Pilot.Modifier.FRIENDLY_FIRE)
	teams.settings.impact = not (modifier_id & Pilot.Modifier.NO_IMPACT)
	team_state.clear()
	roster_pending = false
	snapshot_wait = 0
	snapshot_replies.clear()
	last_team_tick = -1
	assembling_tick = -1
	fragments.clear()
	pilot.team_mode = false
	pilot.disabled = false
	pilot.frozen = false
	pilot.motion_rate = 1.
	pilot.armored = false
	pilot.continuous = false
	pilot.healing_blocked = false
	var old := multiplayer.multiplayer_peer
	if rtc: stop_rtc()
	elif old: old.close()
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	for body in roster.values():
		if body!=pilot: body.queue_free()
	roster.clear()
	pending.clear()
	headings.clear()
	inbox.clear()
	prediction = Stream.new()
	connected = false
	have_other = false
	solo = true
	tag = false
	count = 0
	touching = false
	events.clear()
	chase_ticks = 0
	pilot.online = false
	pilot.tool_id = 0
	pilot.tool_targets = []
	if local_arena >= 0:
		modifier_id = local_modifier
		restore = restore or arena_id != local_arena
		arena_id = local_arena
		local_arena = -1
	if restore:
		arena.free()
		arena = Arena.new()
		arena.arena_id = arena_id
		arena.pending = defer_world
		add_child(arena)
		configure_pilot(pilot)
		best = 0
	elif arena.pending and not defer_world:
		load_arena(arena_id)
	pilot.tuning = practice_tuning
	pilot.spawn = Arena.START
	pilot.safe = bool(modifier_id & Pilot.Modifier.NO_IMPACT)
	pilot.forward_blast = false
	pilot.reset()
	reset_course()
	# Connection failures have already been logged with safe details.
	if reason: show_notice(reason)

func _exit_tree():
	finish_connection("")
	stop_rtc()

func finish_connection(reason: String):
	if net_log.attempt:
		net_log.finish(reason,rtc.details() if rtc else "")

func can_send(id: int) -> bool:
	return not bots.has(id) and (not rtc or rtc.channels_open(id))

func stop_rtc():
	if rtc:
		rtc.close()
		rtc = null
	if signaling:
		signaling.stop()
		signaling.queue_free()
		signaling = null

var room_service := "public"
var rtc_endpoint := ""

func can_share_room_code() -> bool:
	return connected and rtc != null and rtc.hosting and rtc_endpoint == room_service \
		and not rtc.deadline and (not rtc.broker or not rtc.broker.offline)

func room_progress(words: String):
	tell(words)
	if hangar and hangar.brief.is_visible_in_tree():
		hangar.update_room_code(words)
	panel.refresh()

var copy_callback

func copy_room_code():
	if not can_share_room_code(): return
	if OS.has_feature("web"):
		var bridge = JavaScriptBridge.get_interface("koRoomCode")
		if bridge:
			if not copy_callback:
				copy_callback = JavaScriptBridge.create_callback(room_copy_finished)
			bridge.copy(room,copy_callback)
		else:
			room_progress("Copy the displayed code manually")
		return
	DisplayServer.clipboard_set(room)
	tell("Room code copied")

func room_copy_finished(args: Array):
	if can_share_room_code():
		room_progress("Room code copied" if args[0] else "Copy the selected code manually")

func start_rtc(create: bool, signal_url := ""):
	offline("")
	var target := address.text.strip_edges()
	if signal_url:
		target = signal_url
	elif create and target == "127.0.0.1":
		signaling = Signaling.new()
		add_child(signaling)
		var result := signaling.start("0.0.0.0",RtcRoom.SIGNAL_PORT)
		if result != OK:
			net_log.begin(true,"webrtc","port=%d" % RtcRoom.SIGNAL_PORT)
			net_log.error("listen",result)
			return_to_menu("Signaling port %d unavailable" % RtcRoom.SIGNAL_PORT)
			return
	var failure := open_rtc(create,target,code.text)
	if failure:
		return_to_menu(failure)
		return
	solo = false
	if create:
		multiplayer.multiplayer_peer = rtc.peer
		begin_host()
	show_menu(false)
	tell("Creating room..." if create else "Joining room...")

func open_rtc(create: bool, target: String, requested: String) -> String:
	rtc_endpoint = target
	rtc = RtcRoom.new()
	net_log = rtc.trace
	rtc.capacity = 8 if dedicated else 7
	var failure := rtc.open(create,target,requested)
	if failure: return failure
	rtc.waiting.connect(room_ready)
	rtc.progress.connect(room_progress)
	rtc.guest_left.connect(depart)
	rtc.assigned.connect(func(): multiplayer.multiplayer_peer = rtc.peer)
	room = rtc.code
	code.text = room
	return ""

func room_ready():
	if local_room:
		# The local lobby and the new WebRTC server both assign the host ID 1.
		multiplayer.multiplayer_peer = rtc.peer
		local_room = false
	print("WebRTC room ready")
	if hangar and hangar.brief.is_visible_in_tree():
		hangar.ready_to_play("Share this code with friends.")
	message = "Room ready"
	notice = 3

func host():
	offline("")
	net_log.begin(true,"enet","port=%d" % PORT)
	room = code.text
	var peer := ENetMultiplayerPeer.new()
	if net_log.error("create_server",peer.create_server(PORT,8)):
		net_log.finish("Port unavailable")
		tell("Port unavailable")
		return
	multiplayer.multiplayer_peer = peer
	net_log.stage = "listening"
	net_log.event("room_ready")
	begin_host()
	show_menu(false)
	tell("Hosting on UDP %d" % PORT)

var pilot_names := {}
var rename_after := {}

func pilot_name(id: int, slot: int) -> String:
	if id > 2147483647: return "Bot %d"%(id-2147483647)
	return pilot_names.get(id,"Pilot %02d"%slot)

func assign_name(id: int, requested: String, previous_id := 0):
	var clean := ""
	for ch in requested.left(16):
		var code := ch.unicode_at(0)
		if code < 32 or (code >= 127 and code <= 159): continue
		if (code >= 0x200b and code <= 0x200f) or (code >= 0x2028 and code <= 0x202e) or (code >= 0x2060 and code <= 0x206f): continue
		clean += ch
	clean = clean.strip_edges()
	var taken := []
	for peer in pilot_names:
		if peer != id: taken.append(pilot_names[peer].to_lower())
	var base := clean if clean else "Pilot"
	var index := 1
	if not clean: clean = "Pilot 01"
	while clean.to_lower() in taken:
		index += 1
		clean = base+" %02d"%index
	pilot_names[id] = clean
	chat.restore_mute(previous_id,id)
	broadcast_names(previous_id,id)
	if in_lobby and not dedicated: panel.refresh_roster()

func broadcast_names(previous_id := 0, current_id := 0):
	for peer in inbox:
		if can_send(peer): sync_names.rpc_id(peer,pilot_names,previous_id,current_id)

@rpc("authority","call_remote","reliable")
func sync_names(names: Dictionary, previous_id: int, current_id: int):
	for peer in pilot_names:
		if not names.has(peer): chat.drop_speaker(peer)
	chat.restore_mute(previous_id,current_id)
	pilot_names = names
	if in_lobby: panel.refresh_roster()

@rpc("any_peer","call_remote","reliable")
func rename_pilot(requested: String):
	if not multiplayer.is_server(): return
	var id := multiplayer.get_remote_sender_id()
	var now := Time.get_ticks_msec()
	if id not in inbox or now < rename_after.get(id,0): return
	rename_after[id] = now+500
	assign_name(id,requested)

func begin_host():
	solo = false
	connected = true
	pilot.online = true
	if "--no-impact" in OS.get_cmdline_user_args(): modifier_id |= Pilot.Modifier.NO_IMPACT
	if not dedicated:
		roster[1] = pilot
		pilot.tool_id = 1
		hunter = 1
		teams.join(1,pilot,"host")
		assign_name(1,settings.callsign.text)
		teams.players[1].next = inventory.role
		teams.players[1].loadout = inventory.loadout.duplicate()
		teams.ready_kit(teams.players[1])
	tag = dedicated
	if "--teams" in OS.get_cmdline_user_args(): team_action("sandbox")

func expire_joins():
	var now := Time.get_ticks_msec()
	for id in pending.keys():
		var deadline: int = pending[id]
		if now < absi(deadline): continue
		if deadline > 0:
			reject_join(id,"Join timed out")
		else:
			pending.erase(id)
			if rtc: rtc.drop(id)
			else: multiplayer.multiplayer_peer.disconnect_peer(id,true)

func reject_join(id: int, reason: String):
	# Give reliable delivery time before dropping an unresponsive peer.
	net_log.event("registration_rejected",'peer=%d reason="%s"' % [id,reason])
	pending[id] = -(Time.get_ticks_msec()+1000)
	if can_send(id): rejected.rpc_id(id,reason)

func join_room():
	offline("")
	net_log.begin(false,"enet","port=%d" % PORT)
	room = code.text
	var peer := ENetMultiplayerPeer.new()
	if net_log.error("create_client",peer.create_client(address.text.strip_edges(),PORT)):
		net_log.finish("Invalid address")
		tell("Invalid address")
		return
	net_log.stage = "connecting"
	net_log.event("connecting")
	multiplayer.multiplayer_peer = peer
	solo = false
	show_menu(false)
	tell("Connecting...")

func register_with_host():
	if solo: return
	net_log.event("transport_connected",rtc.peer_details(1) if rtc else "peer=1")
	if not can_send(1):
		net_log.event("registration_skipped","channels_open=false")
		return
	net_log.stage = "registration"
	var result := rpc_id(1,register.get_method(),VERSION,room,rejoin_key(),inventory.role,settings.callsign.text,inventory.loadout)
	if not net_log.error("register",result,1):
		net_log.event("registration_sent","protocol=" + VERSION)

@rpc("any_peer","call_remote","reliable")
func register(version: String, supplied: String, token := "", role := "Hacker", callsign := "", loadout: Dictionary = {}):
	if not multiplayer.is_server(): return
	var id := multiplayer.get_remote_sender_id()
	if pending.get(id,0)<=0 or not can_send(id): return
	if supplied!=room:
		reject_join(id,"Incorrect room code")
		return
	if version!=VERSION:
		reject_join(id,"Incompatible game version")
		return
	if token.length()!=64 or not token.is_valid_hex_number():
		reject_join(id,"Invalid pilot identity")
		return
	if teams.phase == "trial":
		reject_join(id,"Time trial in progress")
		return
	if not teams.active and roster.size()>=2:
		reject_join(id,"Room full")
		return
	pending.erase(id)
	var body := Pilot.new()
	configure_pilot(body)
	body.online = true
	body.safe = pilot.safe
	body.tuning = pilot.tuning
	if roster.size() and roster.values()[0].spawn==Arena.START:
		body.spawn = Arena.START+Vector3(3,0,4)
	add_child(body)
	var previous_id := 0
	loadout = inventory.valid_loadout(loadout)
	if in_lobby:
		spectators[id] = {"body":body,"token":token,"role":role if role in TeamMatch.ROLES else "Hacker","loadout":loadout}
	else:
		# Only a successful return to a reserved slot can transfer a mute.
		# The private token stays on the server.
		for pilot_state in teams.players.values():
			if not pilot_state.body and pilot_state.token == token:
				previous_id = pilot_state.id
				break
		var error := teams.join(id,body,token)
		if error:
			body.queue_free()
			reject_join(id,error)
			return
		roster[id] = body
		if not previous_id: teams.players[id].loadout = loadout
		if teams.phase == "pursuit":
			teams.players[id].next = role if role in TeamMatch.ROLES else "Hacker"
			teams.ready_kit(teams.players[id])
	body.tool_id = id
	inbox[id] = Stream.new()
	if id in roster and not hunter in roster: hunter = id
	assign_name(id,callsign,previous_id)
	var result := rpc_id(id,welcome.get_method(),body.spawn,body.tuning,body.safe,arena_id,modifier_id)
	if not net_log.error("welcome",result,id):
		net_log.event("welcome_sent","peer=%d" % id)
	if rtc: rtc.deadline = 0
	tell("Pilot joined")
	if in_lobby: publish_lobby()
	else: roster_pending = true

@rpc("authority","call_remote","reliable")
func rejected(reason: String):
	# Only known host responses are safe to repeat in the log.
	var known := ["Join timed out","Incorrect room code","Incompatible game version","Invalid pilot identity",
		"Time trial in progress","Room full","Already joined","Slot in use","Match in progress"]
	finish_connection(reason if reason in known else "Join rejected by host")
	return_to_menu(reason)

@rpc("authority","call_remote","reliable")
func welcome(at: Vector3, tuning: String, safe: bool, map_id: int, modifier: int):
	if modifier < 0 or (modifier & ~Pilot.MODIFIER_MASK) != 0:
		offline("Unsupported modifier")
		return
	if map_id < 0 or map_id >= Catalog.NAMES.size():
		offline("Unsupported arena")
		return
	if tuning not in Pilot.TUNING:
		offline("Unsupported movement preset")
		return
	local_arena = arena_id
	local_modifier = modifier_id
	modifier_id = modifier
	load_arena(map_id)
	reset_course()
	if team_state.get("active",false): arena.mark_gate(arena.points.size())
	pilot.online = true
	pilot.safe = safe
	pilot.tuning = tuning
	pilot.spawn = at
	pilot.reset()
	connected = true
	if rtc: rtc.deadline = 0
	net_log.stage = "connected"
	net_log.event("welcome_received","peer=1")
	tell("Connected")

var lobby_refresh_pending := false

func flush_departures():
	lobby_refresh_pending = false
	if connected and multiplayer.is_server():
		broadcast_names()
		if in_lobby: publish_lobby()

func depart(id: int):
	if id in pending or id in spectators or id in roster:
		net_log.event("peer_disconnected","peer=%d pending=%s" % [id,id in pending])
	snapshot_replies.erase(id)
	chat.drop_speaker(id)
	pilot_names.erase(id)
	rename_after.erase(id)
	if rtc and rtc.hosting and rtc.connections.has(id): rtc.drop.call_deferred(id)
	pending.erase(id)
	# ENet may already have closed other peers in the same poll. Let every
	# departure remove its inbox before sending the remaining pilots a roster.
	if not lobby_refresh_pending and (id in spectators or id in roster):
		lobby_refresh_pending = true
		flush_departures.call_deferred()
	if id in spectators:
		spectators[id].body.queue_free()
		spectators.erase(id)
		inbox.erase(id)
	if id in roster:
		roster_pending = true
		race.erase(id)
		teams.leave(id)
		roster[id].queue_free()
		roster.erase(id)
		inbox.erase(id)
		headings.erase(id)
		count = 0
		touching = false
		if roster.size(): hunter = roster.keys()[0]
		tell("Pilot left")

@rpc("any_peer","call_remote","unreliable_ordered")
func submit(tick: int, batch: Array):
	if not multiplayer.is_server(): return
	var id := multiplayer.get_remote_sender_id()
	if in_lobby or id not in inbox or id in spectators: return
	var stream: Stream = inbox[id]
	stream.receive(tick,batch)
	# Track with the newest validated view, independent of movement playout delay.
	if stream.queued.has(tick):
		var cmd: Array = stream.queued[tick]
		if cmd[3] & Pilot.GUIDE: return
		headings[id] = cmd[0]
		teams.aim(id,cmd[0],cmd[1])

@rpc("authority","call_remote","unreliable_ordered")
func sync_state(tick: int, values: Array, pos: Vector3, present: bool, tagging: bool, leader: int, total: int, wings: bool, facing: float, crouched: bool):
	if not connected or in_lobby or tick < round_tick: return
	prediction.receive_snapshot(tick,values)
	have_other = present
	other_pos = pos
	remote_wings = wings
	remote_crouched = crouched
	remote_yaw = facing
	tag = tagging
	hunter = leader
	count = total

func other(id: int):
	for k in roster:
		if k!=id: return roster[k]
	return null

const CATCH_RADIUS := 2.0

func check_tag(starts: Dictionary):
	if roster.size()!=2: return
	var a: Pilot = roster[hunter]
	var b: Pilot = other(hunter)
	var start_a: Vector3 = starts[hunter]
	var start_b: Vector3 = starts[roster.find_key(b)]
	var offset := start_a - start_b
	var travel := (a.position - b.position) - offset
	if offset.length() > CATCH_RADIUS: touching = false
	if not tag: return
	var t := 0.0
	if travel.length_squared() > 0:
		t = clampf(-offset.dot(travel)/travel.length_squared(), 0, 1)
	var close_a := start_a.lerp(a.position,t)
	var close_b := start_b.lerp(b.position,t)
	if not touching and close_a.distance_to(close_b) <= CATCH_RADIUS and not a.ray(close_a,close_b):
		touching = true
		count += 1
		record_event("catch",hunter)


@rpc("any_peer","call_remote","reliable")
func request_mode(swap: bool):
	if not in_lobby and not teams.active and dedicated and multiplayer.is_server() and roster.size() and roster.keys()[0]==multiplayer.get_remote_sender_id():
		change_mode(swap)

func change_mode(swap: bool):
	if swap:
		if roster.size()!=2: return
		hunter = roster.keys()[1] if hunter==roster.keys()[0] else roster.keys()[0]
	else:
		tag = not tag
	record_event("swap" if swap else ("tag" if tag else "free"),hunter)
	count = 0


func rejoin_key() -> String:
	var endpoint := rtc_endpoint if rtc else address.text
	var key := (endpoint + "|" + room).sha256_text()
	if credentials.has(key): return credentials[key]
	var cache := ConfigFile.new()
	var persist := DisplayServer.get_name() != "headless"
	if persist: cache.load("user://pilots.cfg")
	var token = cache.get_value("rooms",key,"")
	if not token is String or token.length()!=64 or not token.is_valid_hex_number():
		token = Crypto.new().generate_random_bytes(32).hex_encode()
		if persist:
			cache.set_value("rooms",key,token)
			cache.save("user://pilots.cfg")
	credentials[key] = token
	return token

func manages(id: int) -> bool:
	return id==1 or (dedicated and not inbox.is_empty() and inbox.keys()[0]==id)

func can_manage() -> bool:
	return connected and (multiplayer.is_server() or team_state.get("manager",false))

func public_roster(viewer := -1, originals := {}) -> Dictionary:
	var rows := teams.public_roster()
	for key in roster:
		if not rows.has(key): continue
		var body: Pilot = roster[key]
		var row: Dictionary = rows[key]
		if training and key in training.targets.paths: training.targets.describe(key,row)
		if body.wall_running: row.wall_normal = body.wall_normal
		row.position = body.position
		row.velocity = body.velocity
		row.ground = body.ground
		row.crouched = body.crouched
		row.axis = body.axis
		row.deployed = body.deployed
		row.yaw = headings.get(key,0.0)
		row.pitch = asin(clampf(teams.players[key].look.y,-1,1))
		if viewer < 0 or key == viewer or body.disabled or not (body.tethered or body.hook_flying or body.rockets): continue
		# The owner predicts these tools locally. Keep their unadorned row.
		if viewer == 0:
			originals[key] = row
			row = row.duplicate()
			rows[key] = row
		ToolView.describe(body,row)
	return rows

# One read-only set of public rows for this broadcast. No data survives
# into the next broadcast, even when a pilot switches kits on the same tick.
func broadcast_views() -> Dictionary:
	var shared := teams.broadcast_views()
	shared.originals = {}
	shared.players = public_roster(0,shared.originals)
	return shared

func view_for(id: int, shared: Dictionary = {}) -> Dictionary:
	var motion_tick := -1
	if id in inbox:
		var stream: Stream = inbox[id]
		motion_tick = stream.motion_tick()
	var rows: Dictionary = shared.players if shared else public_roster(id)
	if shared and id in shared.originals:
		rows = rows.duplicate()
		rows[id] = shared.originals[id]
	var state := teams.state_for(id,rows,motion_tick,shared)
	state.manager = manages(id)
	state.spectating = id in spectators
	if teams.phase == "trial":
		state.active = false
		if not local_room and not solo: state.race = race.duplicate(true)
		state.course = lobby_course
	return state

func apply_team_state(state: Dictionary):
	sync_spawn_cover(state.phase)
	if team_state and state.phase != team_state.get("phase") and state.phase in ["pursuit","sandbox","live"]:
		team_view.death_feed.clear()
	var id := multiplayer.get_unique_id()
	spectating = state.get("spectating",false)
	if spectating:
		team_state = state
		return
	if state.active and state.phase == "live" and state.settings.mode == "ctf" and team_state.get("phase") == "live":
		for side in 2:
			if state.wins[side] > team_state.wins[side]:
				sounds.play("gate")
				if state.players.get(id,{}).get("team",-1) == side: sounds.speak("objective",3)
				tell("%s captured the hammer!   %d / 3"%[TeamMatch.TEAM_NAMES[side],state.wins[side]])
	if state.has("race"):
		var run: Dictionary = state.race[id]
		if gate < run.gate:
			sounds.play("gate")
			if run.gate == arena.points.size(): sounds.speak("objective",3)
		if gate != run.gate: arena.mark_gate(run.gate)
		gate = run.gate
		clock = run.ticks * Pilot.DT
		running = run.ticks > 0 and gate < arena.points.size()
		if not assisted and run.best and (not best or run.best*Pilot.DT < best):
			best = run.best*Pilot.DT
			save_trial_best()
	var old: Dictionary = team_state.get("players",{}).get(id,{})
	var current: Dictionary = state.players.get(id,{})
	if not current.get("alive",false) or state.phase in ["break","result"]:
		team_view.fire_held = false
	if team_state.get("active",false) != state.active:
		reset_course()
		if state.active:
			arena.mark_gate(arena.points.size())
			have_other = false
			tag = false
			count = 0
			touching = false
		else:
			equip(inventory.role)
	if state.active and current.get("alive",false) and (not team_state.get("active",false) or not old.get("alive",false) or old.get("team")!=current.team or (state.phase=="live" and team_state.get("phase")!="live")):
		yaw = PI if current.team==1 else 0.0
		pitch = -0.05 if practice_mode == "solo" else (-0.019 if practice_mode else -0.16)
	team_view.active = state.armed
	if state.armed and not current.is_empty():
		if current.alive and state.me.get("switch_seq",0) > team_state.get("me",{}).get("switch_seq",0) and state.me.get("clone"):
			yaw = state.me.switch_view.x
			pitch = state.me.switch_view.y
			prediction.view_offset = Vector3.ZERO
		pilot.combat_role = current.role
		if state.me.get("sentry_ammo",-1) == 0 and team_state.get("me",{}).get("sentry_ammo",-1) != 0:
			tell("Sentry out of ammo")
		var rebuilding: bool = current.role == "Operator" and state.me.cd2 > 0 and not state.me.get("cannon",false)
		if rebuilding and team_state.get("me",{}).get("sentry",false):
			tell("Sentry destroyed. Minigun rebuilding.")
		if (state.me.get("sentry",false) or rebuilding) and equipped_slot == 2:
			equipped_slot = 1
			team_view.fire_held = false
		elif team_state.get("me",{}).get("sentry",false) and state.me.slot == 1:
			equipped_slot = 2
		if not team_state.get("active",false) and state.phase == "sandbox" and current.role != inventory.role:
			team_action("class",{"role":inventory.role})
		elif current.alive and (current.role != old.get("role")
				or state.me.get("spawn_id") != team_state.get("me",{}).get("spawn_id")
				or state.me.get("kit_revision") != team_state.get("me",{}).get("kit_revision")):
			equip(current.role)
	pilot.hammer = state.me.get("weapon","") == "Power hammer"
	if pilot.hammer: equipped_slot = 1
	team_state = state
	tool_view.age = 0.0

# A join or departure can push the roster over a packet boundary. Send one
# reliable copy of each recipient's own view, leaving the regular RPC stream
# intact for existing clients. Ordinary movement never waits for a retry.
const ROSTER_TAG := 0x4b4f5253
const ROSTER_HEADER := 16
# A moving client can keep receiving individual fragments without completing
# a snapshot. After four missed updates, ask for one reliable copy of its
# next ordinary view. Both ends limit retries, even if no reply arrives.
const SNAPSHOT_REQUEST := "KORQ"
const SNAPSHOT_RETRY := 12

func send_team_state(id: int, state: Dictionary, confirm_roster := false):
	var raw := var_to_bytes(state)
	if raw.size()>MAX_STATE_BYTES: return
	var packet := raw.compress(CODEC)
	var parts := ceili(float(packet.size())/PART_BYTES)
	if parts>MAX_PARTS: return
	if confirm_roster or snapshot_replies.get(id,-1) == chase_ticks:
		var message := PackedByteArray()
		message.resize(ROSTER_HEADER)
		message.encode_u32(0,ROSTER_TAG)
		message.encode_s64(4,chase_ticks)
		message.encode_u32(12,raw.size())
		message.append_array(packet)
		multiplayer.send_bytes(message,id,MultiplayerPeer.TRANSFER_MODE_RELIABLE)
		team_bytes += message.size()
	team_bytes += packet.size()
	for index in parts:
		var start := index*PART_BYTES
		sync_teams.rpc_id(id,chase_ticks,raw.size(),parts,index,packet.slice(start,start+PART_BYTES))

func receive_roster(sender: int, message: PackedByteArray):
	if not connected or in_lobby: return
	if not multiplayer.multiplayer_peer is ENetMultiplayerPeer: return
	if multiplayer.is_server():
		if message.size() != 4 or message != SNAPSHOT_REQUEST.to_ascii_buffer(): return
		if not teams.active or sender not in inbox: return
		# Coalesce duplicates without dropping an early retry or letting
		# repeated requests push the already scheduled reply further out.
		var previous: int = snapshot_replies.get(sender,-SNAPSHOT_RETRY)
		if previous <= chase_ticks:
			var next := chase_ticks + 3 - chase_ticks % 3
			snapshot_replies[sender] = maxi(next,previous+SNAPSHOT_RETRY)
		return
	if sender != 1: return
	if message.size() <= ROSTER_HEADER or message.size() > ROSTER_HEADER+PART_BYTES*MAX_PARTS: return
	if message.decode_u32(0) != ROSTER_TAG: return
	var tick := message.decode_s64(4)
	var length := message.decode_u32(12)
	if tick <= last_team_tick or length <= 0 or length > MAX_STATE_BYTES: return
	# A newer incomplete snapshot must not prevent a complete roster update.
	apply_team_packet(tick,length,message.slice(ROSTER_HEADER))

# Each tick carries a full state. Keep just one incomplete generation and
# let the next update replace a lost fragment without delaying movement.
@rpc("authority","call_remote","unreliable")
func sync_teams(tick: int, length: int, parts: int, index: int, chunk: PackedByteArray):
	if not connected or in_lobby or tick<=last_team_tick or tick<assembling_tick: return
	if length<=0 or length>MAX_STATE_BYTES or parts<1 or parts>MAX_PARTS: return
	if index<0 or index>=parts or chunk.is_empty() or chunk.size()>PART_BYTES: return
	if index<parts-1 and chunk.size()!=PART_BYTES: return
	if tick!=assembling_tick:
		assembling_tick = tick
		assembling_size = length
		assembling_count = parts
		fragments.clear()
	if length!=assembling_size or parts!=assembling_count or fragments.has(index): return
	fragments[index] = chunk
	if fragments.size()!=parts: return
	var packet := PackedByteArray()
	for i in parts: packet.append_array(fragments[i])
	fragments.clear()
	apply_team_packet(tick,length,packet)

func apply_team_packet(tick: int, length: int, packet: PackedByteArray):
	var raw := packet.decompress(length,CODEC)
	if raw.size()!=length: return
	var state = bytes_to_var(raw)
	if state is Dictionary:
		last_team_tick = tick
		snapshot_wait = 0
		apply_team_state(state)

@rpc("authority","call_remote","unreliable_ordered")
func sync_pilot(tick: int, values: Array):
	if not connected or in_lobby or tick < round_tick: return
	prediction.receive_snapshot(tick,values)

# Keep the peer and authenticated roster alive while gameplay is suspended.
func create_lobby():
	offline("")
	local_room = true
	local_arena = arena_id
	local_modifier = modifier_id
	begin_host()
	team_action("lobby")
	team_action("select_room",{"mode":"lts","map":arena_id})

func bot_setup() -> Array:
	var setup := []
	for id in bots:
		setup.append([teams.players[id].team,teams.players[id].next,bots[id].difficulty])
	return setup

func invite():
	if not local_room or not in_lobby or rtc: return
	var failure := open_rtc(true,room_service,"")
	if failure:
		cancel_invite(failure)
		return
	tell("Creating room...")
	panel.refresh()

func cancel_invite(reason: String):
	finish_connection(reason)
	stop_rtc()
	room = ""
	code.text = ""
	show_notice(reason+" Lobby kept. Retry Invite friends.")
	panel.refresh()

func choose_side(id: int, side: int) -> String:
	if side not in [-1,0,1]: return "Invalid team"
	if side >= 0 and lobby_mode not in BOT_MODES and id in spectators:
		side = int(teams._counts().size[0] > teams._counts().size[1])
	if side == -1:
		if id in spectators: return ""
		var p: Dictionary = teams.players[id]
		spectators[id] = {"body":p.body,"token":p.token,"role":p.next,"loadout":p.loadout}
		teams.leave(id)
		roster.erase(id)
		headings.erase(id)
		return ""
	if id in spectators:
		if teams._counts().size[side] >= teams.settings.size: return "Team full"
		var seat: Dictionary = spectators[id]
		var reason := teams.join(id,seat.body,seat.token)
		if reason: return reason
		roster[id] = seat.body
		teams.players[id].loadout = seat.loadout
		teams.action(id,"class",{"role":seat.role})
		spectators.erase(id)
	return teams.action(id,"team",{"team":side})

func remove_bot(id: int):
	teams.leave(id)
	roster[id].queue_free()
	roster.erase(id)
	headings.erase(id)
	bots.erase(id)

func edit_bot(data: Dictionary) -> String:
	var id = data.get("id")
	if not id is int or not bots.has(id): return "Unknown bot"
	if data.get("remove") == true:
		remove_bot(id)
	elif data.has("difficulty"):
		var level = data.difficulty
		if not level is int or level < 0 or level >= bots[id].LEVELS.size(): return "Invalid difficulty"
		bots[id].difficulty = level
	elif data.has("role"):
		return teams.action(id,"class",data)
	elif data.get("team") is int:
		return teams.action(id,"team",data)
	else: return "Unknown bot setting"
	return ""

func add_bot(side: int, role := "", difficulty := 1) -> String:
	if side not in [0,1]: return "Invalid team"
	if lobby_mode not in BOT_MODES: return "Bots are available in team modes"
	if teams._counts().size[side] >= teams.settings.size: return "Team full"
	var id := 2147483648
	while bots.has(id): id += 1
	var body := Pilot.new()
	configure_pilot(body)
	body.online = true
	body.tool_id = id
	add_child(body)
	var reason := teams.join(id,body,"")
	if reason:
		body.queue_free()
		return reason
	roster[id] = body
	teams.action(id,"team",{"team":side})
	bots[id] = preload("res://practice_bot.gd").new(true)
	bots[id].difficulty = difficulty
	var used_seeds := {}
	for controller in bots.values(): used_seeds[controller.seed_value] = true
	var free_seed := 1
	while used_seeds.has(free_seed): free_seed += 1
	bots[id].seed_value = free_seed
	teams.action(id,"class",{"role":role if role else TeamMatch.ROLES[(bots.size()-1)%3],"revolver":"Frontier"})
	return ""

func room_action(action: String, data: Dictionary) -> String:
	if action == "lobby":
		if local_arena < 0:
			local_arena = arena_id
			local_modifier = modifier_id
		if in_lobby: return ""
		lobby_mode = teams.settings.mode if teams.phase in ["live","break","sudden","result"] else teams.phase
		lobby_map = arena_id
		lobby_course = maxi(0,trial_index)
		trial_index = -1
		race.clear()
		teams.action(1,"sandbox",{})
		if dedicated: in_lobby = true
		publish_lobby()
		return ""
	if not in_lobby: return "Return to the lobby first"
	if action in ["add_bot","edit_bot"]:
		var side = data.get("team",-1)
		if not side is int or side not in [-1,0,1]: return "Invalid team"
		var error := add_bot(side) if action == "add_bot" else edit_bot(data)
		if not error: publish_lobby()
		return error
	if action == "select_room":
		if data.get("mode") not in ROOM_MODES or not data.get("map") is int or data.map < 0 or data.map >= Catalog.NAMES.size():
			return "Invalid room selection"
		var index = data.get("course",0)
		if not index is int or index < 0 or index >= (Catalog.tracks(data.map).size() if data.mode == "trial" else 1):
			return "Invalid room selection"
		var rule = data.get("modifier",modifier_id)
		if not rule is int or rule < 0 or (rule & ~Pilot.MODIFIER_MASK) != 0: return "Invalid modifier"
		modifier_id = rule
		lobby_course = index
		if data.mode not in BOT_MODES and not bots.is_empty():
			parked_bots = bot_setup()
			for id in bots.keys(): remove_bot(id)
		lobby_mode = data.mode
		if lobby_mode in BOT_MODES and not parked_bots.is_empty():
			var skipped := 0
			for bot in parked_bots:
				if add_bot(bot[0],bot[1],bot[2]): skipped += 1
			parked_bots.clear()
			if skipped: tell("Some bot slots are now occupied by pilots.")
		lobby_map = data.map
		publish_lobby()
		return ""
	if local_room and rtc: return "Waiting for room service"
	if roster.is_empty(): return "Join a team or add bots to launch"
	if hunter not in roster: hunter = roster.keys()[0]
	# Preserve explicit lobby assignments, including uneven teams.
	teams.action(1,"settings",{"balance":false})
	if lobby_mode in BOT_MODES: bot_roster.equip(teams,bots,lobby_mode)
	var reason := ""
	if lobby_mode == "trial":
		load_arena(lobby_map)
		trial_index = lobby_course
		reset_course()
		teams.phase = "trial"
		teams.combat.reset()
		for id in roster:
			var body: Pilot = roster[id]
			body.team_mode = false
			body.safe = bool(modifier_id & Pilot.Modifier.NO_IMPACT)
			body.continuous = false
			body.spawn = arena.start_point
			body.online = not local_room
			body.reset()
			teams.ready_kit(teams.players[id])
			race[id] = {"gate":0,"ticks":0,"best":0}
	elif lobby_mode in TeamMatch.MODES:
		reason = teams.action(1,"settings",{"mode":lobby_mode})
		if not reason: reason = teams.action(1,"start",{})
	else:
		reason = teams.action(1,lobby_mode,{})
	if reason: return reason
	load_arena(lobby_map)
	for body in roster.values(): configure_pilot(body)
	publish_round()
	return ""

func publish_round():
	bot_roster.reset()
	# Keep movement acknowledgments above any packets still in flight.
	round_tick = chase_ticks + 1024
	for stream in inbox.values(): round_tick = maxi(round_tick,stream.tick+1024)
	chase_ticks = round_tick
	headings.clear()
	for id in inbox:
		inbox[id] = Stream.new(round_tick)
		# Only these existing peers advance their prediction clock. A new
		# connection starts from zero, even during a much older match.
		inbox[id].last_auto_tick = round_tick-1
		if can_send(id): enter_room.rpc_id(id,arena_id,round_tick,[] if id in spectators else roster[id].snapshot(),view_for(id))
	if dedicated: in_lobby = false
	else: enter_room(arena_id,round_tick,pilot.snapshot(),view_for(1))

func publish_lobby():
	var roles := {}
	var sides := {}
	for id in roster:
		roles[id] = teams.players[id].next
		sides[id] = teams.players[id].team
	for id in spectators:
		roles[id] = spectators[id].role
		sides[id] = -1
	var levels := {}
	for id in bots: levels[id] = bots[id].difficulty
	var config := {"mode":lobby_mode,"map":lobby_map,"course":lobby_course,"modifier":modifier_id,
		"levels":levels,"roles":roles,"teams":sides,"capacity":teams.settings.size,"reserves":teams.settings.respawns}
	for id in inbox:
		if can_send(id): show_lobby.rpc_id(id,config,manages(id))
	if not dedicated: show_lobby(config,true)

@rpc("authority","call_remote","reliable")
func show_lobby(config: Dictionary, manager: bool):
	if not connected: return
	if not in_lobby:
		chat.reset()
		team_view.clear()
	in_lobby = true
	lobby_mode = config.mode
	lobby_capacity = config.capacity
	lobby_reserves = config.get("reserves",0)
	lobby_map = config.map
	lobby_size = config.roles.size()
	lobby_course = config.course
	bot_levels = config.levels
	lobby_roles = config.roles
	lobby_teams = config.teams
	modifier_id = config.modifier
	spectating = lobby_teams.get(multiplayer.get_unique_id(),-1) == -1
	trial_index = -1
	lobby_manager = manager
	notice = 0
	if hangar: hangar.hide()
	if settings.editing and panel.lobby_card.visible:
		panel.refresh()
		panel.refresh_roster()
		return
	settings.editing = false
	settings.hide()
	if bindings.visible: bindings.close()
	if team_view.open: team_view.toggle()
	if not panel.visible or not panel.lobby_card.visible: show_menu(true)
	panel.refresh()
	panel.refresh_roster()

@rpc("authority","call_remote","reliable")
func enter_room(map_id: int, tick: int, snapshot: Array, state: Dictionary):
	if not connected: return
	if bindings.visible: bindings.close()
	if settings.editing: settings.close(true)
	in_lobby = false
	round_tick = tick
	last_team_tick = tick
	snapshot_wait = 0
	assembling_tick = -1
	fragments.clear()
	prediction = Stream.new(tick)
	wait_for_jump_release = Input.is_action_pressed("jump")
	pending_boosts.clear()
	pending_flight = 0
	team_view.clear()
	team_state = {}
	load_arena(map_id)
	trial_index = state.get("course",-1)
	yaw = 0
	pitch = -.16
	if trial_index >= 0: best = trial_best(trial_index)
	reset_course()
	if not state.spectating: pilot.restore(snapshot)
	count = 0
	tag = not state.active and trial_index < 0
	have_other = false
	touching = false
	equip(inventory.role)
	apply_team_state(state)
	show_menu(false)

func team_action(action: String, data: Dictionary={}):
	if practice_mode or (solo and teams.armed):
		if action == "rematch" and teams.phase == "result":
			restart_practice()
		elif action not in TeamMatch.HOST_ACTIONS and action != "team":
			handle_action(1,action,data,Vector2(yaw,pitch))
			if action == "class": apply_team_state(view_for(1))
		return
	if not connected: return
	if multiplayer.is_server(): handle_action(1,action,data,Vector2(yaw,pitch))
	elif can_send(1):
		if action == "fire": data = {"press_tick":prediction.tick+1}
		request_action.rpc_id(1,action,data,Vector2(yaw,pitch))

@rpc("any_peer","call_remote","reliable")
func request_action(action: String, data: Dictionary, view: Vector2):
	if not multiplayer.is_server(): return
	var id := multiplayer.get_remote_sender_id()
	if (not roster.has(id) and not spectators.has(id)) or action_budget.get(id,0)>=8: return
	action_budget[id] = action_budget.get(id,0)+1
	handle_action(id,action,data,view)

func handle_action(id: int, action: String, data: Dictionary, view: Vector2):
	if not view.is_finite() or absf(view.x)>3.15 or absf(view.y)>1.57: return
	if action.length()>24 or data.size()>24: return
	for key in data:
		if not key is String or key.length()>24: return
		var value = data[key]
		if value is String:
			if value.length()>32: return
		elif not (value is bool or value is int): return
	if action=="team" and not data.get("team") is int: return
	var reason := "Host only"
	if action in ["lobby","select_room","launch_room","add_bot","edit_bot"]:
		if manages(id): reason = room_action(action,data)
	elif in_lobby:
		if action == "team":
			reason = choose_side(id,data.team)
		elif action == "class" and data.get("role") in TeamMatch.ROLES:
			if id in spectators:
				spectators[id].role = data.role
				spectators[id].loadout.merge(inventory.valid_loadout(data),true)
				reason = ""
			else: reason = teams.action(id,action,data)
		else: return
		if not reason: publish_lobby()
	elif id in spectators or (teams.phase == "trial" and action in TeamMatch.HOST_ACTIONS) or (bots.size() and action == "pursuit"):
		return
	elif action not in TeamMatch.HOST_ACTIONS or manages(id):
		# A delayed reliable press can follow a shot already scheduled
		# from that guest's movement stream. Never replay it after release.
		if action == "fire" and id in inbox and data.get("press_tick") is int:
			if data.press_tick <= inbox[id].last_auto_tick: return
		teams.aim(id,view.x,view.y)
		reason = teams.action(id,action,data)
		if not reason and action in ["start","rematch"]:
			# Waiting for a physics tick deadlocks a local room paused by its results sheet.
			publish_round()
		elif not reason and local_room and action in ["class","settings","team","sandbox","pursuit"]:
			apply_team_state(view_for(1))
			if team_view.open: team_view.sheet.refresh()
	if reason:
		if id==1: tell(reason)
		elif can_send(id): action_error.rpc_id(id,reason)

@rpc("authority","call_remote","reliable")
func action_error(reason: String):
	team_view.sheet.start_pending_until = 0
	tell(reason)
