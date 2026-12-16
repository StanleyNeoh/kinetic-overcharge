extends Node3D

# Tethers and travelling pulses share a pool of unshaded line segments.
const Pilot = preload("res://pilot.gd")
const CABLE := Color("56edf4")
const BURST := Color("ff9354")
var used := 0
var box := BoxMesh.new()
var age := 0.0
var fx

static func describe(body: Pilot, state: Dictionary):
	if body.disabled: return
	if body.tethered: state.anchor = body.anchor
	if body.hook_flying: state.anchor = body.hook_position
	if body.rockets:
		var pulses := PackedVector3Array()
		for pair in body.rockets:
			pulses.append(pair[0])
			pulses.append(pair[1])
		state.pulses = pulses

func draw_tools(game, dt: float):
	if game.team_view:
		fx = game.team_view.fx
		fx.begin(game.team_view)
	used = 0
	var body: Pilot = game.pilot
	if not body.disabled:
		if body.tethered or body.hook_flying:
			var grip: Vector3 = game.camera.position + game.camera.basis*Vector3(0.29,-0.21,-0.42)
			cable(grip,body.anchor if body.tethered else body.hook_position)
		for pair in body.rockets:
			pulse(pair[0],pair[1])
	var me := multiplayer.get_unique_id()
	if game.connected and age < 0.25:
		var players: Dictionary = game.team_state.get("players",{})
		for id in players:
			var p: Dictionary = players[id]
			if id == me or not p.online or not p.alive: continue
			if p.has("anchor"):
				cable(p.position + Vector3.UP*0.25,p.anchor)
			if p.has("pulses"):
				var pulses: PackedVector3Array = p.pulses
				for i in range(0,pulses.size(),2):
					pulse(pulses[i]+pulses[i+1]*minf(age,0.06),pulses[i+1])
	age += dt
	for i in range(used,get_child_count()): get_child(i).hide()

func cable(start: Vector3, end: Vector3):
	if fx: fx.tether(start,end)
	segment(start,end,0.038,CABLE)
	segment(end,end+Vector3.UP*0.15,0.15,Color.WHITE)

func pulse(at: Vector3, velocity: Vector3):
	if fx and fx.camera: fx.exhaust(at,velocity,BURST)
	var tail := -velocity.normalized()
	segment(at,at+tail*0.55,0.26,Color("fff5bb"))
	segment(at+tail*0.55,at+tail*2.1,0.13,BURST)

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
