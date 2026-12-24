extends Node3D

# One static line mesh per beacon. The shell stays visible across cover.
var outline := MeshInstance3D.new()
var lines := MeshInstance3D.new()
var field := StandardMaterial3D.new()
const Assets = preload("res://assets.gd")
var marker := ShaderMaterial.new()
var mount := Node3D.new()
var sensor := Assets.equipment("beacon")
var turret := Assets.equipment("sentry")
var sweep: Node3D
var swivel: Node3D
var elevation: Node3D
var rotor: Node3D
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
	lines.ignore_occlusion_culling = true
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
	add_child(mount)
	mount.add_child(sensor)
	sensor.scale = Vector3.ONE*10
	sensor.position.y = -.18
	sweep = sensor.find_child("Sweep",true,false)
	add_child(turret)
	turret.position.y = -1.
	turret.scale = Vector3.ONE*(1./.53)
	swivel = turret.find_child("Swivel",true,false)
	elevation = turret.find_child("Elevation",true,false)
	rotor = turret.find_child("Rotor",true,false)
	health.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	health.position.y = 2.9
	health.pixel_size = .024
	health.font_size = 42
	health.outline_size = 10
	add_child(health)

func present(data: Dictionary, friendly: bool, reduced: bool):
	position = data.position
	turret.visible = data.has("aim")
	mount.visible = not turret.visible
	if turret.visible:
		var aim: Vector3 = data.aim
		swivel.rotation.y = atan2(aim.z,-aim.x)
		elevation.rotation.z = -asin(clampf(aim.y,-1.,1.))
		if not reduced and not data.get("empty",false): rotor.rotation.x += .16
	var normal: Vector3 = data.get("normal",Vector3.UP)
	mount.quaternion = Quaternion(Vector3.UP,normal)
	lines.scale = Vector3.ONE*data.radius
	var tint := Color("48edff") if friendly else Color("ff794e")
	marker.set_shader_parameter("tint",tint)
	field.albedo_color = Color(tint,.32 if reduced else .56)
	outline.visible = data.get("revealed",false)
	lines.visible = outline.visible
	health.visible = outline.visible and (turret.visible or data.hp < preload("res://team_combat.gd").BEACON_HP)
	if health.visible:
		health.text = ("SENTRY  " if turret.visible else "")+"%d HP"%data.hp
		if data.get("empty",false): health.text += "  EMPTY"
		health.modulate = tint
	sweep.rotation.y = 0. if reduced or turret.visible else data.time*1.4
