extends SceneTree

const Effects = preload("res://effects.gd")

func _initialize():
	await process_frame
	var listener := Camera3D.new()
	root.add_child(listener)
	listener.make_current()
	var effects := Effects.new()
	root.add_child(effects)
	if effects.clips.is_empty(): effects.prepare_audio()
	assert(not effects.clips.has("Charge"))
	for key in ["wind","glide","Flamethrower"]:
		var stream: AudioStreamWAV = effects.clips[key].stream
		assert(stream.loop_mode == AudioStreamWAV.LOOP_FORWARD)
		var pcm := stream.data
		assert(absf(pcm.decode_s16(0)-pcm.decode_s16(pcm.size()-2)) < 1800)
	var active := {"active":true,"players":{}}
	for id in [1,2]:
		active.players[id] = {"alive":true,"online":true,"position":Vector3.FORWARD*10,"armor":0.,
			"shot":[1,Vector3.ZERO,Vector3.ZERO,"Flamethrower",false,false]}
	effects.sustained_mix(active,1,.016)
	var local = effects.flames[1]
	var remote = effects.flames[2]
	assert(local is AudioStreamPlayer and remote is AudioStreamPlayer3D)
	for frame in 180:
		for id in [1,2]:
			if frame%6 == 0: active.players[id].shot[0] += 1
			effects.gunshot("Flamethrower",Vector3.ZERO,id==1)
		active.players[2].position.x += .1
		effects.sustained_mix(active,1,1./60.)
		assert(local == effects.flames[1] and remote == effects.flames[2])
		assert(remote.global_position == active.players[2].position)
		assert(not effects.clips.Flamethrower.playing)
	assert(local.playing and remote.playing)
	active.players[2].online = false
	for frame in 20: effects.sustained_mix(active,1,1./60.)
	assert(effects.flames.is_empty())
	await process_frame
	if "--capture" in OS.get_cmdline_user_args():
		await record_mix(effects)
	effects.queue_free()
	listener.queue_free()
	await create_timer(.24).timeout
	print("AUDIO MIX COMPLETE")
	quit()

func record_mix(effects):
	var capture := AudioEffectCapture.new()
	capture.buffer_length = 4.
	var slot := AudioServer.get_bus_effect_count(0)
	AudioServer.add_bus_effect(0,capture)
	await create_timer(.2).timeout
	for distance in [0,245]:
		capture.clear_buffer()
		effects.gunshot("Sniper",Vector3.FORWARD*distance,distance == 0)
		await create_timer(.65).timeout
		var frames := capture.get_buffer(capture.get_frames_available())
		var peak := 0.
		for frame in frames: peak = maxf(peak,maxf(absf(frame.x),absf(frame.y)))
		print("SNIPER distance=",distance," peak=",linear_to_db(peak)," dBFS")
		assert(peak > .008 and peak < .95)
	AudioServer.remove_bus_effect(0,slot)
