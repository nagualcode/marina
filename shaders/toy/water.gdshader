shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
// Rivers, falls and the sea: a net of light in the shallows, foam that breathes at the shore, sparks of sun.
#define SOFT
#define GRAIN
#include "res://shaders/toy/light.gdshaderinc"

uniform sampler2D f0 : filter_linear, repeat_disable;
uniform sampler2D f2 : filter_linear, repeat_disable;
uniform sampler2D above : filter_linear, repeat_disable;
uniform highp vec4 frame;
uniform highp vec4 frame_above;
uniform highp vec4 flow = vec4(1.0, 0.0, 1.0, 0.0);
uniform vec3 w1;
uniform vec3 w2;
uniform vec3 w3;

varying highp vec3 v_w;
varying highp vec3 v_n;
varying highp vec4 v_d;

void vertex() {
	v_w = VERTEX.xzy;
	v_n = NORMAL.xzy;
	v_d = CUSTOM0;
}

void fragment() {
	if (PROJECTION_MATRIX[3][3] > 0.5) discard;
	highp vec2 uv = (v_w.xy - frame.xy) * frame.zw, p = v_w.xy;
	vec4 f = texture(f0, uv);
	int k = int(v_d.x + 0.5);
	highp float t = r3_env.z;
	if (k == 5 && (f.b < 0.4 || f.r < 0.5)) discard;
	vec3 c;
	float foam = 0.0;
	highp vec3 N = normalize(v_n);
	float a1 = texture(r3_det, p * 0.062 + vec2(t * 0.0085, t * 0.005)).a, a2 = texture(r3_det, p * 0.071 + vec2(-t * 0.006, t * 0.0095) + 0.43).a;
	float br = texture(r3_det, p * 0.05 + vec2(t * 0.004, -t * 0.003)).r;
	float net = (1.0 - smoothstep(0.0, 0.13, a1)) * 0.55 + (1.0 - smoothstep(0.0, 0.1, a2)) * 0.45;
	if (k == 7) {
		float sw = texture(f2, uv).g, thr = mix(0.47, 0.17, smoothstep(0.4, 0.72, sw)), q = clamp((thr - f.g) / thr, 0.0, 1.0);
		c = mix(w1, w2, smoothstep(0.0, 0.55, q));
		c = mix(c, w3, smoothstep(0.5, 1.0, q) * 0.8);
		c += net * mix(0.17, 0.05, smoothstep(0.1, 0.9, q)) * vec3(0.8, 1.0, 1.0);
		c *= 0.95 + 0.1 * br;
		float n = texture(r3_det, p * 0.19 + vec2(t * 0.01, 0.0)).r, e = q + (n - 0.5) * 0.16, z = e + 0.018 * sin(t * 1.3 + n * 8.0);
		float cove = 0.0;
		if (z < 0.075) {
			float lace = textureLod(r3_det, p * 0.21 + vec2(t * 0.006, -t * 0.004), 0.0).a, rim = 1.0 - smoothstep(0.012, 0.026, abs(z - 0.046));
			cove = smoothstep(thr - 0.004, thr + 0.02, f.g);        // where a beach goes in, wet sand behind the foam
			foam = max(rim, (1.0 - smoothstep(0.03, 0.06, z)) * (0.2 + 0.62 * (1.0 - smoothstep(0.02, 0.2, lace)))) * (1.0 - 0.72 * cove);
			c = mix(mix(c, vec3(0.62, 0.80, 0.72), (1.0 - smoothstep(0.0, 0.07, z)) * 0.45), vec3(0.74, 0.70, 0.47), cove * 0.86);
		}
		float bd = fract(e * 4.2 + t * 0.13 + (n - 0.5) * 0.5);
		foam = max(foam, smoothstep(0.9, 0.95, bd) * (1.0 - smoothstep(0.97, 1.0, bd)) * (1.0 - smoothstep(0.16, 0.62, e)) * step(0.42, texture(r3_det, p * 0.13 + 3.0).r) * (0.75 - 0.6 * cove));
	} else {
		float q = clamp((f.b - 0.5) * 2.0, 0.0, 1.0);
		highp vec2 fl = normalize(flow.xy), pr = vec2(-fl.y, fl.x);
		if (k == 6) {
			q = 0.6;
			float s = texture(r3_det, vec2(v_d.z * 0.5, v_w.z * 0.7 + t * 0.55)).b;
			c = mix(w1, vec3(1.0), 0.25 + 0.55 * smoothstep(0.45, 0.62, s));
			foam = smoothstep(0.62, 0.7, s) * 0.8;
		} else {
			c = mix(w1, w2, smoothstep(0.0, 0.8, q));
			c += net * 0.13;
			highp float al = dot(p, fl), ac = dot(p, pr) + 0.12 * sin(al * 1.1 - t * 0.8);
			float st = texture(r3_det, vec2(al * 0.05 - t * 0.055, ac * 0.72)).r, s2 = texture(r3_det, vec2(al * 0.066 - t * 0.08, ac * 0.98 + 0.37)).r;
			foam = max(smoothstep(0.686, 0.714, st) * 0.85, smoothstep(0.698, 0.726, s2) * 0.6) * flow.z * smoothstep(0.14, 0.4, q);
			float n = texture(r3_det, p * 0.2 + vec2(t * 0.012, 0.0)).r;
			foam = max(foam, 1.0 - smoothstep(0.05, 0.09, q + (n - 0.5) * 0.16));
		}
	}
	N = normalize(N + vec3(a1 - 0.5, a2 - 0.5, 0.0) * 0.16);
	highp vec3 Ey = CAMERA_POSITION_WORLD.xzy - v_w, V = Ey * inversesqrt(dot(Ey, Ey));
	highp vec2 ua = (p - frame_above.xy) * frame_above.zw;
	vec2 ea = abs(ua - 0.5);
	vec4 gs = max(ea.x, ea.y) < 0.5 ? textureLod(above, ua, 0.0) : vec4(1.0);
	float s = r3_env.y < 0.25 ? 1.0 : (k == 7 ? gs.b : gs.a);
	if (s > 0.004) s = min(s, soft_move(v_w.xy));
	if (s > 0.01) s *= clouds(p);
	float nv = max(dot(N, V), 0.0), f1 = 1.0 - nv, f22 = f1 * f1, F = 0.03 + 0.97 * f22 * f22 * f1;
	vec3 L = c * (mix(r3_gnd, r3_sky, 0.8) * 0.75 + r3_sunc * (0.32 + 0.36 * s));
	L = mix(L, vec3(1.6) * (r3_sky * 0.6 + r3_sunc * (0.25 + 0.35 * s)), clamp(foam, 0.0, 1.0) * 0.92);
	if (s > 0.01) {
		highp float nh = max(dot(N, normalize(r3_sun + V)), 0.0);
		if (nh > 0.7) { highp float x2 = nh * nh, x4 = x2 * x2, x8 = x4 * x4, x16 = x8 * x8, x32 = x16 * x16, x64 = x32 * x32, x128 = x64 * x64; L += r3_sunc * (x128 * x128) * 2.6 * s; }
	}
	L += r3_sky * F * 0.7;
	ALBEDO = to_screen(film(haze(L, dot(Ey, r3_view.xyz))));
}
