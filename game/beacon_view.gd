extends Node3D

# One static line mesh per beacon. The shell stays visible across cover.
var outline := MeshInstance3D.new()
var lines := MeshInstance3D.new()
var field := StandardMaterial3D.new()
var lamp := StandardMaterial3D.new()
var marker := ShaderMaterial.new()
var rotor := Node3D.new()
var health := Label3D.new()

func ring(mesh: ImmediateMesh, origin: Vector3, x: Vector3, y: Vector3):
	var prev := origin+x
	for step in range(1,97):
		var angle := TAU*step/96.
		var point := origin+x*cos(angle)+y*sin(angle)
		mesh.surface_add_vertex(prev)
		mesh.surface_add_vertex(point)
		prev = point

func _init():
	var wire := ImmediateMesh.new()
	wire.surface_begin(Mesh.PRIMITIVE_LINES)
	for i in 4:
		ring(wire,Vector3.ZERO,Vector3.RIGHT.rotated(Vector3.UP,i*PI/4),Vector3.UP)
	for h in [-.8,-.45,0.,.45,.8]:
		var span := sqrt(1.-h*h)
		ring(wire,Vector3.UP*h,Vector3.RIGHT*span,Vector3.BACK*span)
	wire.surface_end()
	lines.mesh = wire
	field.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	field.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	field.no_depth_test = true
	lines.material_override = field
	lines.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(lines)
	outline.mesh = QuadMesh.new()
	outline.extra_cull_margin = 3.
	outline.ignore_occlusion_culling = true
	outline.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	marker.shader = preload("res://beacon_marker.gdshader")
	marker.render_priority = 5
	outline.material_override = marker
	add_child(outline)
	add_child(rotor)
	health.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	health.position.y = 2.9
	health.pixel_size = .024
	health.font_size = 42
	health.outline_size = 10
	add_child(health)
	lamp.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var core := MeshInstance3D.new()
	core.mesh = PrismMesh.new()
	core.scale = Vector3(1.3,2.,1.3)
	core.material_override = lamp
	rotor.add_child(core)
	for i in 3:
		var hoop := MeshInstance3D.new()
		hoop.mesh = TorusMesh.new()
		hoop.scale = Vector3.ONE*(1.7 if i == 0 else 1.)
		hoop.rotation.x = i*PI/3
		hoop.material_override = lamp
		rotor.add_child(hoop)

func present(data: Dictionary, friendly: bool, reduced: bool):
	position = data.position
	lines.scale = Vector3.ONE*data.radius
	var tint := Color("48edff") if friendly else Color("ff794e")
	if lamp.albedo_color != tint:
		marker.set_shader_parameter("tint",tint)
		lamp.albedo_color = tint
	field.albedo_color = Color(tint,.32 if reduced else .56)
	outline.visible = data.get("revealed",false)
	lines.visible = outline.visible
	health.visible = outline.visible and data.hp < preload("res://team_combat.gd").BEACON_HP
	if health.visible:
		health.text = "%d HP"%data.hp
		health.modulate = tint
	rotor.scale = Vector3.ONE*(1. if reduced else 1.+.17*pow(maxf(0.,cos(data.time*TAU/3.)),10))
	rotor.rotation.y = 0. if reduced else data.time*1.4
