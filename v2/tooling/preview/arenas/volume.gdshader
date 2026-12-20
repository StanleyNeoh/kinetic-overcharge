shader_type spatial;
render_mode unshaded, fog_disabled, cull_front, depth_draw_never, depth_test_disabled;

// Clip a ray to the ellipsoid and the opaque depth buffer. Geometry is a box
// enclosing the whole volume. Front-face culling also works from inside.
uniform sampler2D opaque_depth : hint_depth_texture, repeat_disable, filter_nearest;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform vec3 origin;
uniform vec3 radii;
uniform vec4 colour : source_color;
uniform vec3 drift;
uniform float density;
varying vec3 ray;

void vertex() {
	ray = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz - CAMERA_POSITION_WORLD;
}
float field(vec3 p) {
	vec3 q = p - TIME*drift;
	float broad = textureLod(grain,q.xz*.47+q.y*.18,3.).r;
	float detail = textureLod(grain,q.xy*.66-q.z*.21+vec2(.4,broad*.2),2.).r;
	return smoothstep(.45,.598,.54*broad+.46*detail);
}
void fragment(){
	vec3 direction = normalize(ray);
	vec3 o=(CAMERA_POSITION_WORLD-origin)/radii;
	vec3 v=direction/radii;
	float a=dot(v,v),b=dot(v,o),c=dot(o,o)-1.;
	float disc=b*b-a*c;
	if (disc<=0.) discard;
	float z=textureLod(opaque_depth,SCREEN_UV,0.).r;
	vec3 ndc = vec3(SCREEN_UV,z)*2.-1.;
	vec4 view = INV_PROJECTION_MATRIX * vec4(ndc,1.);
	float surface=length(view.xyz)/max(view.w,.00001);
	float head=max(0.,(-b-sqrt(disc))/a);
	float tail=min(surface,(-b+sqrt(disc))/a);
	if (tail<=head) discard;
	float step_size=(tail-head)/14.;
	float optical=0.;
	for (int i=0;i<14;i++) {
		vec3 p=o+v*(head+(float(i)+.5)*step_size);
		float radial=max(0.,1.-dot(p,p));
		optical+=radial*(.09+1.28*field(p));
	}
	ALBEDO=colour.rgb*(.89+.18*field(o+v*mix(head,tail,.46)));
	ALPHA=(1.-exp(-optical*density*step_size/length(radii)))*.86;
}
