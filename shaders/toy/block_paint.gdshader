shader_type spatial;
render_mode unshaded, skip_vertex_transform, cull_back, shadows_disabled, fog_disabled;
// What is plain and stands still. How each paint looks is on a chart (nativo/src/tintas.cpp), for each way it may face, once
// in the shade and once in the sun: all that is left for a dot is how much sun gets there.
//   VERTEX, NORMAL: where it is; COLOR: what the lamps add (square root of half of it), how much of the shade that gathers near the ground
//   CUSTOM0: where its paint is on the chart (2) and how many dots across, in sixteens; how much the wind takes it (square root) / 2
#define STILL
#define MOVES
#define GRAIN
#define LIT
#include "res://shaders/toy/light.gdshaderinc"
#include "res://shaders/toy/bathe.gdshaderinc"
uniform mediump sampler2D paints : filter_linear, repeat_disable;
varying highp vec4 v_c;              // on the chart: in the shade (2), how much further across in the sun; how far into the haze
varying mediump float v_low;         // how much gets lost near the ground
#ifdef LAMPS
varying mediump vec3 v_lamp;
#endif

void vertex() {
	highp vec3 w = VERTEX.xzy;
	mediump vec3 n = NORMAL.xzy;
	if (CUSTOM0.w > 0.002) w.xy += breeze(w.xy) * (CUSTOM0.w * CUSTOM0.w * 4.0);
	highp vec4 t = r3_env;
	v_a = vec4(at_still(w + n * 0.035) - vec3(0.0, 0.0, 0.0012), w.x * 0.021 + t.z * 0.006);
	v_b = vec4(at_soft(w), w.y * 0.021 + t.z * 0.0025, 0.0);
	// the half of a ball that the camera sees, laid flat
	highp vec3 f = vec3((n.x - n.y) * 0.70710678, dot(n, vec3(-0.44194174, -0.44194174, 0.78062475)), dot(n, TO_EYE)), q = floor(CUSTOM0.xyz * 255.0 + 0.5) * 16.0;
	highp vec2 one = 1.0 / vec2(textureSize(paints, 0));
	v_c = vec4((q.xy + q.z * 0.5 + f.xy * (0.5 * (q.z - 1.0) / max(1.0 + f.z, length(f.xy)))) * one, q.z * one.x, min((dot(CAMERA_POSITION_WORLD.xzy - w, TO_EYE) - t.x) * k_far, k_haze.w));
	v_low = COLOR.a * 0.4;
#ifdef LAMPS
	v_lamp = COLOR.rgb * COLOR.rgb * 2.0;
#endif
	VERTEX = (VIEW_MATRIX * vec4(w.xzy, 1.0)).xyz;
	NORMAL = vec3(0.0, 0.0, 1.0);
}

void fragment() {
	mediump float s = v_sunlight();
	mediump vec4 c;
	if (s > 0.996) c = textureLod(paints, vec2(v_c.x + v_c.z, v_c.y), 0.0);
	else {
		c = textureLod(paints, v_c.xy, 0.0);
		if (s > 0.004) c += (textureLod(paints, vec2(v_c.x + v_c.z, v_c.y), 0.0) - c) * (s * (1.33 - 0.33 * s));       // (the eye sees half of the sun as more than half)
	}
	mediump vec3 y = c.rgb - c.rgb * (c.a * v_low);
#ifdef LAMPS
	if (v_lamp.r + v_lamp.g + v_lamp.b > 0.004) y = film(unfilm(y) + v_lamp);
#endif
	if (v_c.w > 0.0) y = film(mix(unfilm(y), k_haze.rgb, v_c.w));
	ALBEDO = y;
}
