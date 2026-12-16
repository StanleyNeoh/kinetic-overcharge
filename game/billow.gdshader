shader_type spatial;
// The back faces of a unit box cover the entire cloud, even from inside.
// Reconstruct opaque depth in Compatibility's [-1,1] clip space.
render_mode unshaded, cull_front, depth_test_disabled, depth_draw_never, fog_disabled;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
uniform sampler3D field : filter_linear, repeat_enable;
uniform vec3 tint : source_color;
uniform float density;
uniform float drift = 0.035;
uniform bool hostile = false;
varying vec3 local_eye;
varying vec3 back_face;
varying vec3 offset;

void vertex() {
	local_eye = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD,1.0)).xyz;
	back_face = VERTEX;
	offset = fract(MODEL_MATRIX[3].xyz * .013);
}

void fragment() {
	vec3 ray = normalize(back_face-local_eye);
	float centre = -dot(ray,local_eye);
	vec3 closest = local_eye+centre*ray;
	float chord = 1.0-dot(closest,closest);
	if (chord <= 0.0) { discard; }
	float radius = sqrt(chord);
	float enter = max(0.0, centre-radius);
	float z = textureLod(depth_tex, SCREEN_UV, 0.0).r;
	vec4 point = INV_PROJECTION_MATRIX * vec4(vec3(SCREEN_UV,z)*2.0-1.0,1.0);
	float scene = length(point.xyz) / max(point.w,0.000001);
	float scale = length(back_face-local_eye) / max(length(VERTEX),0.00001);
	float exit_t = min(centre+radius, scene*scale);
	if (exit_t <= enter) { discard; }

	// Integrate in normalized ellipsoid space. Stagger samples across pixels
	// to avoid slicing artifacts at grazing angles and along wall contacts.
	float stride = (exit_t-enter) * 0.1;
	float jitter = .23 + .54*fract(52.982 * fract(dot(FRAGCOORD.xy,vec2(.06711,.00584))));
	vec3 p = local_eye + (enter+stride*jitter)*ray;
	vec3 wind = vec3(-.44,-1.,.17)*TIME*drift;
	float opacity = 0.0;
	float light = 0.0;
	for(int i=0; i<10; i++) {
		float noise = textureLod(field, p*.51+offset+wind, 0.).r;
		float fine = textureLod(field, p*1.29+offset-wind*.39, 0.).r;
		float falloff = 1.-dot(p,p);
		float cloud = smoothstep(.02, .35, falloff*.64 + noise*1.55 + fine*.67 - 1.32);
		float absorb = cloud*sqrt(max(falloff,0.));
		// Preserve a dense enemy core irrespective of the user's comfort settings.
		if (hostile) { absorb += smoothstep(.22,.32,falloff)*.68; }
		float weight = (1.-opacity)*(1.-exp(-absorb*stride*density));
		light += weight * (.04 + .52*p.y + 1.51*noise + .51*fine);
		opacity += weight;
		p += ray*stride;
	}
	ALBEDO = tint * max(.31,light / max(opacity,.0001));
	ALPHA = opacity;
}
