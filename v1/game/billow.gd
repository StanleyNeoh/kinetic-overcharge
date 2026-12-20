extends MeshInstance3D

const Catalog = preload("res://arena_catalog.gd")

# A single seamless density field serves all clouds, including moving exhaust.
static var field: NoiseTexture3D
static var bounds: BoxMesh
const TINT = ["bdd8fa","ffdbc6","e5ffff","e2cab6","ffab70",
	"80dcff","baecff","eaf7ff","84daff","e984ef"]

static func noise_field() -> NoiseTexture3D:
	if not field:
		var noise := FastNoiseLite.new()
		noise.frequency = 0.066
		noise.fractal_octaves = 4
		field = NoiseTexture3D.new()
		field.width = 64
		field.height = 64
		field.depth = 64
		field.seamless = true
		field.noise = noise
	return field

func _init():
	if not bounds:
		bounds = BoxMesh.new()
		bounds.size = Vector3.ONE*2
	mesh = bounds
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	material_override = ShaderMaterial.new()
	material_override.shader = preload("res://billow.gdshader")
	preload("res://graphics.gd").profile.changed.connect(update_noise)
	update_noise()

func update_noise():
	if preload("res://graphics.gd").profile.values.smoke:
		material_override.set_shader_parameter("field",noise_field())

func configure(tint: Color, density: float, drift: float, hostile := false, own_smoke := false):
	material_override.set_shader_parameter("tint",tint)
	material_override.set_shader_parameter("density",density)
	material_override.set_shader_parameter("drift",drift)
	material_override.set_shader_parameter("hostile",hostile)
	material_override.set_shader_parameter("own_smoke",own_smoke)
	material_override.render_priority = 10 if hostile else 0

# Origin and half extents of paired banks. Leave the central practice lane clear.
const BANKS = [
	[Vector3(76,4,46), Vector3(60,13,35)],
	[Vector3(125,295,185), Vector3(190,45,146)],
	[Vector3(158,418,198), Vector3(235,83,175)],
	[Vector3(48,4,79), Vector3(49,10,67)],
	[Vector3(95,61,246), Vector3(125,56,146)],
	[Vector3(194,217,40), Vector3(66,38,112)],
	[Vector3(164,15,175), Vector3(196,36,148)],
	[Vector3(99,86,254), Vector3(140,66,141)],
	[Vector3(300,6,0), Vector3(12,25,12)],
	[Vector3(35,15,40), Vector3(29,36,26)]
]

static func atmosphere(parent: Node3D, id: int, muted: bool):
	for old in parent.get_children(): old.queue_free()
	for side in [-1,1]:
		for layer in (1 if id in [Catalog.OVERCHARGE,Catalog.VELOCITY,Catalog.ORBIT] else 2):
			var bank = new()
			parent.add_child(bank)
			var at: Vector3 = BANKS[id][0]
			var extent: Vector3 = BANKS[id][1]
			if layer:
				at = Vector3(92,5,86)
				extent = Vector3(78,16,53)
			bank.position = Vector3(at.x*side,at.y,-at.z*side)
			bank.scale = extent
			var tint := Color("73eaff") if id == Catalog.NEON_DISTRICT and side < 0 else Color(TINT[id])
			bank.configure(tint,0.31 if muted else 0.74,0.061 if id in [Catalog.REACTOR,Catalog.ORBIT,Catalog.NEON_DISTRICT] else 0.022)
			bank.visibility_range_end = extent.length()*4 + 150
