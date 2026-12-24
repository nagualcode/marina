// The many small things that stand still in a place, already bent, turned and coloured (tools/art_baker/lean.py): hundreds
// of them in a single drawing, and next to nothing left to work out for each point.
//   VERTEX, NORMAL: where they are; COLOR: colour (square root of its light), shine
//   CUSTOM0: light of its own / 2, pattern / 15, how see-through, how much the wind takes it
//   CUSTOM1: where on its own mould, how it is turned; CUSTOM2: its measures, one over its size (only what has a pattern)
#include "res://shaders/toy/light.gdshaderinc"

varying highp vec3 v_w;
varying highp vec3 v_n;
varying flat vec4 v_c;       // colour, light of its own
varying flat vec2 v_m;       // shine, how see-through
varying flat float v_shadow; // are we taking the picture of the shadows?
#ifdef SKIN
varying flat float v_p;      // pattern
varying highp vec3 v_l;
varying flat highp vec3 v_s;
varying flat vec2 v_r;
#endif

void vertex() {
	highp vec3 w = VERTEX.xzy;
	if (CUSTOM0.w > 0.002) w.xy += breeze(w.xy) * CUSTOM0.w;
	v_w = w;
	v_n = NORMAL.xzy;
	float e = CUSTOM0.x * 2.0, p = floor(CUSTOM0.y * 15.0 + 0.5);
	v_c = vec4(COLOR.rgb * COLOR.rgb, e * e);
	v_m = vec2(COLOR.a, CUSTOM0.z);
	v_shadow = PROJECTION_MATRIX[3][3] > 0.5 ? 1.0 : 0.0;
#ifdef SKIN
	v_p = p;
	v_l = CUSTOM1.xyz;
	v_s = CUSTOM2.xyz;
	v_r = vec2(cos(CUSTOM1.w), sin(CUSTOM1.w)) * CUSTOM2.w;
#endif
	if (v_shadow > 0.5 && p == 9.0) w = vec3(0.0, 0.0, -99.0);     // threads and the like throw no shadow
	VERTEX = (VIEW_MATRIX * vec4(w.xzy, 1.0)).xyz;
	NORMAL = vec3(0.0, 0.0, 1.0);
}
