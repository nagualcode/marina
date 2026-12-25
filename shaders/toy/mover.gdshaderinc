// Things that are moved as a whole and never change their shape: one mesh for each, melted once (parado.cpp, brinquedo).
//   COLOR: its colour, and how it shines; CUSTOM0: light of its own / 2, pattern / 15, how see-through, how much the wind takes it / 2
//   CUSTOM2: where on its own mould (for wood, leaves...)
#include "res://shaders/toy/light.gdshaderinc"
#ifdef SKIN
#include "res://shaders/toy/pattern.gdshaderinc"
#endif
global uniform vec4 r3_lod;

uniform vec4 wash : source_color = vec4(0.0);   // a colour laid over it all

varying highp vec3 v_w;
varying highp vec3 v_n;
#if defined(SKIN) || defined(MOULD)
varying highp vec3 v_l;
#endif
varying vec4 v_c;
varying flat vec4 v_m;
varying flat float v_shadow;

void vertex() {
	highp vec3 p = VERTEX.xzy;
	vec3 n = NORMAL.xzy;
	highp vec3 w = (MODEL_MATRIX * vec4(p.xzy, 1.0)).xzy;
	if (CUSTOM0.w > 0.004) w.xy += breeze(w.xy) * CUSTOM0.w * 2.0;
	v_n = normalize((mat3(MODEL_MATRIX) * n.xzy).xzy + vec3(0.0, 0.0, 1e-6));
	v_w = w;
#if defined(SKIN) || defined(MOULD)
	v_l = CUSTOM2.xyz;
#endif
	v_c = vec4(COLOR.rgb * COLOR.rgb, CUSTOM0.x * 2.0);
	v_m = vec4(COLOR.a, CUSTOM0.z, floor(CUSTOM0.y * 15.0 + 0.5), 0.0);
	v_shadow = PROJECTION_MATRIX[3][3] > 0.5 ? 1.0 : 0.0;
	VERTEX = (VIEW_MATRIX * vec4(w.xzy, 1.0)).xyz;
	NORMAL = vec3(0.0, 0.0, 1.0);
}
