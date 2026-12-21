extends SceneTree

# Run against an exported PCK with the headless editor. Compare every PCM
# sample, loop boundary and the RNG position used by the next Boost.
const Effects = preload("res://effects.gd")
const Catalog = preload("res://arena_catalog.gd")

func _initialize():
	if not FileAccess.file_exists(Effects.BANK):
		push_error("Pass an exported Ink pack with --main-pack.")
		quit(2)
		return
	for run in 3:
		if not verify():
			quit(1)
			return
	print("SOUND BANK COMPLETE ",Effects.CUES.size()," cues and ",Catalog.NAMES.size()," loops")
	quit()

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
