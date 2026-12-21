extends RefCounted

static func lamp(parent: Node3D, at: Vector3, tint: String, power: float, radius: float):
	var bulb := OmniLight3D.new()
	bulb.position = at
	bulb.light_color = Color(tint)
	bulb.light_energy = power*1.58
	bulb.omni_range = radius
	bulb.omni_attenuation = .54
	bulb.distance_fade_enabled = true
	bulb.distance_fade_begin = radius*3.
	bulb.distance_fade_length = radius
	parent.add_child(bulb)
