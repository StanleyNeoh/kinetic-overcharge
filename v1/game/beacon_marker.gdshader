shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, depth_draw_never, fog_disabled;

uniform vec4 tint : source_color;
varying float radius;

// Face the camera and keep the outline legible beyond the effective weapon range.
void vertex() {
	vec4 center = PROJECTION_MATRIX * MODELVIEW_MATRIX[3];
	float pixels_per_meter = 0.5 * VIEWPORT_SIZE.y * PROJECTION_MATRIX[1][1] / max(center.w, 0.01);
	radius = max(1.85 * pixels_per_meter, 14.0);
	center.xy += (UV * 2.0 - 1.0) * (radius + 10.0) * 2.0 * center.w / VIEWPORT_SIZE;
	POSITION = center;
}

void fragment() {
	vec2 p = abs(UV * 2.0 - 1.0) * (radius + 10.0);
	float ring = abs(length(p) - radius);
	// Four short sight marks distinguish the core from the field's wire rings.
	float tick = max(min(p.x, p.y), abs(max(p.x, p.y) - radius - 3.0) - 3.0);
	float edge = min(ring, tick);
	ALBEDO = mix(tint.rgb, vec3(0.025, 0.04, 0.09), smoothstep(0.8, 1.6, edge));
	ALPHA = 1.0 - smoothstep(2.2, 3.2, edge);
}
