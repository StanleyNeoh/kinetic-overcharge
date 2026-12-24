extends Node

const AssetCache = preload("res://asset_cache.gd")
const ABILITY_CUES := ["Ricochet","Slash","Heavy slash","Parry","Slice","Armor","Vent","Rocket","Redirect","Smoke","Launch","Lock",
	"Beacon","Strike","Grapple","Sentry","Pickup","Empty"]
const CUES := ABILITY_CUES + ["accept","back","invalid","Minigun","pulse","deploy","gate","impact",
	"wind","glide","landing","alert","HIT","CRITICAL","PROTECTED","ELIMINATION","fire","Shotgun","Sniper","Revolver","damage"]
const BANK := "res://assets/audio/cues.bin"
const AMBIENCE := "res://assets/audio/arena-%d.pcm"
var ambience: AudioStreamPlayer
var tracks := {}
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

func prepare_audio():
	# A nearby squad can fire several bursts on the same sample.
	if AudioServer.get_bus_effect_count(0) == 0:
		var limiter := AudioEffectHardLimiter.new()
		limiter.ceiling_db = -1.0
		AudioServer.add_bus_effect(0,limiter)
	ambience = AudioStreamPlayer.new()
	add_child(ambience)
	var bank := read_bank()
	random.seed = 13
	random.state = bank.state
	for key in CUES:
		var player := AudioStreamPlayer.new()
		player.stream = cue(bank[key])
		player.max_polyphony = 1 if key in ["wind","glide","Minigun","Armor"] else 2
		add_child(player)
		clips[key] = player
		if key in ["wind","glide"]:
			player.volume_db = -80
			player.play()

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

func play(key: String):
	if key not in clips or cue_gain <= 0: return
	clips[key].volume_linear = cue_gain
	if key == "pulse": clips[key].pitch_scale = random.randf_range(0.94,1.04)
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
	_mix_voices(motors,spinning,local_id,"Minigun",.7,dt)
	for id in spinning:
		motors[id].pitch_scale = .45+roster[id].spin*1.25

func _mix_voices(voices: Dictionary, sources: Dictionary, local_id: int, kind: String, gain: float, dt: float):
	for id in sources:
		if not voices.has(id):
			var voice = AudioStreamPlayer.new() if id == local_id else AudioStreamPlayer3D.new()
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
	if kind == "Empty":
		spatial(kind,at)
		return
	if own and kind not in ["Strike","Rocket"]: play(kind)
	else: spatial(kind,at)

func gunshot(kind: String, at: Vector3, own: bool):
	if kind == "Laser gun":
		ability(kind,at,own)
		return
	if not clips.has("fire") or cue_gain <= 0: return
	var key := kind if kind in ["Shotgun","Sniper","Revolver"] else "fire"
	var pitch := random.randf_range(.975,1.025)
	if own:
		clips[key].pitch_scale = pitch
		play(key)
	else:
		spatial(key,at,pitch)

func remote_pulse(at: Vector3):
	spatial("pulse",at)

func spatial(key: String, at: Vector3, pitch := 1.0):
	if not clips.has(key) or cue_gain <= 0: return
	var player := AudioStreamPlayer3D.new()
	player.stream = clips[key].stream
	# Keep the report directional and audible across the rifle's 245 m reach.
	var sniper := key == "Sniper"
	player.max_distance = 490 if sniper else 220
	player.unit_size = 82 if sniper else (24 if key == "pulse" else 18)
	player.pitch_scale = random.randf_range(0.91,1.03) if key == "pulse" else pitch
	var gain := cue_gain*(.86 if sniper else .54)

	player.max_db = linear_to_db(gain)
	player.volume_linear = gain
	add_child(player)
	player.global_position = at
	player.finished.connect(player.queue_free)
	player.play()

func flight(speed: float, deployed: bool, dt: float):
	if clips.is_empty(): return
	var game = get_parent()
	if ambient_id != game.arena_id:
		ambient_id = game.arena_id
		if not tracks.has(ambient_id): tracks[ambient_id] = soundscape(ambient_id)
		ambience.stream = tracks[ambient_id]
		ambience.play()
	ambience.volume_linear = 0.0 if game.menu or game.team_view.open else 0.55*wind_gain
	var strength := smoothstep(5.,155.,speed)*wind_gain
	var blend := 1. if wind_gain <= 0. else 1.-exp(-dt*7.)
	clips.wind.volume_linear = lerpf(clips.wind.volume_linear,strength,blend)
	clips.glide.volume_linear = lerpf(clips.glide.volume_linear,strength if deployed else 0.,blend)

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
				# Air displacement with a short, pitched motor tail.
				rumble = lerpf(rumble,low,.065)
				value = ((low-rumble)*.86+.19*sin(TAU*(178*t+1.7*(1.-exp(-37*t)))))*exp(-8*t)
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
			"deploy","Sentry": value = noise*0.1*exp(-14*t)+low*0.45*sin(40*t)*exp(-7*t)
			"gate": value = (sin(TAU*660*t)+sin(TAU*990*t))*0.14*exp(-9*t)
			"impact": value = (noise*.09+low*.81+sin(TAU*192*t)*.22)*exp(-18*t)
			"damage":
				var thud := sin(TAU*(265.-820.*t)*t)
				value = (.44*thud+.54*low)*exp(-30*t)+.19*noise*exp(-90*t)
			"landing": value = (sin(TAU*168*t)*.13+low*.68)*exp(-23*t)
			"alert": value = sin(TAU*800*t)*0.23*pow(cos(t*20),4)*exp(-4*t)
			"Ricochet": value = (sin(TAU*1360*t)+.4*sin(TAU*3170*t))*exp(-14*t)*.55

			"Redirect": value = (low*.89+sin(TAU*442*t)*.14+sin(TAU*663*t)*.08)*exp(-9*t)
			"Smoke": value = (low*.72+noise*.08)*smoothstep(0.,.04,t)*exp(-4*t)
			"Launch": value = (low*.75+sin(TAU*208*t)*.19)*exp(-7*t)
			"Lock": value = sin(TAU*960*t)*pow(cos(25*t),12)*.44*exp(-3*t)
			"Strike": value = (low*.92+sin(TAU*205*t)*.23)*exp(-16*t)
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
			"Slash": value = low*2.2*sin(PI*minf(1.,t*6.))*exp(-9*t)
			"Heavy slash": value = (low*2.6+sin(TAU*188*t)*.23)*sin(PI*minf(1.,t*4.))*exp(-6*t)
			"Parry": value = (sin(TAU*1180*t)+sin(TAU*1790*t)*.42+noise*.45)*.32*exp(-16*t)
			"Slice": value = (low*2.+noise*.18)*exp(-20*t)
			"fire": value = (low*.85+.17*sin(TAU*272*t))*exp(-21*t)
			"HIT": value = (low*.7+sin(TAU*920*t))*0.24*exp(-42*t)
			"CRITICAL": value = (sin(TAU*1080*t)+sin(TAU*1440*t))*.19*exp(-13*t)
			"PROTECTED": value = sin(TAU*248*t)*sin(112*t)*.26*exp(-11*t)
			"ELIMINATION": value = (sin(TAU*580*t)+sin(TAU*870*t)+sin(TAU*1160*t))*0.18*exp(-5*t)
		if key != "Armor":
			var attack := .0006 if click else (.003 if key == "Sniper" else .009)
			value *= smoothstep(0.,attack,t)*(1.-smoothstep(.84,1.,float(i)/(samples-1)))
			# Remove sub-bass before softening the top end.
			bass = lerpf(bass,value,.041)
			filtered = lerpf(filtered,value-bass,.78 if click else .56)
			value = filtered * (.85 if key in ["HIT","CRITICAL","ELIMINATION","accept","back","invalid","gate"] else .54)
		data.encode_s16(i*2,int(clampf(value,-1,1)*24000))
	if key == "Armor":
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
