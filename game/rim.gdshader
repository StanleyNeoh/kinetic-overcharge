shader_type spatial;
render_mode unshaded, depth_test_disabled, depth_draw_never;
uniform vec4 team : source_color;
uniform bool frozen;
uniform float opacity = 1.0;
void fragment(){
	float rim = 1.0 - abs(dot(normalize(NORMAL), normalize(VIEW)));
	if (rim < 0.66 || (frozen && mod(FRAGCOORD.y, 11.0) < 4.0)) discard;
	ALBEDO = frozen ? vec3(0.92,0.88,1.0) : team.rgb;
	ALPHA = 0.49 * opacity;
}
