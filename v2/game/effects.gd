extends Node

const AssetCache = preload("res://asset_cache.gd")
const Library = preload("res://sound_library.gd")
const ABILITY_CUES := ["Ricochet","Slash","Heavy slash","Parry","Slice","Armor","Vent","Rocket","Redirect","Smoke","Launch","Lock",
	"Beacon","Strike","Grapple","Sentry","Pickup","Empty","Flash"]
const WHIP_CUES := ["Whip lash","Whip grab","Whip sweep","Whip catch","Whip release","Whip reel"]
const CUES := ABILITY_CUES + ["accept","back","invalid","Minigun","pulse","gate","impact",
	"wind","glide","landing","alert","HIT","CRITICAL","PROTECTED","ELIMINATION","fire","Shotgun","Sniper","Revolver","damage"] + WHIP_CUES
const BANK := "res://assets/audio/cues.bin"
const AMBIENCE := "res://assets/audio/arena-%d.pcm"
var ambience: AudioStreamPlayer
var detail: AudioStreamPlayer
var music: AudioStreamPlayer
var voice: AudioStreamPlayer
var library := Library.new()
var ambient_id := -1
var clips := {}
var random := RandomNumberGenerator.new()
var next_menu_cue := 0
var cue_gain := 0.8:
	set(value):
		cue_gain = value
		if value == 0:
			for key in clips:
				if key not in ["wind","glide"]: clips[key].stop()
			for child in get_children():
				if child is AudioStreamPlayer3D:
					child.volume_linear = 0.
			for hum in hums.values(): hum.volume_linear = 0.
			for motor in motors.values(): motor.volume_linear = 0.
var wind_gain := 0.45
var music_gain := .4
var pilot_gain := .8:
	set(value):
		pilot_gain = value
		if voice:
			voice.volume_linear = value
			if value == 0: voice.stop()
var voice_priority := 0
var next_breath := 0
var tethered := false
var whip_attached := false
var exhausted := false
var sprint_time := 0.
var foot := 0
var last_kill := 0
var chain := 0

func _ready():
	if DisplayServer.get_name() == "headless": return
	prepare_audio()

# The export plugin runs the same synthesizer as the editor. Save the
# generator state after the last cue to preserve subsequent pitch variation.
static func generate_bank() -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = 13
	var bank := {}
	for key in CUES:
		var sound := synth(key,rng)
		bank[key] = [sound.data,sound.loop_mode,sound.loop_end]
	bank.state = rng.state
	return bank

static func read_bank() -> Dictionary:
	if FileAccess.file_exists(BANK):
		return bytes_to_var(FileAccess.get_file_as_bytes(BANK))
	if OS.has_feature("template"): return generate_bank()
	var cache := AssetCache.new("cues.bin",["res://effects.gd"])
	if cache.current():
		var saved = bytes_to_var(FileAccess.get_file_as_bytes(cache.path))
		if saved is Dictionary and saved.has("state") and saved.has_all(CUES): return saved
	var bank := generate_bank()
	cache.store(var_to_bytes(bank))
	return bank

static func cue(entry: Array) -> AudioStreamWAV:
	var sound := AudioStreamWAV.new()
	sound.format = AudioStreamWAV.FORMAT_16_BITS
	sound.mix_rate = 22050
	sound.data = entry[0]
	sound.loop_mode = entry[1]
	sound.loop_end = entry[2]
	return sound

func player_on(bus_name: StringName) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.bus = bus_name
	player.volume_db = -80
	add_child(player)
	return player

func prepare_audio():
	if ambience: return
	# A nearby squad can fire several bursts on the same sample.
	if AudioServer.get_bus_effect_count(0) == 0:
		var limiter := AudioEffectHardLimiter.new()
		limiter.ceiling_db = -1.0
		AudioServer.add_bus_effect(0,limiter)
	library.read()
	ambience = player_on(&"Ambience")
	detail = player_on(&"Ambience")
	voice = player_on(&"Pilots")
	voice.volume_linear = pilot_gain
	music = player_on(&"Music")
	music.stream = Library.score()
	if music.stream: music.play()
	var bank := read_bank()
	random.seed = 13
	random.state = bank.state
	for key in CUES + Library.EXTRA + ["Hammer"]:
		var looping: bool = key in ["wind","glide"]
		var stream: AudioStream = library.sound(key,looping)
		if not stream and bank.has(key): stream = cue(bank[key])
		if not stream: continue
		var player := player_on(&"Ambience" if looping else &"Effects")
		player.stream = stream
		player.max_polyphony = 1 if key in ["wind","glide","Minigun","Armor","Whip reel"] else 2
		clips[key] = player
		if looping: player.play()

func speak(key: String, priority := 2):
	if not voice or pilot_gain <= 0 or key not in Library.PILOTS: return
	if voice.playing and priority <= voice_priority: return
	var stream := library.sound(key)
	if not stream: return
	voice_priority = priority
	voice.stream = stream
	voice.play()

func effort(key: String):
	var now := Time.get_ticks_msec()
	if now < next_breath: return
	next_breath = now + 2100
	speak(key,1)

func reset_pilot():
	tethered = false
	whip_attached = false
	exhausted = false
	sprint_time = 0.
	chain = 0
	next_breath = 0
	if voice: voice.stop()
	stop_reel()

func stop_reel():
	if clips.has("reel"): clips.reel.stop()
	if clips.has("Whip reel"): clips["Whip reel"].stop()

func movement(pilot, dt: float):
	if clips.is_empty(): return
	var attached: bool = pilot.tethered and pilot.whip_drawn and not pilot.tool_equipped
	if attached and not whip_attached: play("Whip catch")
	elif whip_attached and not attached: play("Whip release")
	if pilot.tethered and not tethered and not attached: play("lock")
	whip_attached = attached
	tethered = pilot.tethered
	var hum: AudioStreamPlayer = clips["Whip reel"]
	if attached and pilot.reel_speed > 0 and cue_gain > 0:
		var speed := clampf(pilot.reel_speed/pilot.Utility.REEL_SPEED,0.,1.)
		hum.pitch_scale = .82 + .48*speed
		if not hum.playing:
			hum.volume_linear = 0.
			hum.play()
		hum.volume_linear = move_toward(hum.volume_linear,cue_gain*(.45+.55*speed),dt*14.)
	elif hum.playing:
		hum.volume_linear = move_toward(hum.volume_linear,0.,dt*14.)
		if hum.volume_linear < .001: hum.stop()
	if clips.has("reel"):
		if tethered and not attached and pilot.reel_speed > 0:
			if not clips.reel.playing: play("reel")
		elif clips.reel.playing:
			clips.reel.volume_linear = move_toward(clips.reel.volume_linear,0.,dt*10.)
			if clips.reel.volume_linear < .001: clips.reel.stop()
	if pilot.stamina > 180: exhausted = false
	if pilot.sprinting:
		sprint_time += dt
		if not exhausted and pilot.stamina < 90:
			exhausted = true
			effort("pant")
	else:
		if sprint_time > 2.: effort("breath-recover" if exhausted else "breath-release")
		sprint_time = 0.

func combat_feedback(kills: int, headshot: bool, alive: bool):
	var now := Time.get_ticks_msec()
	if not alive or now - last_kill > 5000: chain = 0
	if kills > 0:
		last_kill = now
		chain += kills
		if chain >= 3 and chain-kills < 3:
			speak("monster",3)
			return
	if headshot: speak("headshot")

func step(pilot):
	if cue_gain <= 0. or not clips.has("sole-a"): return
	foot = (foot + random.randi_range(1,2)) % 3
	var key: String = ["sole-a","sole-b","sole-c"][foot]
	clips[key].pitch_scale = random.randf_range(.97,1.03)
	play(key,.07 if pilot.crouched else (.22 if pilot.sprinting else .16))

func menu_cue(key: String):
	var now := Time.get_ticks_msec()
	if now < next_menu_cue: return
	next_menu_cue = now+90
	play(key)

func bind_button(button: Button):
	button.pressed.connect(func():
		if button.text == "Preview effects": return
		var back := button.text.begins_with("Back") or button.text in ["Cancel","Done","Resume"]
		menu_cue("back" if back else "accept"))

func play(key: String, level := 1.):
	if key not in clips or cue_gain <= 0: return
	clips[key].volume_linear = cue_gain * level
	if key == "pulse": clips[key].pitch_scale = random.randf_range(0.94,1.04)
	elif key in WHIP_CUES: clips[key].pitch_scale = random.randf_range(.97,1.03)
	clips[key].play()

# Each pilot has one continuous motor voice, pitched by the replicated spin.
var hums := {}
var motors := {}

func sustained_mix(state: Dictionary, local_id: int, dt: float):
	if not clips.has("Armor"): return
	var roster: Dictionary = state.get("players",{}) if state.get("active",false) else {}
	var armor := {}
	var spinning := {}
	for id in roster:
		var p: Dictionary = roster[id]
		if not p.online or not p.alive or cue_gain <= 0: continue
		if p.armor: armor[id] = p.position
		if p.get("spin",0.) > 0: spinning[id] = p.position
	_mix_voices(hums,armor,local_id,"Armor",.5,dt)
	_mix_voices(motors,spinning,local_id,"Minigun",.48,dt)
	for id in spinning:
		motors[id].pitch_scale = .45+roster[id].spin*1.25

func _mix_voices(voices: Dictionary, sources: Dictionary, local_id: int, kind: String, gain: float, dt: float):
	for id in sources:
		if not voices.has(id):
			var voice = AudioStreamPlayer.new() if id == local_id else AudioStreamPlayer3D.new()
			voice.bus = &"Effects"
			voice.stream = clips[kind].stream
			voice.volume_db = -80
			if id != local_id:
				voice.unit_size = 6. if kind == "Armor" else 14.
				voice.max_distance = 42. if kind == "Armor" else 80.
				voice.max_db = -7.
			add_child(voice)
			if id != local_id: voice.global_position = sources[id]
			voice.play()
			voices[id] = voice
		elif id != local_id: voices[id].global_position = sources[id]
	for id in voices.keys():
		var voice = voices[id]
		var on := sources.has(id)
		var rate := 2. if kind == "Armor" else (18. if on else 9.)
		voice.volume_linear = move_toward(voice.volume_linear,cue_gain*gain if on else 0.,dt*rate)
		if not on and voice.volume_linear < .001:
			voice.queue_free()
			voices.erase(id)

func ability(kind: String, at: Vector3, own: bool):
	if kind == "Armor": return
	if not own and kind in WHIP_CUES:
		spatial(kind,at,random.randf_range(.97,1.03))
		return
	if kind in ["Slash","Heavy slash","Parry","Slice"]:
		if own: play(kind,.65)
		else: spatial(kind,at,1.,.65)
		return
	if kind == "hammer-impact" and not clips.has(kind): kind = "impact"
	if kind == "Empty":
		spatial(kind,at)
		return
	if own and kind not in ["Strike","Rocket","hammer-impact"]: play(kind)
	else: spatial(kind,at)

func gunshot(kind: String, at: Vector3, own: bool):
	if kind == "Laser gun":
		ability(kind,at,own)
		return
	if not clips.has("fire") or cue_gain <= 0: return
	var key := kind if kind in ["Shotgun","Sniper","Revolver"] else "fire"
	var pitch := random.randf_range(.975,1.025)
	# Sentries share the report but don't sustain the minigun's rate of fire.
	var level := .68 if kind in ["Minigun","Mirage"] else 1.
	if kind == "Mirage": pitch *= 1.28
	if kind == "Marksman rifle":
		key = "Sniper"
		pitch *= 1.19
		level = .8
	if kind == "Autocannon":
		key = "Shotgun"
		pitch *= .83
		level = .79
	if own:
		clips[key].pitch_scale = pitch
		play(key,level)
	else:
		spatial(key,at,pitch,level)

func remote_pulse(at: Vector3):
	spatial("pulse",at)

func spatial(key: String, at: Vector3, pitch := 1.0, level := 1.):
	if not clips.has(key) or cue_gain <= 0: return
	var player := AudioStreamPlayer3D.new()
	player.bus = &"Effects"
	player.stream = clips[key].stream
	# Keep the report directional and audible across the rifle's 245 m reach.
	var sniper := key == "Sniper"
	player.max_distance = 490 if sniper else 220
	player.unit_size = 82 if sniper else (24 if key == "pulse" else 18)
	player.pitch_scale = random.randf_range(0.91,1.03) if key == "pulse" else pitch
	var gain := cue_gain*(.86 if sniper else .54)*level

	player.max_db = linear_to_db(gain)
	player.volume_linear = gain
	add_child(player)
	player.global_position = at
	player.finished.connect(player.queue_free)
	player.play()

func flight(speed: float, deployed: bool, dt: float):
	if clips.is_empty(): return
	var game = get_parent()
	var home: bool = game.in_lobby or (game.hangar and game.hangar.visible) or game.arena.pending
	var quiet: bool = home or game.menu or game.team_view.open
	var talking: bool = game.chat.transmitting or not game.chat.voice_until.is_empty()
	var duck := .32 if talking else (.56 if voice.playing else 1.)
	var score := .46 if home else (.20 if game.solo else .12)
	if quiet and not home: score = .27
	var mix := 1. - exp(-dt*(9. if talking or voice.playing else 1.6))
	music.volume_linear = lerpf(music.volume_linear,score*music_gain*duck,mix) if music_gain > 0 else 0.
	var training: bool = game.arena.training_course or game.arena.training_range or game.arena.training_world
	var arena_id: int = game.arena.arena_id if training else game.arena_id
	if not quiet and ambient_id != arena_id:
		ambient_id = arena_id
		var scene: Array = Library.ARENAS[ambient_id]
		ambience.stream = library.sound(scene[0],true)
		if not ambience.stream: ambience.stream = soundscape(ambient_id)
		detail.stream = library.sound(scene[1],true)
		ambience.volume_db = -80
		detail.volume_db = -80
		ambience.play()
		if detail.stream: detail.play()
	var position: Vector3 = game.camera.global_position
	var distance_gain := 0. if quiet or training else Library.local_level(ambient_id,position)
	var bed := 0. if quiet else .35 * wind_gain * (.67 if talking else 1.)
	var altitude := 1. - .65*smoothstep(35.,300.,position.y)
	var fade := 1. if wind_gain <= 0. else 1. - exp(-dt*3.)
	ambience.volume_linear = lerpf(ambience.volume_linear,bed*altitude,fade)
	detail.volume_linear = lerpf(detail.volume_linear,bed*distance_gain,fade)
	var strength := smoothstep(5.,155.,speed)*bed
	var blend := 1. if wind_gain <= 0. else 1.-exp(-dt*7.)
	clips.wind.volume_linear = lerpf(clips.wind.volume_linear,strength,blend)
	clips.glide.volume_linear = lerpf(clips.glide.volume_linear,strength*.25 if deployed else 0.,blend)

# Overlap the filtered noise across the seam. The tonal layers complete
# whole cycles, so a held trigger or long glide has no periodic dip.
static func airflow(key: String, rng: RandomNumberGenerator) -> AudioStreamWAV:
	var motor := key == "Minigun"
	var glide := key == "glide"
	var sound := AudioStreamWAV.new()
	sound.format = AudioStreamWAV.FORMAT_16_BITS
	sound.mix_rate = 22050
	sound.loop_mode = AudioStreamWAV.LOOP_FORWARD
	sound.loop_end = sound.mix_rate*(2 if motor else 4)
	var data := PackedByteArray()
	data.resize(2*sound.loop_end)
	var fast := 0.
	var soft := 0.
	var drift := 0.
	var overlap := 2205
	for i in sound.loop_end+overlap:
		var t := float(i)/sound.mix_rate
		var phase := TAU*t
		fast = lerpf(fast,rng.randf_range(-1,1),.16 if motor else .058)
		soft = lerpf(soft,fast,.19 if motor else .064)
		drift = lerpf(drift,soft,.026)
		var air := soft-drift
		var value: float
		if motor:
			var pressure := .84+.16*sin(phase*12.)
			value = pressure*(.072*sin(phase*158.)+.028*sin(phase*316.)+.012*sin(phase*474.)+.08*air)
		elif glide:
			value = .017*sin(phase*174.)+.009*sin(phase*261.)+.082*air
		else:
			var gust := .76+.14*sin(phase*.5)+.1*sin(phase*1.25)
			value = gust*(air*.41+.023*sin(phase*116.)+.013*sin(phase*117.25))
		var index := i%sound.loop_end
		if i >= sound.loop_end:
			value = lerpf(value,data.decode_s16(index*2)/24000.,smoothstep(0.,float(overlap),index))
		data.encode_s16(index*2,int(value*24000))
	sound.data = data
	return sound

static func synth(key: String, rng: RandomNumberGenerator) -> AudioStreamWAV:
	if key in ["Minigun","wind","glide"]: return airflow(key,rng)
	var sound := AudioStreamWAV.new()
	sound.format = AudioStreamWAV.FORMAT_16_BITS
	sound.mix_rate = 22050
	var data := PackedByteArray()
	var low := 0.0
	var rumble := 0.0
	var bass := 0.0
	var filtered := 0.
	var click := key in ["accept","back","invalid"]
	var samples := 1984 if click else (3087 if key == "damage" else 11025)
	data.resize(samples*2)
	for i in samples:
		var t := float(i)/22050.0
		var noise := rng.randf_range(-1,1)
		low = lerpf(low,noise,0.15)
		var value := 0.0
		match key:
			"Empty":
				var strike := fmod(t,.16)
				if t < .48: value = (noise*.6+sin(TAU*1320*strike)*.45)*exp(-115*strike)
			"pulse":
				# A rounded swell of filtered air.
				rumble = lerpf(rumble,low,.065)
				value = (.36*rumble+.16*low)*smoothstep(0.,.025,t)*exp(-7*t)
			"Shotgun":
				var rack := maxf(0.,t-.145)
				value = (low*1.15+noise*.12+.21*sin(TAU*214*t))*exp(-17*t)
				value += (.54*low+.08*sin(TAU*732*rack))*smoothstep(0.,.012,rack)*exp(-25*rack)
			"Sniper":
				# Saturated electrical arc, a fixed resonant body and two short reflections.
				var arc := tanh(3.2*low+.63*noise)*exp(-25*t)
				var snap := sin(TAU*312*t)+.45*sin(TAU*624*t)
				var metal := sin(TAU*1248*t)+.46*sin(TAU*1841*t)
				value = .88*arc+.39*snap*exp(-13*t)+.145*metal*exp(-10*t)
				for delay in [973,1877]:
					if i >= delay: value += data.decode_s16((i-delay)*2)/41000.
			"Revolver":
				value = (.83*noise*exp(-68*t)+.74*low*exp(-21*t)+.31*sin(TAU*112*t)*exp(-24*t)+.11*sin(TAU*1730*t)*exp(-42*t))
			"Beacon":
				var ping := maxf(0.,t-.12)
				value = .27*(sin(TAU*620*t)*exp(-15*t)+sin(TAU*930*ping)*exp(-14*ping))
			"accept","back","invalid":
				# Switch contact and a lighter return click, with no pitch bend.
				var contact := maxf(0.,t-(.025 if key == "invalid" else .012))
				var body := 1260. if key == "accept" else 840.
				value = (.22*noise+.17*sin(TAU*body*t)+.09*sin(TAU*2400*t))*exp(-235*t)
				value += (.21*low+.085*sin(TAU*body*.6*contact))*smoothstep(0.,.001,contact)*exp(-155*contact)
			"Sentry": value = noise*0.1*exp(-14*t)+low*0.45*sin(40*t)*exp(-7*t)
			"gate": value = (sin(TAU*660*t)+sin(TAU*990*t))*0.14*exp(-9*t)
			"impact": value = (noise*.09+low*.81+sin(TAU*192*t)*.22)*exp(-18*t)
			"damage":
				var thud := sin(TAU*(265.-820.*t)*t)
				value = (.44*thud+.54*low)*exp(-30*t)+.19*noise*exp(-90*t)
			"landing": value = (sin(TAU*168*t)*.13+low*.68)*exp(-23*t)
			"alert": value = sin(TAU*800*t)*0.23*pow(cos(t*20),4)*exp(-4*t)
			"Ricochet": value = (sin(TAU*1360*t)+.4*sin(TAU*3170*t))*exp(-14*t)*.55
			"Flash":
				var pop := (noise*.85+low*.82+sin(TAU*176*t)*.24)*exp(-30*t)
				value = pop+sin(TAU*1240*t)*.105*exp(-7*t)

			"Redirect": value = (low*.89+sin(TAU*442*t)*.14+sin(TAU*663*t)*.08)*exp(-9*t)
			"Smoke": value = (low*.72+noise*.08)*smoothstep(0.,.04,t)*exp(-4*t)
			"Launch": value = (low*.75+sin(TAU*208*t)*.19)*exp(-7*t)
			"Lock": value = sin(TAU*960*t)*pow(cos(25*t),12)*.44*exp(-3*t)
			"Strike": value = (low*.92+sin(TAU*205*t)*.23)*exp(-16*t)
			"Whip sweep":
				# The tip breaks the air at the five-tick melee contact.
				var snap := t - 5./60.
				var rush := smoothstep(0.,.072,t)*(1.-smoothstep(.083,.19,t))
				value = (1.5*low + .15*sin(TAU*(145.*t+1780.*t*t)))*rush
				if snap >= 0.:
					var crack := exp(-133.*snap) + .36*exp(-240.*absf(snap-.014))
					var arc := TAU*(2140.*snap + 6.*(1.-exp(-330.*snap)))
					value += (noise*2.5 + .57*sin(arc))*crack
					value += (.23*sin(TAU*227.*snap)+low*.96+.22*noise)*exp(-17.*snap)
					value += .16*sin(TAU*1135.*snap+2.*sin(TAU*227.*snap))*exp(-14.*snap)
			"Whip lash","Whip grab":
				# A rising, fluttering zip. The assisted launch adds a higher overtone.
				var phase := TAU*(270.*t+2690.*t*t)
				var strand := sin(phase + 1.1*sin(phase*2.))
				if key == "Whip grab": strand += .55*sin(phase*1.5)
				value = (low*1.35+noise*.32+strand*.28)*exp(-13.*t)
				value += .62*noise*exp(-120.*absf(t-.023))
			"Whip catch":
				var tug := TAU*(158.*t+2.4*(1.-exp(-115.*t)))
				value = (.63*sin(tug)+low*1.4)*exp(-32.*t)
				value += .24*sin(TAU*1344.*t)*exp(-40.*t)
			"Whip release":
				var tail := TAU*(180.*t+22.*(1.-exp(-46.*t)))
				value = (sin(tail)*.32+(noise-low)*.27+low*.57)*exp(-19.*t)
			"Whip reel":
				# Whole cycles across half a second keep the tension hum seamless.
				var phase := TAU*206.*t
				var tension := TAU*18.*t
				value = (.064*sin(phase+1.5*sin(tension))+.037*sin(phase*3.+sin(tension)))*(.8+.2*cos(tension))
				value += .17*(low+.25*noise)*(.6+.4*cos(tension))*sin(TAU*t) ** 2
			"Grapple":
				# A mechanical latch followed by braided line passing over a slowing reel.
				rumble = lerpf(rumble,low,.072)
				var teeth := pow(.5+.5*cos(TAU*(38*t-23*t*t)),4)
				var tug := smoothstep(0.,.027,t)*(1.-smoothstep(.21,.42,t))
				value = (low*.75+.16*sin(TAU*384*t))*exp(-66*t)
				value += (low-rumble)*(.27+.68*teeth)*tug
			"Armor":
				# Integer cycles across half a second keep the loop seamless.
				value = .029*sin(TAU*152*t)+.013*sin(TAU*228*t)+.008*sin(TAU*304*t)
			"Vent","Pickup": value = sin(TAU*(88*t-34*t*t))*.085*exp(-7*t)
			"Rocket": value = (low*1.05+sin(TAU*(245*t-175*t*t))*.24)*exp(-7*t)
			"Slash": value = low*.92*sin(PI*minf(1.,t*6.))*exp(-9*t)
			"Heavy slash": value = (low*1.15+sin(TAU*188*t)*.11)*sin(PI*minf(1.,t*4.))*exp(-6*t)
			"Parry": value = (sin(TAU*1180*t)+sin(TAU*1790*t)*.42+noise*.45)*.32*exp(-16*t)
			"Slice": value = (low*2.+noise*.18)*exp(-20*t)
			"fire": value = (low*.85+.17*sin(TAU*272*t))*exp(-21*t)
			"HIT": value = (low*.7+sin(TAU*920*t))*0.24*exp(-42*t)
			"CRITICAL": value = (sin(TAU*1080*t)+sin(TAU*1440*t))*.19*exp(-13*t)
			"PROTECTED": value = sin(TAU*248*t)*sin(112*t)*.26*exp(-11*t)
			"ELIMINATION": value = (sin(TAU*580*t)+sin(TAU*870*t)+sin(TAU*1160*t))*0.18*exp(-5*t)
		if key not in ["Armor","Whip reel"]:
			var attack := .0006 if click else (.003 if key == "Sniper" else .009)
			value *= smoothstep(0.,attack,t)*(1.-smoothstep(.84,1.,float(i)/(samples-1)))
			# Remove sub-bass before softening the top end.
			bass = lerpf(bass,value,.041)
			filtered = lerpf(filtered,value-bass,.78 if click else .56)
			value = filtered * (.85 if key in ["HIT","CRITICAL","ELIMINATION","accept","back","invalid","gate"] else .54)
		data.encode_s16(i*2,int(clampf(value,-1,1)*24000))
	if key in ["Armor","Whip reel"]:
		sound.loop_mode = AudioStreamWAV.LOOP_FORWARD
		sound.loop_end = 11025
	sound.data = data
	return sound

# A single mono loop under the movement sounds. Tones complete whole cycles
# in eight seconds. Taper the noise at the seam to prevent clicks.
static func soundscape(id: int, generate := false) -> AudioStreamWAV:
	var sound := AudioStreamWAV.new()
	sound.mix_rate = 11025
	sound.format = AudioStreamWAV.FORMAT_16_BITS
	sound.loop_mode = AudioStreamWAV.LOOP_FORWARD
	sound.loop_end = sound.mix_rate*8
	if not generate and FileAccess.file_exists(AMBIENCE%id):
		sound.data = FileAccess.get_file_as_bytes(AMBIENCE%id)
		return sound
	var cache: AssetCache
	if not generate and not OS.has_feature("template"):
		cache = AssetCache.new("arena-%d.pcm"%id,["res://effects.gd"])
		if cache.current():
			var samples := FileAccess.get_file_as_bytes(cache.path)
			if samples.size()==sound.loop_end*2:
				sound.data = samples
				return sound
	var data := PackedByteArray()
	data.resize(sound.loop_end*2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 850+id
	var air := 0.0
	var rumble := 0.0
	for sample in sound.loop_end:
		var t := float(sample)/sound.mix_rate
		var phase := TAU*t
		air = lerpf(air,rng.randf_range(-1,1),.075)
		rumble = lerpf(rumble,air,0.034)
		var swell := 0.5+0.5*sin(phase/4)
		var value := 0.0
		match id:
			0: value = 0.4*rumble+0.026*sin(phase*83)+0.012*sin(phase*166.25)
			1: value = 0.3*air*swell+0.45*rumble+0.018*sin(phase*142)
			2: value = 0.28*air+0.024*sin(phase*498+2*sin(phase))*pow(swell,8)
			3: value = rumble*(0.18+pow(swell,3))+0.03*sin(phase*90-28*cos(phase/4))*swell
			4: value = 0.6*rumble+0.038*sin(phase*207+8*sin(phase/8))*swell
			5: value = 0.06*sin(phase*55)+0.03*sin(phase*110.5)+0.26*air*pow(swell,5)
			6: value = (air*0.42+rumble*0.55)*(0.32+0.68*swell)+0.018*sin(phase*129)*pow(swell,8)
			7: value = 0.25*air+0.55*rumble*swell+0.017*sin(phase*347+11*sin(phase/4))
			8: value = 0.045*sin(phase*74)+0.028*sin(phase*111.125)+0.008*sin(phase*444)*swell
			9: value = 0.032*sin(phase*98)+0.024*sin(phase*147)*swell+0.024*sin(phase*196)*pow(cos(phase),4)
		var fade := smoothstep(0.0,0.035,minf(t,8.0-t))
		data.encode_s16(sample*2,int(value*fade*14500))
	if cache: cache.store(data)
	sound.data = data
	return sound
