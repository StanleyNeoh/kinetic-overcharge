extends SceneTree

# Run against an exported PCK with the headless editor. Compare every PCM
# sample, loop boundary and the RNG position used by the next Boost.
const Effects = preload("res://effects.gd")
const Catalog = preload("res://arena_catalog.gd")
const Library = preload("res://sound_library.gd")

func _initialize():
	if not FileAccess.file_exists(Effects.BANK):
		push_error("Pass an exported V2 pack with --main-pack.")
		quit(2)
		return
	if not verify_recordings():
		push_error("Invalid audio assets in exported pack")
		quit(1)
		return
	for run in 3:
		if not verify():
			quit(1)
			return
	print("SOUND BANK COMPLETE ",Effects.CUES.size()," cues and ",Catalog.NAMES.size()," loops")
	quit()

static func verify_recordings() -> bool:
	var music := Library.score()
	if not music or not music.loop or music.get_length() < 60.: return false
	for bus in ["Effects","Ambience","Music","Pilots","Chat"]:
		if AudioServer.get_bus_index(bus) <= 0: return false
	var library := Library.new()
	library.read()
	if library.data.is_empty():
		print("AUDIO music and synthetic fallback")
		return not FileAccess.file_exists(Library.Assets.source(Library.RECORDINGS))
	for id in Catalog.NAMES.size():
		var arena: Array = Library.ARENAS[id]
		if Library.local_level(id,arena[2]) != 1. or Library.local_level(id,arena[2]+Vector3.UP*arena[3]) != 0.: return false
		for name in [arena[0],arena[1]]:
			var layer := library.sound(name,true)
			if not layer or not layer.loop or layer.get_length() < 10.: return false
	for name in Library.EXTRA + Library.PILOTS + Library.REPLACE.keys() + ["wind","glide","alert","accept",
			"landing","invalid","fire","Shotgun","Sniper","Revolver"]:
		if not library.sound(name,name in ["wind","glide"]): return false
	if library.data.size() != library.streams.size(): return false
	print("AUDIO ",library.streams.size()," recorded cues and loops plus music")
	return true

func verify() -> bool:
	var start := Time.get_ticks_usec()
	var bank := Effects.read_bank()
	var loaded := {}
	for key in Effects.CUES: loaded[key] = Effects.cue(bank[key])
	var cues_us := Time.get_ticks_usec()-start
	start = Time.get_ticks_usec()
	var tracks := []
	for id in Catalog.NAMES.size():
		if not FileAccess.file_exists(Effects.AMBIENCE%id): return false
		tracks.append(Effects.soundscape(id))
	var loops_us := Time.get_ticks_usec()-start
	var rng := RandomNumberGenerator.new()
	rng.seed = 13
	var generated := {}
	start = Time.get_ticks_usec()
	for key in Effects.CUES: generated[key] = Effects.synth(key,rng)
	var synth_us := Time.get_ticks_usec()-start
	var originals := []
	start = Time.get_ticks_usec()
	for id in Catalog.NAMES.size(): originals.append(Effects.soundscape(id,true))
	var ambience_us := Time.get_ticks_usec()-start
	if rng.state!=bank.state: return false
	for key in Effects.CUES:
		if not identical(loaded[key],generated[key]):
			push_error("Mismatched cue "+key)
			return false
	for id in tracks.size():
		if not identical(tracks[id],originals[id]):
			push_error("Mismatched ambience "+Catalog.NAMES[id])
			return false
	print("AUDIO ",JSON.stringify({"cues_synth_us":synth_us,"cues_load_us":cues_us,
		"loops_synth_us":ambience_us,"loops_load_us":loops_us}))
	return true

func identical(a: AudioStreamWAV,b: AudioStreamWAV) -> bool:
	return a.format==b.format and a.mix_rate==b.mix_rate and a.stereo==b.stereo \
		and a.loop_mode==b.loop_mode and a.loop_begin==b.loop_begin and a.loop_end==b.loop_end and a.data==b.data
