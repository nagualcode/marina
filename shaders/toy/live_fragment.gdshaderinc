// What somebody drawn afresh looks like once it is known where they are (shared by live.gdshader, live_skin.gdshader…).
void fragment() {
	if (v_shadow > 0.5) {
#ifdef STUDIO
		ALBEDO = to_bytes(pack_depth((s_m * vec4(v_w, 1.0)).z));
#else
		ALBEDO = to_bytes(pack_depth(at_move(v_w).z));
#endif
	} else {
		highp vec3 N = normalize(v_n), Ey = CAMERA_POSITION_WORLD.xzy - v_w, V = Ey * inversesqrt(dot(Ey, Ey));
		vec3 a = v_c.rgb;
		float g = v_m.x, em = v_c.a, cv = 1.0;
#ifdef SKIN
		skin(int(v_m.z + 0.5), a, N, g, em, cv, v_w, v_l, v_s, v_r, V);
		g *= mix(0.5, 1.0, cv);
#endif
		float ao = mix(0.66, 1.0, smoothstep(-0.02, 0.42, v_w.z)) * mix(0.86, 1.0, smoothstep(-1.0, 0.1, N.z)) * mix(0.62, 1.0, cv);
		float sh = 1.0;
#ifdef STUDIO
		if (dot(N, L_SUN) > -0.12) sh = studio_sun(v_w, N);
		ALBEDO = to_screen(film(lit(a, N, v_w, V, g, em, ao, sh)));
#else
		if (dot(N, r3_sun) > -0.12) {
			sh = sun_still(v_w, N);
			if (sh > 0.0) sh = min(sh, sun_move(v_w, N));
			if (sh > 0.01) sh *= clouds(v_w.xy);
		}
		ALBEDO = to_screen(film(haze(lit(a, N, v_w, V, g, em, ao, sh), dot(Ey, r3_view.xyz))));
#endif
	}
}
