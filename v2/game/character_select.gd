extends Control

const Style = preload("res://ui_style.gd")
const Assets = preload("res://assets.gd")
const Preview = preload("res://gear_preview.gd")
const SLOTS := ["PRIMARY","SECONDARY","MOBILITY"]

var game
var ui
var stage: Control
var backing: Control
var source: Button
var apply: Callable
var tabs := {}
var portraits := {}
var portrait: TextureRect
var nameplate: Label
var class_label: Label
var bio: Label
var weapons := []
var variants := []
var heading: Label
var detail: Label
var confirm: Button
var hint: Label
var role := ""
var slot := 0
var key := ""
var draft := {}

func setup(main):
	game = main
	hide()
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	theme = game.panel.theme
	resized.connect(layout)

func layout():
	if not stage: return
	var fit := minf(size.x/1280.,size.y/720.)
	stage.scale = Vector2.ONE*fit
	stage.position = (size-stage.size*fit)*.5

func _draw():
	draw_rect(Rect2(Vector2.ZERO,size),Style.INK)

func timing() -> String:
	if game.tutorial:
		if not game.tutorial.drill: return "Save your loadout. Each drill lends you the gear it requires."
		return "Changes apply now. Restart the drill to restore its training gear."
	var state: Dictionary = game.team_state
	if game.in_lobby or not state.get("armed",false):
		return "Preview a pilot, then confirm to save your loadout."
	if state.phase == "result": return "Your loadout will apply on rematch."
	var mine: Dictionary = state.players.get(multiplayer.get_unique_id(),{})
	if state.phase in game.TeamMatch.INSTANT_LOADOUT_PHASES and mine.get("alive",false):
		return "Pilot and weapon changes apply immediately."
	if state.phase == "break" or state.settings.mode == "elimination":
		return "Your loadout will apply next round."
	return "Your loadout will apply on your next spawn."

func _process(_dt):
	if visible and game.connected and not game.local_room:
		# A network match can advance to a new round while browsing.
		hint.text = timing() + ("  Play continues online." if not game.in_lobby else "")

func open(parent: Control, trigger: Button, action: Callable):
	if not ui:
		game.ensure_hangar()
		ui = game.hangar
		build()
	backing = parent
	source = trigger
	apply = action
	draft = game.inventory.loadout.duplicate()
	backing.hide()
	move_to_front()
	hint.text = timing()
	show()
	layout()
	role = ""
	preview(game.inventory.role)
	tabs[role].grab_focus()

func close():
	hide()
	backing.show()
	if source.is_visible_in_tree(): source.grab_focus()

func commit():
	game.inventory.loadout = draft.duplicate()
	apply.call(role)
	close()

func _input(event):
	if visible and (event.is_action_pressed("ui_cancel") or event.is_action_pressed("menu")):
		get_viewport().set_input_as_handled()
		close()

func build():
	stage = Control.new()
	ui.place(self,stage,0,0,1280,720)
	stage.draw.connect(Style.header.bind(stage))
	ui.label(stage,"CHARACTER SELECT",43,18,700,39).add_theme_font_override("font",Style.display())
	ui.button(stage,"Back",1083,25,153,44,close)
	ui.label(stage,"PILOTS",44,111,190,15,Style.GOLD,true)
	ui.label(stage,"INVENTORY",672,111,270,15,Style.GOLD,true)
	ui.label(stage,"Select equipment to customize",973,111,269,15,Style.MUTED)
	for pilot in Assets.ROLES:
		var index := tabs.size()
		var tab: Button = ui.button(stage,"",44,144+index*155,218,143,pick.bind(pilot))
		tabs[pilot] = tab
		tab.accessibility_name = Assets.PILOT_NAMES[pilot]+", "+pilot
		tab.mouse_entered.connect(tab.grab_focus)
		tab.focus_entered.connect(preview.bind(pilot))
		var photo := Assets.painting(Assets.ART.Pilots[pilot],true)
		portraits[pilot] = photo
		var tile := AtlasTexture.new()
		tile.atlas = photo
		var side := photo.get_height()*.33
		tile.region = Rect2(photo.get_width()*.5-side*.5,photo.get_height()*.035,side,side)
		var icon := TextureRect.new()
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.texture = tile
		icon.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		icon.mouse_filter = MOUSE_FILTER_IGNORE
		ui.place(tab,icon,15,26,90,90)
		ui.label(tab,"0%d"%(index+1),118,28,87,13,ui.PROFILE[pilot][5],true)
		ui.label(tab,Assets.first_name(pilot),117,50,98,22,Style.PAPER,true)
		ui.label(tab,pilot,118,84,98,15,Style.MUTED)
	portrait = TextureRect.new()
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	ui.place(stage,portrait,278,111,376,397)
	nameplate = ui.label(stage,"",276,510,382,39)
	nameplate.add_theme_font_override("font",Style.display())
	class_label = ui.label(stage,"",280,559,370,17,Style.MUTED,true)
	bio = ui.label(stage,"",280,589,373,16,Style.MUTED)
	for i in 3:
		weapons.append(card(672+i*192,144,180,168,select_slot.bind(i)))
		variants.append(card(672+i*192,452,180,145,equip.bind(i)))
	heading = ui.label(stage,"",672,328,562,19,Style.GOLD,true)
	detail = ui.label(stage,"",672,361,562,16,Style.MUTED)
	hint = ui.label(stage,"",44,651,740,17,Style.MUTED)
	confirm = ui.button(stage,"",877,632,359,58,commit,20)
	ui.highlight(confirm,true)

func card(x: int, y: int, width: int, height: int, action: Callable) -> Dictionary:
	var button: Button = ui.button(stage,"",x,y,width,height,action)
	var title: Label = ui.label(button,"",14,10,width-24,13,Style.MUTED,true)
	var image := Preview.new()
	ui.place(button,image,9,31,width-18,height-73)
	var item: Label = ui.label(button,"",14,height-38,width-24,17,Style.PAPER,true)
	return {"button":button,"title":title,"image":image,"item":item}

func preview(pilot: String):
	if role == pilot: return
	role = pilot
	portrait.texture = portraits[pilot]
	var accent: Color = ui.PROFILE[role][5]
	nameplate.text = Assets.PILOT_NAMES[role].to_upper()
	class_label.text = role.to_upper()
	class_label.add_theme_color_override("font_color",accent)
	bio.text = ui.PROFILE[role][0]
	confirm.text = "Confirm   /   "+Assets.first_name(role)
	for id in tabs: ui.mark_selection(tabs[id],id == role,accent)
	select_slot(1 if role == "Rogue" else 0)

func pick(pilot: String):
	preview(pilot)
	weapons[slot].button.grab_focus()

func select_slot(index: int):
	slot = index
	var profile: Array = ui.PROFILE[role]
	for i in weapons.size():
		var weapon: String = game.inventory.equipment(i+1,role)
		var prop := "mobility" if i == 2 else Assets.weapon_key(weapon)
		var choice: String = draft.get(prop,Assets.gear_options(prop)[0])
		var tile: Dictionary = weapons[i]
		tile.title.text = SLOTS[i]
		tile.item.text = Assets.mobility(role,draft) if i == 2 else choice
		tile.button.accessibility_name = SLOTS[i]+" "+tile.item.text
		tile.image.display(prop,tile.item.text)
		ui.mark_selection(tile.button,i==slot,profile[5])
		if i == slot: key = prop
	var choices := Assets.gear_options(key)
	var selected: String = draft.get(key,choices[0])
	if key == "mobility" and Assets.mobility(role,draft) == "Integrated":
		choices = ["Integrated"]
		selected = "Integrated"
	if key in Assets.PRIMARIES:
		heading.text = selected.to_upper()+"    /    "+ui.PRIMARY_MODES[selected]
		detail.text = ui.PRIMARY_HINTS[selected]
	elif key == "minigun":
		heading.text = "AUTOCANNON    /    BARRIER DOME" if selected == "Autocannon" else "MINIGUN    /    SENTRY"
		detail.text = ui.CANNON_HINT if selected == "Autocannon" else "Spin up for rapid fire. "+profile[4]
	elif key == "shotgun":
		heading.text = "MIRAGE SMG    /    BODY SWITCH" if selected=="Mirage" else "PUMP SHOTGUN    /    SMOKE DECOY"
		detail.text = ui.MIRAGE_HINT if selected=="Mirage" else "Hold Fire to tighten the spread of ten pellets. "+profile[4]
	elif key == "revolver":
		heading.text = selected.to_upper()+"    /    "+Assets.SIDEARM_ABILITIES[selected].to_upper()
		detail.text = ui.revolver_hint(selected)
	else:
		heading.text = "MOBILITY    /    "+selected.to_upper()
		detail.text = "Glide by holding Jump. Equipping Grapple replaces wings." if selected == "Wings" else "Equip slot 3 to hook and reel. No wings."
		if selected == "Integrated": detail.text = "Twin Fangs locks in Grapple. Use Ability to hook or transfer, Reload to release."
	for i in variants.size():
		var tile: Dictionary = variants[i]
		tile.button.visible = i < choices.size()
		if not tile.button.visible: continue
		var choice: String = choices[i]
		var active := choice == selected
		var width := 576/choices.size()-12
		tile.button.position.x = 672+i*(width+12)
		tile.button.size.x = width
		tile.image.size.x = width-18
		tile.title.size.x = width-24
		tile.title.text = "SELECTED" if active else "SKIN"
		if key != "grapple":
			var mode := ""
			if key == "revolver": mode = Assets.SIDEARM_ABILITIES[choice].to_upper()
			if key == "mobility": mode = "TRAVERSAL"
			if key == "shotgun": mode = "BODY SWITCH" if choice == "Mirage" else "SMOKE DECOY"
			if key == "minigun": mode = "BARRIER DOME" if choice == "Autocannon" else "SENTRY"
			if key in Assets.PRIMARIES: mode = ui.PRIMARY_MODES[choice]
			tile.title.text = ("SELECTED    /    " if active else "")+mode
		tile.title.add_theme_color_override("font_color",Style.GOLD if active else Style.MUTED)
		tile.item.text = choice
		tile.button.accessibility_name = choice+" "+tile.title.text
		tile.image.display(key,choice)
		ui.mark_selection(tile.button,active,Style.GOLD)

func equip(index: int):
	if key == "mobility" and Assets.mobility(role,draft) == "Integrated": return
	draft[key] = Assets.gear_options(key)[index]
	select_slot(slot)
