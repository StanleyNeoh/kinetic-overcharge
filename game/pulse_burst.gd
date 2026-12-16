extends MeshInstance3D
# World-space single draw call. A soft radial texture feathers the smoke,
# the same texture sampled at its centre gives hard-edged shrapnel and rings.
static var feather: GradientTexture2D
var batch := ImmediateMesh.new()
var tint: Color
var dim: bool
var reduced: bool
var age := 0.0
var rays: Array[Vector3] = []
const UV_CENTER := Vector2(0.5,0.5)

func _init(color: Color, muted: bool, still: bool):
	tint = color
	dim = muted
	reduced = still
	mesh = batch
	custom_aabb = AABB(-Vector3.ONE*5,Vector3.ONE*10)
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if not feather:
		feather = GradientTexture2D.new()
		feather.fill = GradientTexture2D.FILL_RADIAL
		feather.fill_from = UV_CENTER
		feather.fill_to = Vector2(1,0.5)
		feather.gradient = Gradient.new()
		feather.gradient.colors = [Color.WHITE,Color(1,1,1,0)]
	var paint := StandardMaterial3D.new()
	paint.vertex_color_use_as_albedo = true
	paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	paint.albedo_texture = feather
	material_override = paint
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	for i in (12 if reduced else 36):
		var ray := Vector3(rng.randfn(),rng.randfn(),rng.randfn()).normalized()
		rays.append(ray*rng.randf_range(1.2,4.4))

func vertex(at: Vector3, uv := UV_CENTER):
	batch.surface_set_uv(uv)
	batch.surface_add_vertex(at)

func puff(center: Vector3, x: Vector3, y: Vector3, color: Color):
	batch.surface_set_color(color)
	vertex(center-x-y,Vector2.ZERO)
	vertex(center+x-y,Vector2.RIGHT)
	vertex(center-x+y,Vector2.DOWN)
	vertex(center+x-y,Vector2.RIGHT)
	vertex(center-x+y,Vector2.DOWN)
	vertex(center+x+y,Vector2.ONE)

func _process(dt: float):
	age += dt
	if age >= 0.68:
		queue_free()
		return
	var camera := get_viewport().get_camera_3d()
	if not camera: return
	var basis_view := camera.global_basis
	var distance := camera.global_position.distance_to(global_position)
	var near_fade := smoothstep(0.28,1.25,distance)
	var gain := (0.38 if dim else 1.0)*smoothstep(0.2,2.9,distance)
	var fade := 1-age/0.68
	var wave := 1-exp(-7*age)
	batch.clear_surfaces()
	batch.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 10:
		var center := rays[i]*0.38*wave+Vector3.UP*age*1.4
		var size := 0.35+age*1.6
		var smoke := Color("ffad59").lerp(Color("39445c"),smoothstep(0.04,0.29,age))
		puff(center,basis_view.x*size,basis_view.y*size,Color(smoke,0.58*fade*gain))
	if age < 0.32:
		var heat := 1-age/0.32
		var glow := 1.65*wave
		puff(Vector3.ZERO,basis_view.x*glow,basis_view.y*glow,Color(tint,heat*gain))
		puff(Vector3.ZERO,basis_view.x*glow*0.64,basis_view.y*glow*0.64,Color("fffbd7",heat*gain))
		for j in (1 if reduced else 2):
			var radius := (2.95-j*0.48)*wave
			var width := (0.13-j*0.08)*heat
			batch.surface_set_color(Color(tint,(0.32 if dim else 0.95)*heat*near_fade))
			for i in 56:
				var a := basis_view*Vector3.RIGHT.rotated(Vector3.BACK,TAU*i/56)
				var b := basis_view*Vector3.RIGHT.rotated(Vector3.BACK,TAU*(i+1)/56)
				vertex(a*radius)
				vertex(b*radius)
				vertex(a*(radius-width))
				vertex(a*(radius-width))
				vertex(b*radius)
				vertex(b*(radius-width))
	for i in rays.size():
		var ray := rays[i]
		var tip := ray*wave+Vector3.DOWN*age*age*3
		var side := ray.cross(basis_view.z).normalized()*0.028*fade
		var spark := Color("ffbe64") if i%2 else tint
		batch.surface_set_color(Color(spark.lerp(Color.WHITE,fade*0.5),fade*near_fade*(0.5 if dim else 1.0)))
		vertex(tip+side)
		vertex(tip-side)
		vertex(tip-ray*0.28*fade)
	batch.surface_end()
