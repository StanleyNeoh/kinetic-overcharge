shader_type spatial;
render_mode unshaded, depth_test_disabled, depth_draw_never, cull_disabled, fog_disabled;
uniform sampler2D depth : hint_depth_texture, repeat_disable, filter_nearest;
uniform float amount;
uniform sampler3D field : filter_linear, repeat_enable;
void vertex(){
	POSITION = vec4(VERTEX.xy,1.0,1.0);
}
void fragment(){
	float z = textureLod(depth, SCREEN_UV, 0.0).r;
	vec4 p = INV_PROJECTION_MATRIX * vec4(vec3(SCREEN_UV, z)*2.0-1.0, 1.0);
	float distance_m = length(p.xyz)/max(p.w,0.0001);
	// Camera rotation reveals different eddies, even under full blindness.
	vec3 dir = mat3(INV_VIEW_MATRIX)*normalize(p.xyz);
	vec3 uvw = dir*.31+vec3(.021,-.052,.012)*TIME;
	float cloud = textureLod(field,uvw,0.).r*.7+textureLod(field,uvw*2.5,0.).r*.3;
	ALBEDO = mix(vec3(.12,.13,.21),vec3(.35,.38,.56),smoothstep(.18,.8,cloud));
	ALPHA = mix(.30,1.,smoothstep(2.3,4.,distance_m))*amount;
}
