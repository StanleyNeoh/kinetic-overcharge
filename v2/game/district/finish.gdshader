shader_type spatial;

uniform sampler2D material_scan : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D clouds : source_color, repeat_enable, filter_linear_mipmap;
uniform int finish;
uniform int climate;
uniform bool motion;

uniform float metres;
varying vec3 world;
varying vec3 face;

void vertex() {
	float clock_time = motion ? TIME : 0.;
	if (finish == 17 && climate==6 && motion) {
		VERTEX.y += 2.4*sin(VERTEX.x*.074+clock_time)+1.7*sin(dot(VERTEX.xz,vec2(.036,.079))-clock_time)+.9*sin(dot(VERTEX.xz,vec2(.13,.09))+clock_time*1.3);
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
	float clock_time = motion ? TIME : 0.;
	vec2 uv = UV / metres;
	vec3 scan = texture(material_scan, uv).rgb;
	float tone = dot(scan,vec3(.26,.58,.16));
	vec3 base = COLOR.rgb;
	if (OUTPUT_IS_SRGB) base = pow(base,vec3(.53));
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
		pigment *= .87 + .17*noise - .57*ink - .55*bolt + .29*line(joint-.036,.009,px);
		if (finish == 0 || finish == 2) {
			ROUGHNESS = .28 + .39*tone;
			METALLIC = .14;
		}
		if (finish == 3) {
			pigment = base * (.58 + tone*1.14 - .23*ink);
			vec2 t=UV/vec2(9.,18.);
			float wheel=abs(abs(fract(t.x)-.5)-.17);
			pigment*=1.-.31*(1.-smoothstep(.012,.09,wheel))*texture(material_scan,uv*.32).r;
			pigment*=.83+.24*variation(floor(t))-.66*line((.5-abs(fract(t.y)-.5))*18.,.068,px);
			ROUGHNESS = .76;
		}
		if (finish == 0 || finish == 1 || finish == 2) {
			float streak = texture(material_scan,uv*vec2(3.7,.32)).r;
			vec2 plate=UV/vec2(9.,6.);
			vec2 d=(.5-abs(fract(plate)-.5))*vec2(9.,6.);
			float shade=variation(floor(plate));
			float cut=line(min(d.x,d.y),.056,px);
			pigment*=.81+shade*.26-.54*cut+.27*line(d.y-.13,.042,px);
			float patches=texture(material_scan,uv*vec2(.53,.16)).r;
			pigment *= .81+.32*smoothstep(.11,.58,patches);
			if(finish==2 && (climate==5 || climate==6) && abs(face.y)>.82){
				// Perforated grating, with distance fade to avoid sparkling.
				vec2 holes=abs(fract(UV*vec2(6.,2.5))-.5);
				float mask=(1.-smoothstep(.25,.38,holes.x))*(1.-smoothstep(.32,.44,holes.y));
				pigment*=1.-.69*mask*(1.-smoothstep(.01,.11,px));
				pigment+=vec3(.08,.06,.04)*line(joint,.04,px);
			}
			float stain = 1.-smoothstep(.19,.48,streak+.28*tone-.22*noise);
			pigment *= mix(vec3(1.),vec3(.75,.7,.66),stain*.72);
		}
		if (finish==4 && climate==2){
			vec2 block=UV*vec2(.19,.35);
			block.x+=.5*mod(floor(block.y),2.);
			float chip=texture(clouds,vec2(uv.x*.054,.21+.05*sin(uv.y*3.))).r;
			vec2 edge=(.5-abs(fract(block)-.5))*vec2(5.26,2.85);
			float crack=line(min(edge.x,edge.y),.035+(1.-chip)*.116,px);
			pigment = base*vec3(.94,.9,.88)*(.62+.34*variation(floor(block))+.31*chip-.58*crack);
			ROUGHNESS=.84;
		} else if (finish == 4 || finish == 5) {
			ROUGHNESS = .14 + .16*tone;
			SPECULAR = .68;
			float ripple = texture(material_scan,uv*.24).r;
			if (finish == 5 && abs(face.y)>.7) {
				float streak = world.x*1.6+sin(world.z*3.)*.16+ripple*2.;
				vec3 light = mix(vec3(.05,.63,1.),vec3(1.,.07,.62),step(0.,sin(world.z*.08)));
				glow = light * (.08+.64*pow(abs(sin(streak)),8.)) * smoothstep(.31,.49,ripple);
				glow+=vec3(1.,.34,.07)*smoothstep(.39,.56,ripple)*(.19+.8*fresnel);
			}
		}
	} else if (finish == 6 || finish == 7) {
		// Sunlit and nocturnal curtain walls, each floor has a different occupancy.
		vec2 tile = UV / vec2(2.4,3.8);
		float room = variation(floor(tile)*vec2(.98,.97));
		float district = variation(floor(tile*vec2(.15,.3)));
		room = mix(room,district,.29);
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
			if(climate==1) {
				float horizon=exp(-abs(reflected.y)*5.);
				float sun=max(0.,dot(reflected,normalize(vec3(.27,.13,-1.))));
				glow+=glass*vec3(1.,.58,.26)*(.38*horizon+1.4*pow(sun,13.)+.72*smoothstep(.63,.91,room));
			}
		} else {
			glow = glass*mix(vec3(.36,.64,1.),warm,step(.86,room))*smoothstep(.68,.96,room)*1.3;
			glow += mix(vec3(.05,.18,.41),vec3(.4,.035,.24),district)*glass*(.25+fresnel);
			glow *= .72+.32*smoothstep(-250.,120.,world.y);
			if(climate==9) glow+=glass*warm*smoothstep(.53,.8,room)*.58;
		}
	} else if (finish == 8) {
		float rib = sin(UV.x*10.);
		pigment *= .89+.21*rib-.26*step(.84,rib);
		pigment *= .82 + .25*tone;
	} else if (finish >= 9 && finish <= 13) {
		float detail = texture(material_scan,uv*.21+vec2(.04,.13)).r;
		float lump=texture(material_scan,uv*.068+vec2(.36,.29)).r;
		float erosion=smoothstep(.34,.55,.45*tone+.33*detail+.22*lump);
		float band = sin(world.y*.47 + 17.*detail + tone*5.);
		pigment = base*(.17+tone*.94+detail*.45);
		if (finish == 9) {
			float slope=world.y*.115+sin(world.x*.034)*.9+sin(world.z*.042)*.8+detail*1.18;
			float layer=variation(vec2(floor(slope),1.));
			float cleft=smoothstep(.56,.95,fract(slope+.05*band));
			pigment *= vec3(1.,.93,.99)*(.43+.59*layer+.48*erosion-.23*cleft);
			pigment+=vec3(.14,.079,.091)*smoothstep(.78,.92,layer);
			if(face.y>.88) {
				vec2 turf=mat2(vec2(.8,.6),vec2(-.6,.8))*world.xz;
				vec3 sand=texture(material_scan,turf*.124+vec2(.31,.1)).rgb;
				float grains=texture(material_scan,world.zx*.386+vec2(.7,.4)).r;
				float powder=smoothstep(.23,.72,tone*.59+detail*.41);
				pigment=base*(.31+.19*powder+.3*grains+.65*sand);
			}
		}
		if (finish == 10) pigment *= .59+.69*erosion;
		if (finish == 11) pigment = base*(.37+1.17*tone)*(.87+.2*detail);
		if (finish == 12) {
			float drift=texture(material_scan,uv*.17+detail*.16).r;
			pigment = base*vec3(.87,.94,1.)*(.61+.37*smoothstep(.56,.73,tone))*(.87+.18*smoothstep(.57,.7,drift));
			float tracks=abs(abs(mod(UV.x+.81,12.)-6.)-1.76);
			pigment*=1.-.14*(1.-smoothstep(.12,.41,tracks))*(.64+mod(floor(UV.y*2.),2.)*.24);
		}
		if (finish == 13) {
			float snow = smoothstep(.61,.88,face.y*.5+(tone-.41)*1.6+(detail-.5)*1.7+.01*band+.42);
			pigment = mix(vec3(.22,.27,.38)*(.34+erosion*1.25),vec3(.91,.96,1.05)*(.72+.38*detail),snow);
		}
		ROUGHNESS = .87;
	} else if (finish == 14) {
		pigment *= .37;
		glow = base*1.65;
		if(climate==8 && base.b>.7 && base.g<.68) glow=vec3(.64,.19,1.15);
	} else if (finish == 15) {
		float plasma = sin(world.y*.32-clock_time*4.+tone*6. + sin(world.x*.4+world.z*.76));
		float arc=sin(atan(face.z,face.x)*2.+world.y*.063+clock_time*1.7+(tone-.5)*.77);
		glow=mix(vec3(.01,.08,.5),vec3(.07,.51,1.65),smoothstep(-.7,.94,plasma));
		glow+=vec3(.45,.87,1.4)*(.6*fresnel+2.1*exp(-18.*abs(arc)));
	} else if (finish == 16) {
		uv = vec2(world.z+world.x*.5,-world.y) / metres;
		float stream = texture(material_scan,vec2(uv.x*1.4,uv.y*.32-clock_time*.27)).r;
		stream+=.62*(texture(material_scan,uv*.47+vec2(.01,-clock_time*.39)).r-.63);
		float spray = sin(dot(world.xz,vec2(3.5,2.3)) + sin(world.y*.28+clock_time*3.7));
		float foam = smoothstep(.58,.75,stream+.018*spray+sin(uv.y*3.-clock_time*3.)*.031);
		pigment = mix(vec3(.12,.63,.84),vec3(.88,.97,1.),foam);
		glow = pigment*(.22+.46*fresnel+.18*foam);
		float spray_mist=1.-smoothstep(-391.,-210.,world.y);
		glow=mix(glow,vec3(.49,.63,.73),spray_mist*.81);
		pigment=mix(pigment,vec3(.63,.84,.95),spray_mist);
	} else if (finish == 17) {
		vec2 water=world.xz*.022;
		float chop=texture(material_scan,water*.83+clock_time*vec2(.036,-.018)).r;
		float swell=texture(material_scan,water.yx*.35+clock_time*vec2(-.021,.017)).r;
		float ripples=texture(material_scan,water*2.04-clock_time*.083).r;
		float wave=sin(world.x*.074+clock_time+sin(world.z*.11))+sin(dot(world.xz,vec2(.036,.079))-clock_time+chop*9.);
		float basin=texture(material_scan,water*.055+clock_time*.008).r;
		float crest=smoothstep(.57,.68,chop*.44+swell*.23+ripples*.17+basin*.16+.029*wave);
		if(COLOR.b>.14 && COLOR.r<.78) crest=mix(crest,.53,.56);
		vec3 deep=mix(vec3(.006,.036,.096),vec3(.035,.16,.24),swell);
		vec3 foam=vec3(.54,.74,.79);
		pigment=mix(deep,foam,crest);
		glow=vec3(.08,.27,.42)*fresnel*(.43+chop)+foam*crest*.69;
		glow+=vec3(.23,.46,.62)*smoothstep(.51,.74,swell*.6+ripples*.4+.024*wave);
		NORMAL=normalize(NORMAL+vec3(chop-.44,.09,ripples-.39)*.49);
		ROUGHNESS=.49;
		SPECULAR=.32;
	}
	if (finish < 14 && !(finish==9 && face.y>.88)) {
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
	// Tinted bounce in shadowed shafts and a cooler underside on large overhangs.
	if(finish<14){
		float grit = texture(material_scan,uv*.083+world.yy*.00015).r;
		pigment *= (.84+.28*grit) * mix(.59,1.,smoothstep(-.9,.21,face.y));
		if(climate==5 || climate==6) {
			float grime=smoothstep(.233,.36,grit+.26*tone);
			float drip=texture(material_scan,uv*vec2(2.29,.09)).r;
			if(climate==6 && finish==2 && abs(face.y)<.57){
				pigment=mix(pigment,vec3(.59,.24,.14),smoothstep(.258,.374,drip+.02*tone)*.81);
			}
			pigment=mix(pigment,pigment*vec3(1.12,.63,.38),grime*.55);
		}
		if(climate==2 && finish==4){
			float moss=texture(material_scan,uv*.25).r*.59+.41*grit;
			float growth=texture(material_scan,uv.yx*.9+vec2(.28,.35)).r;
			float patches=smoothstep(.691,.745,moss*.58+.42*growth);
			float cover=smoothstep(.692,.779,moss*.49+.51*growth+.043*patches*line(joint,.16,px));
			pigment=mix(pigment,vec3(.27,.346,.161)*(.76+.3*noise),cover*.68);
		}
		if(climate==4) {
			pigment*=vec3(.92,.99,1.16);
			if(finish!=9) pigment*=vec3(.56,1.11,1.74);
			glow+=vec3(.051,.079,.157)*(1.-smoothstep(-148.,125.,world.y));
			glow+=vec3(.035,.055,.132)*smoothstep(74.,338.,world.z);
			glow+=vec3(.24,.108,.051)*pow(fresnel,2.)*smoothstep(-121.,155.,world.y);
		}
		if(climate==0 && finish!=3) {
			float dist=distance(world,vec3(-144.,43.,-26.));
			glow+=vec3(.07,.48,.92)*exp(-dist*.026);
		}
		if(climate==8 && abs(face.y)<.87){
			float radius=length(vec2(world.x+9.,world.y-(world.z<0.?67.:3.)));
			float proximity=min(abs(world.z+179.),abs(world.z-211.));
			glow+=vec3(.51,.17,.99)*exp(-.14*abs(radius-65.)-.12*proximity);
		}
		if(climate==5) {
			float radial=length(world.xz+vec2(7.,9.));
			float inner=exp(-radial*.014);
			glow+=vec3(.09,.38,.98)*inner*(.32+max(0.,dot(normalize(-world.xz-vec2(7.,9.)),face.xz)));
			glow+=vec3(.31,.15,.045)*exp(-abs(sin(world.y*.05236)) * 9.)*smoothstep(385.,420.,radial);
		}
	}
	ALBEDO = pigment;
	EMISSION = glow;
}
