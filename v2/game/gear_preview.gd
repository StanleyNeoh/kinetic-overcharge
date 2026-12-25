extends TextureRect

# Each tile renders only when its model changes. The game and viewer share
# the same model catalog, including instance-local material overrides.
const Assets = preload("res://assets.gd")
var studio := SubViewport.new()
var camera := Camera3D.new()
var model: Node3D
var current := ""

func _ready():
	mouse_filter = MOUSE_FILTER_IGNORE
	texture_filter = TEXTURE_FILTER_LINEAR
	expand_mode = EXPAND_IGNORE_SIZE
	stretch_mode = STRETCH_KEEP_ASPECT_CENTERED
	studio.size = Vector2i(480,200)
	studio.own_world_3d = true
	studio.transparent_bg = true
	studio.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(studio)
	texture = studio.get_texture()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.position.z = 3.
	camera.environment = Environment.new()
	camera.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	camera.environment.ambient_light_color = Color("fff4fa")
	camera.environment.ambient_light_energy = .95
	studio.add_child(camera)
	for at in [Vector3(-1,3,2),Vector3(2,2,-3)]:
		var light := DirectionalLight3D.new()
		studio.add_child(light)
		light.position = at
		light.look_at(Vector3.ZERO)
		light.light_energy = 1.4

func display(key: String, variant: String):
	if current == key+variant: return
	current = key+variant
	if model: model.free()
	if key == "mobility": key = "wings" if variant == "Wings" else ("winch" if variant == "Integrated" else "grapple")
	model = Assets.equipment(key,variant)
	studio.add_child(model)
	model.rotation = Vector3(.24,.3,-.12)
	if variant == "Twin Fangs": model.rotation = Vector3(.48,0,.54)
	var bounds := AABB()
	for part in model.find_children("*","MeshInstance3D",true,false):
		var box: AABB = part.global_transform * part.get_aabb()
		if variant == "Twin Fangs":
			# The two curved blades fill only a narrow diagonal of their mesh boxes.
			var points: PackedVector3Array = part.global_transform*part.mesh.get_faces()
			box = AABB(points[0],Vector3.ZERO)
			for point in points: box = box.expand(point)
		bounds = bounds.merge(box) if bounds.has_volume() else box
	model.position -= bounds.get_center()
	camera.size = maxf(bounds.size.y,bounds.size.x/studio.size.aspect())*1.1
	studio.render_target_update_mode = SubViewport.UPDATE_ONCE
