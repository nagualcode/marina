// What stands still and looks its colours up on the paint chart of the place (nativo/src/tintas.cpp), where each paint lies lit for
// every way it may face, once in the shade and once in the sun: what is left to be done (block_paint, block_leaf).
// FAR: the haze of a city gathers over all that is far: what it makes of a tone y is v_p0 + y * (v_p1 + y * v_p2)
#define STILL
#define MOVES
#define LIT
#include "res://shaders/toy/light.gdshaderinc"
#include "res://shaders/toy/bathe.gdshaderinc"
uniform mediump sampler2D paints : filter_linear, repeat_disable;
varying mediump float v_low;         // how much gets lost near the ground
#ifdef LAMPS
varying mediump vec3 v_lamp;         // what the lamps add
#endif
#ifdef FAR
varying mediump vec3 v_p0;
varying mediump vec3 v_p1;
varying mediump vec3 v_p2;
#endif

// at the corners. w: where it is, n: which way it faces, c: what the lamps add (square root of half of it), how much of the shade that gathers near the ground
// (LOOSE: some of the lamps go about; c is its colour then (square root of its light), and how it shines comes where the wind would)
#ifdef LOOSE
#define PAINTED_LAMPS(c) v_lamp = lamplight((c).rgb * (c).rgb, n, normalize(CAMERA_POSITION_WORLD.xzy - w), gloss(CUSTOM0.w), w);
#elif defined(LAMPS)
#define PAINTED_LAMPS(c) v_lamp = (c).rgb * (c).rgb * 2.0;
#else
#define PAINTED_LAMPS(c)
#endif
#ifdef FAR
// (worked out for a dark tone, a middle one and a light one; the others follow the curve that goes through these)
const highp vec3 TONES = vec3(0.04, 0.42, 0.9);
highp vec3 far_tone(highp float y, highp float haze) { return film(mix(unfilm(vec3(y)), k_haze.rgb, haze)); }
#define PAINTED_FAR { \
	highp float h_ = clamp(v_a.w, 0.0, 1.0); \
	highp vec3 a_ = far_tone(TONES.x, h_), b_ = (far_tone(TONES.y, h_) - a_) / (TONES.y - TONES.x), c_ = ((far_tone(TONES.z, h_) - a_) / (TONES.z - TONES.x) - b_) / (TONES.z - TONES.y); \
	b_ -= c_ * (TONES.x + TONES.y); \
	v_p0 = a_ - TONES.x * (b_ + TONES.x * c_); \
	v_p1 = b_; \
	v_p2 = c_; }
#else
#define PAINTED_FAR
#endif
#define PAINTED(w, n, c) { \
	v_a = vec4(at_still((w) + (n) * 0.035), min((dot(CAMERA_POSITION_WORLD.xzy - (w), TO_EYE) - r3_env.x) * k_far, k_haze.w)); \
	v_b = vec4(at_soft(w), 0.0, 0.0); \
	v_low = (c).a * 0.4; \
	PAINTED_LAMPS(c) \
	PAINTED_FAR }

// u: where the paint is on the chart, in the shade; x: how much further across it is in the sun; s: how much sun gets there
mediump vec4 on_chart(highp vec2 u, highp float x, mediump float s) {
	if (s > 0.996) return textureLod(paints, vec2(u.x + x, u.y), 0.0);
	mediump vec4 c = textureLod(paints, u, 0.0);
	if (s > 0.004) c += (textureLod(paints, vec2(u.x + x, u.y), 0.0) - c) * (s * (1.33 - 0.33 * s));       // (the eye sees half of the sun as more than half)
	return c;
}
// the lamps and the haze
mediump vec3 and_the_rest(mediump vec3 y) {
#ifdef LAMPS
	if (v_lamp.r + v_lamp.g + v_lamp.b > 0.004) y = film(unfilm(y) + v_lamp);
#endif
#ifdef FAR
	if (v_a.w > 0.0) y = v_p0 + y * (v_p1 + y * v_p2);
#else
	if (v_a.w > 0.0) y = film(mix(unfilm(y), k_haze.rgb, v_a.w));
#endif
	return y;
}
