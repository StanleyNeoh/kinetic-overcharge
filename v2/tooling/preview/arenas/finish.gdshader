shader_type spatial;

uniform sampler2D material_scan : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D clouds : source_color, repeat_enable, filter_linear_mipmap;
uniform int finish;
uniform float metres;
varying vec3 world;
varying vec3 face;

void vertex() {
	if (finish == 17) {
		VERTEX.y += 1.6*sin(VERTEX.x*.096+TIME)+1.1*sin(dot(VERTEX.xz,vec2(.073,.12))-TIME);
	}
	world = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz;
	face = MODEL_NORMAL_MATRIX * NORMAL;
}

float variation(vec2 p) {
	vec3 n = fract(p.xyx * vec3(.1031,.1099,.13787));
	n += dot(n, n.yzx + 33.33);
	return fract((n.x+n.y)*n.z);
}

float line(float d, float width, float pixel) {
	return (1. - smoothstep(width,width+pixel,abs(d))) * width / (width+pixel*.45);
}

void fragment() {
	vec2 uv = UV / metres;
	vec3 scan = texture(material_scan, uv).rgb;
	float tone = dot(scan,vec3(.26,.58,.16));
	vec3 base = COLOR.rgb;
	if (OUTPUT_IS_SRGB) base = pow(base,vec3(.45455));
	float px = max(.0001,length(fwidth(UV))*.5);
	float fresnel = pow(1.-max(0.,dot(NORMAL,VIEW)),4.);
	vec2 panel = UV/vec2(3.,1.5);
	vec2 seam = abs(fract(panel)-.5);
	float joint = min((.5-seam.x)*3.,(.5-seam.y)*1.5);
	float noise = variation(floor(panel));
	vec3 pigment = base*(.67+.65*tone);
	vec3 glow = vec3(0.);
	ROUGHNESS = .61;
	SPECULAR = .24;
	if (finish <= 5) {
		// Paired shadow and sunward key line, seams, sunk rivets and chipped paint.
		float ink = line(joint,.017,px);
		float bolt = line(length((seam-vec2(.47,.44))*vec2(3.,1.5)),.029,px);
		pigment *= .95 + .11*noise - .57*ink - .55*bolt + .29*line(joint-.036,.009,px);
		if (finish == 0 || finish == 2) {
			ROUGHNESS = .28 + .39*tone;
			METALLIC = .14;
		}
		if (finish == 3) {
			pigment = base * (.55 + tone*1.2 - .23*ink);
			ROUGHNESS = .76;
		}
		if (finish == 0 || finish == 1 || finish == 2) {
			float streak = texture(material_scan,uv*vec2(3.7,.32)).r;
			float stain = 1.-smoothstep(.19,.48,streak+.28*tone-.22*noise);
			pigment *= mix(vec3(1.),vec3(.75,.7,.66),stain*.72);
		}
		if (finish == 4 || finish == 5) {
			ROUGHNESS = .14 + .16*tone;
			SPECULAR = .68;
			float ripple = texture(material_scan,uv*.24).r;
			if (finish == 5 && abs(face.y)>.7) {
				float streak = world.x*1.6+sin(world.z*3.)*.16+ripple*2.;
				vec3 light = mix(vec3(.05,.63,1.),vec3(1.,.07,.62),step(0.,sin(world.z*.08)));
				glow = light * (.09+.64*pow(abs(sin(streak)),8.)) * smoothstep(.21,.56,ripple);
			}
		}
	} else if (finish == 6 || finish == 7) {
		// Sunlit and nocturnal curtain walls, each floor has a different occupancy.
		vec2 tile = UV / vec2(2.4,3.8);
		float room = variation(floor(tile));
		vec2 edge = abs(fract(tile)-.5);
		float glass = (1.-smoothstep(.428,.47,edge.x))*(1.-smoothstep(.34,.39,edge.y));
		glass = mix(glass,.65,smoothstep(.22,1.,px));
		vec3 reflected = reflect(normalize(world-CAMERA_POSITION_WORLD),face);
		vec2 sky_uv = vec2(atan(reflected.z,reflected.x)/TAU,.48-abs(reflected.y)*.3);
		vec3 sky = texture(clouds,sky_uv).rgb;
		pigment = base*(.25+glass*(.33+.57*room));
		ROUGHNESS = .18;
		vec3 warm = vec3(1.,.71,.38);
		if (finish == 6) {
			glow = glass*(sky*vec3(.35,.24,.34)+warm*smoothstep(.85,.95,room)*.47);
		} else {
			glow = glass*mix(vec3(.36,.64,1.),warm,step(.86,room))*smoothstep(.68,.96,room)*1.3;
			glow += vec3(.27,.04,.28)*glass*(.2+fresnel);
		}
	} else if (finish == 8) {
		float rib = sin(UV.x*10.);
		pigment *= .89+.21*rib-.26*step(.84,rib);
	} else if (finish >= 9 && finish <= 13) {
		float detail = texture(material_scan,uv*.21+vec2(.04,.13)).r;
		float band = sin(world.y*.47 + 17.*detail + tone*5.);
		pigment = base*(.24+tone*1.14+detail*.54);
		if (finish == 9) pigment *= vec3(1.,.95,.96)*(.84+.15*smoothstep(-.6,.5,band));
		if (finish == 10) pigment *= .85+.24*smoothstep(.28,.62,tone);
		if (finish == 11) pigment = base*(.37+1.17*tone)*(.87+.2*detail);
		if (finish == 12) pigment = base*(.52+.62*tone);
		if (finish == 13) {
			float snow = smoothstep(.63,.89,face.y*.59+tone*.82+detail*.4+.042*band);
			pigment = mix(vec3(.25,.27,.38)*(.52+tone),vec3(.91,.96,1.05)*(.73+.52*tone),snow);
		}
		ROUGHNESS = .87;
	} else if (finish == 14) {
		pigment *= .37;
		glow = base*1.68;
	} else if (finish == 15) {
		float plasma = sin(world.y*.32-TIME*4.+tone*6. + sin(world.x*.4+world.z*.76));
		glow = mix(vec3(.03,.26,1.),vec3(.49,1.2,2.2),smoothstep(.32,.91,plasma))+.6*fresnel;
	} else if (finish == 16) {
		float stream = texture(material_scan,vec2(uv.x*1.9,uv.y*.22-TIME*.23)).r;
		float spray = sin(dot(world.xz,vec2(3.5,2.3)) + sin(world.y*.28+TIME*3.7));
		float foam = smoothstep(.63,.84,stream+.065*spray+sin(uv.y*8.-TIME*3.)*.06);
		pigment = mix(vec3(.01,.46,.75),vec3(.77,.97,1.),foam);
		glow = pigment*(.22+.46*fresnel+.18*foam);
	} else if (finish == 17) {
		float chop = texture(material_scan,uv*1.5+TIME*vec2(.056,.031)).r;
		float wave = sin(world.x*.096+TIME)+sin(dot(world.xz,vec2(.073,.12))-TIME);
		float crest = smoothstep(1.8,2.4,wave+chop*.96+tone*.48);
		pigment = mix(base*(.39+chop+.4*wave),vec3(.73,.95,1.),crest);
		glow = vec3(.16,.37,.55)*fresnel*(chop+tone);
		NORMAL = normalize(NORMAL+vec3(chop-.5,.14*wave,tone-.5));
		ROUGHNESS = .19;
		SPECULAR = .68;
	}
	if (finish < 14) {
		// Shallow relief from the scanned luminance at one pixel per sample.
		vec3 u = dFdx(VERTEX);
		vec3 v = dFdy(VERTEX);
		vec3 a = cross(v,NORMAL);
		vec3 b = cross(NORMAL,u);
		float det = dot(u,a);
		float relief = (finish >= 9 ? .31 : .021) * (1.-smoothstep(.05,1.9,px));
		vec3 slope = dFdx(tone)*a + dFdy(tone)*b;
		NORMAL = normalize(NORMAL - sign(det)*relief*slope/max(abs(det),.00001));
	}
	ALBEDO = pigment;
	EMISSION = glow;
}
