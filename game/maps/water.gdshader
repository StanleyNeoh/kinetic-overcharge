shader_type spatial;
render_mode unshaded;
void fragment() {
	float x = UV.x * 6.2831853;
	float t = UV.y * 54.0 - TIME * 3.6;
	float streams = sin(23.0*x + sin(t)) + sin(x*49.0 + t*0.31);
	float foam = smoothstep(1.1,2.0,streams + sin(t)*0.21);
	ALBEDO = mix(vec3(0.085,0.62,0.75),vec3(0.77,1.0,1.0),foam + streams*0.08);
}
