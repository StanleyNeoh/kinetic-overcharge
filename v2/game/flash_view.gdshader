shader_type canvas_item;
render_mode unshaded;

uniform sampler2D still_frame : source_color, filter_linear, repeat_disable;
uniform bool captured;
uniform bool dim;
uniform float opacity;

void fragment() {
	vec3 image = captured ? texture(still_frame, UV).rgb : vec3(0.35);
	float luminance = dot(image, vec3(0.2126, 0.7152, 0.0722));
	vec3 imprint = mix(vec3(luminance), image, 0.26);
	vec3 tint = dim ? vec3(0.13, 0.16, 0.21) : vec3(0.95, 0.93, 0.87);
	// The frozen image only comes through as sight returns.
	COLOR = vec4(mix(imprint, tint, opacity), opacity);
}
