shader_type spatial;
render_mode unshaded, skip_vertex_transform, cull_back, shadows_disabled, fog_disabled;
// Any ordinary mesh in the same soft plastic: raised letters, toys put together by a script.
#include "res://shaders/toy/light.gdshaderinc"

uniform vec4 color : source_color = vec4(1.0);
uniform float shine = 0.4;
uniform float glow = 0.0;
uniform vec4 wash : source_color = vec4(0.0);
varying highp vec3 v_w;
varying highp vec3 v_n;
varying flat float v_shadow;

void vertex() {
	v_w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xzy;
	v_n = (MODEL_NORMAL_MATRIX * NORMAL).xzy;
	v_shadow = PROJECTION_MATRIX[3][3] > 0.5 ? 1.0 : 0.0;
	VERTEX = (VIEW_MATRIX * vec4(v_w.xzy, 1.0)).xyz;
	NORMAL = vec3(0.0, 0.0, 1.0);
}

void fragment() {
	if (v_shadow > 0.5) {
		ALBEDO = to_bytes(pack_depth(at_move(v_w).z));
	} else {
		highp vec3 N = normalize(v_n), Ey = CAMERA_POSITION_WORLD.xzy - v_w, V = Ey * inversesqrt(dot(Ey, Ey));
		float ao = mix(0.66, 1.0, smoothstep(-0.02, 0.42, v_w.z)) * mix(0.86, 1.0, smoothstep(-1.0, 0.1, N.z));
		float sh = 1.0;
		if (dot(N, r3_sun) > -0.12) {
			sh = sun_still(v_w, N);
			if (sh > 0.0) sh = min(sh, sun_move(v_w, N));
			if (sh > 0.01) sh *= clouds(v_w.xy);
		}
		vec3 c = film(haze(lit(pow(color.rgb, vec3(2.2)), N, v_w, V, shine, glow, ao, sh), dot(Ey, r3_view.xyz)));
		ALBEDO = to_screen(mix(c, wash.rgb, wash.a));
	}
}
