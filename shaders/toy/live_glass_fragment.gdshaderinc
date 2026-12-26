// Glass, bubbles and beams of light (shared by live_glass.gdshader and live_glass_studio.gdshader).
void fragment() {
	mediump vec3 N = normalize(v_n.xyz);
	int p = int(v_t.z + 0.5);
#ifdef STUDIO
	mediump vec3 c = film_eye(v_lit(v_c.rgb, N, gloss(v_t.x), v_c.a, 1.0, 1.0));
#else
	mediump vec3 c = film_eye(v_lit(v_c.rgb, N, gloss(v_t.x), v_c.a, v_low(), dot(N, k_sun) < -0.12 ? 0.0 : still_at(v_a.xyz)));
#endif
	mediump float nv = max(dot(N, v_v.xyz), 0.0), f1 = 1.0 - nv, A = clamp(v_t.y + f1 * f1 * f1 * 0.75 * (1.0 - min(v_c.a, 1.0)), 0.0, 1.0);
	if (p == 7) { mediump float f = 1.0 - clamp(v_l.z / 3.6, 0.0, 1.0); A = v_t.y * f * f * smoothstep(0.0, 0.5, nv); }
	ALBEDO = to_screen(c * A);
	ALPHA = A;
}
