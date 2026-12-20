extends Node3D

# One static line mesh per beacon. The shell stays visible across cover.
var outline := MeshInstance3D.new()
var lines := MeshInstance3D.new()
var field := StandardMaterial3D.new()
var lamp := StandardMaterial3D.new()
var marker := ShaderMaterial.new()
const Finish = preload("res://surfaces/finish.gd")
var mount := Node3D.new()
var turret := Node3D.new()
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
	add_child(mount)
	mount.add_child(rotor)
	health.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	health.position.y = 2.9
	health.pixel_size = .024
	health.font_size = 42
	health.outline_size = 10
	add_child(health)
	lamp.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	build_sensor()
	add_child(turret)
	part(turret,Finish.shell(Vector3(.82,.74,.96),.1),metal(Color("334258")),Vector3.ZERO)
	for i in 6:
		var at := Vector3.UP.rotated(Vector3.BACK,TAU*i/6)*.22
		part(turret,Finish.shell(Vector3(.14,.14,1.2),.03),metal(Color("8494a3")),at+Vector3.FORWARD*.94)
		part(turret,Finish.shell(Vector3(.15,.15,.06),.02),lamp,at+Vector3.FORWARD*1.5)

func metal(color: Color) -> StandardMaterial3D:
	var paint := StandardMaterial3D.new()
	paint.albedo_color = color
	Finish.coat(paint,1.35)
	return paint

func part(parent: Node3D, mesh: Mesh, paint: Material, at: Vector3) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.mesh = mesh
	item.material_override = paint
	item.position = at
	parent.add_child(item)
	return item

func disc(y: float, height: float, base: float, top: float, paint: Material):
	var mesh := CylinderMesh.new()
	mesh.radial_segments = 48
	mesh.bottom_radius = base
	mesh.top_radius = top
	mesh.height = height
	part(mount,mesh,paint,Vector3.UP*y)

func build_sensor():
	# Local +Y points out of the mounting surface. The origin sits 18 cm above it.
	var graphite := metal(Color("192332"))
	var alloy := metal(Color("718599"))
	var shell := metal(Color("e5e7de"))
	disc(-.035,.29,1.25,1.38,graphite)
	disc(.15,.09,1.32,1.32,lamp)
	disc(.29,.21,1.38,1.22,alloy)
	disc(.45,.13,1.13,1.02,graphite)
	disc(.54,.06,.86,.86,lamp)
	disc(.63,.15,.82,.69,shell)
	disc(.75,.16,.62,.51,graphite)
	var guard := Finish.shell(Vector3(.49,.36,.44),.07)
	var inset := Finish.shell(Vector3(.29,.026,.092),.012)
	var fastener := Finish.shell(Vector3(.075,.035,.075),.015)
	for i in 12:
		var panel := Node3D.new()
		mount.add_child(panel)
		panel.rotation.y = i*TAU/12.
		part(panel,guard,shell if i%3 == 0 else graphite,Vector3(0,.42,1.18))
		part(panel,inset,lamp if i%3 == 0 else alloy,Vector3(0,.604,1.24))
		part(panel,fastener,alloy,Vector3(0,.61,1.08))
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color("102335")
	glass.metallic = .6
	glass.roughness = .15
	var lens := SphereMesh.new()
	lens.radius = .48
	lens.height = .8
	part(mount,lens,glass,Vector3.UP*.8)
	var rim := TorusMesh.new()
	rim.inner_radius = .38
	rim.outer_radius = .45
	part(mount,rim,lamp,Vector3.UP*.99)
	disc(1.18,.08,.2,.15,lamp)
	# A single rotating sweep hand leaves the armored base stationary.
	part(rotor,Finish.shell(Vector3(.09,.075,.35),.02),lamp,Vector3(0,.83,.68))

func present(data: Dictionary, friendly: bool, reduced: bool):
	position = data.position
	turret.visible = data.has("aim")
	rotor.visible = not turret.visible
	mount.position.y = -1. if turret.visible else 0.
	if turret.visible:
		var aim: Vector3 = data.aim
		turret.basis = Basis.looking_at(aim,Vector3.RIGHT if absf(aim.y) > .99 else Vector3.UP)
	var normal: Vector3 = data.get("normal",Vector3.UP)
	mount.quaternion = Quaternion(Vector3.UP,normal)
	lines.scale = Vector3.ONE*data.radius
	var tint := Color("48edff") if friendly else Color("ff794e")
	if lamp.albedo_color != tint:
		marker.set_shader_parameter("tint",tint)
		lamp.albedo_color = tint
	field.albedo_color = Color(tint,.32 if reduced else .56)
	outline.visible = data.get("revealed",false)
	lines.visible = outline.visible
	health.visible = outline.visible and (turret.visible or data.hp < preload("res://team_combat.gd").BEACON_HP)
	if health.visible:
		health.text = ("SENTRY  " if turret.visible else "")+"%d HP"%data.hp
		if data.get("empty",false): health.text += "  EMPTY"
		health.modulate = tint
	rotor.rotation.y = 0. if reduced or turret.visible else data.time*1.4
