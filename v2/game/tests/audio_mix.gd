extends SceneTree

const Library = preload("res://sound_library.gd")
const PackTest = preload("res://tests/sound_bank.gd")
var failed := 0
var checked := 0

func check(ok: bool, label: String):
	checked += 1
	if not ok:
		failed += 1
		printerr("FAIL ",label)

func tap(code: Key):
	for down in [true,false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.pressed = down
		Input.parse_input_event(event)
		Input.flush_buffered_events()

func _initialize():
	await physics_frame
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.team_view.set_process(false)
	var mix = game.sounds
	var fallback := "--fallback" in OS.get_cmdline_user_args()
	var art := OS.get_environment("KO_V2_ART")
	if fallback:
		var folder := ProjectSettings.globalize_path("user://fallback")
		DirAccess.make_dir_recursive_absolute(folder.path_join("audio"))
		var error := DirAccess.copy_absolute(Library.Assets.source(Library.SCORE),folder.path_join(Library.SCORE))
		check(error == OK,"stage music without private recordings")
		OS.set_environment("KO_V2_ART",folder)
	check(PackTest.verify_recordings(),"packed sources and buses")
	mix.prepare_audio()
	if fallback:
		if art: OS.set_environment("KO_V2_ART",art)
		else: OS.unset_environment("KO_V2_ART")
		check(mix.library.data.is_empty() and mix.clips.Strike.stream is AudioStreamWAV,"synth fallback")
	var recorded: bool = mix.library.data.has("melee-hit")
	mix.cue_gain = .8
	mix.wind_gain = .5
	mix.music_gain = .4
	if "--capture" in OS.get_cmdline_user_args():
		await record_mix(game)
	check(mix.music.playing and mix.music.bus == &"Music","music loop")
	check(mix.clips.wind.bus == &"Ambience" and mix.clips.Strike.bus == &"Effects","cue routing")
	check(not mix.clips.has("deploy") and not mix.library.data.has("latch"),"silent wing toggle")
	check(not mix.library.data.has("ten") and not game.settings.PREVIEWS.has("ten"),"no kill countdown")
	mix.gunshot("Minigun",Vector3.ZERO,true)
	check(is_equal_approx(mix.clips.fire.volume_linear,.544),"minigun trim")
	mix.gunshot("Sentry",Vector3.ZERO,true)
	check(is_equal_approx(mix.clips.fire.volume_linear,.8),"unchanged sentry")
	if recorded:
		check(mix.clips.Rocket.stream == mix.library.sound("explosion"),"rocket detonation")
		check(not mix.library.data.has("rocket-roll") and not mix.clips.has("grit-a"),"retired sounds excluded")
	for id in Library.ARENAS:
		game.arena_id = id
		var arena: Array = Library.ARENAS[id]
		game.camera.position = arena[2]
		mix.flight(0.,false,6.)
		check(mix.ambience.playing and is_equal_approx(mix.ambience.volume_linear,.175),"background "+str(id))
		if recorded:
			check(mix.ambience.stream == mix.library.sound(arena[0]),"bed "+str(id))
			check(mix.detail.stream == mix.library.sound(arena[1]) and is_equal_approx(mix.detail.volume_linear,.175),"source "+str(id))
			mix.step(game.pilot)
			var tap = mix.clips[["sole-a","sole-b","sole-c"][mix.foot]]
			check(tap.playing and is_equal_approx(tap.volume_linear,.128),"soft floor tap "+str(id))
		game.camera.position += Vector3.UP*400
		mix.flight(150.,true,3.)
		check(mix.detail.volume_linear < .001 and mix.clips.glide.volume_linear > .01 and mix.clips.glide.volume_linear < .05,"quiet glide "+str(id))
	mix.wind_gain = 0.
	mix.flight(150.,true,.01)
	check(mix.ambience.volume_linear < .001 and mix.clips.glide.volume_linear < .001,"wind mute")
	var level: float = mix.music.volume_linear
	game.chat.transmitting = true
	mix.flight(0.,false,1.)
	check(mix.music.volume_linear < level*.5,"ducking for live chat")
	game.chat.transmitting = false
	mix.music_gain = 0.
	mix.flight(0.,false,.01)
	check(mix.music.volume_linear < .001,"music mute")
	var fx = preload("res://flight_fx.gd").new()
	var events := []
	fx.ability_cue.connect(func(key, _at, _own): events.append(key))
	fx.active = true
	var row := {"bursts":[[1,Vector3.ZERO,"coin-flick"],[2,Vector3.ZERO,"Redirect"],
		[3,Vector3.ZERO,"Slash"],[4,Vector3.ZERO,"Strike"]]}
	fx.combat(1,row,true,false)
	fx.combat(1,row,true,false)
	check(events == ["coin-flick","Redirect","Strike"],"no repeated bursts or doubled dash sounds")
	row.bursts = [[5,Vector3.ZERO,"Fang hook"],[6,Vector3.ZERO,"Fang grab"],[7,Vector3.ZERO,"Fang strike"]]
	events.clear()
	fx.combat(1,row,true,false)
	fx.combat(1,row,true,false)
	check(events == ["Fang grab","Fang strike"],"owner hears each attack once without repeating the predicted hook")
	events.clear()
	fx.combat(2,row,false,false)
	check(events == ["Fang hook","Fang grab","Fang strike"],"other pilots hear all three Twin Fang attacks")
	fx.free()
	for key in mix.FANG_CUES:
		var player: AudioStreamPlayer = mix.clips[key]
		var stream: AudioStreamWAV = player.stream
		check(player.bus == &"Effects" and stream.data.count(0) < stream.data.size(),key+" has audio on the effects bus")
	check(mix.clips["Fang strike"].stream.get_length() < preload("res://team_combat.gd").TWIN_FANG.delay/60.,"each strike finishes sounding before the next one")
	var pilot := preload("res://pilot.gd").new()
	var reel: AudioStreamPlayer = mix.clips["Fang reel"]
	pilot.select_fang(true)
	pilot.tethered = true
	pilot.reel_speed = 4.
	mix.movement(pilot,.1)
	var pitch := reel.pitch_scale
	check(mix.clips["Fang catch"].playing and reel.playing and reel.stream.loop_mode == AudioStreamWAV.LOOP_FORWARD,"Twin Fang catches and starts the reel loop")
	pilot.reel_speed = 38.
	mix.movement(pilot,.1)
	check(reel.pitch_scale > pitch,"Twin Fang reel rises with speed")
	pilot.tethered = false
	pilot.reel_speed = 0.
	mix.movement(pilot,.1)
	check(not reel.playing and mix.clips["Fang release"].playing,"detach ends the hum and sounds the release")
	mix.reset_pilot()
	pilot.free()
	if recorded:
		check(mix.clips.Strike.stream == mix.library.sound("melee-hit"),"approved melee contact")
		mix.cue_gain = 0.
		mix.speak("ready")
		check(mix.voice.playing and mix.voice.bus == &"Pilots","effects mute leaves radio audible")
		mix.pilot_gain = 0.
		check(not mix.voice.playing,"voice mute")
		mix.pilot_gain = .8
		mix.cue_gain = .8
		mix.combat_feedback(1,true,true)
		check(mix.voice.stream == mix.library.sound("headshot"),"headshot")
		mix.combat_feedback(2,false,true)
		check(mix.voice.stream == mix.library.sound("monster"),"kill chain")
		mix.reset_pilot()
		game.pilot.stamina = 75
		game.pilot.sprinting = true
		mix.movement(game.pilot,.1)
		check(mix.voice.stream == mix.library.sound("pant"),"low stamina")
		mix.reset_pilot()
	var slot: int = game.equipped_slot
	tap(KEY_C)
	check(game.chat.radio.visible,"radio opens")
	tap(KEY_2)
	check(not game.chat.radio.visible and slot == game.equipped_slot,"call consumes slot key")
	if recorded: check(mix.voice.stream == mix.library.sound("backup"),"offline call")
	tap(KEY_C)
	tap(KEY_ESCAPE)
	check(not game.chat.radio.visible and not game.menu,"cancel radio")
	game.connected = true
	game.local_room = false
	game.pilot_names[2] = "Pilot two"
	game.chat.receive_text("Pilot two","/laugh",false)
	check(game.chat.lines.size() == 1 and game.chat.lines[0].ends_with("Laughs"),"emote caption")
	game.chat.toggle_mute(2)
	game.chat.receive_text("Pilot two","/sigh",false)
	check(game.chat.lines.size() == 1,"mute emotes")
	game.teams.active = true
	game.team_state.active = true
	game.pilot_names[1] = "Pilot one"
	for id in [1,2,3]:
		game.roster[id] = game.pilot
		game.teams.players[id] = {"team":int(id == 3)}
		if id != 1: game.inbox[id] = []
	check(game.chat.recipients(1,true).has(2) and not game.chat.recipients(1,true).has(3),"radio limited to teammates")
	game.inbox.clear()
	game.chat.relay_text(1,"/ready",false)
	check(game.chat.lines[-1].begins_with("[Team]"),"host enforces radio channel")
	game.chat.cooldown.clear()
	game.chat.relay_text(1,"/backup",true)
	check(game.chat.lines.size() == 2,"radio cooldown survives text cooldown")
	game.teams.active = false
	game.team_state.clear()
	game.roster.clear()
	game.teams.players.clear()
	game.connected = false
	game.settings.open()
	game.settings.select_page("Audio")
	await process_frame
	await process_frame
	check(game.settings.size.y <= 720 and game.settings.size.x <= 1280,"audio settings fit")
	game.settings.hide()
	game.bindings.open()
	await process_frame
	await process_frame
	check(game.bindings.size.y <= 720 and game.bindings.size.x <= 1280,"control bindings fit")
	print("AUDIO MIX ",checked," checks, ",failed," failures")
	game.queue_free()
	# Let the audio thread release playbacks before shutting down.
	await create_timer(.25).timeout
	quit(1 if failed else 0)

func record_mix(game):
	var mix = game.sounds
	var capture := AudioEffectRecord.new()
	var index := AudioServer.get_bus_effect_count(0)
	AudioServer.add_bus_effect(0,capture)
	capture.set_recording_active(true)
	game.arena_id = Library.Catalog.REACTOR
	game.camera.position = Library.ARENAS[game.arena_id][2]
	var spinning := {"active":true,"players":{1:{"online":true,"alive":true,"armor":false,"position":Vector3.ZERO,"spin":1.}}}
	for i in 360:
		if i >= 12 and i < 51 and i%4 == 0: mix.step(game.pilot)
		mix.sustained_mix(spinning if i >= 188 and i < 211 else {},1,.05)
		if i >= 195 and i < 211: mix.gunshot("Minigun",Vector3.ZERO,true)
		match i:
			58,72,86: mix.play("pulse")
			102: mix.play("Grapple")
			111: mix.play("lock")
			115: mix.play("reel")
			134: mix.play("landing")
			151: mix.gunshot("Shotgun",Vector3.ZERO,true)
			171: mix.play("Beacon")
			225: mix.play("Launch")
			235: mix.ability("Rocket",game.camera.position+Vector3.FORWARD*12.,true)
			267: mix.play("coin-flick")
			280,293,306: mix.gunshot("Revolver",Vector3.ZERO,true)
			320: mix.speak("backup",4)
		mix.flight(120. if i >= 58 and i < 125 else 0.,i >= 54 and i < 123,.05)
		await create_timer(.05).timeout
	capture.set_recording_active(false)
	var wav := capture.get_recording()
	check(wav.get_length()>17. and wav.save_to_wav("user://audio-mix.wav")==OK,"record Master output")
	AudioServer.remove_bus_effect(0,index)
	mix.reset_pilot()
