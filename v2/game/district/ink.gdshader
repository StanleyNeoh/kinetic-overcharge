shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, depth_draw_never, depth_test_disabled;

uniform sampler2D depth : hint_depth_texture, repeat_disable, filter_nearest;
uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear_mipmap;
#include "ink_pass.gdshaderinc"
