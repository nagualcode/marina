// Rivers, falls and the sea (SEA): a net of light in the shallows, foam that breathes at the shore, sparks of sun.
#define SOFT
#define GRAIN
#include "res://shaders/toy/light.gdshaderinc"

uniform mediump sampler2D f0 : filter_linear, repeat_disable;
#ifdef SEA
uniform mediump sampler2D f2 : filter_linear, repeat_disable;
#endif
uniform mediump sampler2D above : filter_linear, repeat_disable;
uniform highp vec4 frame;
uniform highp vec4 frame_above;
uniform highp vec4 flow = vec4(1.0, 0.0, 1.0, 0.0);
uniform mediump vec3 w1;
uniform mediump vec3 w2;
uniform mediump vec3 w3;

varying highp vec4 v_u;              // where it lies in the fields, and in the picture taken from above
varying highp vec4 v_s;              // in the picture of the soft shadows, in the clouds
varying highp vec4 v_e;              // towards the eye; how far into the haze
varying highp vec4 v_net;            // the net of light: two layers that drift apart
varying highp vec4 v_p;              // where it is (2), and what drifts along
varying flat highp vec4 v_t;         // how far everything has drifted by now
#ifndef SEA
varying highp vec4 v_d;
varying mediump vec3 v_n;
#endif

void vertex() {
	highp vec3 w = VERTEX.xzy, e = CAMERA_POSITION_WORLD.xzy - w;
	highp vec4 q = r3_env;
	highp float t = q.z;
	v_u = vec4((w.xy - frame.xy) * frame.zw, (w.xy - frame_above.xy) * frame_above.zw);
	v_s = vec4(at_soft(w), w.xy * 0.021 + t * vec2(0.006, 0.0025));
	v_e = vec4(e, (dot(e, TO_EYE) - q.x) * k_far);
	v_net = vec4(w.xy * 0.062 + fract(t * vec2(0.0085, 0.005)), w.xy * 0.071 + fract(t * vec2(-0.006, 0.0095)) + 0.43);
#ifdef SEA
	v_p = vec4(w.xy, w.xy * 0.05 + fract(t * vec2(0.004, -0.003)));
	v_t = vec4(fract(t * 0.01), mod(t * 1.3, TAU), fract(t * 0.13), fract(t * 0.006));
#else
	v_d = CUSTOM0;
	v_n = NORMAL.xzy;
	highp vec2 fl = normalize(flow.xy);
	v_p = vec4(w.xy, dot(w.xy, fl), dot(w.xy, vec2(-fl.y, fl.x)));
	v_t = vec4(fract(t * 0.055), fract(t * 0.08), mod(t * 0.8, TAU), fract(t * 0.55));
	if (CUSTOM0.x > 5.5) v_p.z = w.z;
#endif
	if (PROJECTION_MATRIX[3][3] > 0.5) VERTEX = vec3(0.0, -99.0, 0.0);
}

void fragment() {
	mediump vec4 f = texture(f0, v_u.xy);
#ifndef SEA
	int k = int(v_d.x + 0.5);
#ifdef CUT
	if (f.b < 0.4 || f.r < 0.5) discard;
#endif
#endif
	mediump vec3 c;
	mediump float foam = 0.0;
	mediump float a1 = texture(r3_det, v_net.xy).a, a2 = texture(r3_det, v_net.zw).a, net = (1.0 - smoothstep(0.0, 0.13, a1)) * 0.55 + (1.0 - smoothstep(0.0, 0.1, a2)) * 0.45;
#ifdef SEA
	mediump float br = texture(r3_det, v_p.zw).r, sw = texture(f2, v_u.xy).g, thr = mix(0.47, 0.17, smoothstep(0.4, 0.72, sw)), q = clamp((thr - f.g) / thr, 0.0, 1.0);
	c = mix(mix(w1, w2, smoothstep(0.0, 0.55, q)), w3, smoothstep(0.5, 1.0, q) * 0.8);
	c += net * mix(0.17, 0.05, smoothstep(0.1, 0.9, q)) * vec3(0.8, 1.0, 1.0);
	c *= 0.95 + 0.1 * br;
	// the foam and its rings, only near the coast
	mediump float n = texture(r3_det, v_p.xy * 0.19 + vec2(v_t.x, 0.0)).r, e = q + (n - 0.5) * 0.16;
	if (e < 0.62) {
		mediump float z = e + 0.018 * sin(v_t.y + n * 8.0), cove = 0.0;
		if (z < 0.075) {
			mediump float lace = textureLod(r3_det, v_p.xy * 0.21 + vec2(v_t.w, v_t.w * -0.66667), 0.0).a, rim = 1.0 - smoothstep(0.012, 0.026, abs(z - 0.046));
			cove = smoothstep(thr - 0.004, thr + 0.02, f.g);        // where a beach goes in, wet sand behind the foam
			foam = max(rim, (1.0 - smoothstep(0.03, 0.06, z)) * (0.2 + 0.62 * (1.0 - smoothstep(0.02, 0.2, lace)))) * (1.0 - 0.72 * cove);
			c = mix(mix(c, vec3(0.62, 0.80, 0.72), (1.0 - smoothstep(0.0, 0.07, z)) * 0.45), vec3(0.74, 0.70, 0.47), cove * 0.86);
		}
		mediump float bd = fract(e * 4.2 + v_t.z + (n - 0.5) * 0.5);
		if (bd > 0.9) foam = max(foam, smoothstep(0.9, 0.95, bd) * (1.0 - smoothstep(0.97, 1.0, bd)) * (1.0 - smoothstep(0.16, 0.62, e)) * step(0.42, texture(r3_det, v_p.xy * 0.13 + 3.0).r) * (0.75 - 0.6 * cove));
	}
	highp vec3 N = vec3(0.0, 0.0, 1.0);
	mediump vec2 ea = abs(v_u.zw - 0.5);
	mediump float s = max(ea.x, ea.y) < 0.5 ? textureLod(above, v_u.zw, 0.0).b : 1.0;
#else
	mediump float q = clamp((f.b - 0.5) * 2.0, 0.0, 1.0);
	if (k == 6) {
		mediump float s = texture(r3_det, vec2(v_d.z * 0.5, v_p.z * 0.7 + v_t.w)).b;
		c = mix(w1, vec3(1.0), 0.25 + 0.55 * smoothstep(0.45, 0.62, s));
		foam = smoothstep(0.62, 0.7, s) * 0.8;
	} else {
		c = mix(w1, w2, smoothstep(0.0, 0.8, q)) + net * 0.13;
		highp float al = v_p.z, ac = v_p.w + 0.12 * sin(al * 1.1 - v_t.z);
		mediump float st = texture(r3_det, vec2(al * 0.05 - v_t.x, ac * 0.72)).r, s2 = texture(r3_det, vec2(al * 0.066 - v_t.y, ac * 0.98 + 0.37)).r;
		foam = max(smoothstep(0.686, 0.714, st) * 0.85, smoothstep(0.698, 0.726, s2) * 0.6) * flow.z * smoothstep(0.14, 0.4, q);
		mediump float n = texture(r3_det, v_p.xy * 0.2).r;
		foam = max(foam, 1.0 - smoothstep(0.05, 0.09, q + (n - 0.5) * 0.16));
	}
	highp vec3 N = normalize(v_n);
	mediump vec2 ea = abs(v_u.zw - 0.5);
	mediump float s = max(ea.x, ea.y) < 0.5 ? textureLod(above, v_u.zw, 0.0).a : 1.0;
#endif
	N += vec3(a1 - 0.5, a2 - 0.5, 0.0) * 0.16;
	N *= inversesqrt(dot(N, N));
	highp vec3 V = v_e.xyz * inversesqrt(dot(v_e.xyz, v_e.xyz));
	if (s > 0.004) s = min(s, soft_at(v_s.xy));
	s = clouds(s, v_s.zw);
	mediump float f1 = 1.0 - max(dot(N, V), 0.0), f22 = f1 * f1;
	mediump vec3 sky = k_all.rgb + k_up.rgb;
	mediump vec3 L = mix(c * ((k_all.rgb + k_up.rgb * 0.6) * 0.75 + k_day.rgb * (0.32 + 0.36 * s)), sky * 0.96 + k_day.rgb * (0.4 + 0.56 * s), clamp(foam, 0.0, 1.0) * 0.92);
	if (s > 0.01) {
		highp float nh = max(dot(N, k_sun + V), 0.0) * inversesqrt(2.0 + 2.0 * dot(k_sun, V));
		if (nh > 0.7) { highp float x2 = nh * nh, x4 = x2 * x2, x8 = x4 * x4, x16 = x8 * x8, x32 = x16 * x16, x64 = x32 * x32, x128 = x64 * x64; L += k_day.rgb * (x128 * x128 * 2.6 * s); }
	}
	L += sky * ((0.03 + 0.97 * f22 * f22 * f1) * 0.7);
	ALBEDO = film(mix(L, k_haze.rgb, clamp(v_e.w, 0.0, k_haze.w)));
}
