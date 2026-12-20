shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, depth_draw_never, depth_test_disabled;

uniform sampler2D depth : hint_depth_texture, repeat_disable, filter_nearest;
uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform float ink_strength : hint_range(0.,1.) = .55;

void vertex() {
	POSITION = vec4(VERTEX.xy, 1., 1.);
}

void fragment() {
	// Perspective depth is proportional to inverse range in the reversed Z buffer.
	vec2 d = 1./VIEWPORT_SIZE;
	float z = max(.00004,texture(depth,SCREEN_UV).r);
	vec4 adjacent = vec4(texture(depth,SCREEN_UV+d*vec2(1.,0.)).r, texture(depth,SCREEN_UV-d*vec2(1.,0.)).r,
		texture(depth,SCREEN_UV+d*vec2(0.,1.)).r, texture(depth,SCREEN_UV-d*vec2(0.,1.)).r);
	float edge = max(max(adjacent.x,adjacent.y),max(adjacent.z,adjacent.w));
	float ink = smoothstep(.023,.15,(edge-z)/z);
	vec3 color = textureLod(screen,SCREEN_UV,0.).rgb;
	vec3 soft = textureLod(screen,SCREEN_UV,2.8).rgb;
	vec3 broad = textureLod(screen,SCREEN_UV,4.3).rgb;
	vec3 glow = max(soft-.7,vec3(0.)) + max(broad-.61,vec3(0.));
	color += (color-soft)*.16;
	color = (color-.4)*1.09+.36;
	float gray = dot(color,vec3(.23,.57,.2));
	color = mix(vec3(gray),color,1.15);
	color = mix(color,vec3(.034,.043,.095),ink_strength*ink);
	color += .21*glow;
	color -= .24*max(vec3(0.),color-.73);
	vec2 q = SCREEN_UV-.5;
	ALBEDO = max(vec3(.004,.007,.017),color*(1.05-.49*dot(q,q)));
	ALPHA = 1.;
}
