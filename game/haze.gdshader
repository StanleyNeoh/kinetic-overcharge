shader_type spatial;
render_mode unshaded, depth_test_disabled, depth_draw_never, cull_disabled, fog_disabled;
uniform sampler2D depth : hint_depth_texture, repeat_disable, filter_nearest;
uniform float amount;
void vertex(){
	POSITION = vec4(VERTEX.xy,1.0,1.0);
}
void fragment(){
	float z = textureLod(depth, SCREEN_UV, 0.0).r;
	vec4 p = INV_PROJECTION_MATRIX * vec4(vec3(SCREEN_UV, z)*2.0-1.0, 1.0);
	float distance_m = length(p.xyz)/max(p.w,0.0001);
	ALBEDO = vec3(0.22,0.24,0.37);
	ALPHA = smoothstep(1.7,7.0,distance_m)*amount;
}
