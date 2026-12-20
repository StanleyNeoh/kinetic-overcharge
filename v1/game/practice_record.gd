extends RefCounted

const SAVE := "user://combat_records.cfg"
var records := ConfigFile.new()
var key: String
var best := 0.
var splits := []
var limit := 0
var readable := true
var map: int

func _init(index: int, options: Dictionary, tuning: String):
	map = index
	if map == 1: limit = 3600
	elif map in [2,3]: limit = [1800,3600,7200][options.duration]
	# Retain the original all-class key so earlier records and splits still match.
	key = "%d_%d_%d_%d_%s"%[map,options.difficulty if map>=3 else 0,options.drill,limit,tuning]
	if map >= 4 and options.get("return_fire",false) != (options.difficulty > 0):
		key += "_armed" if options.get("return_fire",false) else "_passive"
	if not FileAccess.file_exists(SAVE): return
	readable = records.load(SAVE)==OK
	if not readable: return
	var value = records.get_value(key,"best",0.)
	var times = records.get_value(key,"splits",[])
	readable = (value is float or value is int) and is_finite(value) and value>=0 and times is Array
	if readable:
		for split in times:
			if not split is int or split<0:
				readable = false
				return
		best = value
		splits = times

func best_text() -> String:
	if not readable: return "Unavailable"
	if not best: return "—"
	return "%.2f s"%best if map>=3 else "%d kills"%best

func save(value: float, times: Array) -> bool:
	if not readable: return false
	var temp := SAVE+".tmp"
	if DirAccess.dir_exists_absolute(temp): return false
	records.set_value(key,"best",value)
	records.set_value(key,"splits",times)
	return records.save(temp)==OK and DirAccess.rename_absolute(temp,SAVE)==OK
