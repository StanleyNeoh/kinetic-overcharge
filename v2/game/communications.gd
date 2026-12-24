extends VBoxContainer

# 20 ms of mono PCM per datagram. Host derives the sender and team.
const RATE := 16000
const FRAMES := RATE / 50
const LIMIT := 180
# Only these commands trigger recordings. The host chooses their channel.
const CALLS := {
	"/ready":["ready","Standing by",true],
	"/backup":["backup","Shots fired! Need backup!",true],
	"/ping":["marker","Attention!",true],
	"/laugh":["laugh-a","Laughs",false],
	"/chuckle":["laugh-b","Chuckles",false],
	"/whistle":["whistle","Whistles",false],
	"/sigh":["sigh","Sighs",false]
}
var radio := Label.new()
var radio_until := 0
var call_cooldown := {}
var game
var history := Label.new()
var indicator := Label.new()
var field := LineEdit.new()
var lines := PackedStringArray()
var editing := false
var team_only := false
var expires := 0
var voice_until := {}
var cooldown := {}
var voice_budget := {}
var last_team := {}
var streams := {}
var muted := {}
var mute_all := false

func _notification(what: int):
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT: stop_mic()

func drop_speaker(peer: int):
	if streams.has(peer):
		streams[peer].stop()
		streams[peer].queue_free()
		streams.erase(peer)
	voice_until.erase(peer)
	channels.erase(peer)
	voice_budget.erase(peer)
	last_team.erase(peer)
	cooldown.erase(peer)
	call_cooldown.erase(peer)

func restore_mute(old_id: int, new_id: int):
	if old_id and muted.erase(old_id):
		muted[new_id] = true

func toggle_mute(peer: int):
	if peer == 0:
		mute_all = not mute_all
	elif muted.has(peer):
		muted.erase(peer)
	else:
		muted[peer] = true
	for id in streams:
		if mute_all or muted.has(id):
			streams[id].stop()
			voice_until.erase(id)
			channels.erase(id)

var voice_gain := 1.0:
	set(value):
		voice_gain = value
		for output in streams.values(): output.volume_linear = value
var mic := AudioStreamPlayer.new()
var capture := AudioEffectCapture.new()
var capture_bus := ""
var mic_enabled: bool = ProjectSettings.get_setting_with_override("audio/driver/enable_input")
var transmitting := false
var first_frame := true
var held := false
var team_voice := true
var channels := {}

func setup(main):
	game = main
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_preset(PRESET_BOTTOM_LEFT)
	offset_left = 26
	offset_right = 462
	offset_top = -396
	offset_bottom = -116
	alignment = BoxContainer.ALIGNMENT_END
	for label in [history,indicator,radio]:
		add_child(label)
		label.add_theme_stylebox_override("normal",game.panel.surface(Color("081322e8"),7))
		label.add_theme_font_size_override("font_size",14)
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.hide()
	indicator.add_theme_color_override("font_color",game.panel.ICE)
	radio.add_theme_color_override("font_color",game.panel.LIME)
	radio.text = "TEAM     1  Standing by     2  Need backup     3  Ping\nMATCH   4  Laugh     5  Chuckle     6  Whistle     7  Sigh\nEsc to cancel"
	add_child(field)
	field.max_length = LIMIT
	field.hide()
	field.text_submitted.connect(func(words):
		send_text(words,team_only)
		close())
	add_child(mic)
	hide()

func in_game() -> bool:
	return game.connected and not game.in_lobby and not game.local_room and not game.dedicated

func has_team() -> bool:
	return game.team_state.get("active",false) and not game.spectating

func can_use_mic() -> bool:
	return mic_enabled and in_game() and not game.menu and not game.team_view.open \
		and not editing and not (get_viewport().gui_get_focus_owner() is LineEdit)

func open(team: bool):
	if team and not has_team():
		game.tell("Join a team to use team chat")
		return
	stop_mic()
	game.team_view.cancel_charge()
	game.team_view.fire_held = false
	team_only = team
	editing = true
	show()
	field.placeholder_text = "Team message" if team else "Match message"
	field.show()
	field.grab_focus()
	field.edit()
	game.capture_mouse(false)

func close():
	editing = false
	field.clear()
	field.hide()
	if not game.menu: game.capture_mouse(true)

func choosing_call(event: InputEvent) -> bool:
	return radio.visible and event is InputEventKey and event.keycode >= KEY_1 and event.keycode <= KEY_7

func quick_chat(event: InputEvent) -> bool:
	if game.dedicated or game.in_lobby or game.menu or game.team_view.open or game.bindings.visible: return false
	if event.is_action_pressed("quick_chat"):
		radio.visible = not radio.visible
		radio_until = Time.get_ticks_msec()+5000
	elif radio.visible and event.is_action_pressed("ui_cancel"):
		radio.hide()
	elif choosing_call(event) and event.pressed and not event.echo:
		radio.hide()
		var command: String = CALLS.keys()[event.keycode-KEY_1]
		var call: Array = CALLS[command]
		if not in_game():
			play_call(call)
			game.tell(call[1])
		elif call[2] and not has_team(): game.tell("Join a team to use team radio")
		else: send_text(command,call[2])
	else: return false
	get_viewport().set_input_as_handled()
	return true

func play_call(call: Array):
	if call[0] == "marker": game.sounds.play("marker")
	else: game.sounds.speak(call[0],4 if call[2] else 2)

func handle(event: InputEvent) -> bool:
	if held and event.is_action_released("push_to_talk" if team_voice else "match_voice"): stop_mic()
	if editing:
		if event.is_action_pressed("ui_cancel"):
			close()
			get_viewport().set_input_as_handled()
		return true
	if quick_chat(event): return true
	if not in_game() or game.menu or game.team_view.open: return false
	# Godot matches V even during Command+V. Keep shortcuts and typing out of voice chat.
	var shortcut: bool = event is InputEventKey and event.meta_pressed and event.keycode != KEY_META
	if not held and not shortcut and can_use_mic():
		if event.is_action_pressed("push_to_talk") and has_team():
			team_voice = true
			held = true
		elif event.is_action_pressed("match_voice") and not Input.is_action_pressed("push_to_talk"):
			team_voice = false
			held = true
	if event.is_action_pressed("team_chat") or event.is_action_pressed("match_chat"):
		radio.hide()
		get_viewport().set_input_as_handled()
		open(event.is_action_pressed("team_chat"))
		return true
	return false

func reset():
	radio.hide()
	call_cooldown.clear()
	if editing: close()
	history.hide()
	indicator.hide()
	stop_mic()
	for player in streams.values(): player.queue_free()
	streams.clear()
	voice_budget.clear()
	last_team.clear()
	cooldown.clear()
	voice_until.clear()
	channels.clear()
	lines.clear()
	history.text = ""
	hide()

func send_text(words: String, team: bool):
	if not in_game(): return
	if multiplayer.is_server(): relay_text(1,words,team)
	elif game.can_send(1): submit_text.rpc_id(1,words,team)

@rpc("any_peer","call_remote","reliable")
func submit_text(words: String, team: bool):
	if multiplayer.is_server(): relay_text(multiplayer.get_remote_sender_id(),words,team)

func recipients(sender: int, team: bool) -> Array:
	var result := []
	if game.in_lobby or not game.connected: return result
	if sender != 1 and not game.inbox.has(sender): return result
	if team and (not game.teams.active or game.teams.phase == "trial" or not game.roster.has(sender)): return result
	var peers: Array = game.inbox.keys()
	if not game.dedicated: peers.append(1)
	for id in peers:
		if team and (not game.roster.has(id) or game.teams.players[id].team != game.teams.players[sender].team): continue
		if id == 1 or game.can_send(id): result.append(id)
	return result

func relay_text(sender: int, words: String, team: bool):
	var now := Time.get_ticks_msec()
	if words.length() > LIMIT or now < cooldown.get(sender,0): return
	words = words.strip_edges().replace("\n"," ").replace("\r"," ").replace("\t"," ")
	if words.is_empty(): return
	if CALLS.has(words):
		if now < call_cooldown.get(sender,0): return
		call_cooldown[sender] = now + 3000
		team = team or CALLS[words][2]
	cooldown[sender] = now + 400
	var author: String = game.pilot_names.get(sender,"Spectator")
	for id in recipients(sender,team):
		if id == 1: receive_text(author,words,team)
		else: receive_text.rpc_id(id,author,words,team)

@rpc("authority","call_remote","reliable")
func receive_text(author: String, words: String, team: bool):
	if not in_game(): return
	if CALLS.has(words):
		var sender = game.pilot_names.find_key(author)
		var own: bool = sender == multiplayer.get_unique_id()
		if not own and (mute_all or muted.has(sender)): return
		var call: Array = CALLS[words]
		if sender != null and (not team or has_team()): play_call(call)
		words = call[1]
	lines.append("[%s] %s   %s"%["Team" if team else "Match",author,words])
	if lines.size() > 5: lines.remove_at(0)
	history.text = "\n".join(lines)
	history.max_lines_visible = 10
	history.lines_skipped = maxi(0,history.get_line_count()-10)
	expires = Time.get_ticks_msec()+8500

func setup_capture():
	if capture_bus.is_empty():
		capture_bus = "VoiceCapture_%d"%get_instance_id()
		var index := AudioServer.bus_count
		AudioServer.add_bus()
		AudioServer.set_bus_name(index,capture_bus)
		AudioServer.set_bus_mute(index,true)
		AudioServer.add_bus_effect(index,capture)
		mic.bus = capture_bus
		mic.stream = AudioStreamMicrophone.new()

func start_mic():
	setup_capture()
	first_frame = true
	capture.clear_buffer()
	mic.play()
	transmitting = true

func stop_mic():
	held = false
	if not transmitting: return
	mic.stop()
	capture.clear_buffer()
	transmitting = false

func _exit_tree():
	stop_mic()
	if capture_bus:
		var index := AudioServer.get_bus_index(capture_bus)
		if index > 0: AudioServer.remove_bus(index)

static func encode(samples: PackedVector2Array) -> PackedByteArray:
	var raw := PackedByteArray()
	raw.resize(FRAMES*2)
	for i in FRAMES:
		var sample := samples[i*samples.size()/FRAMES]
		raw.encode_s16(i*2,roundi(clampf((sample.x+sample.y)*0.5,-1,1)*32767))
	return raw

func transmit():
	if not transmitting: start_mic()
	var count := roundi(AudioServer.get_mix_rate()/50.0)
	while capture.get_frames_available() >= count:
		var raw := encode(capture.get_buffer(count))
		if multiplayer.is_server(): relay_voice(1,raw,team_voice)
		elif game.can_send(1):
			if first_frame: begin_voice.rpc_id(1,raw,team_voice)
			else: submit_voice.rpc_id(1,raw,team_voice)
		first_frame = false

# Protect the onset of a talk burst without retransmitting the continuous stream.
@rpc("any_peer","call_remote","reliable")
func begin_voice(raw: PackedByteArray, team := true):
	if multiplayer.is_server(): relay_voice(multiplayer.get_remote_sender_id(),raw,team)

@rpc("any_peer","call_remote","unreliable")
func submit_voice(raw: PackedByteArray, team := true):
	if multiplayer.is_server(): relay_voice(multiplayer.get_remote_sender_id(),raw,team)

func relay_voice(sender: int, raw: PackedByteArray, team := true):
	if raw.size() != FRAMES*2 or (team and not game.roster.has(sender)): return
	var now := Time.get_ticks_msec()
	var opening: bool = last_team.get(sender) != team or now - int(voice_budget.get(sender,0)) > 320
	var next: int = maxi(now-120,voice_budget.get(sender,0))
	if next > now: return
	voice_budget[sender] = next+20
	last_team[sender] = team
	var slot := sender
	for id in recipients(sender,team):
		if id == sender: continue
		if id == 1: receive_voice(slot,raw,team)
		elif opening: open_voice.rpc_id(id,slot,raw,team)
		else: receive_voice.rpc_id(id,slot,raw,team)

@rpc("authority","call_remote","reliable")
func open_voice(slot: int, raw: PackedByteArray, team := true):
	# A later datagram may have arrived before a retransmitted opening frame.
	if not voice_until.has(slot) or channels.get(slot) != team: receive_voice(slot,raw,team)

@rpc("authority","call_remote","unreliable")
func receive_voice(slot: int, raw: PackedByteArray, team := true):
	# A datagram may overtake the reliable names and mute update.
	if not game.pilot_names.has(slot) or mute_all or muted.has(slot): return
	if not in_game() or (team and not has_team()) or raw.size() != FRAMES*2: return
	if not streams.has(slot):
		var player := AudioStreamPlayer.new()
		player.bus = &"Chat"
		var generator := AudioStreamGenerator.new()
		generator.mix_rate = RATE
		generator.buffer_length = .16
		player.stream = generator
		player.volume_linear = voice_gain
		add_child(player)
		streams[slot] = player
	var output: AudioStreamPlayer = streams[slot]
	if not output.playing: output.play()
	var playback := output.get_stream_playback() as AudioStreamGeneratorPlayback
	if not playback or not playback.can_push_buffer(FRAMES): return
	var samples := PackedVector2Array()
	samples.resize(FRAMES)
	for i in FRAMES: samples[i] = Vector2.ONE*(raw.decode_s16(i*2)/32768.0)
	playback.push_buffer(samples)
	channels[slot] = team
	voice_until[slot] = Time.get_ticks_msec()+320

func _process(_dt):
	if game.menu or game.team_view.open or game.in_lobby or Time.get_ticks_msec() >= radio_until: radio.hide()
	visible = (in_game() or radio.visible) and not game.menu and not game.team_view.open
	if held and can_use_mic() and get_window().has_focus() and (not team_voice or has_team()) \
			and Input.is_action_pressed("push_to_talk" if team_voice else "match_voice"):
		transmit()
	else: stop_mic()
	var now := Time.get_ticks_msec()
	var speakers := PackedStringArray()
	if transmitting: speakers.append("TEAM · You" if team_voice else "MATCH · You")
	for slot in voice_until.keys():
		if now < voice_until[slot]: speakers.append(("TEAM · " if channels[slot] else "MATCH · ")+game.pilot_names.get(slot,"Pilot"))
		else:
			streams[slot].stop()
			voice_until.erase(slot)
	indicator.visible = editing or not speakers.is_empty()
	indicator.text = "VOICE    "+", ".join(speakers)
	if editing: indicator.text = ("TEAM" if team_only else "MATCH")+"     Enter to send    /    Esc to cancel"
	history.visible = not lines.is_empty() and (editing or now < expires)
