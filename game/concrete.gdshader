shader_type spatial;

uniform vec4 tint : source_color;
varying vec2 slab;

void vertex() {
	// Project the mould joints in metres so short and tall blocks share a scale.
	vec3 axis = abs(NORMAL);
	slab = (axis.x * VERTEX.zy + axis.y * VERTEX.xz + axis.z * VERTEX.xy) / 4.0;
}

void fragment() {
	vec2 cell = floor(slab);
	vec2 edge = abs(fract(slab) - 0.5);
	float distance_to_joint = 0.5 - max(edge.x, edge.y);
	float pixel = max(fwidth(slab.x), fwidth(slab.y));
	float joint = (1.0 - smoothstep(0.0, 0.008 + pixel, distance_to_joint))
		* 0.008 / (0.008 + pixel);
	float shade = fract(dot(cell, vec2(0.39, 0.67)));
	ALBEDO = tint.rgb * (0.87 + 0.055 * shade - 0.22 * joint);
	ROUGHNESS = 0.94;
}
