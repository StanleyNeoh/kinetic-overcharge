shader_type spatial;
render_mode unshaded, cull_front, depth_draw_never;

// Expand the back faces by a few screen pixels. Scene depth still hides covered parts.
void vertex() {
	vec4 clip = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	vec2 direction = (MODELVIEW_MATRIX * vec4(VERTEX, 0.0)).xy;
	float width = clamp(VIEWPORT_SIZE.y / 360.0, 1.6, 3.5);
	clip.xy += direction / max(length(direction), 0.00001) * (2.0 * width / VIEWPORT_SIZE) * clip.w;
	POSITION = clip;
}

void fragment() {
	ALBEDO = vec3(1.0, 0.012, 0.035);
}
