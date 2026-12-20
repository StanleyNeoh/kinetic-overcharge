extends SceneTree
# Isolated user profile required. Navigate via actual directional events only.

const DIRECTIONS := [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]
const KEYS := [KEY_LEFT,KEY_UP,KEY_RIGHT,KEY_DOWN,KEY_ENTER,KEY_ESCAPE,KEY_ESCAPE,KEY_F8]
const BUTTONS := [JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_RIGHT,JOY_BUTTON_DPAD_DOWN,JOY_BUTTON_A,JOY_BUTTON_B,JOY_BUTTON_START,JOY_BUTTON_MISC1]
const OKAY := 4
const BACK := 5
const MENU := 6
const REMAP := 7
var values := {}
var pad := false
var game
var failures := 0
var visited := 0
var screen := "Home"

func check(valid: bool, note: String) -> bool:
	if not valid:
		failures += 1
		printerr("FAIL ", "pad" if pad else "keyboard", " ",screen," ",note," focus=",root.gui_get_focus_owner())
	return valid

func tap(action: int):
	for down in [true,false]:
		var event: InputEvent
		if pad:
			event = InputEventJoypadButton.new()
			event.button_index = BUTTONS[action]
		else:
			event = InputEventKey.new()
			event.keycode = KEYS[action]
		event.pressed = down
		Input.parse_input_event(event)
		Input.flush_buffered_events()
	await process_frame
	await process_frame

func luminance(image: Image, button: Button, offset: Vector2i) -> float:
	var position := Vector2i(button.get_global_rect().position)+offset
	return image.get_pixelv(position).srgb_to_linear().get_luminance()

func markers(page: String, selected: Button, other: Button):
	if not await navigate(other): return
	var ring: StyleBoxFlat = other.get_theme_stylebox("focus")
	var bar: StyleBoxFlat = selected.get_theme_stylebox("normal")
	check(bar.border_width_left > 0 and bar.border_width_top == 0,"selection bar "+page)
	check(ring.border_width_top > 0 and ring.expand_margin_top > 0,"focus outline "+page)
	if DisplayServer.get_name() == "headless": return
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	image.save_png("user://"+page+("-pad" if pad else "-keys")+".png")
	# Sample the left bar, the top edge of the focus ring and each button fill.
	var left := luminance(image,selected,Vector2i(3,10))
	var fill := luminance(image,selected,Vector2i(12,10))
	var top := luminance(image,other,Vector2i(12,-1))
	var base := luminance(image,other,Vector2i(12,10))
	print("GRAYSCALE ",page," bar=",(left+.05)/(fill+.05)," outline=",(top+.05)/(base+.05))
	check((left+.05)/(fill+.05) >= 3. and (top+.05)/(base+.05) >= 3.,"luminance contrast "+page)

func paths_from(start: Control) -> Dictionary:
	var paths := {start:[]}
	var queue := [start]
	while not queue.is_empty():
		var node: Control = queue.pop_front()
		for direction in DIRECTIONS:
			var neighbor := node.find_valid_focus_neighbor(direction)
			if neighbor != null and not paths.has(neighbor):
				paths[neighbor] = paths[node]+[direction]
				queue.append(neighbor)
	return paths

func audit(panel: Control):
	var owner := root.gui_get_focus_owner()
	if not check(owner != null,"no focus"): return
	var paths := paths_from(owner)
	for item in panel.find_children("*","Control",true,false):
		if not item.is_visible_in_tree() or item.focus_mode != Control.FOCUS_ALL: continue
		if item is BaseButton and item.disabled: continue
		var label: String = item.text if item is Button else item.get_class()
		visited += 1
		check(paths.has(item),"unreachable "+label)
		check(Rect2(Vector2.ZERO,root.get_visible_rect().size).encloses(item.get_global_rect()),"outside screen "+label)

func navigate(target: Control) -> bool:
	if not check(target != null and target.is_visible_in_tree(),"missing target"): return false
	var start := root.gui_get_focus_owner()
	if not check(start != null,"no starting focus"): return false
	# Find a route through Godot's directional focus graph. Validate each actual
	# event along the way so a control swallowing a direction cannot fake a pass.
	var paths := paths_from(start)
	if not check(paths.has(target),"no directional route to "+str(target)): return false
	for direction in paths[target]:
		var owner := root.gui_get_focus_owner()
		var expected := owner.find_valid_focus_neighbor(direction)
		await tap(direction)
		if not check(expected.has_focus(),"direction %d from %s toward %s"%[direction,owner,expected]): return false
	return check(target.has_focus(),"missed target")

func activate(target: Control) -> bool:
	if not await navigate(target): return false
	await tap(OKAY)
	return true

func button_named(parent: Control, title: String) -> Button:
	for child in parent.find_children("*","Button",true,false):
		if child.text == title and child.is_visible_in_tree(): return child
	return null

func spawn():
	game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.go_home()
	await process_frame
	await process_frame

func nested(opener: Button):
	var settings = game.settings
	var controls = game.bindings
	if not await activate(opener): return
	audit(settings)
	if not await activate(settings.tabs.Audio): return
	audit(settings)
	for key in values:
		check(settings.choices[key].selected == values[key],"restored option "+key)
		var value = values[key]*10 if key == "master" else bool(values[key])
		check(game.team_view.options[key] == value,"applied option "+key)
	await tap(BACK)
	if not await activate(settings.controls): return
	if pad: await tap(OKAY)
	audit(controls)
	var action := "Air Brake" if pad else "Fire"
	if not await activate(button_named(controls,action)): return
	await tap(REMAP)
	check("discard" in controls.hint.text.to_lower(),"unsaved edit warning")
	if not await activate(button_named(controls,"Fire")): return
	check(controls.listening == "fire","capture started")
	var before: Dictionary = controls.pad_draft.duplicate()
	await tap(BACK)
	check(controls.visible and controls.listening.is_empty(),"cancel capture only")
	check(controls.pad_draft == before and "discard" in controls.hint.text.to_lower(),"cancel should not bind")
	await tap(BACK)
	check(controls.pad.air_brake == controls.PAD.air_brake and controls.layout.fire == controls.DEFAULTS.fire,"discard on back")
	check(settings.controls.has_focus() and not controls.visible,"restore Controls opener")
	await tap(BACK)
	check(opener.has_focus() and not settings.visible,"restore Settings opener")
	check(game.menu and not game.team_view.fire_held and not game.pending_flight,"no gameplay leakage")

func exercise():
	screen = "Home"
	audit(game.hangar)
	await markers("Home",game.hangar.modes.create,game.hangar.modes.join)
	if "--focus-only" in OS.get_cmdline_user_args():
		await school()
		return
	var settings = game.settings
	var opener := button_named(game.hangar,"Settings")
	if not await activate(opener): return
	if not await activate(settings.tabs.Audio): return
	for key in ["master","steady","dim","minimal"]:
		if key == "steady" and not await activate(settings.tabs.Comfort): return
		var choice: OptionButton = settings.choices[key]
		var selected := choice.selected
		if not await activate(choice): return
		var popup := choice.get_popup()
		if not check(popup.visible,"popup "+key): return
		await tap(SIDE_TOP if selected else SIDE_BOTTOM)
		await tap(OKAY)
		if not check(not popup.visible and choice.selected != selected,"set "+key): return
		values[key] = choice.selected
	await tap(BACK)
	check(settings.tabs.Comfort.has_focus(),"back from comfort")
	await tap(BACK)
	check(opener.has_focus(),"back from settings")

	game.queue_free()
	await process_frame
	await spawn()
	await nested(button_named(game.hangar,"Settings"))
	screen = "lobby"
	if not await activate(game.hangar.modes.create): return
	if not check(game.in_lobby and game.local_room,"local room"): return
	audit(game.panel)
	await nested(game.panel.controls)
	check(game.in_lobby,"remained in lobby")
	if not await activate(game.panel.home_button): return
	screen = "Free World"
	if not await activate(game.hangar.modes.solo): return
	await tap(OKAY)
	audit(game.hangar.practice)
	if not await activate(game.hangar.practice.launch): return
	if not check(game.practice_mode == "solo" and not game.menu,"training"): return
	await tap(MENU)
	audit(game.panel)
	await nested(game.panel.controls)
	check(game.practice_mode == "solo" and game.menu,"still paused")

	if not await activate(game.panel.practice_maps): return
	check(game.hangar.practice.visible,"back to Practice")
	await tap(BACK)
	await school()

func school():
	screen = "School"
	if not await activate(game.hangar.modes.solo): return
	if not game.hangar.practice.visible: await tap(OKAY)
	var practice = game.hangar.practice
	await markers("Practice",practice.rows[0],practice.rows[1])
	if not await activate(button_named(practice,"School    /    Guided chapters")): return
	audit(game.tutorial)
	await markers("School",game.tutorial.chapters[0],game.tutorial.chapters[1])
	await tap(BACK)
	check(game.hangar.practice.visible and game.hangar.practice.rows[game.hangar.practice.selected].has_focus(),"School back to Practice")

func _initialize():
	await physics_frame
	for controller in [false,true]:
		pad = controller
		await spawn()
		await exercise()
		game.queue_free()
		await process_frame
	print("NAVIGATION checked ",visited," visible focus targets")
	await create_timer(.3).timeout
	print("MENU NAVIGATION COMPLETE failures=",failures)
	quit(1 if failures else 0)
