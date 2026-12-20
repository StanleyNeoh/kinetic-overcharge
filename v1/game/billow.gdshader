shader_type spatial;
// The back faces of a unit box cover the entire cloud, even from inside.
// Reconstruct opaque depth in Compatibility's [-1,1] clip space.
render_mode unshaded, cull_front, depth_test_disabled, depth_draw_never, fog_disabled;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
uniform sampler3D field : filter_linear, repeat_enable;
uniform vec3 tint : source_color;
global uniform int smoke_steps;
uniform float density;
uniform float drift = 0.035;
uniform bool hostile = false;
uniform bool own_smoke = false;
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
	float stride = (exit_t-enter) / float(max(1,smoke_steps));
	float jitter = .23 + .54*fract(52.982 * fract(dot(FRAGCOORD.xy,vec2(.06711,.00584))));
	vec3 p = local_eye + (enter+stride*jitter)*ray;
	vec3 wind = vec3(-.44,-1.,.17)*TIME*drift;
	float opacity = 0.0;
	float light = 0.0;
	// Simple uses an analytic veil without sampling the 3D noise field.
	if (smoke_steps == 0) {
		opacity = 1.-exp(-density*stride*.46*chord);
		light = opacity*.94;
	}
	for(int i=0; i<smoke_steps; i++) {
		float noise = textureLod(field, p*.51+offset+wind, 0.).r;
		float fine = smoke_steps > 5 ? textureLod(field, p*1.29+offset-wind*.39, 0.).r : .5;
		float falloff = 1.-dot(p,p);
		float cloud = smoothstep(.02, .35, falloff*.64 + noise*1.55 + fine*.67 - 1.32);
		float absorb = cloud*sqrt(max(falloff,0.));
		// Preserve a dense enemy core irrespective of the user's comfort settings.
		if (hostile) { absorb += smoothstep(.22,.32,falloff)*.68; }
		if (own_smoke) {
			// Keep wisps along the boundary even in gaps in the noise field.
			absorb += smoothstep(.01,.25,falloff)*(.10+.14*noise);
		}
		float weight = (1.-opacity)*(1.-exp(-absorb*stride*density));
		light += weight * (.04 + .52*p.y + 1.51*noise + .51*fine);
		opacity += weight;
		p += ray*stride;
	}
	ALBEDO = tint * max(.31,light / max(opacity,.0001));
	// The visual fringe is 1.17 times the gameplay radius.
	float nearest = clamp(centre,enter,exit_t);
	float core = length(local_eye+nearest*ray);
	const float boundary = 1.0 / 1.17;
	ALPHA = hostile ? max(opacity,1.-smoothstep(boundary,boundary+.02,core)) : opacity;
	if (hostile && length(local_eye) < boundary) {
		// Keep nearby floor and wall motion visible even under overlapping clouds.
		ALPHA *= smoothstep(3.0, 4.0, scene);
	}
	if (own_smoke) {
		float inside = 1.-smoothstep(.76,1.,length(local_eye));
		float peripheral = smoothstep(.12,.60,length(SCREEN_UV-.5));
		float veil = mix(.48,.23+.19*peripheral,inside);
		ALPHA = opacity*veil;
	}
	if (own_smoke || hostile) {
		// The nearest point traces the silhouette and the near ground contact.
		// From within, only the owner can see the far ground contact.
		float contact = length(local_eye+exit_t*ray);
		float edge = abs(core-boundary);
		float rim = centre > 0.0 ? 1.-smoothstep(.003,.014,edge) : 0.;
		if (own_smoke) {
			float ground = abs(contact-boundary);
			float width = clamp(fwidth(contact),.008,.042);
			rim = max(rim,1.-smoothstep(width*.4,width*1.5,ground));
		}
		float fringe = smoothstep(boundary,boundary+.065,core);
		vec3 accent = own_smoke ? vec3(.78,.64,1.) : vec3(.64,.56,.94);
		ALBEDO = mix(ALBEDO,accent,rim*.88);
		ALPHA = max(ALPHA*(1.-fringe*.91),rim*.91);
	}
}
