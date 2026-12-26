// (shared by block.gdshader, block_skin.gdshader and block_walls.gdshader)
void fragment() {
	mediump vec3 N = normalize(v_n.xyz);
#ifndef SKIN
	mediump float sh = v_sunny(N);
#endif
	mediump vec3 a = v_c.rgb;
	mediump float em = v_c.a, ao = v_low();
#ifdef SKIN
	mediump float g = v_r.w, cv = 1.0;
	skin(int(v_r.z + 0.5), a, N, g, em, cv, v_w, v_l, vec4(v_s, 0.0), v_r.xy, v_v.xyz);
	mediump vec4 G = gloss(g * (0.5 + 0.5 * cv));
	ao *= 0.62 + 0.38 * cv;
	mediump float sh = v_sunny(N);
#else
	mediump vec4 G = v_g;
#endif
	ALBEDO = film(v_lit(a, N, G, em, ao, sh));
}
