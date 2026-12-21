shader_type sky;

uniform sampler2D panorama : source_color, repeat_enable, filter_linear_mipmap;
uniform vec4 zenith : source_color;
uniform vec4 horizon : source_color;
uniform int climate;
uniform sampler2D planet : repeat_enable, filter_linear_mipmap;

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
	vec3 grad = mix(horizon.rgb,zenith.rgb,pow(max(0.,h),.54));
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
		float puff=texture(panorama,vec2(uv.x+.37,.14+.24*abs(h))).r;
		COLOR = mix(vec3(.047,.071,.114),vec3(.46,.53,.62),smoothstep(.34,.94, sample_sky.r*.69+.46*puff))+.13*grad;
		COLOR*=.66+.44*(1.-h);
	} else if (climate == 5 || climate == 9) {
		COLOR = grad;
	} else if (climate == 8) {
		vec2 cell = SKY_COORDS*vec2(1400.,700.);
		float star = step(.992,hash(floor(cell)))*(1.-smoothstep(.05,.29,length(fract(cell)-.5)));
		COLOR = grad+star+vec3(.08,.12,.21)*cloud;
		// Atmospheric limb of a gas giant below the transfer station.
		float angle = dot(EYEDIR,normalize(vec3(-.3,-1.,-.27)));
		// Project the near hemisphere onto a seamless, repeating land texture.
		vec3 axis=normalize(vec3(-.3,-1.,-.27));
		vec3 radius=EYEDIR*(angle-sqrt(max(angle*angle-.25,0.)))-axis;
		vec2 uvp=radius.xz*1.3;
		float shore=texture(planet,uvp*.71).r;
		float p=texture(planet,uvp*2.+.16*shore).r;
		float q=texture(planet,uvp*9.+.044*p).r;
		float cap=smoothstep(.49,.58,p*.49+q*.32+shore*.19);
		vec3 deep=mix(vec3(.015,.085,.48),vec3(.06,.24,.68),shore);
		vec3 sea = mix(deep,vec3(.85,.94,1.),cap);
		sea+=.18*smoothstep(.49,.64,q);
		sea*=.74+.57*smoothstep(-.7,.44,radius.z);
		COLOR = mix(COLOR,sea,smoothstep(.495,.5,angle));
		COLOR += vec3(.23,.59,1.)*exp(-abs(angle-.5)*62.)*2.;
	}
	if(climate==0 || climate==2 || climate==3 || climate==7) {
		float sun=max(0.,dot(EYEDIR,normalize(vec3(-.68,.8,-.52))));
		COLOR+=vec3(1.,.86,.68)*(.34*pow(sun,18.)+pow(sun,460.));
		COLOR=mix(COLOR,sample_sky*vec3(.89,1.,1.1),.21);
	}
	if(h<0. && climate!=8 && climate!=2) {
		vec3 under=vec3(.19,.32,.50);
		if(climate==1) under=vec3(.32,.22,.43);
		if(climate==4) under=vec3(.28,.11,.12);
		if(climate==5 || climate==6) under=vec3(.013,.03,.085);
		if(climate==7) under=vec3(.58,.71,.86);
		if(climate==9) under=vec3(.12,.033,.23);
		vec2 q=EYEDIR.xz/(.42-h);
		vec3 banks=texture(panorama,q*.23+vec2(.23,.31)).rgb;
		COLOR=mix(COLOR,under*(.68+.63*banks),smoothstep(.0,.34,-h));
	}
}
