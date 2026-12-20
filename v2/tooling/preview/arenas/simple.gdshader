shader_type spatial;
uniform int finish;
uniform bool motion;
void vertex() {
	if(motion && finish==17) {
		VERTEX.y+=1.4*sin(VERTEX.x*.13+TIME)+.9*sin(VERTEX.z*.09-TIME);
	}
}
void fragment(){
	vec3 tint=COLOR.rgb;
	if(OUTPUT_IS_SRGB) tint=pow(tint,vec3(.66));
	ALBEDO=tint;
	ROUGHNESS=.83;
	if(finish==14 || finish==15) EMISSION=tint*1.3;
	if(finish==7) EMISSION=tint*.19;
	if(finish==16 || finish==17) {
		ALBEDO=mix(tint,vec3(.06,.36,.54),.35);
		ROUGHNESS=.38;
	}
}
