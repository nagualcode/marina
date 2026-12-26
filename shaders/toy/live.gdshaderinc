// Whoever moves: people, animals, what turns, floats and swims, drawn afresh for every picture by the same hand that draws
// the page (nativo/). One mesh for each of them, made of as many copies of the moulds as they have parts; where each part
// is, how big and of which colour comes from a table written once for each picture. So each asks for a single drawing.
//   VERTEX, NORMAL: where on the mould; CUSTOM0.x: 16 x line of the table + 8 where the second colour goes + how the mould bends
// LIT: how each paint looks is already on a page of the inkwell (Tinteiro, nativo/src/tintas.hpp), for each way it may face,
// once in the shade and once in the sun: all that is left for a dot is how much sun gets there.
#define ALIVE
#include "res://shaders/toy/light.gdshaderinc"
#include "res://shaders/toy/bathe.gdshaderinc"
#include "res://shaders/toy/shape.gdshaderinc"
#ifdef SKIN
#include "res://shaders/toy/pattern.gdshaderinc"
#endif
global uniform highp sampler2D r3_rows : filter_nearest, repeat_disable;

instance uniform int first = -1;      // where their lines begin; before they have any, all of them read the first, which is nothing at all

#ifdef LIT
uniform mediump sampler2DArray paints : filter_linear, repeat_disable;
varying highp vec4 v_f;              // which way it faces, on the picture of a paint (2); how much it faces the sun; how much gets lost near the ground
varying flat highp vec4 v_c;         // the picture: its middle (2), how far it goes, how much further across the one in the sun is
varying flat mediump float v_page;
#ifdef LAMPS
varying mediump vec3 v_lamp;
#endif
#else
varying flat mediump vec4 v_c;       // colour, light of its own
#endif
#ifdef STUDIO
varying flat highp float v_shadow;   // are we taking the picture of the shadows? (in the world that is another mesh: shade_live.gdshader)
#endif
#ifdef SKIN
varying highp vec3 v_w;              // where it is
varying highp vec3 v_l;              // where on its own mould
varying flat highp vec4 v_s;         // its measures
varying flat mediump vec4 v_r;       // how it is turned (2), pattern, shine
#elif defined(GLASS)
varying highp vec3 v_l;
varying flat mediump vec3 v_t;       // shine, how see-through, pattern
#elif !defined(GHOST) && !defined(LIT)
varying flat mediump vec4 v_g;       // gloss()
#endif

void vertex() {
	int q = int(CUSTOM0.x + 0.5), k = q & 7, s = first < 0 ? 0 : first + (q >> 4);
	ivec2 at = ivec2((s & 63) * 5, s >> 6);
	highp vec4 r0 = texelFetch(r3_rows, at, 0), r1 = texelFetch(r3_rows, at + ivec2(1, 0), 0), r2 = texelFetch(r3_rows, at + ivec2(2, 0), 0);
	highp vec4 what = texelFetch(r3_rows, at + ivec2(3, 0), 0), S = texelFetch(r3_rows, at + ivec2(4, 0), 0);
	highp vec3 p; vec3 n;
	bend(k, VERTEX, NORMAL, S, p, n);
	highp vec4 h = vec4(p, 1.0);
	highp vec3 w = (MODEL_MATRIX * vec4(vec3(dot(r0, h), dot(r1, h), dot(r2, h)).xzy, 1.0)).xzy;
	highp float pat = floor(what.w * 0.0625), sw = what.w - pat * 16.0 - 8.0;
#ifndef GLASS
	if (abs(sw) > 0.01) w.xy += breeze((MODEL_MATRIX * vec4(r0.w, r2.w, r1.w, 1.0)).xz) * (sw > 0.0 ? sw : -sw * p.z * p.z);
#endif
#ifdef STUDIO
	v_shadow = PROJECTION_MATRIX[3][3] > 0.5 ? 1.0 : 0.0;
	if (v_shadow > 0.5) {
		// (threads and the like throw no shadow; glass neither)
#ifdef GLASS
		w = vec3(0.0, 0.0, -99.0);
#else
		if (pat > 8.5 && pat < 9.5) w = vec3(0.0, 0.0, -99.0);
#endif
		v_a = vec4(at_still(w), 0.0);
	} else
#endif
	{
#ifdef GHOST
		w += normalize(CAMERA_POSITION_WORLD.xzy - w) * 0.75;
		v_a = vec4(w, 0.0);
#else
		highp vec3 a = cross(r1.xyz, r2.xyz), N = vec3(dot(a, n), dot(cross(r2.xyz, r0.xyz), n), dot(cross(r0.xyz, r1.xyz), n));
		if (dot(r0.xyz, a) < 0.0) N = -N;
		N = normalize((mat3(MODEL_MATRIX) * N.xzy).xzy + vec3(0.0, 0.0, 1e-9));
#ifdef LIT
		bool two = (q & 8) != 0 && k == 0;
		highp vec3 e = CAMERA_POSITION_WORLD.xzy - w, o = w + N * 0.035;
		v_a = vec4(at_still(o), min((dot(e, TO_EYE) - r3_env.x) * k_far, k_haze.w));
		v_b = vec4((r3_m1 * vec4(o, 1.0)).xyz - vec3(0.0, 0.0, 0.0015), THROUGH(w));
		// the half of a ball that the camera sees, laid flat
		highp vec3 f = vec3((N.x - N.y) * 0.70710678, dot(N, vec3(-0.44194174, -0.44194174, 0.78062475)), dot(N, TO_EYE));
		highp float low = clamp(w.z * 2.272727 + 0.045455, 0.0, 1.0);
		v_f = vec4(f.xy * vec2(1.0, 2.0) / max(1.0 + f.z, length(f.xy)), dot(N, k_sun), 0.4 - 0.4 * (low * low * (3.0 - 2.0 * low)));
		int c = int((two ? S.w : what.y) + 0.5);
		o = vec3(float(c & 31), float((c >> 5) & 15), float((c >> 9) & 7)) * 16.0;
		v_c = vec4((o.xy + o.z * 0.5) / vec2(512.0, 256.0), (o.z - 1.0) * 0.5 / 512.0, o.z / 512.0);
		v_page = float(c >> 12);
#ifdef LAMPS
		highp float cb = floor(what.x / 65536.0), cg = floor((what.x - cb * 65536.0) / 256.0);
		vec3 a_ = vec3(what.x - cb * 65536.0 - cg * 256.0, cg, cb) / 255.0;
		v_lamp = lamplight(two ? S.rgb : a_ * a_, N, normalize(e), gloss(what.z), w);
#endif
#else
		BATHE(w, N)
		highp float cb = floor(what.x / 65536.0), cg = floor((what.x - cb * 65536.0) / 256.0);
		vec3 c = vec3(what.x - cb * 65536.0 - cg * 256.0, cg, cb) / 255.0;
		v_c = vec4(c * c, what.y);
		if ((q & 8) != 0 && k == 0) v_c.rgb = S.rgb;
#ifdef SKIN
		v_w = w;
		v_l = p;
		v_s = S;
		highp vec3 r = (mat3(MODEL_MATRIX) * vec3(r0.x, r2.x, r1.x)).xzy;
		v_r = vec4(r.xy / max(dot(r, r), 1e-6), pat, what.z);
#elif defined(GLASS)
		v_l = p;
		v_t = vec3(what.z, sw, pat);
#else
		v_g = gloss(what.z);
#endif
#endif
#endif
	}
	VERTEX = (VIEW_MATRIX * vec4(w.xzy, 1.0)).xyz;
	NORMAL = vec3(0.0, 0.0, 1.0);
}
