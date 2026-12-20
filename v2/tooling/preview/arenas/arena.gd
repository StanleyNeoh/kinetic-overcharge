extends Node3D

const MAPS := "res://../../concepts/round-2/maps"
const NAMES := ["overcharge", "vertigo", "freefall", "velocity", "rift", "reactor",
	"undertow", "avalanche", "orbit", "neon-district"]
# Zenith, horizon, shade, key light, elevation, azimuth, energy, haze.
const LIGHT := [
	["0954dc","a6e0ff","a6c3ff","fff2d9", -44,-38, 1.02,.00095],
	["584694","ffb07a","c6b4ff","ffb068", -19,162, 1.34,.00135],
	["1465d5","cdeaff","afc9ff","fff6d3", -46,52, 1.09,.00114],
	["0654cc","badbff","a5c1ff","fff5dd", -56,26, 1.08,.00115],
	["40246e","ff9958","accaff","ffd19c", -29,171, 1.28,.00129],
	["091028","283f67","bbcbff","89bbff", -52,-43, .62,.00178],
	["121e42","9db4c6","b9d7ff","c9e4ff", -34,26, .73,.00178],
	["144cb6","c5e5ff","9ab9fe","fff5e8", -41,48, .98,.00106],
	["01010b","080920","9c9fde","ffeacc", -30,63, 1.24,.00013],
	["0d0825","853e98","cca1ff","f398ff", -67,-47, .55,.0028]
]
# Index matches finish.gdshader. The second entry is the repeat period in metres.
const SURFACES := {
	"Enamel":[0,"concrete_panels",7], "Porcelain":[1,"concrete_panels",12],
	"Iron":[2,"metal_plate",5], "Road":[3,"asphalt_02",9], "Marble":[4,"marble_01",8],
	"Wet":[5,"asphalt_02",8], "Glass":[6,"marble_01",6], "Neon":[7,"marble_01",6],
	"Container":[8,"concrete_panels",8], "Sandstone":[9,"rock_face_03",25],
	"Crag":[10,"rock_face_03",23], "Grass":[11,"aerial_grass_rock",18],
	"Snow":[12,"snow_02",14], "Alpine":[13,"rock_face_03",55],
	"Light":[14,"marble_01",6], "Arc":[15,"rock_face_03",12], "Waterfall":[16,"snow_02",32],
	"Sea":[17,"rock_face_03",36]
}

var flight: Dictionary
var scans := {}
var finishes := {}
const Atmosphere = preload("atmosphere.gd")
var weather: CPUParticles3D
var map_id: int
var options: Dictionary
var folder: String
var model: Node3D
var detail: Node3D
var sun := DirectionalLight3D.new()
var env := Environment.new()
var lamps: Node3D
var vapour: Node3D
var bank: MeshInstance3D
var sea: MeshInstance3D
var sea_base: Mesh

static func xyz(v: Array) -> Vector3:
	return Vector3(v[0],v[1],v[2])

static func read_model(path: String) -> Node3D:
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	var err := doc.append_from_file(ProjectSettings.globalize_path(path),state)
	if err != OK:
		push_error("Cannot read "+path)
		return null
	return doc.generate_scene(state)

func scan(asset: String) -> Texture2D:
	if not scans.has(asset):
		var path := ProjectSettings.globalize_path(MAPS+"/materials/"+asset+".jpg")
		var image := Image.load_from_file(path)
		image.generate_mipmaps()
		scans[asset] = ImageTexture.create_from_image(image)
	return scans[asset]

func finish(kind: String) -> Material:
	if not finishes.has(kind):
		var settings: Array = SURFACES[kind]
		var mat := ShaderMaterial.new()
		mat.shader = preload("finish.gdshader") if options.surfaces else preload("simple.gdshader")
		mat.set_shader_parameter("finish",settings[0])
		mat.set_shader_parameter("motion",options.motion)
		if options.surfaces:
			mat.set_shader_parameter("material_scan",scan(settings[1]))
			mat.set_shader_parameter("metres",float(settings[2]))
			mat.set_shader_parameter("climate",map_id)
			mat.set_shader_parameter("clouds",scan("sky"))
		finishes[kind] = mat
	return finishes[kind]

func assemble(id: int, settings: Dictionary):
	map_id = id
	folder = ProjectSettings.globalize_path(MAPS+"/"+NAMES[id])
	flight = JSON.parse_string(FileAccess.get_file_as_string(folder+"/flight.json"))
	model = read_model(folder+"/arena.glb")
	add_child(model)
	for part in model.find_children("*","MeshInstance3D",true,false):
		var kind: String = part.mesh.surface_get_material(0).resource_name
		if kind in ["Light","Waterfall","Arc"]:
			part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# Mesh collision keeps roof edges and the openings between wings aligned.
		if kind not in ["Light","Waterfall","Arc","Sea"] and not part.name.begins_with("Surroundings"):
			var body := StaticBody3D.new()
			part.add_child(body)
			var hit := CollisionShape3D.new()
			hit.shape = part.mesh.create_trimesh_shape()
			body.add_child(hit)
	illuminate(id)
	apply_graphics(settings)

func tint_meshes(root: Node3D):
	for part in root.find_children("*","MeshInstance3D",true,false):
		var kind: String = part.mesh.surface_get_material(0).resource_name
		if map_id==6 and kind=="Sea" and root==model:
			sea=part
			if not sea_base: sea_base=part.mesh
		part.material_override = finish(kind)
		if part.name.begins_with("Surroundings") or part.name.begins_with("Detail skyline"):
			part.visible = options.background
		if kind in ["Light","Waterfall","Arc","Sea"]:
			part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func apply_graphics(settings: Dictionary):
	var before := options
	options = settings.duplicate()
	if not options.detail and detail:
		detail.free()
	if options.detail and not detail and FileAccess.file_exists(folder+"/detail.glb"):
		detail = read_model(folder+"/detail.glb")
		add_child(detail)
	var rebuild: bool = before.get("surfaces") != options.surfaces or before.get("motion") != options.motion
	if rebuild: finishes.clear()
	if rebuild or before.get("background") != options.background: tint_meshes(model)
	if detail and (rebuild or before.get("background") != options.background or not before.get("detail",false)): tint_meshes(detail)
	if sea:
		if options.surfaces and options.background and options.motion:
			if sea.mesh==sea_base:
				var water := PlaneMesh.new()
				water.size=Vector2(5200,5200)
				water.subdivide_width=384
				water.subdivide_depth=384
				water.material=sea_base.surface_get_material(0)
				sea.mesh=water
				sea.position.y=-264.
		else:
			sea.mesh=sea_base
			sea.position.y=0.
	if not options.lights and lamps: lamps.free()
	if options.lights and not lamps:
		lamps=Node3D.new()
		add_child(lamps)
		Atmosphere.lights(self,lamps,map_id)
	if not options.volumes and vapour: vapour.free()
	if options.volumes and not vapour:
		vapour=Node3D.new()
		add_child(vapour)
		Atmosphere.volumes(self,vapour,map_id)
	if not options.weather and weather: weather.free()
	if options.weather and not weather and map_id in [6,7,9]: precipitation(map_id==7)
	sun.shadow_enabled = options.shadows
	env.fog_enabled = options.haze
	env.background_mode = Environment.BG_SKY if options.sky else Environment.BG_COLOR
	if not options.sky:
		env.sky = null
		if bank: bank.free()
	elif not env.sky:
		skydome(map_id)
	if bank: bank.material_override.set_shader_parameter("motion",options.motion)
	if not options.surfaces:
		for key in scans.keys():
			if key=="rock_face_03" and (options.volumes or (map_id==8 and options.sky)): continue
			if key=="sky" and options.sky: continue
			scans.erase(key)

func precipitation(snow: bool):
	var shower := CPUParticles3D.new()
	shower.amount = 900 if snow else 3100
	shower.lifetime = 5. if snow else 1.42
	shower.preprocess = shower.lifetime
	shower.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	shower.emission_box_extents = Vector3(42,8,42)
	shower.direction = Vector3.DOWN
	shower.spread = 13. if snow else 3.
	shower.initial_velocity_min = 5. if snow else 39.
	shower.initial_velocity_max = 7. if snow else 45.
	shower.gravity = Vector3(-.6,-1,0) if snow else Vector3(6,-9,0)
	shower.local_coords = true
	var flake := BoxMesh.new()
	flake.size = Vector3.ONE*.064 if snow else Vector3(.013,1.04,.013)
	var tint := StandardMaterial3D.new()
	tint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	tint.albedo_color = Color("ffffffba") if snow else Color("bbdaff59")
	tint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	tint.render_priority = 2
	flake.material = tint
	shower.mesh = flake
	shower.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	weather = shower
	add_child(shower)

func _process(_delta: float):
	if weather:
		var eye := get_viewport().get_camera_3d()
		if eye:
			weather.global_position = eye.global_position + Vector3.UP*(17. if weather.lifetime>2. else 28.)

func skydome(id: int):
	var palette: Array = LIGHT[id]
	var sky := ShaderMaterial.new()
	sky.shader = preload("horizon.gdshader")
	sky.set_shader_parameter("panorama",scan("sky"))
	if id==8: sky.set_shader_parameter("planet",scan("rock_face_03"))
	sky.set_shader_parameter("zenith",Color(palette[0]))
	sky.set_shader_parameter("horizon",Color(palette[1]))
	sky.set_shader_parameter("climate",id)
	env.sky = Sky.new()
	env.sky.sky_material = sky
	if id==2: cloudbank()

func illuminate(id: int):
	var palette: Array = LIGHT[id]
	var world := WorldEnvironment.new()
	env.background_color = Color(palette[1]).darkened(.17)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(palette[2])
	env.ambient_light_energy = [.36,.41,.39,.38,.53,.73,.58,.4,.55,.53][id]
	env.fog_enabled = true
	env.fog_density = palette[7]*(.21 if id in [4,6,7] else .32)
	env.fog_light_color = Color(palette[1]).lerp(Color("6a82b7"),.57)
	env.fog_sky_affect = .045
	env.glow_enabled = false
	env.glow_intensity = .57
	env.glow_bloom = .06
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_white = 4.
	world.environment = env
	add_child(world)
	sun.light_color = Color(palette[3])
	sun.rotation_degrees = Vector3(palette[4],palette[5],0)
	sun.light_energy = palette[6] * (.65 if id in [0,1,2,7,8] else .9)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 623.
	sun.directional_shadow_split_1 = .067
	sun.directional_shadow_split_2 = .181
	sun.directional_shadow_split_3 = .43
	# The canyon's low sun grazes the horizontal quarry faces.
	sun.shadow_bias = .14 if id==4 else .035
	sun.shadow_normal_bias = 2. if id==4 else .31
	sun.directional_shadow_blend_splits = true
	add_child(sun)

func cloudbank():
	bank = MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(9800,9800)
	plane.subdivide_depth = 112
	plane.subdivide_width = 112
	bank.mesh = plane
	bank.position.y = -407
	var mist := ShaderMaterial.new()
	mist.shader = preload("clouds.gdshader")
	mist.set_shader_parameter("panorama",scan("sky"))
	bank.material_override = mist
	bank.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(bank)
