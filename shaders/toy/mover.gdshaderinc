// Things that are moved as a whole and never change their shape: one mesh for each, melted once (parado.cpp, brinquedo).
//   COLOR: its colour, and how it shines; CUSTOM0: light of its own / 2, pattern / 15, how see-through, how much the wind takes it / 2
//   CUSTOM2: where on its own mould (for wood, leaves...)
#define ALIVE
#include "res://shaders/toy/light.gdshaderinc"
#include "res://shaders/toy/bathe.gdshaderinc"
#ifdef SKIN
#include "res://shaders/toy/pattern.gdshaderinc"
#endif

#ifdef SKIN
varying highp vec3 v_w;
#endif
#if defined(SKIN) || defined(MOULD)
varying highp vec3 v_l;
#endif
varying mediump vec4 v_c;
varying flat mediump vec4 v_m;       // shine, how see-through, pattern, are we taking the picture of the shadows?

void vertex() {
	highp vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xzy;
	if (CUSTOM0.w > 0.004) w.xy += breeze(w.xy) * CUSTOM0.w * 2.0;
	v_m = vec4(COLOR.a, CUSTOM0.z, floor(CUSTOM0.y * 15.0 + 0.5), PROJECTION_MATRIX[3][3] > 0.5 ? 1.0 : 0.0);
	if (v_m.w > 0.5) {
#ifdef MOULD
		w = vec3(0.0, 0.0, -99.0);
#endif
		v_a = vec4((r3_m1 * vec4(w, 1.0)).xyz, 0.0);
	} else {
		highp vec3 n = normalize((mat3(MODEL_MATRIX) * NORMAL).xzy + vec3(0.0, 0.0, 1e-6));
		BATHE(w, n)
#ifdef SKIN
		v_w = w;
#endif
#if defined(SKIN) || defined(MOULD)
		v_l = CUSTOM2.xyz;
#endif
		v_c = vec4(COLOR.rgb * COLOR.rgb, CUSTOM0.x * 2.0);
	}
	VERTEX = (VIEW_MATRIX * vec4(w.xzy, 1.0)).xyz;
	NORMAL = vec3(0.0, 0.0, 1.0);
}
