shader_type spatial;
render_mode unshaded, skip_vertex_transform, cull_back, shadows_disabled, fog_disabled, blend_premul_alpha, depth_draw_never;
#define STILL
#define GRAIN
#define CELLS
#define SKIN
#include "res://shaders/toy/block.gdshaderinc"
#include "res://shaders/toy/pattern.gdshaderinc"

void fragment() {
	if (v_shadow > 0.5) discard;
	highp vec3 N = normalize(v_n), Ey = CAMERA_POSITION_WORLD.xzy - v_w, V = Ey * inversesqrt(dot(Ey, Ey));
	vec3 a = v_c.rgb;
	float g = v_m.x, em = v_c.a, cv = 1.0;
	int p = int(v_p + 0.5);
	if (p != 7) skin(p, a, N, g, em, cv, v_w, v_l, vec4(v_s, 0.0), v_r, V);
	float ao = mix(0.66, 1.0, smoothstep(-0.02, 0.42, v_w.z)) * mix(0.86, 1.0, smoothstep(-1.0, 0.1, N.z));
	float sh = dot(N, r3_sun) > -0.12 ? sun_still(v_w, N) : 1.0;
	vec3 c = film(haze(lit(a, N, v_w, V, g, em, ao, sh), dot(Ey, r3_view.xyz)));
	float nv = max(dot(N, V), 0.0), f1 = 1.0 - nv, A = clamp(v_m.y + f1 * f1 * f1 * 0.75 * (1.0 - min(v_c.a, 1.0)), 0.0, 1.0);
	if (p == 7) { float f = 1.0 - clamp(v_l.z / 3.6, 0.0, 1.0); A = v_m.y * f * f * smoothstep(0.0, 0.5, nv); }
	ALBEDO = to_screen(c * A);
	ALPHA = A;
}
