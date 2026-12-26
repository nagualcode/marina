// The sides of the land: cliffs and banks, quays, beaches that go down into the sea, the walls of a cave. How much light a white
// thing gets there, in the shade and in the sun, and what it mirrors, is worked out at the corners; a dot has to know what is there.
// Over the lip that is still the ground of the top, just as it lies on its sheet (ground_look, scripts/art/carpet.gd). DEEP: all of
// it is so far under the lip that there is only soil, stone or rock.
#define STILL
#define SOFT
#define GRAIN
#include "res://shaders/toy/light.gdshaderinc"
global uniform vec4 r3_lod;                       // how sharp the grain is read at this distance

uniform mediump vec3 soil[3];
uniform mediump vec4 shape = vec4(1.0, 0.0, 0.0, 10.0);     // how deep the cliffs are, space or city (as in ground)
#ifndef DEEP
uniform mediump sampler2D sheet : filter_linear, repeat_enable;     // the ground of the top; how much sun gets there
uniform highp vec2 roll = vec2(0.1);
uniform mediump vec3 top[3];         // what light flat ground gets in the shade; how much more in the sun; what it mirrors (Carpet)
uniform mediump float shine = 0.2;   // how much it shines
varying highp vec2 v_t;              // where it lies on the sheet
#ifdef MOUTH                         // (where a river falls from the land its cliff has a gap)
uniform highp vec4 frame;
uniform mediump sampler2D f0 : filter_linear, repeat_disable;
varying highp vec2 v_u;
#endif
#endif

varying highp vec4 v_a;              // where it lies in the picture of the still shadows; how far into the haze
varying highp vec4 v_w;              // in the picture of what moves and of the clouds (2); how far under the top; how far along the edge
varying mediump vec4 v_shade;        // the light of white in the shade; what it mirrors: by how much of an edge shows (gloss().w),
varying mediump vec4 v_sun;          // the same in the sun; by gloss().x,
varying mediump vec4 v_h;            // how far it faces from halfway between the eye and the sun; and always
varying mediump vec4 v_k;            // how much warmer a colour gets, in the shade and in the sun; how much it faces the sun; is it sand (in a cave: its wall)?
varying flat highp vec2 v_g;         // 1 a cliff, 2 the bank of a river, 4 a cave; how sharp the grain is read
#ifdef LAMPS
varying mediump vec3 v_lamp;         // what the lamps add to white here
#ifdef CAVE
varying mediump vec3 v_glow;         // the strongest of them, that the wet stone mirrors,
varying mediump vec3 v_half;         // and how far the wall faces from halfway between it and the eye
#endif
#ifndef DEEP
varying mediump vec3 v_flat;         // and to white on flat ground, as it was when the sheet was painted
#endif
#endif

void vertex() {
	highp vec3 w = VERTEX.xzy, e = CAMERA_POSITION_WORLD.xzy - w, u = e * inversesqrt(dot(e, e));
	mediump vec3 n = NORMAL.xzy;
	highp float dz = -w.z, deep = clamp(dz / shape.x, 0.0, 1.0);
	bool sand = CUSTOM0.w >= 0.5;
	v_g = vec2(CUSTOM0.x, r3_lod.x);
	v_a = vec4(at_still(w + n * 0.035), min((dot(e, TO_EYE) - r3_env.x) * k_far, k_haze.w));
	v_w = vec4(at_soft(w), dz, CUSTOM0.z);
	// less of the sky gets to what is lower
	mediump float ao = 1.0, dusk = 1.0;
#ifdef TOWN
	ao = dz < 0.07 ? 1.0 : mix(1.0, 0.72, deep);
#else
#ifdef CAVE
	if (sand) {
		ao = mix(0.8, 1.0, smoothstep(0.0, 0.3, w.z));
		dusk = mix(1.0, 0.05, smoothstep(0.35, 0.95, w.z));
	} else {
		ao = dz < 0.14 ? 1.0 : mix(0.95, 0.62, deep);
		dusk = 1.0 - smoothstep(0.25, 1.2, dz);
	}
#else
	if (!sand && dz > (CUSTOM0.x > 1.5 ? 0.07 : 0.14)) ao = mix(0.95, 0.62, deep);
	if (shape.y > 0.5 && shape.y < 1.5 && CUSTOM0.x < 1.5) dusk = mix(1.0, 0.55, smoothstep(0.3, shape.x, dz));
#endif
#endif
	// as lit() does it
	mediump float nl = dot(n, k_sun), nw = dot(n, u), fl = max(dot(n, vec3(0.8442, 0.3089, 0.4324)), 0.0);
	mediump vec4 q = clamp(vec4(nl * 0.884956 + 0.159292, nl * 4.166667 + 0.5, nl * 1.25 + 0.875, (2.0 * nw * dot(n, CEILING) - dot(u, CEILING)) * 1.333333 - 0.266667), 0.0, 1.0);
	q *= q * (3.0 - 2.0 * q);
	mediump vec2 d = vec2(q.x - q.x * q.y, q.x);
	v_k = vec4(0.2925 - 0.2925 * d, nl, CUSTOM0.w);
#ifdef CAVE
	bool ground = dz < 0.14 && (!sand || dz > -0.02);
#else
	bool ground = dz < 0.14 || sand;
#endif
	mediump vec3 all = (k_all.rgb + k_up.rgb * n.z + k_side.rgb * (fl * fl)) * ao, warm = k_day.rgb * (ground ? vec3(0.6) : soil[1]) * (q.z * ao * 0.16);
	mediump float f1 = 1.0 - max(nw, 0.0), f2 = f1 * f1, f3 = f2 * f1;
	v_shade = vec4((all + k_day.rgb * d.x + warm * (1.0 - d.x)) * dusk, (0.035 + 0.965 * f3 * f2) * (0.35 + 0.9 * q.w) * ao);
	v_sun = vec4((all + k_day.rgb * d.y + warm * (1.0 - d.y)) * dusk, q.w * ao);
	v_h = vec4(n - normalize(k_sun + u), k_ceil.w * f3 * (n.z * 0.4 + 0.6) * ao);
#ifdef LAMPS
	v_lamp = lamp_film(lamp_sum(0, k_lamps, n, w)) * dusk;
#ifdef CAVE
	v_glow = vec3(0.0);
	v_half = n;
	float most = 0.0;
	for (int i = 0; i < k_lamps; i++) {
		highp vec3 L = k_lamp[i].xyz - w;
		highp float d = length(L), t = min(d / k_lamp[i].w, 1.0), f = 1.0 - t * t * (3.0 - 2.0 * t);
		vec3 a = k_glow[i].rgb * (f * f);
		float much = max(a.r, max(a.g, a.b));
		if (much <= most) continue;
		most = much;
		v_glow = a * (0.09 * k_all.w / (1.0 + 0.5 * much));
		v_half = n - normalize(L / max(d, 0.001) + u);
	}
#endif
#ifndef DEEP
	v_flat = lamp_film(lamp_sum(k_hands, k_lamps, vec3(0.0, 0.0, 1.0), vec3(w.xy, 0.0)));          // (whoever carries a lamp is not on the sheet)
#endif
#endif
#ifndef DEEP
	v_t = vec2(w.x - w.y, w.x + w.y) * 0.70710678 * roll;
#ifdef MOUTH
	v_u = (w.xy - frame.xy) * frame.zw;
#endif
#endif
}

#define DT(u, l) textureLod(r3_det, u, v_g.y + (l))

void fragment() {
	bool bank = v_g.x > 1.5 && v_g.x < 2.5, sand = v_k.w >= 0.5;
	highp float dz = v_w.z;
#ifdef MOUTH
	if (v_g.x < 1.5 && dz < 0.2 && textureLod(f0, v_u, 0.0).b > 0.5) discard;
#endif
	mediump float s = v_k.z < -0.12 ? 0.0 : still_at(v_a.xyz), g = 0.3, wave = 0.0;
	mediump vec3 a;
#ifndef DEEP
	// the ground of the top goes a little over the edge, that wavers; a beach is made of nothing else
#ifdef TOWN
	bool top_of = dz < 0.075;
#elif defined(CAVE)
	bool top_of = sand ? dz > -0.012 : dz < 0.155 + 0.03 * sin(v_w.w * 7.0) + 0.02 * sin(v_w.w * 17.0 + 1.0);
#else
	bool top_of = sand || dz < (bank ? 0.075 : 0.155 + 0.03 * sin(v_w.w * 7.0) + 0.02 * sin(v_w.w * 17.0 + 1.0));
#endif
	if (top_of) {
		// from how it looks up there, back to what it is
		mediump vec4 y = textureLod(sheet, v_t, 0.0);
		s = mix(s, y.a, smoothstep(0.2, 0.07, abs(dz)));
		mediump vec3 L = top[0] + top[1] * y.a;
#ifdef LAMPS
		L += v_flat;
#endif
		a = max(unfilm(y.rgb) - top[2], 0.0) / L;
		mediump float m0 = 0.2925 - 0.2925 * y.a;
		a /= 1.0 - m0 + m0 * (1.0 + 0.3 * m0) * a;
		g = shine;
#if !defined(TOWN) && !defined(CAVE)
		if (sand) {
			mediump float wet = smoothstep(0.3, 0.44, dz);
			a *= 1.0 - wet * vec3(0.26, 0.31, 0.38);
			g = mix(0.17, 0.63, wet);
		}
#endif
	} else
#endif
	{
#ifdef TOWN
		// the stone quays of a river in town
		highp float r = dz / 0.19, q = v_w.w / 0.42 + 0.5 * mod(floor(r), 2.0), h = fract(sin(floor(r) * 12.7 + floor(q) * 78.2) * 43.7);
		mediump float jr = abs(fract(r) - 0.5), jq = abs(fract(q) - 0.5), wl = smoothstep(shape.x - 0.34, shape.x - 0.05, dz);
		a = mix(soil[0], soil[1], h * 0.6) * (1.0 - 0.26 * max(smoothstep(0.40, 0.49, jr), smoothstep(0.45, 0.495, jq)));
		a = mix(a * (0.88 + 0.24 * DT(vec2(v_w.w * 0.22, dz * 0.9), -0.15).g), soil[2], wl * 0.75);
		g = mix(0.28, 0.7, wl);
#else
#ifdef CAVE
		if (sand) {
			// the walls of a cave
			mediump float n = DT(vec2(v_w.w * 0.16, -dz * 0.5), -1.0).r;
			wave = (n - 0.5) * 0.56;
			a = mix(soil[0], soil[1], n) * (1.0 + 0.25 * (DT(vec2(v_w.w * 0.4, -dz * 1.1), 0.14).g - 0.5));
		} else
#endif
		{
			// earth in layers, like a cake
			mediump float grain = 0.92 + 0.16 * DT(vec2(v_w.w * 0.22, dz * 0.9), -0.15).g;
			if (bank) a = soil[1] * 0.82;
			else {
				mediump float t = clamp((dz - 0.17) / (shape.x - 0.17), 0.0, 0.999) * 3.0 + (DT(vec2(v_w.w * 0.06, 0.3), -4.0).r - 0.5) * 0.5, ft = fract(t);
				a = (t < 1.0 ? soil[0] : (t < 2.0 ? soil[1] : soil[2])) * ((0.9 + 0.14 * smoothstep(0.0, 0.3, ft) * (1.0 - smoothstep(0.75, 1.0, ft))) * grain);
			}
		}
#endif
	}
	s = veiled(s, v_w.xy);
	mediump vec4 G = gloss(g);
	mediump float x = 0.5 * dot(v_h.xyz, v_h.xyz), m = mix(v_k.x, v_k.y, s);
	mediump vec3 c = a * mix(v_shade.rgb, v_sun.rgb, s) * (1.0 - m + m * a) + k_ceil.rgb * (v_shade.w * G.w + v_sun.w * G.x + v_h.w) + k_day.rgb * (exp2(-G.y * x * (1.0 + 0.5 * x)) * G.z * s);
#ifdef LAMPS
	c += a * v_lamp;
#ifdef CAVE
	mediump vec3 h = v_half + vec3(wave, -wave, 0.0);
	mediump float z = 0.5 * dot(h, h);
	c += v_glow * exp2(-57.7 * z * (1.0 + 0.5 * z));
#endif
#endif
	if (v_a.w > 0.0) c = mix(c, k_haze.rgb, v_a.w);
	ALBEDO = film(c);
}
