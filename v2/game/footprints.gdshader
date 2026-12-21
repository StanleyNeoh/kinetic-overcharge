shader_type canvas_item;
render_mode unshaded;

uniform float altitude;

void vertex() {
	// Collapse all four corners of floors outside the original altitude band.
	if (UV.y < altitude - 45.0 || UV.x > altitude + 55.0) {
		VERTEX = vec2(0.0);
	}
	vec3 tint = UV.y >= altitude ? vec3(59., 75., 97.) : vec3(38., 54., 74.);
	COLOR = vec4(tint / 255., 1.);
}
