shader_type spatial;
render_mode unshaded, skip_vertex_transform, cull_back, shadows_disabled, fog_disabled, blend_premul_alpha, depth_draw_never;
// Glass, bubbles and beams of light in front of the photographer's lamps.
#define STUDIO
#define MOULD
#include "res://shaders/toy/mover.gdshaderinc"

void fragment() {
	if (v_shadow > 0.5) discard;
	highp vec3 N = normalize(v_n), Ey = CAMERA_POSITION_WORLD.xzy - v_w, V = Ey * inversesqrt(dot(Ey, Ey));
	int p = int(v_m.z + 0.5);
	vec3 c = film(lit(v_c.rgb, N, v_w, V, v_m.x, v_c.a, 1.0, 1.0));
	float nv = max(dot(N, V), 0.0), f1 = 1.0 - nv, A = clamp(v_m.y + f1 * f1 * f1 * 0.75 * (1.0 - min(v_c.a, 1.0)), 0.0, 1.0);
	if (p == 7) { float f = 1.0 - clamp(v_l.z / 3.6, 0.0, 1.0); A = v_m.y * f * f * smoothstep(0.0, 0.5, nv); }
	ALBEDO = to_screen(c * A);
	ALPHA = A;
}
