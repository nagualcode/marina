// The ground as it lies on its sheet (ground_sheet, scripts/art/carpet.gd), just as the eye sees it; what is missing is what
// moves: the shadows of whoever walks, the clouds, and the haze that gathers far from the camera.
#define SOFT
#include "res://shaders/toy/light.gdshaderinc"
uniform mediump sampler2D sheet : filter_linear, repeat_enable;     // its colour; how much sun gets there
uniform highp vec2 roll = vec2(0.1);     // how many sheets to a tile, across and towards the camera
uniform mediump vec3 dim[6];             // how much a colour loses in the shade: by how light it is (0, 1, 2), and more when there is more of it (3, 4, 5)
varying highp vec4 v_a;                  // where it lies in the sheet, and in the picture of what moves and of the clouds
varying highp float v_far;               // how far into the haze
#ifdef CUT
uniform mediump sampler2D f0 : filter_linear, repeat_disable;   // land, wide land, water, path
uniform highp vec4 frame;
varying highp vec2 v_u;
#endif

void vertex() {
	highp vec3 w = VERTEX.xzy;
	v_a = vec4(vec2(w.x - w.y, w.x + w.y) * 0.70710678 * roll, at_soft(w));
	v_far = min((dot(CAMERA_POSITION_WORLD.xzy - w, TO_EYE) - r3_env.x) * k_far, k_haze.w);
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
	mediump vec3 y = c.rgb;
	mediump float d = c.a - veiled(c.a, v_a.zw);
	if (d > 0.002) y -= y * (((dim[2] + dim[5] * d) * y + dim[1] + dim[4] * d) * y + dim[0] + dim[3] * d) * d;
	if (v_far > 0.0) y = film(mix(unfilm(y), k_haze.rgb, v_far));
	ALBEDO = y;
}
