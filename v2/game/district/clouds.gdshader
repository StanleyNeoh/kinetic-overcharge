shader_type spatial;
render_mode unshaded, shadows_disabled;
uniform sampler2D panorama : source_color, repeat_enable, filter_linear_mipmap;
uniform bool motion;
varying vec2 field;

void vertex() {
	// Keep the cloud surface level with its collider on every preset.
	field = (MODEL_MATRIX * vec4(VERTEX, 1.)).xz*.003;
}

void fragment() {
	vec2 p = field + (motion ? TIME : 0.)*vec2(.001,-.003);
	float large = texture(panorama,.25+.16*p).r;
	float detail = texture(panorama,.23+.22*sin(p.yx*2.)).r;
	float crest = texture(panorama,.28+.19*sin(p*.92+detail*.33)).r;
	float vapour = large*.28+detail*.27+crest*.45;
	vec3 tint = mix(vec3(.25,.49,.82),vec3(.7,.86,1.),smoothstep(.42,.73,vapour));
	ALBEDO = mix(tint,vec3(1.),smoothstep(.72,.87,vapour));
}
