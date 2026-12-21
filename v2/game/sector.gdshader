shader_type spatial;
render_mode unshaded;

uniform vec4 accent : source_color;
uniform bool twin;

// A cut corner and one or two oblique white strokes echo the mast skyline.
void fragment() {
	vec2 p = UV - 0.5;
	p.x += p.y * 0.34;
	float x = twin ? abs(abs(p.x) - 0.135) : abs(p.x);
	vec3 ink = vec3(0.045, 0.065, 0.115);
	if (p.x > 0.45 || p.x < -0.45) {
		ink = accent.rgb;
	}
	if (x < 0.083 && abs(p.y) < 0.34) {
		ink = vec3(1.0);
	}
	ALBEDO = ink;
}
