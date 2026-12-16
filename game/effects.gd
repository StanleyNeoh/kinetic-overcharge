extends Node

var ambience: AudioStreamPlayer
var ambient_id := -1
var clips := {}
var random := RandomNumberGenerator.new()
var cue_gain := 0.8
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
	for key in ["pulse","deploy","gate","impact","wind","glide","landing","alert","armor","HIT","CRITICAL","PROTECTED","ELIMINATION","fire"]:
		var player := AudioStreamPlayer.new()
		player.stream = synth(key)
		player.max_polyphony = 3
		add_child(player)
		clips[key] = player
		if key in ["wind","glide"]:
			player.volume_db = -80
			player.play()

func play(key: String):
	if key not in clips or cue_gain <= 0: return
	clips[key].volume_linear = cue_gain
	if key == "pulse": clips[key].pitch_scale = random.randf_range(0.94,1.04)
	clips[key].play()

func remote_pulse(at: Vector3):
	if not clips.has("pulse") or cue_gain <= 0: return
	var player := AudioStreamPlayer3D.new()
	player.stream = clips.pulse.stream
	player.max_distance = 55
	player.unit_size = 5
	player.pitch_scale = random.randf_range(0.91,1.03)
	player.max_db = linear_to_db(cue_gain*0.6)
	player.volume_linear = cue_gain*0.6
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
	var samples := 22050 if key=="pulse" else 11025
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
				var boom := sin(TAU*(49*t+3.1*(1-exp(-51*t))))*0.89*exp(-11*t)
				var roar := (rumble-pressure)*5.2+low*0.67
				var blast := tanh(crack+boom+roar*exp(-4.7*t))
				# Two early reflections give the blast a brief spatial tail.
				for delay in [1741,3017]:
					if i>=delay: blast += data.decode_s16((i-delay)*2)/110000.0
				value = blast*0.76*smoothstep(0.0,0.0008,t)*(1-smoothstep(0.82,1.0,t))
			"deploy": value = noise*0.1*exp(-14*t)+low*0.45*sin(40*t)*exp(-7*t)
			"gate": value = (sin(TAU*660*t)+sin(TAU*990*t))*0.14*exp(-9*t)
			"impact": value = (noise*0.4+low+sin(220*t)*0.55)*exp(-18*t)
			"wind": value = low*0.49
			"glide": value = low*0.2 + sin(TAU*188*t)*0.045*(1+sin(TAU*6*t))
			"landing": value = (sin(360*t)*0.46+low)*exp(-26*t)
			"alert": value = sin(TAU*800*t)*0.23*pow(cos(t*20),4)*exp(-4*t)
			"armor": value = (sin(TAU*(100*t+500*t*t))+low)*0.38*exp(-6*t)
			"fire": value = (low+sin(TAU*260*t)*0.28)*exp(-35*t)
			"HIT": value = (noise+sin(TAU*1100*t))*0.44*exp(-42*t)
			"CRITICAL": value = (sin(TAU*1220*t)+sin(TAU*1660*t))*0.27*exp(-13*t)
			"PROTECTED": value = sin(TAU*248*t)*signf(sin(112*t))*0.34*exp(-11*t)
			"ELIMINATION": value = (sin(TAU*580*t)+sin(TAU*870*t)+sin(TAU*1160*t))*0.18*exp(-5*t)
		data.encode_s16(i*2,int(clampf(value,-1,1)*24000))
	if key in ["wind","glide"]:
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
