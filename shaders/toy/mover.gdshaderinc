// Everything that moves: one mesh for each thing, and a little film of where each of its bones goes, read by the
// graphics card itself, so that a carousel costs the processor no more than a stone.
//   UV: where a bone's film begins and how many moments it has; UV2: moments a second, 1 when it jumps instead of gliding
//   CUSTOM0: light of its own / 2, pattern / 15, how see-through, how much the wind takes it / 2
//   CUSTOM1: the same as UV and UV2, for colours that change; CUSTOM2: where on its own mould (for wood, leaves...)
#include "res://shaders/toy/light.gdshaderinc"
#ifdef SKIN
#include "res://shaders/toy/pattern.gdshaderinc"
#endif
global uniform vec4 r3_lod;

uniform highp sampler2D tracks : filter_nearest, repeat_disable;
uniform highp float shift = 0.0;      // seconds ahead of the others
uniform float pace = 1.0;
uniform vec4 wash : source_color = vec4(0.0);   // a colour laid over it all

varying highp vec3 v_w;
varying highp vec3 v_n;
#if defined(SKIN) || defined(MOULD)
varying highp vec3 v_l;
#endif
varying vec4 v_c;
varying flat vec4 v_m;
varying flat float v_shadow;

highp vec4 moment(int i) { return texelFetch(tracks, ivec2(i & 255, i >> 8), 0); }

void when(highp vec2 w, highp vec2 r, highp float t, int stride, out int a, out int b, out highp float k) {
	int n = int(w.y + 0.5), o = int(w.x + 0.5);
	highp float f = mod(t * r.x, w.y);
	int i = min(int(f), n - 1);
	k = r.y > 0.5 ? 0.0 : f - float(i);
	a = o + i * stride;
	b = o + (i + 1 >= n ? 0 : i + 1) * stride;
}

void vertex() {
	highp vec3 p = VERTEX.xzy;
	vec3 n = NORMAL.xzy;
	highp float t = r3_env.z * pace + shift;
	if (UV.y > 0.5) {
		int a, b; highp float k;
		when(UV, UV2, t, 3, a, b, k);
		highp vec4 r0 = moment(a), r1 = moment(a + 1), r2 = moment(a + 2);
		if (k > 0.001) { r0 = mix(r0, moment(b), k); r1 = mix(r1, moment(b + 1), k); r2 = mix(r2, moment(b + 2), k); }
		highp vec4 q = vec4(p, 1.0);
		p = vec3(dot(r0, q), dot(r1, q), dot(r2, q));
		n = vec3(dot(cross(r1.xyz, r2.xyz), n), dot(cross(r2.xyz, r0.xyz), n), dot(cross(r0.xyz, r1.xyz), n));
	}
	highp vec3 w = (MODEL_MATRIX * vec4(p.xzy, 1.0)).xzy;
	if (CUSTOM0.w > 0.004) w.xy += breeze(w.xy) * CUSTOM0.w * 2.0;
	v_n = normalize((mat3(MODEL_MATRIX) * n.xzy).xzy + vec3(0.0, 0.0, 1e-6));
	v_w = w;
#if defined(SKIN) || defined(MOULD)
	v_l = CUSTOM2.xyz;
#endif
	v_c = vec4(COLOR.rgb * COLOR.rgb, CUSTOM0.x * 2.0);
	if (CUSTOM1.y > 0.5) {
		int a, b; highp float k;
		when(CUSTOM1.xy, CUSTOM1.zw, t, 1, a, b, k);
		v_c = mix(moment(a), moment(b), k);
	}
	v_m = vec4(COLOR.a, CUSTOM0.z, floor(CUSTOM0.y * 15.0 + 0.5), 0.0);
	v_shadow = PROJECTION_MATRIX[3][3] > 0.5 ? 1.0 : 0.0;
	VERTEX = (VIEW_MATRIX * vec4(w.xzy, 1.0)).xyz;
	NORMAL = vec3(0.0, 0.0, 1.0);
}
