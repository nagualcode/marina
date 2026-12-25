// The ground of a place. The tile map was melted into smooth fields (land, water, kinds of ground, paths); here they are
// painted with crisp edges at any zoom: grass, sand, planks, paving, rock, earth, layer over layer like cut felt.
// Most of the screen is ground, so each place gets a shader with nothing in it but its own kinds (Easel.shader): KINDS says
// how many there are, K1, K2… which ones: 1 grass, 2 sand, 3 paving, 4 rock, 6 tiles that glow, 7 dunes, 8 cobbles, 9 planks.
// And most of the ground is of a single kind, with no border near: PLAIN paints only that. PATH: the same, with a path over it.
// SHEET: painted from above, once, on the sheet that is looked up afterwards (scripts/art/carpet.gd): no clouds, nothing that moves.
#ifndef KINDS
#define KINDS 5
#define K1
#define K2
#define K3
#define K4
#define K6
#define K7
#define K8
#define K9
#endif
#include "res://shaders/toy/light.gdshaderinc"

#ifdef SHEET
uniform highp vec4 v_g;              // as below; the same for the whole sheet
#else
global uniform vec4 r3_lod;                       // how sharp the grain is read at this distance
#endif

uniform mediump sampler2D f0 : filter_linear, repeat_disable;   // land, wide land, water, path
uniform mediump sampler2D f1 : filter_linear, repeat_disable;   // the kinds of ground that lie over the first
uniform mediump sampler2D above : filter_linear, repeat_disable;// taken from above: sun on the ground, shade in the corners, sun on the sea and on the river
uniform highp vec4 frame;                         // where the fields are
uniform highp vec4 frame_above;
uniform mediump vec3 col_a[5];
uniform mediump vec3 col_b[5];
uniform mediump float pat[5];
uniform mediump vec4 over_path;
uniform mediump vec3 path_a;
uniform mediump vec3 path_b;
uniform mediump vec3 soil[3];
uniform mediump vec4 shape = vec4(1.0, 0.0, 0.0, 10.0);     // how deep the cliffs are, space or city, whether the first ground hides the path, dots to a tile
uniform mediump vec3 neon;

#ifndef SHEET
varying highp vec4 v_u;              // where it lies in the fields, and in the picture taken from above
varying highp vec4 v_s;              // in the picture of the soft shadows, in the clouds
varying mediump vec4 v_v;            // towards the eye; how much of the bright ceiling is behind it
varying mediump vec4 v_h;            // halfway to the sun; how far into the haze
varying flat highp vec4 v_g;         // how sharp the grain is read; how many fields' dots a dot of the screen takes, across and up; the time; how wide a line is
#ifdef PLAIN
varying flat mediump vec4 v_ka;      // the only kind there is here: its two colours, its pattern, how much of a path shows over it
varying flat mediump vec4 v_kb;
#endif
#if defined(SIDE) || defined(DEEP)
varying highp vec4 v_a;              // in the picture of the still shadows
varying mediump vec3 v_n;
varying highp vec4 v_d;
varying highp vec3 v_w;
#else
varying highp vec2 v_w;
#endif

void vertex() {
	highp vec3 w = VERTEX.xzy, e = CAMERA_POSITION_WORLD.xzy - w, u = e * inversesqrt(dot(e, e));
	highp vec4 t = r3_env;
	highp float lod = r3_lod.x, fine = exp2(lod);
	v_u = vec4((w.xy - frame.xy) * frame.zw, (w.xy - frame_above.xy) * frame_above.zw);
	v_s = vec4(at_soft(w), w.xy * 0.021 + t.z * vec2(0.006, 0.0025));
	v_v = vec4(u, dot(u, CEILING));
	v_h = vec4(normalize(k_sun + u), (dot(e, TO_EYE) - t.x) * k_far);
	v_g = vec4(lod, fine * 0.0172633 * shape.w * 0.1, t.z, fine);
#ifdef PLAIN
	int k = int(CUSTOM0.x + 0.5), i = k % 8;
	vec4 a = mod(floor(vec4(float(k / 8)) / vec4(1.0, 2.0, 4.0, 8.0)), 2.0);          // which of the kinds that lie over the first are there
	v_ka = vec4(col_a[i], pat[i]);
	v_kb = vec4(col_b[i], 1.0 - min(dot(a, over_path) + shape.z * (1.0 - a.x) * (1.0 - a.y) * (1.0 - a.z) * (1.0 - a.w), 1.0));
#endif
#if defined(SIDE) || defined(DEEP)
	v_w = w;
	v_n = NORMAL.xzy;
	v_d = CUSTOM0;
	v_a = vec4(at_still(w + NORMAL.xzy * 0.035) - vec3(0.0, 0.0, 0.0012), 0.0);
#else
	v_w = w.xy;
#endif
}

// what the drawing of a kind has to be told: nothing, it finds where it is by itself
#define OF_HERE
#define HERE
#else
#define OF_HERE , highp vec2 v_w
#define HERE , v_w
#endif

// the fine grain, read at the sharpness this distance asks for (l: how much this layer is stretched); two slow clouds give every ground its patches
#define DT(u, l) textureLod(r3_det, u, v_g.x + (l))
#define CLOUD_1 DT(v_w.xy * 0.095, -3.4)
#define CLOUD_2 DT(v_w.xy * 0.21 + 0.37, -2.25)

#ifndef DEEP
mediump vec3 ground_kind(int i, out mediump vec2 bump, out mediump float gls, out mediump float emi OF_HERE) {
#ifdef PLAIN
	mediump vec3 a = v_ka.rgb, b = v_kb.rgb, c;
	int p = int(v_ka.w + 0.5);
#else
	mediump vec3 a = col_a[i], b = col_b[i], c;
	int p = int(pat[i] + 0.5);
#endif
	highp vec2 q = v_w.xy;
	bump = vec2(0.0); gls = 0.22; emi = 0.0;
#ifdef K1
	if (p == 1) { // grass
		c = mix(a, b, smoothstep(0.45, 0.55, CLOUD_1.r) * 0.85);
		c = mix(c, a * 1.13, smoothstep(0.55, 0.63, CLOUD_2.r) * 0.6);
		mediump float g = DT(q * 0.62, -0.69).g;
		bump = vec2(g - 0.5, DT(q * 0.62 + 0.31, -0.69).g - 0.5) * 0.42;
		gls = 0.2;
		return c * (0.93 + 0.14 * g);
	}
#endif
#ifdef K2
	if (p == 2) { // sand combed by the wind
		mediump float n = CLOUD_1.r;
		highp float ph = (q.x * 0.75 + q.y * 1.15) * 5.2 + n * 13.0;
		mediump float r = sin(ph) * 0.5 + 0.5;
		c = mix(a, b, smoothstep(0.46, 0.6, n) * 0.7);
		bump = vec2(0.75, 1.15) * (cos(ph) * 0.045);
		gls = 0.16;
		return c * ((0.965 + 0.05 * r) * (0.97 + 0.06 * DT(q * 1.4, 0.485).g));
	}
#endif
#ifdef K7
	if (p == 7) { // dunes
		mediump float n = CLOUD_1.r;
		highp float ph = (q.y * 0.98 - q.x * 0.2) * 7.4 + n * 15.0 + sin((q.x * 0.98 + q.y * 0.2) * 0.9) * 0.8;
		mediump float k = smoothstep(0.44, 0.6, CLOUD_2.r), d = cos(ph) + 0.4 * cos(2.0 * ph + 0.7);
		c = mix(a, b, smoothstep(0.46, 0.6, n) * 0.7);
		bump = vec2(-0.2, 0.98) * (d * (0.03 + 0.13 * k));
		gls = 0.16;
		return c * (0.97 + 0.06 * DT(q * 1.4, 0.485).g);
	}
#endif
#ifdef K8
	if (p == 8) { // cobbles
		highp float r = q.y / 0.21, s = q.x / 0.3 + 0.5 * mod(floor(r), 2.0);
		mediump float h = fract(sin(floor(r) * 12.71 + floor(s) * 78.23) * 43.758);
		mediump vec2 e = vec2(fract(s) - 0.5, fract(r) - 0.5), z = abs(e);
		mediump float w = 0.02 * v_g.w, k = (1.0 - smoothstep(0.43 - w, 0.47 + w, z.x)) * (1.0 - smoothstep(0.41 - w, 0.46 + w, z.y));
		c = mix(b * 0.72, mix(a, b, h * 0.8), k);
		bump = vec2(smoothstep(0.2, 0.48, z.x) * sign(e.x), smoothstep(0.2, 0.47, z.y) * sign(e.y)) * (0.34 * k);
		gls = 0.3;
		return c;
	}
#endif
#ifdef K9
	if (p == 9) { // floorboards
		highp float r = q.x / 0.36, n0 = floor(r), h = fract(sin(n0 * 12.71) * 43.758), s = q.y / 2.3 + h * 3.0, h2 = fract(sin(n0 * 12.71 + floor(s) * 78.23) * 43.758);
		mediump float ex = fract(r) - 0.5, es = fract(s) - 0.5, w = 0.012 * v_g.w;
		mediump float gr = DT(vec2(q.x * 0.9 + h2 * 3.0, q.y * 0.11), -0.5).b;
		mediump float k = max(smoothstep(0.465 - w, 0.49 + w, abs(ex)), smoothstep(0.492 - w * 0.2, 0.498 + w * 0.2, abs(es)));
		bump = vec2(smoothstep(0.36, 0.5, abs(ex)) * sign(ex) * 0.4 + (gr - 0.5) * 0.12, 0.0);
		gls = 0.5;
		return mix(a, b, h2 * 0.85) * ((0.86 + 0.26 * gr) * (1.0 - 0.45 * k));
	}
#endif
#ifdef K3
	if (p == 3) { // paving
		mediump vec3 e = textureLod(r3_cel, q * 0.42, v_g.x - 1.25).xyz;
		c = mix(b * 0.74, mix(a, b, CLOUD_2.r * 0.9), smoothstep(0.03, 0.24, e.x));
		bump = (0.5 - e.yz) * (0.799 * (1.0 - smoothstep(0.2, 0.42, e.x)));
		gls = 0.34;
		return c;
	}
#endif
#ifdef K4
	if (p == 4) { // rock
		mediump vec3 e = textureLod(r3_cel, q * 0.27 + 0.13, v_g.x - 1.89).xyz;
		bump = (0.5 - e.yz) * 0.461;
		gls = 0.26;
		return mix(a, b, smoothstep(0.4, 0.6, CLOUD_1.r)) * mix(0.86, 1.0, smoothstep(0.0, 0.2, e.x));
	}
#endif
#ifdef K6
	if (p == 6) { // tiles that glow
		highp vec2 id = floor(q), f = abs(q - id - 0.5);
		mediump float l = max(f.x, f.y), w = 0.0045 * v_g.w + 0.004, k = smoothstep(0.47 - w, 0.47 + w, l);
		highp float h = fract(sin(dot(id, vec2(12.7, 78.2))) * 437.5);
		mediump float pu = 0.5 + 0.5 * sin(v_g.z * 1.6 - (id.x + id.y) * 0.55);
		emi = k * (0.25 + 0.4 * pu);
		gls = 0.6;
		return mix(mix(a, b, h), neon, k * (0.35 + 0.4 * pu));
	}
#endif
	mediump vec2 n = vec2(CLOUD_2.g, CLOUD_1.g);
	c = mix(a, b, smoothstep(0.42, 0.58, CLOUD_1.r)) * (0.95 + 0.1 * n.x);
	bump = (n - 0.5) * 0.3;
	gls = 0.18;
	return c;
}
#endif

#if defined(SIDE) || defined(DEEP)
// earth in layers, like a cake (k: 2 the bank of a river). dz: how far under the top
void layers(int k, mediump float dz, out mediump vec3 c, out mediump float g, out mediump float ao) {
	mediump float t = clamp((dz - 0.17) / (shape.x - 0.17), 0.0, 0.999) * 3.0 + (DT(vec2(v_d.z * 0.06, 0.3), -4.0).r - 0.5) * 0.5, ft = fract(t);
	c = t < 1.0 ? soil[0] : (t < 2.0 ? soil[1] : soil[2]);
	c *= (0.9 + 0.14 * smoothstep(0.0, 0.3, ft) * (1.0 - smoothstep(0.75, 1.0, ft))) * (0.92 + 0.16 * DT(vec2(v_d.z * 0.22, dz * 0.9), -0.15).g);
	if (k == 2) c = soil[1] * 0.82;
	g = 0.3;
	ao = mix(0.95, 0.62, clamp(dz / shape.x, 0.0, 1.0));
}
// the stone quays of a river in town
void quay(mediump float dz, out mediump vec3 c, out mediump float g, out mediump float ao) {
	highp float r = dz / 0.19, q = v_d.z / 0.42 + 0.5 * mod(floor(r), 2.0), h = fract(sin(floor(r) * 12.7 + floor(q) * 78.2) * 43.7);
	mediump float jr = abs(fract(r) - 0.5), jq = abs(fract(q) - 0.5), wl = smoothstep(shape.x - 0.34, shape.x - 0.05, dz);
	c = mix(soil[0], soil[1], h * 0.6) * (1.0 - 0.26 * max(smoothstep(0.40, 0.49, jr), smoothstep(0.45, 0.495, jq)));
	c = mix(c * (0.88 + 0.24 * DT(vec2(v_d.z * 0.22, dz * 0.9), -0.15).g), soil[2], wl * 0.75);
	g = mix(0.28, 0.7, wl);
	ao = mix(1.0, 0.72, clamp(dz / shape.x, 0.0, 1.0));
}
// the walls of a cave
void cave_wall(out mediump vec3 c, out mediump vec2 bm, out mediump float g, out mediump float ao) {
	mediump float n = DT(vec2(v_d.z * 0.16, v_w.z * 0.5), -1.0).r, h = v_w.z;
	c = mix(soil[0], soil[1], n) * ((1.0 + 0.25 * (DT(vec2(v_d.z * 0.4, v_w.z * 1.1), 0.14).g - 0.5)) * mix(1.0, 0.05, smoothstep(0.35, 0.95, h)));
	bm = vec2(n - 0.5, 0.5 - n) * 1.4;
	g = 0.3;
	ao = mix(0.8, 1.0, smoothstep(0.0, 0.3, h));
}
#endif

#ifndef DEEP
#ifdef SHEET
// MODULATE: where this piece of the sheet begins on the ground, across and towards the camera, and how much of it there is
void blit() {
	highp vec2 at = MODULATE.xy + UV * MODULATE.zw, v_w = vec2(at.x + at.y, at.y - at.x) * 0.70710678;
	highp vec4 v_u = vec4((v_w - frame.xy) * frame.zw, (v_w - frame_above.xy) * frame_above.zw);
	mediump vec4 v_v = vec4(TO_EYE, dot(TO_EYE, CEILING)), v_h = vec4(normalize(k_sun + TO_EYE), 0.0);
#else
void fragment() {
#endif
#if !defined(PLAIN) || defined(PATH)
	mediump vec4 f = textureLod(f0, v_u.xy, 0.0);
#endif
#ifdef CUT
	if (f.r < 0.6 || f.b > 0.42) discard;
#endif
#ifdef SIDE
	int k = int(v_d.x + 0.5);
	if (k == 1 && f.b > 0.5 && v_w.z > -0.2) discard;
	mediump vec3 N = normalize(v_n);
#endif
	mediump vec3 c = vec3(0.0);
	mediump vec2 bm = vec2(0.0), ea = abs(v_u.zw - 0.5);
	mediump float g = 0.22, e = 0.0, ao = 1.0;
	mediump vec2 gs = max(ea.x, ea.y) < 0.5 ? textureLod(above, v_u.zw, 0.0).rg : vec2(1.0);
#ifdef SIDE
	if (v_d.w >= 0.5 || v_w.z > (k == 2 ? -0.08 : -0.21))
#endif
	{
#if !defined(PLAIN) || defined(PATH)
		highp vec2 px = frame.zw / shape.w;
#endif
#if KINDS > 1 && !defined(PLAIN)
		mediump vec4 l = textureLod(f1, v_u.xy, 0.0), a = step(0.5, l), v = l, gx = vec4(0.0), gy = vec4(0.0);
		// only where one ground meets another is there an edge to draw: its slope tells how wide a dot is there
		bool meet = dot(step(0.25, l) * step(l, vec4(0.73)), vec4(1.0)) > 0.0;
		if (meet) {
			gx = textureLod(f1, v_u.xy + vec2(px.x, 0.0), 0.0) - l;
			gy = textureLod(f1, v_u.xy + vec2(0.0, px.y), 0.0) - l;
			v += (CLOUD_2.r - 0.5) * 0.17 * step(0.04, l) * step(l, vec4(0.96));
			a = clamp((v - 0.5) / ((abs(gx - gy) + abs(gx + gy) * 1.6) * (v_g.y * 1.6) + 0.008) + 0.5, 0.0, 1.0);
			a *= a * (3.0 - 2.0 * a);
		}
		// the highest kind of ground that covers everything here comes first; the ones underneath are never painted
		int s = 0;
		if (a.x > 0.998) s = 1;
#if KINDS > 2
		if (a.y > 0.998) s = 2;
#endif
#if KINDS > 3
		if (a.z > 0.998) s = 3;
#endif
#if KINDS > 4
		if (a.w > 0.998) s = 4;
#endif
		c = ground_kind(s, bm, g, e HERE);
		if (meet) {
			mediump vec2 bump;
			mediump float gls, emi;
			for (int i = max(s, 1); i < KINDS; i++) {
				mediump float y = v[i - 1];
				if (y <= 0.36) continue;
				mediump float A = a[i - 1], rim = A * (1.0 - smoothstep(0.5, 0.62, y));
				mediump vec2 gr = vec2(gx[i - 1], gy[i - 1]) * shape.w;
				if (i == s) { c *= 1.0 + 0.1 * rim; bm -= gr * (rim * 0.9); continue; }
				mediump float under = smoothstep(0.36, 0.5, y) * (1.0 - A);
				c *= 1.0 - 0.2 * under;
				if (A > 0.0) {
					mediump vec3 q = ground_kind(i, bump, gls, emi HERE);
					c = mix(c, q * (1.0 + 0.1 * rim), A);
					bm = mix(bm, bump, A); g = mix(g, gls, A); e = mix(e, emi, A);
				}
				bm -= gr * (rim * 0.9 + under * 0.25);
			}
		}
#else
		mediump vec4 a = vec4(0.0);
		c = ground_kind(0, bm, g, e HERE);
#endif
#if !defined(PLAIN) || defined(PATH)
		// the earth path runs up to the paving and goes under its rim
		if (f.a > 0.33) {
			mediump vec2 gp = vec2(0.0);
			mediump float w = 0.004;
			if (f.a < 0.66) {
				gp = vec2(textureLod(f0, v_u.xy + vec2(px.x, 0.0), 0.0).a, textureLod(f0, v_u.xy + vec2(0.0, px.y), 0.0).a) - f.a;
				w += (abs(gp.x - gp.y) + abs(gp.x + gp.y) * 1.6) * (v_g.y * 0.8);
			}
			mediump float pa = smoothstep(0.5 - w, 0.5 + w, f.a), pe = smoothstep(0.385 - w, 0.385 + w, f.a);
#ifdef PLAIN
			mediump float cv = v_kb.w;
#else
			mediump float cv = 1.0 - min(dot(a, over_path) + shape.z * (1.0 - a.x) * (1.0 - a.y) * (1.0 - a.z) * (1.0 - a.w), 1.0);
#endif
			pa *= cv; pe *= cv;
			mediump vec3 pc = mix(path_a, path_a * 0.93, smoothstep(0.45, 0.6, CLOUD_2.r));
			pc *= mix(0.93, 1.03, smoothstep(0.02, 0.2, textureLod(r3_cel, v_w.xy * 0.55, v_g.x - 0.86).x));
			c = mix(mix(c, path_b, pe), pc, pa);
			bm = bm * (1.0 - pe) + gp * (shape.w * 0.75 * pe * (1.0 - smoothstep(0.5, 0.66, f.a)));
			g = mix(g, 0.24, pe);
			e *= 1.0 - pe;
		}
#endif
#ifdef SIDE
		ao = v_w.z > -0.1 ? gs.g : 1.0;
#else
		ao = gs.g;
#endif
	}
#ifdef SIDE
	mediump float dz = -v_w.z;
	// what is under the lip; at the lip itself its edge wavers
	if (k == 1 || k == 2 || (k == 4 && v_d.w < 0.5)) {
#ifdef TOWN
		if (dz > 0.075) quay(dz, c, g, ao);
#else
		mediump float sand = k == 4 ? 0.0 : v_d.w, lip = k == 2 ? 0.075 : 0.155 + 0.03 * sin(v_d.z * 7.0) + 0.02 * sin(v_d.z * 17.0 + 1.0);
		if (sand < 0.5 && dz > lip) { layers(k, dz, c, g, ao); bm = vec2(0.0); e = 0.0; }
		if (sand >= 0.5) {
			mediump float wt = smoothstep(0.3, 0.44, dz);
			c = mix(c, c * vec3(0.74, 0.69, 0.62), wt);
			g = mix(g, 0.75, wt * 0.8);
		}
#endif
	}
#ifdef CAVE
	if (v_d.w >= 0.5) { if (v_w.z > 0.012) cave_wall(c, bm, g, ao); }
	else c *= 1.0 - smoothstep(0.25, 1.2, dz);
#endif
	if (shape.y > 0.5 && shape.y < 1.5 && k == 1) c *= mix(1.0, 0.55, smoothstep(0.3, shape.x, dz));
	N = normalize(N + vec3(bm * (N.z > 0.3 ? 1.0 : 0.4), 0.0));
	mediump float sh = 0.0;
	if (dot(N, k_sun) > -0.12) {
		mediump float t = smoothstep(-0.2, -0.07, v_w.z) * step(v_w.z, 0.02);
		sh = mix(t < 1.0 ? still_at(v_a.xyz) : 1.0, gs.r, t);
	}
#else
	mediump vec3 N = normalize(vec3(bm, 1.0));
	mediump float sh = gs.r;
#endif
#ifndef SHEET
	if (sh > 0.004) sh = min(sh, soft_at(v_s.xy));
	sh = clouds(sh, v_s.zw);
#endif
	mediump vec4 G = gloss(g);
	mediump vec3 col = c;
	c = lit(col, N, v_v, v_h.xyz, G, e, ao, sh);
#ifdef LAMPS
#ifdef SIDE
	c += lamplight(col, N, v_v.xyz, G, v_w) * (1.0 - min(e, 1.0));
#else
	c += lamplight(col, N, v_v.xyz, G, vec3(v_w, 0.0)) * (1.0 - min(e, 1.0));
#endif
#endif
#ifdef SHEET
	COLOR0 = vec4(sqrt(clamp(c / BRIGHTEST, 0.0, 1.0)) + (fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715)))) - 0.5) / 255.0, sh);
#else
	ALBEDO = film(mix(c, k_haze.rgb, clamp(v_h.w, 0.0, k_haze.w)));
#endif
}
#else
// well under the lip nothing is left of the ground of the top
void fragment() {
	int k = int(v_d.x + 0.5);
	if (k == 1 && v_w.z > -0.2 && texture(f0, v_u.xy).b > 0.5) discard;
	mediump vec3 N = normalize(v_n), c;
	mediump vec2 bm = vec2(0.0);
	mediump float g, ao, dz = -v_w.z;
#ifdef TOWN
	quay(dz, c, g, ao);
#else
#ifdef CAVE
	if (v_d.w >= 0.5) cave_wall(c, bm, g, ao);
	else { layers(k, dz, c, g, ao); c *= 1.0 - smoothstep(0.25, 1.2, dz); }
	N = normalize(N + vec3(bm * (N.z > 0.3 ? 1.0 : 0.4), 0.0));
#else
	layers(k, dz, c, g, ao);
	if (shape.y > 0.5 && k == 1) c *= mix(1.0, 0.55, smoothstep(0.3, shape.x, dz));
#endif
#endif
	mediump float sh = dot(N, k_sun) > -0.12 ? still_at(v_a.xyz) : 0.0;
	if (sh > 0.004) sh = min(sh, soft_at(v_s.xy));
	sh = clouds(sh, v_s.zw);
	mediump vec4 G = gloss(g);
	mediump vec3 q = lit(c, N, v_v, v_h.xyz, G, 0.0, ao, sh);
#ifdef LAMPS
	q += lamplight(c, N, v_v.xyz, G, v_w);
#endif
	ALBEDO = film(mix(q, k_haze.rgb, clamp(v_h.w, 0.0, k_haze.w)));
}
#endif
