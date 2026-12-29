extends Panel

const Assets = preload("res://assets.gd")
const Record = preload("res://practice_record.gd")
const DIFFICULTIES := ["Easy","Normal","Expert"]
const MAPS = ["Free World","Airshot Academy","Target Frenzy","Evasion","The Gauntlet","Swing City","Terminal Velocity","Kill House","Overdrive"]
const NOTES = [
	"With Dummy on, practise against Iris, Bram and Ren at spawn. Cross the ramp for moving targets.",
	"Aim at the pilot or open wings. Lead rockets and pellets. Aim directly with the sniper, minigun or revolver.",
	"Turn, track and switch targets in a 360-degree chamber. Eliminate as many as possible before the clock expires.",
	"Survive incoming rockets and missile locks. Use cover to break sightlines. Hacker smoke breaks guidance and beacons slow missiles.",
	"10 sections   /   Vault, wall-run and cross moving platforms before climbing the tower.",
	"10 sections   /   Hook distant cyan edges. Release on a wide arc for speed or reel to 4 m to climb.",
	"10 sections   /   Ride a launch channel, dive through gates and engage airborne targets on the descent.",
	"10 sections   /   Breach tight corridors, clear ambushes and chase targets across exposed courtyards.",
	"16 sections   /   Chain parkour, corner swings, dives and room clears in one championship run."
]
const TYPES = ["Dummy","Runner","Strafer","Jumper","Flyer","Launcher","Diver","Grappler","Dodger"]
const DRILLS = [[],["All stages","Slow arcs","High arcs","Flybys","Crossfire","Aerial platform"],["Flick","Track","Switch","Precision","Reflex","Overload"]]
var ui
var selected := 0
var rows := []
var options := []
var patterns := []
var title: Label
var note: Label
var launch: Button
var character_select: Button
var result: Label
var modifiers := preload("res://modifier_picker.gd").new()
var config := {"return_fire":false,"difficulty":1,"scored":true,"duration":1,"speed":1,"count":2,"ammo":false,"god":false,"instant":false,"disabled":[],"drill":0,"modifiers":0}

func setup(hangar):
	ui = hangar
	ui.place(ui.stage,self,0,0,1280,720)
	add_theme_stylebox_override("panel",ui.game.panel.surface(ui.INK,0))
	draw.connect(preload("res://ui_style.gd").header.bind(self))
	ui.game.panel.brand_icon(self,38).position = Vector2(46,31)
	ui.label(self,"PRACTICE",94,28,430,32,ui.LIME,true)
	ui.button(self,"First flight    /    Guided takeoff",680,28,380,44,ui.start_flight,17).name = "FirstFlight"
	ui.button(self,"Hangar",1080,28,150,44,ui.home)
	ui.button(self,"School    /    Guided chapters",48,98,345,48,school,18)
	ui.label(self,"TRAINING",48,164,340,16,ui.ORANGE,true)
	ui.label(self,"COMBAT TIME TRIALS",48,393,340,16,ui.ORANGE,true)
	for i in MAPS.size():
		var row = ui.button(self,"    "+MAPS[i],48,197+i*47+(43 if i>=4 else 0),345,41,choose.bind(i))
		row.alignment = HORIZONTAL_ALIGNMENT_LEFT
		rows.append(row)
	title = ui.label(self,"",449,97,750,29,ui.WHITE,true)
	note = ui.label(self,"",449,152,730,18,ui.DIM)
	for i in 6:
		options.append(ui.button(self,"",449+i%2*372,255+int(i/2)*54,354,46,cycle.bind(i)))
	ui.place(self,modifiers,821,363,354,46)
	modifiers.changed.connect(func(mask): config.modifiers = mask)
	for i in TYPES.size():
		patterns.append(ui.button(self,"",449+i%3*248,432+int(i/3)*46,230,38,toggle.bind(i)))
	result = ui.label(self,"",449,426,750,17,ui.WHITE)
	launch = ui.button(self,"Start training",449,608,350,56,start,21)
	ui.highlight(launch,true)
	character_select = ui.button(self,"",821,608,366,56,func():
		ui.game.panel.selector.open(self,character_select,select_role),18)
	hide()

func open(summary := ""):
	ui.choices.hide()
	ui.brief.hide()
	show()
	refresh()
	if summary:
		for row in patterns+options: row.hide()
		modifiers.hide()
		result.position.y = 244
		result.text = summary
		launch.text = "Run again"
		launch.grab_focus()
	else: rows[selected].grab_focus()

func select_role(role: String):
	ui.select_role(role)
	refresh()

func school():
	ui.hide()
	ui.game.start_tutorial()

func choose(i: int):
	if selected != i: config.drill = 0
	selected = i
	refresh()

func toggle(i: int):
	if i in config.disabled: config.disabled.erase(i)
	else: config.disabled.append(i)
	refresh()

func fields() -> Array:
	if selected == 0: return ["count","speed","ammo","god","instant"]
	if selected == 1: return ["drill","scored"]
	if selected == 2: return ["drill","duration","scored"]
	if selected == 3: return ["difficulty","duration","scored"]
	return ["difficulty","scored","return_fire"]

func choices(key: String) -> Array:
	match key:
		"count": return ["Clear","16","32","40"]
		"speed": return ["50%","100%","150%","200%"]
		"difficulty": return DIFFICULTIES
		"duration": return ["30 s","60 s","120 s"]
		"drill": return DRILLS[selected]
		"scored": return ["Practice","Scored"]
	return ["Off","On"]

func cycle(i: int):
	var key: String = fields()[i]
	if config[key] is bool: config[key] = not config[key]
	else: config[key] = (config[key]+1)%choices(key).size()
	refresh()

func refresh():
	var names := {"return_fire":"Enemy return fire","count":"Population","speed":"Bot speed","ammo":"Infinite ammo","god":"Invincible","instant":"No ability cooldowns","scored":"Run","difficulty":"Difficulty","duration":"Duration","drill":"Pattern"}
	for i in rows.size(): ui.mark_selection(rows[i],i == selected)
	title.text = MAPS[selected]
	var kit = ui.game.inventory
	character_select.text = "Character select    /    "+Assets.pilot_label(kit.role)
	note.text = NOTES[selected]+"\n%s    /    %s    /    %s"%[kit.equipment_name(1),kit.equipment_name(2),kit.equipment(3)]
	launch.text = "Start training"
	modifiers.visible = selected == 0
	modifiers.display(config.modifiers)
	var keys := fields()
	for i in options.size():
		options[i].visible = i < keys.size()
		if options[i].visible:
			var key: String = keys[i]
			options[i].text = names[key]+"    /    "+choices(key)[int(config[key])]
	for i in patterns.size():
		patterns[i].visible = selected == 0
		patterns[i].text = TYPES[i]+"   "+("OFF" if i in config.disabled else "ON")
	result.position.y = 426
	result.text = ""
	if selected == 0:
		result.position.y = 566
		if kit.role == "Rogue":
			result.text = "Frontier   /   Track the gold ring. Single shots crit for 90. Fan rounds deal 35."
			if kit.revolver() == "Flashpoint":
				result.text = "Flashpoint   /   %s   Afterimage      %s   Flash Pulse"%[ui.key("aim"),ui.key("ability")]
			if kit.equipment_name(1) == "Twin Fang":
				result.text = "%s   Slash      %s   Catch a shot      %s   Vaulting Cut"%[ui.key("fire"),ui.key("aim"),ui.key("ability")]
		elif kit.role == "Hacker":
			var primary := "Mark for Death" if kit.equipment_name(1) == "Marksman rifle" else "Beacon round"
			var secondary := "Deploy clone, Aim to swap" if kit.equipment_name(2) == "Mirage" else "Smoke decoy"
			result.text = "Ability     /     1    "+primary+"      2    "+secondary
		elif kit.role == "Operator":
			var primary := "Proximity Mine" if kit.equipment_name(1) == "Demolisher" else "Lock-on"
			var secondary := "Deploy or recall dome" if kit.equipment_name(2) == "Autocannon" else "Deploy sentry"
			result.text = "Ability     /     1    "+primary+"      2    "+secondary
		return
	var record := Record.new(selected,config,ui.game.practice_tuning)
	var metric := "most kills"
	if selected == 3: metric = "longest survival"
	if selected >= 4:
		metric = "fastest time"
		var interval: int = [1,2,4][config.difficulty] if config.scored else 1
		result.text = "Pass cyan markers, eliminate all three targets and cross the lime exit.\n"
		result.text += "Checkpoint every %d section%s. Retries count toward your time.\n"%[interval,"" if interval==1 else "s"]
		result.text += "Return fire uses a sniper, rockets and a revolver. Best times are separate.\n"
	result.text += "All classes    /    %s tuning    /    %s    /    Personal best    %s\n"%[ui.game.practice_tuning,metric,record.best_text()]
	if not config.scored: result.text += "Practice runs do not update records."
	elif not record.readable: result.text += "Records unavailable. This run cannot be saved."
	else: result.text += "Scored runs save on this device. Free World assists are off."
	result.text += "\nAccuracy counts shells and fan shots individually. Beacon Rounds are excluded."

func start():
	ui.hide()
	ui.game.start_training(selected,config.duplicate(true))
