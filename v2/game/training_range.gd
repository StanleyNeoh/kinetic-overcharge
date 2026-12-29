extends Control

const Assets = preload("res://assets.gd")
const Course = preload("res://range_lessons.gd")
const Map = preload("res://range_map.gd")
const Drill = preload("res://range_drill.gd")
const Pilot = preload("res://pilot.gd")
const SAVE := "user://range_progress.cfg"
const LIME := Color("ccff47")
const ICE := Color("52f8ff")
const DIM := Color("b4c8dc")
const HOT := Color("ffa579")
var game
var saved_modifier: int
var progress := ConfigFile.new()
var chapter := 0
var index := 0
var current := 0
var lesson := 0
var drill
var stage := Control.new()
var chapters := []
var lessons := []
var overview: Label
var objective: Label
var defense: Label
var begin: Button
var receive: Button
var resume: Button
var replay: Button
var following: Button
var character_select: Button
var counter: Label
var fraction := 0.
var save_path := SAVE
var prompt := ""
var pad_prompt := false
var flight_step := -1
var flight_finish := Panel.new()
var retry_flight: Button
var continue_school: Button
var play_bots: Button

func load_progress():
	if not FileAccess.file_exists(save_path) or progress.load(save_path) != OK: return
	# Keep credit for the corresponding lesson on both sides of the range.
	var retired := {"sweep":"fang_strikes","lash":"vault_cut","whip_combo":"vault_combo",
		"fang_hook":"vault_cut","grab":"fang_catch","fang_combo":"vault_combo"}
	for side in ["play","receive"]:
		for old_key in retired:
			if not progress.has_section_key(side,old_key): continue
			if progress.get_value(side,old_key): progress.set_value(side,retired[old_key],true)
			progress.erase_section_key(side,old_key)

func setup(main):
	game = main
	saved_modifier = game.modifier_id
	game.modifier_id = Pilot.Modifier.STANDARD
	game.start_practice(false)
	game.practice_mode = "range"
	load_progress()
	var ui = game.hangar
	theme = ui.theme
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	ui.place(self,stage,0,0,1280,720)
	stage.draw.connect(background)
	resized.connect(layout)
	layout()
	game.panel.brand_icon(stage,38).position = Vector2(46,34)
	ui.label(stage,"PRACTICE   /   SCHOOL",94,31,550,32,LIME,true)
	counter = ui.label(stage,"",710,45,340,17,DIM,true)
	ui.button(stage,"Quit to Practice",1000,31,232,44,game.training_menu)
	for item in [[48,"01    CHAPTER"],[390,"02    DRILL"],[802,"03    BRIEFING"]]:
		ui.label(stage,item[1],item[0],115,300,15,HOT,true)
	for i in Course.CHAPTERS.size():
		var row = ui.button(stage,"",48,154+56*i,306,49,choose.bind(i),17)
		row.alignment = HORIZONTAL_ALIGNMENT_LEFT
		chapters.append(row)
	var most_lessons: int = Course.CHAPTERS.map(func(group): return group[2].size()).max()
	for i in most_lessons:
		var row = ui.button(stage,"",390,150+36*i,374,33,select.bind(i),16)
		row.alignment = HORIZONTAL_ALIGNMENT_LEFT
		lessons.append(row)
	overview = ui.label(stage,"",802,154,422,23,Color.WHITE,true)
	objective = ui.label(stage,"",802,203,415,18,DIM)
	defense = ui.label(stage,"",802,348,415,17,ICE)
	begin = ui.button(stage,"Start drill",802,504,202,51,launch.bind(false),17)
	receive = ui.button(stage,"Receive attack",1014,504,218,51,launch.bind(true),17)
	ui.highlight(begin,true)
	ui.highlight(receive,true,ICE)
	resume = ui.button(stage,"Resume",48,614,192,52,pause.bind(false))
	replay = ui.button(stage,"Restart drill",254,614,202,52,restart)
	following = ui.button(stage,"Next drill   >",470,614,202,52,advance)
	character_select = ui.button(stage,"Character select",686,614,222,52,func():
		game.panel.selector.open(stage,character_select,apply_loadout))
	ui.label(stage,"Drill progress saves on this device.",930,625,306,16,DIM)
	ui.place(self,flight_finish,0,0,760,208)
	flight_finish.add_theme_stylebox_override("panel",game.panel.surface(Color("0c1627"),8))
	ui.label(flight_finish,"FIRST FLIGHT    /    LANDED",36,26,660,26,LIME,true)
	ui.label(flight_finish,"You boosted, opened your wings and landed. Where next?",36,76,680,18,DIM)
	retry_flight = ui.button(flight_finish,"Retry",36,128,180,48,first_flight)
	continue_school = ui.button(flight_finish,"Continue school",230,128,240,48,open_school)
	play_bots = ui.button(flight_finish,"Play with bots",484,128,240,48,bot_match)
	flight_finish.hide()
	layout()
	pause(true)

func apply_loadout(role: String):
	game.inventory.choose(game,role)
	select(index)

func first_flight():
	flight_finish.hide()
	stage.show()
	chapter = 0
	index = 1
	launch(false)
	flight_step = 0
	# Start angled up so the first pulse lifts a pilot without mouse input.
	game.pitch = .36
	game.wait_for_jump_release = Input.is_action_pressed("jump")

func open_school():
	flight_step = -1
	drill = null
	flight_finish.hide()
	stage.show()
	pause(true)

func bot_match():
	var main = game
	main.offline("")
	main.start_practice(true)
	main.wait_for_jump_release = Input.is_action_pressed("jump")
	main.show_menu(false)

func flight_hint() -> String:
	var bindings = game.bindings
	match flight_step:
		0:
			var move: String = "Left stick" if bindings.using_pad else bindings.prompt("forward")
			return "Move forward with %s and hold %s to sprint."%[move,bindings.prompt("sprint")]
		1: return "Aim up and press %s to Boost. Each pulse costs %d HP."%[bindings.prompt("boost"),Pilot.BOOST_COST]
		2: return "Hold %s to deploy your wings and glide."%bindings.prompt("jump")
		_: return "Release %s to fold your wings and land."%bindings.prompt("jump")

func observe_flight():
	var pilot: Pilot = game.pilot
	if pilot.hp <= 0:
		first_flight()
		return
	match flight_step:
		0:
			if pilot.sprinting and pilot.velocity.length() >= 20.: flight_step = 1
		1:
			if pilot.boosted: flight_step = 2
		2:
			if pilot.deployed: flight_step = 3
		3:
			if pilot.ground and not pilot.deployed:
				flight_step = 4
				pause(true)
				stage.hide()
				flight_finish.show()
				retry_flight.grab_focus()

func layout():
	stage.position = (size-stage.size)*.5
	flight_finish.position = (size-flight_finish.size)*.5

func background():
	stage.draw_rect(Rect2(0,0,1280,720),Color("0c1627f5"))
	for y in [94,585]:
		stage.draw_line(Vector2(48,y),Vector2(1232,y),Color("38516b"),2)
	stage.draw_rect(Rect2(48,548,306,7),Color("29445e"))
	stage.draw_rect(Rect2(48,548,306*fraction,7),LIME)

func done(row: Array, side := false) -> bool:
	return progress.get_value("receive" if side else "play",row[0],false)

func chapter_title(group: Array) -> String:
	return Assets.pilot_label(group[0]) if group[0] in Assets.ROLES else group[0]

func choose(i: int):
	chapter = i
	var total := 0
	var count := 0
	for c in chapters.size():
		var group: Array = Course.CHAPTERS[c]
		var cleared := 0
		for row in group[2]:
			total += 1
			if done(row): cleared += 1
		count += cleared
		var title := chapter_title(group)
		chapters[c].text = "   %02d    %s    %d/%d"%[c+1,title,cleared,group[2].size()]
		game.hangar.mark_selection(chapters[c],c == chapter)
	counter.text = "%02d   /   %02d     DRILLS COMPLETE"%[count,total]
	fraction = float(count)/total
	stage.queue_redraw()
	var rows: Array = Course.CHAPTERS[chapter][2]
	for n in lessons.size():
		lessons[n].visible = n < rows.size()
		if n < rows.size():
			lessons[n].text = "   %s    %s"%["OK" if done(rows[n]) else "%02d"%(n+1),rows[n][1]]
	select(lesson if drill and chapter == current else 0)

func defense_kit(key: String) -> Array:
	var role: String = game.inventory.role
	if key in ["hook","reel","swing"]: return [role,3]
	var secondary := (role == "Hacker" and key in ["beacon","missile"]) or (role != "Hacker" and key in ["guard","disc","coin_fan"])
	return [role,2 if secondary else 1]

func defense_hint(row: Array) -> String:
	var role: String = game.inventory.role
	match row[0]:
		"scope" when role != "Rogue":
			return "The bot scopes for three seconds. Move behind cover before it fires."
		"beacon" when role == "Rogue":
			return "Hold {fire} and release a katana wave to destroy the glowing scan core."
		"beacon" when role == "Operator":
			return "Aim at the glowing scan core and fire a direct rocket to destroy it."
		"missile" when role != "Hacker":
			return "Break sight during the lock. If the missile launches, move behind cover."
		"combo" when role != "Hacker":
			return "The bot fires at your feet, then locks on. Boost sideways and get behind cover."
		"disarm" when role == "Hacker":
			return "Load a beacon with {ability} and fire at the floor. The bot sends a katana wave to destroy it. Place it behind cover."
	return row[5]

func lesson_weapon(key: String, slot: int, role: String) -> String:
	if role == "Operator" and slot == 1: return "Demolisher" if key in ["pill","mine"] else "Rocket launcher"
	if role == "Operator" and slot == 2: return "Autocannon" if key in ["cannon","barrier"] else "Minigun"
	if role == "Hacker" and slot == 1: return "Marksman rifle" if key in ["marksman","mark"] else "Sniper"
	if role == "Rogue" and slot == 1: return "Twin Fang" if key in ["fang_strikes","vault_cut","fang_catch","vault_combo"] else "Katana"
	if role == "Hacker" and slot == 2: return "Mirage" if key == "mirage" else "Pump shotgun"
	if role == "Rogue" and slot == 2:
		if key in ["flash","afterimage","pistol"]: return "Flashpoint"
		if key in ["disc","bank","revolver","coin_hit","coin_fan"]: return "Frontier"
	return game.inventory.equipment_name(slot,role)

func select(i: int):
	index = i
	var group: Array = Course.CHAPTERS[chapter]
	var row: Array = group[2][i]
	for n in lessons.size(): game.hangar.mark_selection(lessons[n],n == i,ICE)
	overview.text = row[1]
	var weapon := lesson_weapon(row[0],row[3],group[1])
	objective.text = "%s    /    %s    /    Slot %d\n%s"%[Assets.pilot_label(group[1]),weapon,row[3],explain(attack_hint(row))]
	var kit := defense_kit(row[0])
	defense.text = "DEFEND    /    %s    /    %s\n%s"%[Assets.pilot_label(kit[0]),lesson_weapon(row[0],kit[1],kit[0]),explain(defense_hint(row))]
	receive.text = "Replay defense" if done(row,true) else "Receive attack"
	begin.text = "Practice again" if done(row) else "Start drill"

func attack_hint(row: Array) -> String:
	return row[2]

func explain(text: String) -> String:
	var b = game.bindings
	var words := {}
	for action in ["crouch","sprint","jump","boost","fire","aim","ability","reload","slot_1","slot_2","slot_3"]:
		words[action] = b.prompt(action)
	words.scope = ("Tap " if b.toggle_aim else "Hold ") + words.aim
	words.look = "the right stick" if b.using_pad else "the mouse"
	words.reverse = "Use "+b.prompt("forward_blast")+" to boost back." if b.using_pad else "Face away to retreat."
	words.move = "the left stick" if b.using_pad else " / ".join([b.prompt("forward"),b.prompt("left"),b.prompt("back"),b.prompt("right")])
	words.brake = b.prompt("air_brake" if b.using_pad else "back")
	return game.hangar.keep_units(text.format(words))

func pause(open: bool):
	if not open and not drill:
		game.training_menu()
		return
	visible = open
	game.menu = open
	game.capture_mouse(not open)
	if open:
		game.team_view.cancel_charge()
		game.team_view.fire_held = false
		for button in [resume,replay,following]: button.visible = drill != null
		choose(current)
		if drill: resume.grab_focus()
		else: chapters[0].grab_focus()

func handle(event: InputEvent) -> bool:
	if game.bindings.roster_pressed(event,visible): return true
	if not event.is_pressed() or event.is_echo(): return false
	if event.is_action_pressed("menu") or (visible and event.is_action_pressed("ui_cancel")):
		if flight_finish.visible: open_school()
		else: pause(not visible)
		return true
	if visible: return false
	if event is InputEventKey:
		if event.is_action_pressed("reset"): restart()
		elif event.keycode == KEY_N and not game.bindings.layout.values().has(KEY_N): advance()
		elif event.keycode == KEY_F and flight_step < 0 and not game.bindings.layout.values().has(KEY_F):
			chapter = current
			index = lesson
			launch(not drill.receiving)
		else: return false
		return true
	return false

func restart():
	if flight_step >= 0:
		first_flight()
		return
	chapter = current
	index = lesson
	launch(drill.receiving)

func advance():
	chapter = current
	index = lesson+1
	if index >= Course.CHAPTERS[chapter][2].size():
		chapter += 1
		index = 0
	if chapter < Course.CHAPTERS.size(): launch(drill.receiving)
	else: pause(true)

func launch(side: bool):
	flight_step = -1
	current = chapter
	lesson = index
	var group: Array = Course.CHAPTERS[current]
	var row: Array = group[2][lesson]
	drill = Drill.new(game,row,side)
	prompt = ""
	var players: Dictionary = game.teams.players
	var start := Map.start(row[0])
	var distance: float = row[4]
	var target := start+Vector3.FORWARD*distance
	if not side and (start != Map.LINE or drill.key in ["swap","jumpjet"]):
		# Keep solo practice lanes clear, including the grapple beam.
		target = Map.LINE+Vector3.FORWARD*20
		distance = 24.
	elif side and start.y > Map.LINE.y:
		# Shoot from the corner of the deck, leaving the run-up clear.
		start += Vector3.BACK*13.
		target = start+Vector3(6,0,-distance)
	elif side and drill.key == "bank":
		# The thrower needs the white block beside the original firing line.
		start = target
		target = Map.LINE
	players[1].practice_spawn = start
	players[2].practice_spawn = target
	players[3].practice_spawn = Map.LINE+Vector3(12,0,-35)
	# Keep the roaming target outside the blade drill.
	if row[0] in ["vault_cut","fang_catch","vault_combo","fang_strikes"]: players[3].practice_spawn = start + Vector3.BACK*25.
	players[1].next = group[1]
	players[1].loadout = game.inventory.loadout.duplicate()
	# Drill-specific weapons stay on the training copy of the loadout.
	players[1].loadout.shotgun = lesson_weapon(row[0],2,"Hacker")
	players[1].loadout.sniper = lesson_weapon(row[0],1,"Hacker")
	players[1].loadout.minigun = lesson_weapon(row[0],2,"Operator")
	players[1].loadout.launcher = lesson_weapon(row[0],1,"Operator")
	players[1].loadout.katana = lesson_weapon(row[0],1,"Rogue")
	players[1].loadout.revolver = lesson_weapon(row[0],2,"Rogue")
	players[2].loadout = players[1].loadout.duplicate() if side else {}
	players[2].next = "Hacker"
	if not side and row[0] in ["fang_catch","vault_combo"]:
		players[2].next = "Rogue"
		players[2].loadout.revolver = "Frontier"
	players[3].next = "Operator"
	var slot: int = row[3]
	if not side and row[0] == "disarm":
		players[2].practice_spawn.x -= 4
	if side:
		players[2].next = group[1]
		var kit := defense_kit(row[0])
		players[1].next = kit[0]
		slot = kit[1]
	game.team_view.clear()
	game.pending_boosts.clear()
	game.pending_flight = 0
	for p in players.values():
		p.body.channels = [Map.CHANNEL]
		p.commands.clear()
		p.body.tool_equipped = false
	game.teams.action(1,"sandbox",{})
	players[1].slot = mini(slot-1,1)
	players[2].slot = drill.instructor_slot() if side else int(row[0] in ["fang_catch","vault_combo"])
	game.apply_team_state(game.view_for(1))
	game.team_view.active = game.teams.active
	game.equip(players[1].role)
	game.equipped_slot = slot
	game.yaw = PI if side and row[0] == "bank" else 0.
	game.pitch = -atan2(.6,distance)
	if row[0] in ["hook","reel","swing"]: game.pitch = atan2(17.5,33.)
	if not side:
		match row[0]:
			"pill": game.pitch = -.055
			"mine": game.pitch = -.11
			"bank":
				# Catch the inside face so the rebound has a clear line to the bot.
				game.yaw = -0.66
				game.pitch = .22
	game.camera.position = start+Vector3.UP*.6
	game.camera.rotation = Vector3(game.pitch,game.yaw,0)
	pause(false)

func bot(id: int) -> Array:
	return drill.bot(id)

func observe(cmd: Array):
	if not drill: return
	if game.pilot.position.y < -8:
		restart()
		return
	if flight_step >= 0:
		observe_flight()
		return
	if drill.observe(cmd):
		progress.set_value("receive" if drill.receiving else "play",drill.key,true)
		if save_path and progress.save(save_path) != OK: game.tell("Could not save range progress")

func draw_guide(h):
	if not drill: return
	if flight_step >= 0:
		h.caption(Vector2(h.size.x*.5,39),"FIRST FLIGHT    /    %d of 4"%(flight_step+1),ICE,17)
		h.caption(Vector2(h.size.x*.5,76),flight_hint(),Color.WHITE,18)
		return
	var row: Array = drill.row
	var tint := ICE if drill.receiving else LIME
	var x: float = h.size.x
	var w: float = x-52
	h.draw_rect(Rect2(26,19,w,76),Color("0c1627f5"))
	h.draw_rect(Rect2(26,19,5,76),tint)
	var group: Array = Course.CHAPTERS[current]
	var title := chapter_title(group)
	h.word(Vector2(46,45),"%02d.%02d   /   %s"%[current+1,lesson+1,"RECEIVE" if drill.receiving else title.to_upper()],14,tint,true)
	h.word(Vector2(46,75),row[1],18,Color.WHITE,true)
	if prompt.is_empty() or pad_prompt != game.bindings.using_pad:
		pad_prompt = game.bindings.using_pad
		prompt = explain(defense_hint(row) if drill.receiving else attack_hint(row))
	h.draw_multiline_string(h.font,Vector2(302,44),prompt,HORIZONTAL_ALIGNMENT_LEFT,x-630,16,3,DIM)
	var hint: String = game.bindings.prompt("menu").replace("Escape","Esc")+"  Chapters"
	if not game.bindings.using_pad:
		var keys: Array = game.bindings.layout.values()
		if not keys.has(KEY_N): hint += "    N  Next"
		if not keys.has(KEY_F): hint += "    F  Swap"
	h.word(Vector2(x-302,46),drill.status(),16,LIME if drill.complete else HOT,true)
	h.word(Vector2(x-302,75),hint,14,Color.WHITE,true)
