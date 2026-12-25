shader_type spatial;
render_mode unshaded, skip_vertex_transform, cull_back, shadows_disabled, fog_disabled;
// What is plain and stands still. How each paint looks is on a chart (nativo/src/tintas.cpp), for each way it may face, once
// in the shade and once in the sun: all that is left for a dot is how much sun gets there.
//   VERTEX, NORMAL: where it is; COLOR: what the lamps add (square root of half of it), how much of the shade that gathers near the ground
//   CUSTOM0: where its paint is on the chart (2) and how many dots across, in sixteens; how much the wind takes it (square root) / 2
#define STILL
#define MOVES
#define LIT
#include "res://shaders/toy/light.gdshaderinc"
#include "res://shaders/toy/bathe.gdshaderinc"
uniform mediump sampler2D paints : filter_linear, repeat_disable;
varying highp vec3 v_c;              // on the chart: in the shade (2), how much further across in the sun
varying mediump float v_low;         // how much gets lost near the ground
#ifdef LAMPS
varying mediump vec3 v_lamp;
#endif
#ifdef FAR                           // (the haze of a city, that gathers over all that is far: what it makes of a tone y is v_p0 + y * (v_p1 + y * v_p2))
varying mediump vec3 v_p0;
varying mediump vec3 v_p1;
varying mediump vec3 v_p2;
#endif

void vertex() {
	highp vec3 w = VERTEX.xzy;
	mediump vec3 n = NORMAL.xzy;
	if (CUSTOM0.w > 0.002) w.xy += breeze(w.xy) * (CUSTOM0.w * CUSTOM0.w * 4.0);
	v_a = vec4(at_still(w + n * 0.035), min((dot(CAMERA_POSITION_WORLD.xzy - w, TO_EYE) - r3_env.x) * k_far, k_haze.w));
	v_b = vec4(at_soft(w), 0.0, 0.0);
	// the half of a ball that the camera sees, laid flat
	highp vec3 f = vec3((n.x - n.y) * 0.70710678, dot(n, vec3(-0.44194174, -0.44194174, 0.78062475)), dot(n, TO_EYE)), q = floor(CUSTOM0.xyz * 255.0 + 0.5) * 16.0;
	highp vec2 one = 1.0 / vec2(textureSize(paints, 0));
	v_c = vec3((q.xy + q.z * 0.5 + f.xy * (0.5 * (q.z - 1.0) / max(1.0 + f.z, length(f.xy)))) * one, q.z * one.x);
	v_low = COLOR.a * 0.4;
#ifdef LAMPS
	v_lamp = COLOR.rgb * COLOR.rgb * 2.0;
#endif
#ifdef FAR
	// worked out for a dark tone, a middle one and a light one; the others follow the curve that goes through these
	highp float haze = clamp(v_a.w, 0.0, 1.0);
	const highp vec3 TONES = vec3(0.04, 0.42, 0.9);
	highp vec3 y0 = film(mix(unfilm(vec3(TONES.x)), k_haze.rgb, haze)), d1 = (film(mix(unfilm(vec3(TONES.y)), k_haze.rgb, haze)) - y0) / (TONES.y - TONES.x), d2 = (film(mix(unfilm(vec3(TONES.z)), k_haze.rgb, haze)) - y0) / (TONES.z - TONES.x);
	d2 = (d2 - d1) / (TONES.z - TONES.y);
	d1 -= d2 * (TONES.x + TONES.y);
	v_p0 = y0 - TONES.x * (d1 + TONES.x * d2);
	v_p1 = d1;
	v_p2 = d2;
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
#ifdef FAR
	if (v_a.w > 0.0) y = v_p0 + y * (v_p1 + y * v_p2);
#else
	if (v_a.w > 0.0) y = film(mix(unfilm(y), k_haze.rgb, v_a.w));
#endif
	ALBEDO = y;
}
