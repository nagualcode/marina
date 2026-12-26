// The many small things that stand still in a place, already bent, turned and coloured (nativo/src/celas.cpp): hundreds
// of them in a single drawing, and next to nothing left to work out for each point.
//   VERTEX, NORMAL: where they are; COLOR: colour (square root of its light), shine
//   CUSTOM0: light of its own (square root) / 2, pattern / 15, how see-through, how much the wind takes it (square root) / 2
//   CUSTOM1: where on its own mould, how it is turned; CUSTOM2: its measures, one over its size (only what has a pattern)
#include "res://shaders/toy/light.gdshaderinc"
#include "res://shaders/toy/bathe.gdshaderinc"

varying flat mediump vec4 v_c;       // colour, light of its own
#ifdef SKIN
varying highp vec3 v_w;
varying highp vec3 v_l;              // where on its own mould
varying flat highp vec3 v_s;         // its measures
varying flat mediump vec4 v_r;       // how it is turned (2), pattern, shine
#else
varying flat mediump vec4 v_g;       // gloss()
#endif
#ifdef GLASS
varying flat mediump float v_t;      // how see-through
#endif

void vertex() {
	highp vec3 w = VERTEX.xzy;
	mediump vec3 n = NORMAL.xzy;
	if (CUSTOM0.w > 0.002) w.xy += breeze(w.xy) * (CUSTOM0.w * CUSTOM0.w * 4.0);
	BATHE(w, n)
#ifdef SKIN
	w += (CAMERA_POSITION_WORLD.xzy - w) * 0.00012;        // what has a skin lies a hair above a plain thing in the same place
#endif
	mediump float e = CUSTOM0.x * 2.0;
	v_c = vec4(COLOR.rgb * COLOR.rgb, e * e);
#ifdef SKIN
	v_w = w;
	v_l = CUSTOM1.xyz;
	v_s = CUSTOM2.xyz;
	v_r = vec4(vec2(cos(CUSTOM1.w), sin(CUSTOM1.w)) * CUSTOM2.w, floor(CUSTOM0.y * 15.0 + 0.5), COLOR.a);
#else
	v_g = gloss(COLOR.a);
#endif
#ifdef GLASS
	v_t = CUSTOM0.z;
#endif
	VERTEX = (VIEW_MATRIX * vec4(w.xzy, 1.0)).xyz;
	NORMAL = vec3(0.0, 0.0, 1.0);
}
