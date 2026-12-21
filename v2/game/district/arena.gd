extends Node3D

const Ink = preload("res://ink.gd")
const NAMES = preload("res://arena_catalog.gd").FOLDERS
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

const Site = preload("res://district/site.gd")
var site: Site
# The ten districts use the same eight immutable scans. Keep a single copy
# across map changes. apply_sky releases unused scans on a quality downgrade.
static var scans := {}
var finishes := {}
const Atmosphere = preload("atmosphere.gd")
var weather: CPUParticles3D
var map_id: int
var options: Dictionary
var sun := DirectionalLight3D.new()
var env := Environment.new()
var lamps: Node3D
var bank: MeshInstance3D

func scan(asset: String) -> Texture2D:
	if not scans.has(asset):
		scans[asset] = Ink.painting("maps/materials/"+asset+".jpg",true)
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
	var path: String = "res://district/worlds/"+NAMES[id]+".gd"
	site = load(path).new()
	add_child(site)
	site.assemble()
	illuminate(id)
	env.ambient_light_energy += .24 if id in [5,6,9] else .19
	if id in [5,6,9]:
		env.ambient_light_color = env.ambient_light_color.lerp(Color.WHITE,.26)
	apply_graphics(settings)

func apply_graphics(settings: Dictionary):
	if options == settings: return
	var before := options
	options = settings.duplicate()
	if before.get("surfaces")!=options.surfaces or before.get("motion")!=options.motion:
		finishes.clear()
	site.quality(self,options)
	if options.lights and not lamps:
		lamps = Node3D.new()
		add_child(lamps)
		for stop in site.stops:
			Atmosphere.lamp(lamps,stop.floor+Vector3.UP*3.2,"ffe6cb",.91,12.)
	elif lamps and not options.lights:
		lamps.free()
	apply_sky()

func apply_sky():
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
	if options.sky and map_id==2:
		if options.volumes and not bank: cloudbank()
		elif bank and not options.volumes: bank.free()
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

var cover_at := Vector3.INF
func _physics_process(_delta: float):
	if not weather: return
	var eye := get_viewport().get_camera_3d()
	if not eye: return
	var pos := eye.global_position
	weather.global_position = pos + Vector3.UP*(17. if weather.lifetime>2. else 28.)
	if pos.distance_squared_to(cover_at)<.25: return
	cover_at = pos
	var query := PhysicsRayQueryParameters3D.create(pos,pos+Vector3.UP*56,1)
	weather.visible = get_world_3d().direct_space_state.intersect_ray(query).is_empty()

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
	if id==2 and options.volumes: cloudbank()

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
