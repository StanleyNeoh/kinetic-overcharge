shader_type spatial;

uniform vec4 tint : source_color;
global uniform int surface_detail;
uniform bool painted = false;
uniform sampler2D aggregate : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D bumps : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
varying vec2 slab;

void vertex() {
	// Project the mould joints in metres so short and tall blocks share a scale.
	vec3 axis = abs(NORMAL);
	if (UV2.x >= 1.) axis = vec3(UV2.x - 1., UV2.y, 2. - UV2.x - UV2.y);
	slab = (axis.x * VERTEX.zy + axis.y * VERTEX.xz + axis.z * VERTEX.xy) / 4.0;
}

void fragment() {
	vec2 tile = painted ? slab * vec2(1.25, 2.5) : slab;
	vec2 cell = floor(tile);
	vec2 edge = abs(fract(tile) - 0.5);
	float distance_to_joint = 0.5 - max(edge.x, edge.y);
	float pixel = max(fwidth(tile.x), fwidth(tile.y));
	float joint = (1.0 - smoothstep(0.0, 0.008 + pixel, distance_to_joint))
		* 0.008 / (0.008 + pixel);
	float shade = fract(dot(cell, vec2(0.39, 0.67)));
	// Recessed form ties and a bevel on the sunward lip of each panel.
	vec2 offset = edge - vec2(0.45);
	float tie = 1.0 - smoothstep(0.005, 0.009 + pixel, length(offset));
	tie *= 0.009 / (0.009 + pixel);
	float lip = (1.0 - smoothstep(0.0, 0.004 + pixel, abs(distance_to_joint - 0.011)))
		* 0.004 / (0.004 + pixel);
	vec2 projected = slab * 1.37;
	float stone = surface_detail > 0 ? texture(aggregate, projected).r : .5;
	ALBEDO = tint.rgb * (0.74 + 0.24 * stone + 0.072 * shade - 0.29 * joint - 0.37 * tie + 0.13 * lip);
	NORMAL_MAP = surface_detail == 2 ? texture(bumps, projected).rgb : vec3(.5,.5,1.);
	NORMAL_MAP_DEPTH = painted ? .16 : .54;
	SPECULAR = painted ? .48 : .18;
	METALLIC = painted ? .31 : 0.;
	ROUGHNESS = (painted ? .24 : .58) + .34 * (surface_detail == 2 ? texture(grain, projected).r : .5);
}
