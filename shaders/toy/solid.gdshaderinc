#include "res://shaders/toy/toy.gdshaderinc"
#include "res://shaders/toy/pattern.gdshaderinc"

void fragment() {
	if (v_shadow > 0.5) {
		ALBEDO = to_bytes(pack_depth(at_still(v_w).z));
	} else {
		highp vec3 N = normalize(v_n), Ey = CAMERA_POSITION_WORLD.xzy - v_w, V = Ey * inversesqrt(dot(Ey, Ey));
		vec3 a = v_c.rgb;
		float g = v_m.x, em = v_c.a, cv;
		skin(int(v_m.z + 0.5), a, N, g, em, cv, v_w, v_l, v_s, v_r, V);
		float ao = mix(0.66, 1.0, smoothstep(-0.02, 0.42, v_w.z)) * mix(0.86, 1.0, smoothstep(-1.0, 0.1, N.z)) * mix(0.62, 1.0, cv);
		g *= mix(0.5, 1.0, cv);
		float sh = 1.0;
		if (dot(N, r3_sun) > -0.12) {
			sh = sun_still(v_w, N);
			if (sh > 0.0) sh = min(sh, sun_move(v_w, N));
			if (sh > 0.01) sh *= clouds(v_w.xy);
		}
		vec3 c = lit(a, N, v_w, V, g, em, ao, sh);
		ALBEDO = to_screen(film(haze(c, dot(Ey, r3_view.xyz))));
	}
}
