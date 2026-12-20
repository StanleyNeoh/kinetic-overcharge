extends SceneTree

const SAVE := "user://combat_records.cfg"
var failures := 0
var game
var ui

func check(ok: bool, label: String):
	if not ok:
		failures += 1
		printerr("FAIL ",label)

func complete(role: String, kills: int):
	game.inventory.role = role
	ui.launch.pressed.emit()
	await physics_frame
	var run = game.training
	check(game.teams.players[1].role == role,"selected role")
	run.kills = kills
	run.stats.shots = 4
	run.stats.hits = 3
	run.ticks = run.limit-1
	game._physics_process(1./60)
	await process_frame
	await process_frame
	check(run.finished and ui.visible and ui.launch.text == "Run again","retry available")
	check("3/4" in ui.result.text and "75%" in ui.result.text,"hit denominator")

func _initialize():
	if FileAccess.file_exists(SAVE) or FileAccess.file_exists(SAVE+".tmp"):
		printerr("Use a fresh test profile for practice records")
		quit(1)
		return
	await physics_frame
	game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.go_home()
	game.hangar.select_mode("solo")
	game.hangar.deploy()
	ui = game.hangar.practice
	var old := ConfigFile.new()
	old.set_value("2_0_0_3600_baseline","best",5.)
	old.set_value("other","best",99.)
	check(old.save(SAVE)==OK,"legacy fixture")
	ui.choose(2)
	check("All classes" in ui.result.text and "5 kills" in ui.result.text,"legacy selection best")
	await complete("Hacker",8)
	check("5 kills" in ui.result.text and "New record" in ui.result.text,"previous saved best")
	await complete("Rogue",7)
	check("8 kills" in ui.result.text and "New record" not in ui.result.text,"cross-class comparison")
	ui.cycle(1)
	check("8 kills" not in ui.result.text,"different duration")
	await complete("Rogue",9)
	check("New record" in ui.result.text,"separate duration record")
	ui.cycle(2)
	await complete("Operator",11)
	check("Unranked" in ui.result.text and "New record" not in ui.result.text,"unscored exclusion")
	ui.cycle(2)
	check("9 kills" in ui.result.text,"practice preserves score")
	check(DirAccess.make_dir_absolute(SAVE+".tmp")==OK,"block temporary write")
	await complete("Operator",12)
	check("Save failed" in ui.result.text and "New record" not in ui.result.text,"failed write")
	check(DirAccess.remove_absolute(SAVE+".tmp")==OK,"unblock temporary write")
	await complete("Operator",12)
	check("9 kills" in ui.result.text and "New record" in ui.result.text,"retry keeps previous best")
	check(old.load(SAVE)==OK and old.get_value("other","best",0)==99.,"unrelated records preserved")
	ui.choose(3)
	check("survival" in ui.result.text,"survival metric")
	ui.choose(8)
	for level in 3:
		ui.config.difficulty = level
		var legacy := "8_%d_0_0_baseline"%level
		old.set_value(legacy,"best",70.+level)
		check(old.save(SAVE) == OK,"seed existing course record")
		ui.config.return_fire = level > 0
		var matching = ui.Record.new(8,ui.config,"baseline")
		check(matching.best == 70.+level,"course best remains on original return fire setting")
		ui.config.return_fire = not ui.config.return_fire
		var separate = ui.Record.new(8,ui.config,"baseline")
		check(not separate.best and separate.save(65.,[3900]),"independent return fire record")
		ui.config.return_fire = level > 0
		check(ui.Record.new(8,ui.config,"baseline").best == 70.+level,"opposite setting preserves record")
	ui.config.return_fire = false
	ui.refresh()
	check("fastest" in ui.result.text and "checkpoint" in ui.result.text.to_lower(),"course eligibility")
	await process_frame
	check(ui.result.position.y+ui.result.get_minimum_size().y <= ui.launch.position.y,"record details fit above launch")
	ui.choose(2)
	ui.config.duration = 1
	game.practice_tuning = "quick"
	ui.refresh()
	check("8 kills" not in ui.result.text,"tuning isolates records")
	game.practice_tuning = "baseline"
	ui.refresh()
	check("8 kills" in ui.result.text,"earlier duration preserved")
	game.queue_free()
	await process_frame
	print("PRACTICE RECORDS COMPLETE failures=",failures)
	quit(1 if failures else 0)
