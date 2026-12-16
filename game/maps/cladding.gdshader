shader_type spatial;
uniform vec4 tint : source_color;
uniform vec4 light : source_color;
uniform int surface;
varying vec2 panel;
varying float roof;

void vertex() {
	vec3 axis = abs(NORMAL);
	panel = axis.x * VERTEX.zy + axis.y * VERTEX.xz + axis.z * VERTEX.xy;
	roof = axis.y;
	if (surface == 3) {
		VERTEX.y += 0.7 * sin(panel.x * .12 + TIME) + sin(panel.y * .08 - TIME);
	}
}

float hash(vec2 p) {
	vec3 q = fract(p.xyx * vec3(.1031,.1099,.13787));
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

void fragment() {
	vec2 p = panel / vec2(3.,4.);
	vec2 edge = abs(fract(p) - .5);
	float fade = 1. - smoothstep(.04,.65,length(fwidth(p)));
	float random = hash(floor(p));
	float window = step(edge.x,.46) * step(edge.y,.32) * fade;
	ALBEDO = tint.rgb;
	ROUGHNESS = .44;
	if (surface == 3) {
		vec2 wave = panel * .49;
		float swell = sin(wave.x + .6 * sin(wave.y) + TIME) + cos(wave.y - TIME);
		float ripples = sin(wave.y * 4. + swell * 5. + TIME);
		ALBEDO *= 1. + swell * .26 + ripples * .14;
		EMISSION = light.rgb * smoothstep(2.44,3.,swell + ripples) * fade;
		NORMAL = normalize(NORMAL + vec3(.13 * swell,0.,ripples * .12));
		ROUGHNESS = .23;
	} else if (surface == 2) {
		float rib = sin(panel.x * 10.);
		ALBEDO *= 1. + .28 * rib * fade;
		if (roof < .5 && abs(UV.y - .5) > .43) ALBEDO *= .54;
	} else if (surface == 4) {
		float v = fract((panel.y + abs(panel.x) * .46 + TIME * 5.) / 6.);
		EMISSION = light.rgb * step(.8,v);
	} else if (roof > .5) {
		ALBEDO *= .84 + fade * (.17 * random - .36 * step(.49,max(edge.x,edge.y)));
		if (surface == 1) {
			float streak = sin(panel.x*.78 + 0.06*sin(panel.y*14.+TIME));
			EMISSION = mix(light.rgb,vec3(.03,.63,1.),streak*.5+.5) * pow(abs(streak),7.) * .13;
			ROUGHNESS = .21;
		}
	} else {
		ALBEDO *= .4 + window * (.5 + random*.48) + (1. - fade) * .5;
		EMISSION = light.rgb * window * smoothstep(.81,1.,random) * .84;
	}
}
