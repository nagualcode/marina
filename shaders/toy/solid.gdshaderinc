#include "res://shaders/toy/toy.gdshaderinc"
#include "res://shaders/toy/pattern.gdshaderinc"

void fragment() {
	mediump vec3 N = normalize(v_n.xyz), a = v_c.rgb;
	mediump float g = v_r.w, em = v_c.a, cv = 1.0;
	int p = int(v_r.z + 0.5);
	if (p != 0) skin(p, a, N, g, em, cv, v_w, v_l, v_s, v_r.xy, v_v.xyz);
	ALBEDO = film(v_lit(a, N, gloss(g * (0.5 + 0.5 * cv)), em, v_low() * (0.62 + 0.38 * cv), v_sunny(N)));
}
