// Whoever moves: people, animals, what turns, floats and swims, drawn afresh for every picture by the same hand that draws
// the page (nativo/). One mesh for each of them, made of as many copies of the moulds as they have parts; where each part
// is, how big and of which colour comes from a table written once for each picture. So each asks for a single drawing.
//   VERTEX, NORMAL: where on the mould; CUSTOM0.x: 16 x line of the table + 8 where the second colour goes + how the mould bends
#include "res://shaders/toy/light.gdshaderinc"
#include "res://shaders/toy/shape.gdshaderinc"
#ifdef SKIN
#include "res://shaders/toy/pattern.gdshaderinc"
#endif
global uniform highp sampler2D r3_rows : filter_nearest, repeat_disable;

uniform int first = 0;                // where their lines begin

varying highp vec3 v_w;      // where it is
varying highp vec3 v_n;
varying flat vec4 v_c;       // colour, light of its own
varying flat vec3 v_m;       // shine, how see-through, pattern
varying flat float v_shadow; // are we taking the picture of the shadows?
#if defined(SKIN) || defined(GLASS)
varying highp vec3 v_l;      // where on its own mould
#endif
#ifdef SKIN
varying flat highp vec4 v_s; // its measures
varying flat vec2 v_r;       // how it is turned
#endif

void vertex() {
	int q = int(CUSTOM0.x + 0.5), k = q & 7, s = first + (q >> 4);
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
	v_m = vec3(what.z, 1.0, pat);
#else
	v_m = vec3(what.z, sw, pat);
#endif
	highp vec3 a = cross(r1.xyz, r2.xyz), N = vec3(dot(a, n), dot(cross(r2.xyz, r0.xyz), n), dot(cross(r0.xyz, r1.xyz), n));
	if (dot(r0.xyz, a) < 0.0) N = -N;
	v_n = normalize((mat3(MODEL_MATRIX) * N.xzy).xzy + vec3(0.0, 0.0, 1e-9));
	v_w = w;
	highp float cb = floor(what.x / 65536.0), cg = floor((what.x - cb * 65536.0) / 256.0);
	vec3 c = vec3(what.x - cb * 65536.0 - cg * 256.0, cg, cb) / 255.0;
	v_c = vec4(c * c, what.y);
	if ((q & 8) != 0 && k == 0) v_c.rgb = S.rgb;
#if defined(SKIN) || defined(GLASS)
	v_l = p;
#endif
#ifdef SKIN
	v_s = S;
	highp vec3 r = (mat3(MODEL_MATRIX) * vec3(r0.x, r2.x, r1.x)).xzy;
	v_r = r.xy / max(dot(r, r), 1e-6);
#endif
	v_shadow = PROJECTION_MATRIX[3][3] > 0.5 ? 1.0 : 0.0;
#ifdef GHOST
	v_w += normalize(CAMERA_POSITION_WORLD.xzy - v_w) * 0.75;
	if (v_shadow > 0.5) v_w = vec3(0.0);
#endif
	if (v_shadow > 0.5 && pat > 8.5 && pat < 9.5) v_w = vec3(0.0, 0.0, -99.0);     // threads and the like throw no shadow
	VERTEX = (VIEW_MATRIX * vec4(v_w.xzy, 1.0)).xyz;
	NORMAL = vec3(0.0, 0.0, 1.0);
}
