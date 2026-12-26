// Rivers, falls and the sea (SEA). How each depth of the water looks in the sun is on a picture painted beforehand (pool), and
// what moves all over it on another, made anew every time (ripple). All that is left for a dot is to put them together: how a
// tone y changes with the net of light, in the shade and in the haze is known for each place as a curve through three tones
// (Water, scripts/art/water.gd). Then comes the foam, that breathes at the shore and runs down the river.
#define SOFT
#define GRAIN
#include "res://shaders/toy/light.gdshaderinc"

uniform mediump sampler2D pool : filter_linear, repeat_disable;
global uniform mediump sampler2D r3_ripple : filter_linear, repeat_disable;
global uniform highp vec4 r3_pool;                                       // from the water to that picture: where it begins (2), one over how big it is (2)
uniform highp vec4 frame;
uniform highp vec2 part = vec2(1.0, 0.0);                                // which part of the pool, across: how much of it, from where
uniform mediump vec3 crest[3];                                           // what the net of light adds, by how light it is (0, 1, 2)
uniform mediump vec3 fade[3];                                            // how much of it is lost in the shade
uniform mediump vec3 mist[3];                                            // what the haze adds, for each part of it
uniform mediump vec3 froth;                                              // foam
uniform mediump vec3 other[2];                                           // near a shore: the shallows, wet sand; of a fall: between its threads, and these
#ifndef SEA
uniform highp vec4 flow = vec4(1.0, 0.0, 1.0, 0.0);
#endif
#ifdef CUT
uniform mediump sampler2D f0 : filter_linear, repeat_disable;
varying highp vec2 v_f;
#endif

varying highp vec4 v_u;              // where it lies on the pool, and among the ripples
varying highp vec3 v_s;              // in the picture of what moves and of the clouds; how far into the haze
varying highp vec4 v_p;              // where it is (2); along the river and across
varying flat highp vec4 v_t;         // how far everything has drifted by now
#ifndef SEA
varying highp vec4 v_d;
#endif

void vertex() {
	highp vec3 w = VERTEX.xzy;
	highp float t = r3_env.z;
	highp vec2 u = (w.xy - frame.xy) * frame.zw;
	v_u = vec4(clamp(u.x, -9.0, 9.0) * part.x + part.y, u.y, (vec2(w.x - w.y, w.x + w.y) - r3_pool.xy) * r3_pool.zw);
	v_s = vec3(at_soft(w), (dot(CAMERA_POSITION_WORLD.xzy - w, TO_EYE) - r3_env.x) * k_far);
#ifdef SEA
	v_p = vec4(w.xy, 0.0, 0.0);
	v_t = vec4(mod(t * 1.3, TAU), fract(t * 0.13), fract(t * 0.006), 0.0);
#else
	v_d = CUSTOM0;
	highp vec2 fl = normalize(flow.xy);
	v_p = vec4(w.xy, dot(w.xy, fl), dot(w.xy, vec2(-fl.y, fl.x)));
	v_t = vec4(fract(t * 0.055), fract(t * 0.08), mod(t * 0.8, TAU), fract(t * 0.55));
	if (CUSTOM0.x > 5.5) v_p.z = w.z;
#endif
#ifdef CUT
	v_f = u;
#endif
}

void fragment() {
#ifdef CUT
	mediump vec4 f = textureLod(f0, v_f, 0.0);
	if (f.b < 0.4 || f.r < 0.5) discard;
#endif
	mediump vec4 r = textureLod(r3_ripple, v_u.zw, 0.0);
	mediump vec2 v = textureLod(r3_shadow2, v_s.xy, 0.0).rg;
	mediump float foam = 0.0, d = 1.0 - (1.0 - v.x) * (1.0 - v.y);          // (d: how much of the sun is lost on its way)
#ifdef SEA
	// (beyond the pool the sea goes on as at its edge; it never looks into the other half)
	mediump vec4 p = textureLod(pool, vec2(clamp(v_u.x, part.y + 0.001, part.y + part.x - 0.001), v_u.y), 0.0);
	mediump float q = p.a * 1.12 - 0.12, k = r.x * (1.0 - 0.706 * smoothstep(0.1, 0.9, q));
	mediump vec3 y = p.rgb * (0.975 + 0.05 * r.a);
	y += ((crest[2] * y + crest[1]) * y + crest[0]) * (k * (1.25 - 0.25 * k));
	// the foam and its rings, only near the coast
	mediump float e = max(q, 0.0) + (r.z - 0.5) * 0.16;
	if (e < 0.62) {
		mediump float z = e + 0.018 * sin(v_t.x + r.z * 8.0), cove = 0.0;
		if (z < 0.075) {
			mediump float lace = textureLod(r3_det, v_p.xy * 0.21 + vec2(v_t.z, v_t.z * -0.66667), 0.0).a, rim = 1.0 - smoothstep(0.012, 0.026, abs(z - 0.046));
			cove = smoothstep(0.0, 0.06, -q);        // where a beach goes in, wet sand behind the foam
			foam = max(rim, (1.0 - smoothstep(0.03, 0.06, z)) * (0.2 + 0.62 * (1.0 - smoothstep(0.02, 0.2, lace)))) * (1.0 - 0.72 * cove);
			y = mix(mix(y, other[0], (1.0 - smoothstep(0.0, 0.07, z)) * 0.45), other[1], cove * 0.86);
		}
		mediump float bd = fract(e * 4.2 + v_t.y + (r.z - 0.5) * 0.5);
		if (bd > 0.9) foam = max(foam, smoothstep(0.9, 0.95, bd) * (1.0 - smoothstep(0.97, 1.0, bd)) * (1.0 - smoothstep(0.16, 0.62, e)) * step(0.42, texture(r3_det, v_p.xy * 0.13 + 3.0).r) * (0.75 - 0.6 * cove));
	}
#else
	mediump vec3 y;
	if (v_d.x > 5.5) {
		mediump float s = texture(r3_det, vec2(v_d.z * 0.5, v_p.z * 0.7 + v_t.w)).b;
		y = mix(other[0], other[1], smoothstep(0.45, 0.62, s));
		foam = smoothstep(0.62, 0.7, s) * 0.8;
	} else {
		mediump vec4 p = textureLod(pool, v_u.xy, 0.0);
		mediump float k = r.x * 0.765, q = max(p.a * 1.12 - 0.12, 0.0);
		y = p.rgb;
		y += ((crest[2] * y + crest[1]) * y + crest[0]) * (k * (1.25 - 0.25 * k));
		if (flow.z > 0.0) {
			highp float al = v_p.z, ac = v_p.w + 0.12 * sin(al * 1.1 - v_t.z);
			mediump float st = texture(r3_det, vec2(al * 0.05 - v_t.x, ac * 0.72)).r, s2 = texture(r3_det, vec2(al * 0.066 - v_t.y, ac * 0.98 + 0.37)).r;
			foam = max(smoothstep(0.686, 0.714, st) * 0.85, smoothstep(0.698, 0.726, s2) * 0.6) * flow.z * smoothstep(0.14, 0.4, q);
		}
		foam = max(foam, 1.0 - smoothstep(0.05, 0.09, q + (r.z - 0.5) * 0.16));
	}
#endif
	if (foam > 0.004) {
		// (a little of something so bright shows more over what is dark)
		mediump vec3 a = max(8.6 - 9.0 * y, 0.0);
		foam = min(foam, 1.0) * 0.92;
		y += (froth - y) * (foam * (1.0 + a) / (1.0 + a * foam));
	}
	if (d > 0.002) y -= y * ((fade[2] * y + fade[1]) * y + fade[0]) * d;
	y += (1.0 - y) * (r.y * (1.0 - d));
	if (v_s.z > 0.0) y += ((mist[2] * y + mist[1]) * y + mist[0]) * min(v_s.z, k_haze.w);
	ALBEDO = y;
}
