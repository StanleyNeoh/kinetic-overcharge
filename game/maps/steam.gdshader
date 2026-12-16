shader_type spatial;
render_mode unshaded, cull_disabled;
void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	MODELVIEW_MATRIX *= mat4(vec4(length(MODEL_MATRIX[0].xyz),0.,0.,0.),
		vec4(0.,length(MODEL_MATRIX[1].xyz),0.,0.),vec4(0.,0.,1.,0.),vec4(0.,0.,0.,1.));
}
void fragment() {
	ALBEDO = vec3(0.68,0.84,1.0);
	ALPHA = 0.25 * (1.0 - smoothstep(0.03,0.5,length(UV-0.5)));
}
