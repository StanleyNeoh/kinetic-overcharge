extends Node3D

# Tethers and travelling pulses share a pool of unshaded line segments.
const Pilot = preload("res://pilot.gd")
const Suit = preload("res://flight_suit.gd")
const CABLE := Color("56edf4")
const GRIP := Vector3.UP*.25
const BURST := Color("ff9354")
var used := 0
var box := BoxMesh.new()
var age := 0.0
var fx
var rockets := []
var visible_rockets := 0
var view

static func describe(body: Pilot, state: Dictionary):
	if body.disabled: return
	if body.tethered: state.anchor = body.anchor
	if body.hook_flying:
		if body.tethered: state.transfer = body.hook_position
		else: state.anchor = body.hook_position
	if body.rockets:
		var pulses := PackedVector3Array()
		for i in body.rockets.size():
			var pair: Array = body.rockets[i]
			pulses.append(pair[0])
			pulses.append(pair[1])
			pulses.append(Pilot.Utility.rocket_tail(pair[0],pair[1],body.rocket_ticks[i]))
		state.pulses = pulses

func draw_tools(game, dt: float):
	if game.team_view:
		fx = game.team_view.fx
		fx.begin(game.team_view)
	used = 0
	visible_rockets = 0
	view = game.team_view
	var body: Pilot = game.pilot
	if not body.disabled:
		if body.tethered or body.hook_flying:
			var grip: Vector3 = game.camera.position + game.camera.basis*Vector3(0.29,-0.21,-0.42)
			var blades: bool = view and view.emitter.visible and view.emitter.weapon == "fangs"
			if blades: grip = view.emitter.parts.FangR.to_global(Suit.FANG_TIP)
			cable(grip,body.anchor if body.tethered else body.hook_position,.004 if blades else .038)
			# The attached cable keeps tension until the replacement makes contact.
			if body.tethered and body.hook_flying:
				cable(grip-game.camera.basis.x*.58,body.hook_position,.022)
		for i in body.rockets.size():
			var pair: Array = body.rockets[i]
			var at: Vector3 = game.rocket_position(Engine.get_physics_interpolation_fraction()) if body.controlling_rocket() and i == body.remote_index else pair[0]
			pulse(at,pair[1],Pilot.Utility.rocket_tail(at,pair[1],body.rocket_ticks[i]))
	var me := multiplayer.get_unique_id()
	if (game.connected and age < 0.25) or game.practice_mode:
		var players: Dictionary = game.team_state.get("players",{})
		for id in players:
			var p: Dictionary = players[id]
			if id == me or not p.online or not p.alive: continue
			if p.has("anchor"):
				var start: Vector3 = p.position + GRIP
				if view and id in view.suits:
					var suit = view.suits[id]
					start = suit.position + GRIP
					if suit.equipped == "fangs": start = suit.fangs.FangR.to_global(Suit.FANG_TIP)
				# Keep distant cables legible, but don't widen cables near the camera.
				var eye: Vector3 = game.camera.position
				var nearest := Geometry3D.get_closest_point_to_segment(eye,start,p.anchor)
				cable(start,p.anchor,clampf(eye.distance_to(nearest)*.003,.038,.36))
				if p.has("transfer"): cable(start,p.transfer,.022)
			if p.has("pulses"):
				var pulses: PackedVector3Array = p.pulses
				for i in range(0,pulses.size(),3):
					pulse(pulses[i]+pulses[i+1]*minf(age,0.06),pulses[i+1],pulses[i+2])
	for i in range(visible_rockets,rockets.size()): rockets[i].hide()
	age += dt
	for i in range(used,get_child_count()): get_child(i).hide()

func cable(start: Vector3, end: Vector3, width := .038):
	if fx: fx.tether(start,end)
	segment(start,end,width,CABLE)
	segment(end,end+Vector3.UP*0.15,0.15,Color.WHITE)

func pulse(at: Vector3, velocity: Vector3, tail: Vector3):
	if fx and fx.camera: fx.exhaust(at,velocity,BURST)
	if not fx or not fx.active: return
	fx.tracer(tail,at,BURST,1.,.085)
	if visible_rockets == rockets.size():
		var model = view.missile_model(Pilot.Utility.ROCKET_RADIUS)
		view.add_child(model)
		rockets.append(model)
	var rocket: Node3D = rockets[visible_rockets]
	visible_rockets += 1
	rocket.show()
	rocket.position = at
	var axis := velocity.normalized()
	if not axis.is_zero_approx():
		rocket.look_at(at+axis,Vector3.RIGHT if absf(axis.y) > .99 else Vector3.UP)

func segment(a: Vector3, b: Vector3, width: float, tint: Color):
	var length := a.distance_to(b)
	if length < 0.001: return
	if used == get_child_count():
		var part := MeshInstance3D.new()
		part.mesh = box
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var paint := StandardMaterial3D.new()
		paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		part.material_override = paint
		add_child(part)
	var model := get_child(used) as MeshInstance3D
	used += 1
	model.visible = true
	model.position = (a+b)*0.5
	model.quaternion = Quaternion(Vector3.BACK,(b-a)/length)
	model.scale = Vector3(width,width,length)
	model.material_override.albedo_color = tint
