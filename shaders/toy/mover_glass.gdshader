shader_type spatial;
render_mode unshaded, skip_vertex_transform, cull_back, shadows_disabled, fog_disabled, blend_premul_alpha, depth_draw_never;
#define STILL
#define GRAIN
#define MOULD
#include "res://shaders/toy/mover.gdshaderinc"

void fragment() {
	mediump vec3 N = normalize(v_n.xyz);
	int p = int(v_m.z + 0.5);
	mediump vec3 c = film_eye(v_lit(v_c.rgb, N, gloss(v_m.x), v_c.a, v_low(), dot(N, k_sun) < -0.12 ? 0.0 : still_at(v_a.xyz)));
	mediump float nv = max(dot(N, v_v.xyz), 0.0), f1 = 1.0 - nv, A = clamp(v_m.y + f1 * f1 * f1 * 0.75 * (1.0 - min(v_c.a, 1.0)), 0.0, 1.0);
	if (p == 7) { mediump float f = 1.0 - clamp(v_l.z / 3.6, 0.0, 1.0); A = v_m.y * f * f * smoothstep(0.0, 0.5, nv); }
	ALBEDO = to_screen(c * A);
	ALPHA = A;
}
