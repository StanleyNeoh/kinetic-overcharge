shader_type spatial;
uniform vec4 tint : source_color;
uniform vec4 light : source_color;
global uniform int surface_detail;
uniform int surface;
uniform sampler2D brushing : hint_normal, repeat_enable, filter_linear_mipmap;
varying vec2 panel;
varying float roof;

void vertex() {
	vec3 axis = abs(NORMAL);
	if (UV2.x >= 1.) axis = vec3(UV2.x - 1., UV2.y, 2. - UV2.x - UV2.y);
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
	if (surface != 3 && surface_detail == 2) {
		NORMAL_MAP = texture(brushing,panel*.32).rgb;
		NORMAL_MAP_DEPTH = .23;
	}
	if (surface == 3) {
		vec2 wave = panel * .21;
		float tide = sin(dot(wave,vec2(.28,.57)) + TIME*.56);
		float swell = sin(dot(wave,vec2(.53,.9)) + tide + TIME) + cos(dot(wave,vec2(-.6,.33)) - TIME*.8);
		vec2 ripples = surface_detail == 2 ? texture(brushing, panel*.027 + vec2(.013,.026)*TIME).rg - .5 : vec2(0.);
		ALBEDO *= .74 + swell*.09 + tide*.11;
		EMISSION = light.rgb * smoothstep(2.4,3.,swell + tide) * .12;
		NORMAL = normalize(NORMAL + vec3(.04*swell,0.,.05*tide) + vec3(ripples,0.)*.54);
		ROUGHNESS = .33;
		SPECULAR = .68;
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
