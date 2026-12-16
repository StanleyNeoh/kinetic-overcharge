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
	// Recessed form ties and a bevel on the sunward lip of each panel.
	vec2 offset = edge - vec2(0.45);
	float tie = 1.0 - smoothstep(0.005, 0.009 + pixel, length(offset));
	tie *= 0.009 / (0.009 + pixel);
	float lip = (1.0 - smoothstep(0.0, 0.004 + pixel, abs(distance_to_joint - 0.011)))
		* 0.004 / (0.004 + pixel);
	ALBEDO = tint.rgb * (0.81 + 0.072 * shade - 0.29 * joint - 0.37 * tie + 0.13 * lip);
	SPECULAR = 0.18;
	ROUGHNESS = 0.94;
}
