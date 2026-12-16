extends Node

var clips := {}
var random := RandomNumberGenerator.new()

func _ready():
	random.seed = 13
	for key in ["pulse","deploy","gate","impact","ready"]:
		var player := AudioStreamPlayer.new()
		player.stream = synth(key)
		player.max_polyphony = 3
		add_child(player)
		clips[key] = player

func play(key: String):
	if DisplayServer.get_name() == "headless": return
	clips[key].play()

func synth(key: String) -> AudioStreamWAV:
	var sound := AudioStreamWAV.new()
	sound.format = AudioStreamWAV.FORMAT_16_BITS
	sound.mix_rate = 22050
	var data := PackedByteArray()
	var low := 0.0
	for i in 11025:
		var t := float(i)/22050.0
		var noise := random.randf_range(-1,1)
		low = lerpf(low,noise,0.15)
		var value := 0.0
		match key:
			"pulse": value = (sin(TAU*(44*t+4*(1-exp(-34*t))))*0.55 + low)*exp(-10*t)
			"deploy": value = noise*0.1*exp(-14*t)+low*0.45*sin(40*t)*exp(-7*t)
			"gate": value = (sin(TAU*660*t)+sin(TAU*990*t))*0.14*exp(-9*t)
			"impact": value = (noise*0.4+low+sin(220*t)*0.55)*exp(-18*t)
			"ready": value = sin(TAU*1240*t)*0.09*exp(-50*t)
		data.resize(data.size()+2)
		data.encode_s16(i*2,int(clampf(value,-1,1)*24000))
	sound.data = data
	return sound
