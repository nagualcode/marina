// What a thing looks like once it knows where it is (shared by mover.gdshader and mover_skin.gdshader).
void fragment() {
	if (v_m.w > 0.5) {
		ALBEDO = to_bytes(pack_depth(v_a.z));
	} else {
		mediump vec3 N = normalize(v_n.xyz), a = v_c.rgb;
		mediump float g = v_m.x, em = v_c.a, cv = 1.0;
#ifdef SKIN
		int p = int(v_m.z + 0.5);
		if (p != 0) skin(p, a, N, g, em, cv, v_w, v_l, vec4(0.0), vec2(1.0, 0.0), v_v.xyz);
#endif
		ALBEDO = film(v_lit(a, N, gloss(g * (0.5 + 0.5 * cv)), em, v_low() * (0.62 + 0.38 * cv), v_sunny(N)));
	}
}
