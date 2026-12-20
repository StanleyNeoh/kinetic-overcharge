shader_type spatial;
uniform sampler2D scene : hint_screen_texture, filter_linear, repeat_disable;
void fragment() {
	float x = UV.x * 6.2831853;
	float t = UV.y * 54.0 - TIME * 3.6;
	float streams = sin(23.0*x + sin(t)) + sin(x*49.0 + t*0.31);
	float foam = smoothstep(1.1,2.0,streams + sin(t)*0.21);
	vec2 offset = vec2(streams, sin(t)) * .003;
	vec3 behind = texture(scene, clamp(SCREEN_UV + offset, vec2(.001), vec2(.999))).rgb;
	float rim = pow(1. - clamp(dot(NORMAL, VIEW), 0., 1.), 3.);
	vec3 tint = mix(vec3(.07,.48,.64), vec3(.76,.95,1.), foam);
	ALBEDO = tint;
	EMISSION = mix(behind * vec3(.47,.77,.86),tint,.54 + .38 * rim);
	ROUGHNESS = .16 + .35 * foam;
	SPECULAR = .72;
}
