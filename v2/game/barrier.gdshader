shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;

uniform vec4 tint : source_color;
uniform float stability;
varying vec3 shell;

void vertex() {
	shell = VERTEX;
}

// Hexagonal cells fade at the crown and at distances where they would alias.
float lattice(vec2 p) {
	const vec2 spacing = vec2(1.0, 1.73205);
	vec2 a = mod(p, spacing) - 0.5 * spacing;
	vec2 b = mod(p + 0.5 * spacing, spacing) - 0.5 * spacing;
	vec2 q = abs(dot(a, a) < dot(b, b) ? a : b);
	float edge = max(q.x, dot(q, vec2(0.5, 0.866025)));
	float width = max(0.006, fwidth(edge));
	return smoothstep(0.49 - width, 0.49 + width, edge) * (1.0 - smoothstep(0.07, 0.25, width));
}

void fragment() {
	// SphereMesh closes its hemisphere with a disk. Leave the floor clear.
	if (shell.y < 0.001) { discard; }
	vec3 n = normalize(shell);
	float angle = atan(n.z, n.x) / TAU + 0.5;
	float height = n.y;
	float rim = pow(1.0 - abs(dot(NORMAL, VIEW)), 3.0);
	float cells = lattice(vec2(angle * 32.0, height * 5.1)) * (1.0 - smoothstep(0.72, 0.99, height));
	float foot = 1.0 - smoothstep(0.008, 0.015, height);
	float halo = exp(-height * 13.0);
	// Repeat a segmented health gauge around the base so it reads from any side.
	float arc = fract(angle * 8.0);
	float bar = (1.0 - smoothstep(0.008, 0.012, abs(height - 0.051)))
			* step(0.055, arc) * step(arc, 0.945) * step(0.12, fract(arc * 10.0));
	float lit = bar * step(arc, 0.055 + 0.89 * stability);
	float strength = FRONT_FACING ? 1.0 : 0.52;
	float shine = max(foot, max(lit, rim));
	ALBEDO = mix(tint.rgb, vec3(0.92, 0.99, 1.0), shine * 0.62);
	ALPHA = min(1.0, strength * (0.065 + 0.25 * cells + 0.52 * rim + 0.28 * halo)
			+ foot * 0.8 + bar * 0.16 + lit * 0.65);
}
