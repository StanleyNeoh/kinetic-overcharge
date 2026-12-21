extends RefCounted

const RENDER_DISTANCES := [250,500,1000,2000,3300]

# Each row lists the menu indices for Low, Balanced, High and Ultra.
const PRESETS := ["Low","Balanced","High","Ultra","Custom"]
const QUALITY := {
	"scale":[2,1,0,0],
	"msaa":[0,0,1,3],
	"detail":[0,1,2,2],
	"filtering":[0,1,3,4],
	"decor":[0,2,2,2],
	"distance":[1,2,3,4],
	"lights":[0,1,2,2],
	"shadows":[0,1,1,2],
	"reflections":[0,0,1,2],
	"glow":[0,0,0,1],
	"fog":[0,0,1,1],
	"weather":[0,0,2,2],
	"clouds":[0,0,1,1],
	"smoke":[0,1,2,3],
	"water":[0,1,1,1],
}

# Keep the 1 km sightline on the web. Spend fewer pixels on the world,
# leaving text and the crosshair at the viewport resolution.
const WEB_BALANCED := {"scale":2,"detail":0,"decor":0,"lights":0,"shadows":0,"smoke":0,"water":0}

static func preset_value(key: String, index: int, web: bool) -> int:
	var value: int = QUALITY[key][index]
	if not web: return value
	if index == 1: return WEB_BALANCED.get(key,value)
	return mini(value,1) if key == "reflections" else value

class Profile:
	signal changed
	signal decor_range(distance: float)
	signal polish
	signal matte
	signal textured
	signal basic
	signal detailed
	signal simple
	signal refract
	signal opaque
	var values := {}

	func _init():
		for key in QUALITY: values[key] = QUALITY[key][1]

	func detail_distance() -> float:
		return [80.,200.,0.][values.decor]

	func apply(next: Dictionary):
		if values == next: return
		var previous := values
		values = next
		if previous.decor != values.decor: decor_range.emit(detail_distance())
		if previous.detail != values.detail:
			RenderingServer.global_shader_parameter_set("surface_detail",values.detail)
			if values.detail: textured.emit()
			else: basic.emit()
			if values.detail == 2:
				detailed.emit()
				polish.emit()
			else:
				simple.emit()
				matte.emit()
		if previous.water != values.water:
			if values.water: refract.emit()
			else: opaque.emit()
		RenderingServer.global_shader_parameter_set("smoke_steps",[0,5,10,16][values.smoke])
		changed.emit()

static var profile := Profile.new()

# Connect directly to the resource so freeing a map or suit also disconnects it.
static func surface(mat: StandardMaterial3D):
	mat.normal_enabled = profile.values.detail == 2
	profile.detailed.connect(mat.set.bind("normal_enabled",true))
	profile.simple.connect(mat.set.bind("normal_enabled",false))

static func finish(mat: StandardMaterial3D, texture: Texture2D):
	surface(mat)
	if profile.values.detail == 2: mat.roughness_texture = texture
	profile.polish.connect(mat.set.bind("roughness_texture",texture))
	profile.matte.connect(mat.set.bind("roughness_texture",null))

static func terrain(mat: StandardMaterial3D):
	surface(mat)
	var texture := mat.albedo_texture
	if not texture: return
	profile.textured.connect(mat.set.bind("albedo_texture",texture))
	profile.basic.connect(mat.set.bind("albedo_texture",null))
	if not profile.values.detail: mat.albedo_texture = null
