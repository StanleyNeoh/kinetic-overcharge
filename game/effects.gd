extends Node

const ABILITY_CUES := ["Slash","Heavy slash","Parry","Slice","Armor","Vent","Rocket","Redirect","Smoke","Launch","Lock","Stall charge",
	"Beacon","Stall","Strike","Charge","Grapple"]
var ambience: AudioStreamPlayer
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
var wind_gain := 0.45

func _ready():
	if DisplayServer.get_name() == "headless": return
	# A nearby squad can fire several bursts on the same sample.
	if AudioServer.get_bus_effect_count(0) == 0:
		var limiter := AudioEffectHardLimiter.new()
		limiter.ceiling_db = -1.0
		AudioServer.add_bus_effect(0,limiter)
	ambience = AudioStreamPlayer.new()
	add_child(ambience)
	random.seed = 13
	for key in ABILITY_CUES + ["accept","back","invalid","Laser gun","Flamethrower","pulse","deploy","gate","impact","wind","glide","landing","alert","HIT","CRITICAL","PROTECTED","ELIMINATION","fire"]:
		var player := AudioStreamPlayer.new()
		player.stream = synth(key)
		player.max_polyphony = 3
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

# Track sustained armor by pilot so repeated snapshots never restart the loop.
var hums := {}

func armor_mix(state: Dictionary, local_id: int, dt: float):
	if not clips.has("Armor"): return
	var roster: Dictionary = state.get("players",{}) if state.get("active",false) else {}
	for id in roster:
		var p: Dictionary = roster[id]
		if not p.online or not p.alive or not p.armor or cue_gain <= 0: continue
		if not hums.has(id):
			var voice = AudioStreamPlayer.new() if id == local_id else AudioStreamPlayer3D.new()
			voice.stream = clips.Armor.stream
			voice.volume_db = -80
			if id != local_id:
				voice.unit_size = 6.
				voice.max_distance = 42.
				voice.max_db = -7.
			add_child(voice)
			voice.play()
			hums[id] = voice
		if id != local_id: hums[id].global_position = p.position
	for id in hums.keys():
		var voice = hums[id]
		var p: Dictionary = roster.get(id,{})
		var on: bool = p.get("online",false) and p.alive and p.armor > 0 and cue_gain > 0
		voice.volume_linear = move_toward(voice.volume_linear,cue_gain*.5 if on else 0.,dt*2.)
		if not on and voice.volume_linear < .001:
			voice.queue_free()
			hums.erase(id)

func ability(kind: String, at: Vector3, own: bool):
	if kind == "Armor": return
	if own and kind not in ["Strike","Stall","Rocket"]: play(kind)
	else: spatial(kind,at)

const FIRE_PITCH := {"Charged":.51,"Autocannon":.73,"Sniper":.58}

func gunshot(kind: String, at: Vector3, own: bool):
	if kind in ["Laser gun","Flamethrower"]:
		ability(kind,at,own)
		return
	if not clips.has("fire") or cue_gain <= 0: return
	var pitch: float = FIRE_PITCH.get(kind,1.) * random.randf_range(.96,1.04)
	if own:
		clips.fire.pitch_scale = pitch
		play("fire")
	else:
		spatial("fire",at,pitch)

func remote_pulse(at: Vector3):
	spatial("pulse",at)

func spatial(key: String, at: Vector3, pitch := 1.0):
	if not clips.has(key) or cue_gain <= 0: return
	var player := AudioStreamPlayer3D.new()
	player.stream = clips[key].stream
	player.max_distance = 220
	player.unit_size = 24 if key == "pulse" else 18
	player.pitch_scale = random.randf_range(0.91,1.03) if key == "pulse" else pitch
	player.max_db = linear_to_db(cue_gain*0.85)
	player.volume_linear = cue_gain*0.85
	add_child(player)
	player.global_position = at
	player.finished.connect(player.queue_free)
	player.play()

func flight(speed: float, deployed: bool):
	if clips.is_empty(): return
	var game = get_parent()
	if ambient_id != game.arena_id:
		ambient_id = game.arena_id
		ambience.stream = soundscape(ambient_id)
		ambience.play()
	ambience.volume_linear = 0.0 if game.menu or game.team_view.open else 0.55*wind_gain
	var strength := clampf(speed/155,0,1)*wind_gain
	clips.wind.volume_linear = strength
	clips.glide.volume_linear = strength if deployed else 0.0

func synth(key: String) -> AudioStreamWAV:
	var sound := AudioStreamWAV.new()
	sound.format = AudioStreamWAV.FORMAT_16_BITS
	sound.mix_rate = 22050
	var data := PackedByteArray()
	var low := 0.0
	var rumble := 0.0
	var pressure := 0.0
	var filtered := 0.
	var sustained := key in ["Flamethrower","Laser gun"]
	var samples := 39690 if key=="pulse" else (3969 if sustained else 11025)
	data.resize(samples*2)
	for i in samples:
		var t := float(i)/22050.0
		var noise := random.randf_range(-1,1)
		low = lerpf(low,noise,0.15)
		var value := 0.0
		match key:
			"pulse":
				# Short ignition crack, descending shock front and turbulent bass.
				rumble = lerpf(rumble,low,0.047)
				pressure = lerpf(pressure,rumble,0.008)
				var crack := (noise*0.91+low*2.6)*exp(-54*t)
				var boom := sin(TAU*(49*t+3.1*(1-exp(-51*t))))*1.2*exp(-6*t) + sin(TAU*68*t)*0.42*exp(-3.8*t)
				var roar := (rumble-pressure)*5.2+low*0.67
				var blast := tanh(crack+boom+roar*exp(-3.4*t))
				# Diffuse the tail with staggered feedback taps baked into the sample.
				for delay in [941,1559,2371,3469,4931]:
					if i >= delay: blast += data.decode_s16((i-delay)*2)/133000.0
				value = tanh(blast*1.25)*smoothstep(0.0,0.0008,t)*(1-smoothstep(1.25,1.8,t))
			"Beacon":
				var ping := maxf(0.,t-.12)
				value = .27*(sin(TAU*620*t)*exp(-15*t)+sin(TAU*930*ping)*exp(-14*ping))
			"accept": value = .09*sin(TAU*(630*t+950*t*t))*exp(-31*t)
			"back": value = .09*sin(TAU*(510*t-620*t*t))*exp(-28*t)
			"invalid": value = .07*(sin(TAU*196*t)+sin(TAU*207*t))*exp(-20*t)
			"deploy": value = noise*0.1*exp(-14*t)+low*0.45*sin(40*t)*exp(-7*t)
			"gate": value = (sin(TAU*660*t)+sin(TAU*990*t))*0.14*exp(-9*t)
			"impact": value = (noise*0.4+low+sin(220*t)*0.55)*exp(-18*t)
			"wind": value = low*0.49
			"glide": value = low*0.2 + sin(TAU*188*t)*0.045*(1+sin(TAU*6*t))
			"landing": value = (sin(360*t)*0.46+low)*exp(-26*t)
			"alert": value = sin(TAU*800*t)*0.23*pow(cos(t*20),4)*exp(-4*t)
			"Redirect": value = (low*1.6+sin(TAU*(540*t-495*t*t))*.43)*exp(-7*t)
			"Smoke": value = (low*1.5+noise*.18+sin(TAU*64*t)*exp(-20*t))*exp(-4*t)
			"Launch": value = tanh(low*3+sin(TAU*(80*t+270*t*t))*.6)*exp(-5*t)
			"Lock": value = sin(TAU*960*t)*pow(cos(25*t),12)*.44*exp(-3*t)
			"Stall charge": value = sin(TAU*(460*t+580*t*t))*pow(cos(15*t),4)*.34*exp(-3*t)
			"Stall": value = (sin(TAU*380*t)+sin(TAU*758*t)+low)*.36*exp(-7*t)
			"Strike": value = tanh(low*3+sin(TAU*88*t))*exp(-15*t)
			"Grapple": value = (noise*.32+sin(TAU*(1650*t-1360*t*t))*.48)*exp(-12*t)
			"Charge": value = sin(TAU*(210*t+360*t*t))*.33*exp(-3*t)
			"Armor":
				# Integer cycles across half a second keep the loop seamless.
				value = .085*sin(TAU*76*t)+.032*sin(TAU*114*t)+.014*sin(TAU*152*t)
			"Vent": value = sin(TAU*(88*t-34*t*t))*.085*exp(-7*t)
			"Rocket": value = tanh(low*4+sin(TAU*(120*t-90*t*t)))*exp(-7*t)
			"Laser gun":
				value = (sin(TAU*300*t)+sin(TAU*600*t)*.18)*.135
			"Flamethrower":
				rumble = lerpf(rumble,low,.055)
				value = tanh(rumble*3.1+low*.55)*.34
			"Slash": value = low*2.2*sin(PI*minf(1.,t*6.))*exp(-9*t)
			"Heavy slash": value = (low*2.6+sin(TAU*(205*t-310*t*t))*.48)*sin(PI*minf(1.,t*4.))*exp(-6*t)
			"Parry": value = (sin(TAU*1180*t)+sin(TAU*1790*t)*.42+noise*.45)*.32*exp(-16*t)
			"Slice": value = (low*2.+noise*.18)*exp(-20*t)
			"fire": value = tanh((noise*0.28+low*1.7)*exp(-31*t)+sin(TAU*(112*t+2*(1-exp(-80*t))))*0.85*exp(-20*t))
			"HIT": value = (low*.7+sin(TAU*920*t))*0.24*exp(-42*t)
			"CRITICAL": value = (sin(TAU*1080*t)+sin(TAU*1440*t))*.19*exp(-13*t)
			"PROTECTED": value = sin(TAU*248*t)*sin(112*t)*.26*exp(-11*t)
			"ELIMINATION": value = (sin(TAU*580*t)+sin(TAU*870*t)+sin(TAU*1160*t))*0.18*exp(-5*t)
		# Crossfade rapid layers across the four-tick firing interval.
		if sustained:
			value *= smoothstep(0.,.036,t)*(1.-smoothstep(.067,.135,t))
		elif key not in ["wind","glide","pulse","Armor"]:
			value *= smoothstep(0.,.0015,t)*(1.-smoothstep(.84,1.,float(i)/(samples-1)))
		if key not in ["wind","glide","Armor"]:
			filtered = lerpf(filtered,value,.4 if sustained else .66)
			value = filtered
		data.encode_s16(i*2,int(clampf(value,-1,1)*24000))
	if key in ["wind","glide","Armor"]:
		sound.loop_mode = AudioStreamWAV.LOOP_FORWARD
		sound.loop_end = 11025
	sound.data = data
	return sound

# A single mono loop under the movement sounds. Tones complete whole cycles
# in eight seconds. Taper the noise at the seam to prevent clicks.
static func soundscape(id: int) -> AudioStreamWAV:
	var sound := AudioStreamWAV.new()
	sound.mix_rate = 11025
	sound.format = AudioStreamWAV.FORMAT_16_BITS
	sound.loop_mode = AudioStreamWAV.LOOP_FORWARD
	sound.loop_end = sound.mix_rate*8
	var data := PackedByteArray()
	data.resize(sound.loop_end*2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 850+id
	var air := 0.0
	var rumble := 0.0
	for sample in sound.loop_end:
		var t := float(sample)/sound.mix_rate
		var phase := TAU*t
		air = lerpf(air,rng.randf_range(-1,1),0.2)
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
		data.encode_s16(sample*2,int(value*fade*26000))
	sound.data = data
	return sound
