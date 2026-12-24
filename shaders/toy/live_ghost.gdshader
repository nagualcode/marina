shader_type spatial;
render_mode unshaded, skip_vertex_transform, cull_back, shadows_disabled, fog_disabled, depth_draw_never, depth_test_inverted;
stencil_mode read, write, compare_not_equal, 7;
// When Marina walks behind something, a soft shape of her shows through (only when she is well behind it).
#define GHOST
#include "res://shaders/toy/live.gdshaderinc"

void fragment() {
	if (v_shadow > 0.5 || v_w.z < 0.06) discard;
	ALBEDO = vec3(1.0, 0.93, 0.86);
	ALPHA = 0.44;
}
