shader_type spatial;
render_mode unshaded, depth_test_disabled, depth_draw_never;
uniform vec4 team : source_color;
uniform bool frozen;
uniform bool enemy;
uniform float opacity = 1.0;
void vertex() {
	if (enemy) {
		VERTEX *= 1.06;
	}
}
void fragment(){
	float rim = 1.0 - abs(dot(normalize(NORMAL), normalize(VIEW)));
	if (frozen && mod(FRAGCOORD.y, 11.0) < 4.0) discard;
	if (enemy) {
		float edge = smoothstep(0.18, 0.48, rim);
		vec3 glow = frozen ? vec3(0.92,0.88,1.0) : vec3(1.0,0.55,0.025);
		ALBEDO = mix(vec3(0.12,0.035,0.01), glow, edge);
		ALPHA = mix(0.22,0.96,edge) * (opacity * (2.0 - opacity));
	} else {
		if (rim < 0.66) discard;
		ALBEDO = frozen ? vec3(0.92,0.88,1.0) : team.rgb;
		ALPHA = 0.49 * opacity;
	}
}
