shader_type sky;

uniform sampler2D panorama : source_color, repeat_enable, filter_linear_mipmap;
uniform vec4 zenith : source_color;
uniform vec4 horizon : source_color;
uniform int climate;

float hash(vec2 v) {
	vec3 q = fract(v.xyx * vec3(.1031,.1099,.13787));
	q += dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}

void sky() {
	float h = EYEDIR.y;
	vec2 uv = vec2(SKY_COORDS.x+.29, .494 - asin(abs(h))*.305);
	vec3 sample_sky = texture(panorama,uv).rgb;
	float cloud = smoothstep(.45,.97,sample_sky.r);
	vec3 grad = mix(horizon.rgb,zenith.rgb,pow(abs(h),.37));
	COLOR = mix(grad, mix(horizon.rgb,vec3(1.),.74),cloud);
	if (climate == 2 && h < 0.) {
		vec2 bed = EYEDIR.xz/(.56-h);
		vec3 wisps = texture(panorama,vec2(.43,.26)+.24*bed).rgb;
		vec3 billow = texture(panorama,vec2(.83,.27)-.44*bed).rgb;
		float cap = smoothstep(.52,.91,wisps.r*.58+billow.r*.42);
		vec3 bank = mix(vec3(.18,.49,.82),vec3(1.),cap);
		COLOR = mix(COLOR,bank,smoothstep(.04,.4,-h));
	}
	if (climate == 1 || climate == 4) {
		vec3 sun = normalize(vec3(.27,.13,-1.));
		float d = max(dot(EYEDIR,sun),0.);
		COLOR = mix(grad,vec3(1.,.68,.47),cloud*.79);
		COLOR += vec3(1.,.45,.16)*(.69*pow(d,18.)+1.56*pow(d,460.)+1.9*smoothstep(.9993,.9997,d));
	} else if (climate == 6) {
		COLOR = grad * (.42+.72*cloud);
	} else if (climate == 5 || climate == 9) {
		COLOR = grad;
	} else if (climate == 8) {
		vec2 cell = SKY_COORDS*vec2(1400.,700.);
		float star = step(.992,hash(floor(cell)))*(1.-smoothstep(.05,.29,length(fract(cell)-.5)));
		COLOR = grad+star;
		// Atmospheric limb of a gas giant below the transfer station.
		float angle = dot(EYEDIR,normalize(vec3(-.3,-1.,-.27)));
		vec3 mist = texture(panorama,uv*vec2(2.7,3.)+vec2(.32,.13)).rgb;
		vec3 sea = mix(vec3(.018,.16,.45),vec3(.68,.85,1.),smoothstep(.46,.94,mist.r));
		COLOR = mix(COLOR,sea,smoothstep(.495,.5,angle));
		COLOR += vec3(.23,.59,1.)*exp(-abs(angle-.5)*62.)*2.;
	}
}
