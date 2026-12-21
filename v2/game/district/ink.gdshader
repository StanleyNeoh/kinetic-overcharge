shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, depth_draw_never, depth_test_disabled;

uniform sampler2D depth : hint_depth_texture, repeat_disable, filter_nearest;
uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform bool use_occlusion;
uniform bool use_bloom;
uniform bool use_ink;
uniform bool use_reflections;
uniform float reflectivity;
uniform float ink_strength : hint_range(0.,1.) = .55;

void vertex() {
	POSITION = vec4(VERTEX.xy, 1., 1.);
}

// View-space reflection trace for wet concourses. Limit the trace to
// upward-facing fragments and fade the hit as it leaves the viewport.
vec3 mirror(vec3 color, vec2 uv, float z, mat4 inv_proj, mat4 proj, vec3 up) {
	vec4 view=inv_proj*vec4(vec3(uv,z)*2.-1.,1.);
	vec3 p=view.xyz/view.w;
	vec3 normal=normalize(cross(dFdx(p),dFdy(p)));
	float plane=abs(dot(normal,up));
	vec3 view_dir=normalize(p);
	float slope=-dot(view_dir,up);
	if (plane<.956 || slope<=.014 || p.z < -170.) return color;
	vec3 ray=reflect(view_dir,up);
	float stride=.26+abs(p.z)*.044;
	float dist=stride;
	for(int i=0;i<26;i++){
		vec4 clip=proj*vec4(p+ray*dist,1.);
		vec3 coord=clip.xyz/clip.w*.5+.5;
		if(clip.w<=.0 || min(coord.x,coord.y)<.0 || max(coord.x,coord.y)>1.) break;
		float sample_depth=textureLod(depth,coord.xy,0.).r;
		float delta=sample_depth-coord.z;
		if(delta>0. && delta<max(.00003,coord.z*stride*2.5/clip.w)){
			vec2 edge=smoothstep(vec2(.0),vec2(.12),min(coord.xy,1.-coord.xy));
			float strength=reflectivity*edge.x*edge.y*pow(1.-slope,1.5);
			vec3 hit=textureLod(screen,coord.xy,1.68).rgb;
			return mix(color,hit,strength);
		}
		stride*=1.162;
		dist+=stride;
	}
	return color;
}

void fragment() {
	// Perspective depth is proportional to inverse range in the reversed Z buffer.
	vec2 d = 1./VIEWPORT_SIZE;
	float z = max(.00004,texture(depth,SCREEN_UV).r);
	vec4 adjacent = vec4(texture(depth,SCREEN_UV+d*vec2(1.,0.)).r, texture(depth,SCREEN_UV-d*vec2(1.,0.)).r,
		texture(depth,SCREEN_UV+d*vec2(0.,1.)).r, texture(depth,SCREEN_UV-d*vec2(0.,1.)).r);
	float edge = max(max(adjacent.x,adjacent.y),max(adjacent.z,adjacent.w));
	float ink = use_ink ? smoothstep(.023,.15,(edge-z)/z) : 0.;
	vec3 color = textureLod(screen,SCREEN_UV,0.).rgb;
	if(use_reflections && reflectivity>.0){
		color=mirror(color,SCREEN_UV,z,INV_PROJECTION_MATRIX,PROJECTION_MATRIX,VIEW_MATRIX[1].xyz);
	}
	vec3 glow=vec3(0.);
	if(use_bloom) {
		vec3 soft = textureLod(screen,SCREEN_UV,2.8).rgb;
		vec3 broad = textureLod(screen,SCREEN_UV,4.6).rgb;
		float peak=max(max(soft.r,soft.g),soft.b);
		float spread=max(max(broad.r,broad.g),broad.b);
		glow = soft*smoothstep(.61,.97,peak)*.42 + broad*smoothstep(.44,.96,spread)*.29;
		glow += max(soft-.44,vec3(0.))*.63;
		color += (color-soft)*.11;
	}
	if(use_occlusion && z>.0001){
		float shade=0.;
		float radius=clamp(z*9000.,3.,18.);
		for(int j=0;j<6;j++){
			float theta = float(j)*.5235988;
			vec2 offset=vec2(cos(theta),sin(theta))*d*radius*(.4+.6*mod(float(j),2.));
			float l=texture(depth,SCREEN_UV+offset).r;
			float r=texture(depth,SCREEN_UV-offset).r;
			float curvature=max(0.,l+r-2.*z)/z;
			shade+=smoothstep(.007,.095,curvature)*(1.-smoothstep(.22,.6,curvature));
		}
		color*=1.-shade*.080;
	}
	color = (color-.4)*1.06+.39;
	float gray = dot(color,vec3(.23,.57,.2));
	color = mix(vec3(gray),color,1.09);
	color = mix(color,vec3(.034,.043,.095),ink_strength*ink);
	color += .82*glow*(1.-smoothstep(.32,.89,gray)*.91);
	color -= .24*max(vec3(0.),color-.73);
	vec2 q = SCREEN_UV-.5;
	ALBEDO = max(vec3(.004,.007,.017),color*(1.04-.38*dot(q,q)));
	ALPHA = 1.;
}
