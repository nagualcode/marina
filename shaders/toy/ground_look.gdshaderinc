// The ground as it lies on its sheet (ground_sheet, scripts/art/carpet.gd), already lit; what is missing is what moves: the
// shadows of whoever walks, the clouds, and the haze that gathers far from the camera.
#define SOFT
#define GRAIN
#include "res://shaders/toy/light.gdshaderinc"
uniform mediump sampler2D sheet : filter_linear, repeat_enable;
uniform highp vec2 roll = vec2(0.1);     // how many sheets to a tile, across and towards the camera
uniform mediump vec3 dusk;               // how much of its light the ground loses where no sun gets,
uniform mediump vec3 warm;               // and how much less the lighter grounds do
varying highp vec4 v_a;                  // where it lies in the sheet, and in the picture of the soft shadows
varying highp vec3 v_c;                  // in the clouds; how far into the haze
#ifdef CUT
uniform mediump sampler2D f0 : filter_linear, repeat_disable;   // land, wide land, water, path
uniform highp vec4 frame;
varying highp vec2 v_u;
#endif

void vertex() {
	highp vec3 w = VERTEX.xzy;
	highp vec4 t = r3_env;
	v_a = vec4(vec2(w.x - w.y, w.x + w.y) * 0.70710678 * roll, at_soft(w));
	v_c = vec3(w.xy * 0.021 + t.z * vec2(0.006, 0.0025), (dot(CAMERA_POSITION_WORLD.xzy - w, TO_EYE) - t.x) * k_far);
#ifdef CUT
	v_u = (w.xy - frame.xy) * frame.zw;
#endif
}

void fragment() {
#ifdef CUT
	mediump vec4 f = textureLod(f0, v_u, 0.0);
	if (f.r < 0.6 || f.b > 0.42) discard;
#endif
	mediump vec4 c = textureLod(sheet, v_a.xy, 0.0);
	mediump vec3 q = c.rgb * c.rgb * BRIGHTEST;
	mediump float s = c.a;
	if (s > 0.004) s = min(s, soft_at(v_a.zw));
	s = clouds(s, v_c.xy);
	q -= q * (dusk - warm * q) * (c.a - s);
	ALBEDO = film(mix(q, k_haze.rgb, clamp(v_c.z, 0.0, k_haze.w)));
}
