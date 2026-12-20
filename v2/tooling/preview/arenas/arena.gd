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
	["40246e","ff9958","cfa4ee","ffaf69", -20,147, 1.22,.00162],
	["091028","283f67","99baff","89bbff", -52,-43, .47,.0021],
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

var layout: Dictionary
var flight: Dictionary
var scans := {}
var finishes := {}
var weather: CPUParticles3D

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
		mat.shader = preload("finish.gdshader")
		mat.set_shader_parameter("finish",settings[0])
		mat.set_shader_parameter("material_scan",scan(settings[1]))
		mat.set_shader_parameter("metres",float(settings[2]))
		mat.set_shader_parameter("clouds",scan("sky"))
		finishes[kind] = mat
	return finishes[kind]

func assemble(id: int):
	var folder := ProjectSettings.globalize_path(MAPS+"/"+NAMES[id])
	layout = JSON.parse_string(FileAccess.get_file_as_string(folder+"/layout.json"))
	flight = JSON.parse_string(FileAccess.get_file_as_string(folder+"/flight.json"))
	var model := read_model(folder+"/arena.glb")
	add_child(model)
	for part in model.find_children("*","MeshInstance3D",true,false):
		var kind: String = part.mesh.surface_get_material(0).resource_name
		part.material_override = finish(kind)
		if kind in ["Light","Waterfall","Arc"]:
			part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var body := StaticBody3D.new()
	add_child(body)
	var omitted := PackedInt32Array(flight.omit)
	for i in layout.shapes.size():
		if i in omitted: continue
		var shape: Dictionary = layout.shapes[i]
		var hit := CollisionShape3D.new()
		var b: Array = shape.basis
		hit.transform = Transform3D(Basis(xyz(b),xyz(b.slice(3)),xyz(b.slice(6))),xyz(shape.at))
		if shape.has("box"):
			var slab := BoxShape3D.new()
			slab.size = xyz(shape.box)
			hit.shape = slab
		elif shape.has("round"):
			var pipe := CylinderShape3D.new()
			pipe.radius = shape.tube[0]
			pipe.height = shape.tube[2]
			hit.shape = pipe
		else:
			var rock := CylinderMesh.new()
			rock.bottom_radius = shape.tube[0]
			rock.top_radius = shape.tube[1]
			rock.height = shape.tube[2]
			rock.radial_segments = int(shape.tube[3])
			rock.rings = 0
			hit.shape = rock.create_convex_shape()
		body.add_child(hit)
	for deck in flight.decks:
		var size := xyz(deck.size)
		box(body,xyz(deck.at)-Vector3.UP*size.y*.5,size)
	for block in flight.blocks:
		box(body,xyz(block.at),xyz(block.size))
	for bridge in flight.bridges:
		var a := xyz(bridge[0])
		var b := xyz(bridge[1])
		var forward := a.direction_to(b)
		var across := Vector3.UP.cross(forward).normalized()
		var up := forward.cross(across)
		box(body,(a+b)*.5-up*1.5,Vector3(bridge[2],3,a.distance_to(b)),Basis(across,up,forward))
	illuminate(id)

func box(body: StaticBody3D, center: Vector3, size: Vector3, axes := Basis.IDENTITY):
	var hit := CollisionShape3D.new()
	var slab := BoxShape3D.new()
	slab.size = size
	hit.shape = slab
	hit.transform = Transform3D(axes,center)
	body.add_child(hit)

func lamp(at: Vector3, tint: String, power: float, radius: float):
	var bulb := OmniLight3D.new()
	bulb.position = at
	bulb.light_color = Color(tint)
	bulb.light_energy = power
	bulb.omni_range = radius
	bulb.omni_attenuation = 1.25
	add_child(bulb)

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

func illuminate(id: int):
	var palette: Array = LIGHT[id]
	var sky := ShaderMaterial.new()
	sky.shader = preload("horizon.gdshader")
	sky.set_shader_parameter("panorama",scan("sky"))
	sky.set_shader_parameter("zenith",Color(palette[0]))
	sky.set_shader_parameter("horizon",Color(palette[1]))
	sky.set_shader_parameter("climate",id)
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(palette[2])
	env.ambient_light_energy = .45 if id not in [8,9] else .36
	env.fog_enabled = true
	env.fog_density = minf(.00064,palette[7]*.46)
	env.fog_light_color = Color(palette[1])
	env.fog_sky_affect = .045
	env.glow_enabled = true
	env.glow_intensity = .57
	env.glow_bloom = .06
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_white = 4.
	world.environment = env
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.light_color = Color(palette[3])
	sun.rotation_degrees = Vector3(palette[4],palette[5],0)
	sun.light_energy = palette[6] * (.8 if id in [0,1,2,7,8] else 1.)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 420.
	sun.directional_shadow_blend_splits = true
	add_child(sun)
	if id in [6,7,9]:
		precipitation(id==7)
	match id:
		0: lamp(Vector3(0,31,4),"39b4ff",3.,23.)
		2:
			var bank := MeshInstance3D.new()
			var plane := PlaneMesh.new()
			plane.size = Vector2(9800,9800)
			plane.subdivide_depth = 112
			plane.subdivide_width = 112
			bank.mesh = plane
			bank.position.y = -1540
			var mist := ShaderMaterial.new()
			mist.shader = preload("clouds.gdshader")
			mist.set_shader_parameter("panorama",scan("sky"))
			bank.material_override = mist
			bank.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(bank)
		5:
			for level in range(8): lamp(Vector3(0,90+195*level,0),"177eff",4.,185.)
		9:
			for side in [-1,1]:
				for z in range(-140,141,70):
					lamp(Vector3(side*22,62,z),"29deff" if z*side < 0 else "ff2498",4.,52.)
