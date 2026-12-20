shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, depth_draw_never, depth_test_disabled;

uniform sampler2D depth : hint_depth_texture, repeat_disable, filter_nearest;
uniform vec4 pigment : source_color = vec4(0.082,0.046,0.094,0.91);
uniform float radius_px : hint_range(0.5, 4.0) = 1.8;
uniform float gap_m : hint_range(0.001, 0.20) = 0.016;

void vertex() {
    POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

void fragment() {
    // This study uses an orthographic camera. Reverse Z is linear here.
    vec2 delta = radius_px / VIEWPORT_SIZE;
    float z = texture(depth, SCREEN_UV).r;
    float nearer = max(
        max(texture(depth, SCREEN_UV + vec2(delta.x,0.0)).r,
            texture(depth, SCREEN_UV - vec2(delta.x,0.0)).r),
        max(texture(depth, SCREEN_UV + vec2(0.0,delta.y)).r,
            texture(depth, SCREEN_UV - vec2(0.0,delta.y)).r));
    float dz = (nearer-z) * abs(INV_PROJECTION_MATRIX[2][2]);
    dz *= (CLIP_SPACE_FAR < 0.0) ? 2.0 : 1.0;
    ALBEDO = pigment.rgb;
    ALPHA = pigment.a * smoothstep(gap_m, 2.5*gap_m, dz);
}
