// The ground of a place. The tile map was melted into smooth fields (land, water, kinds of ground, paths); here they are
// painted with crisp edges at any zoom: grass, sand, planks, paving, rock, earth, layer over layer like cut felt.
#include "res://shaders/toy/light.gdshaderinc"

global uniform vec4 r3_lod;                       // how sharp the grain is read at this distance

uniform sampler2D f0 : filter_linear, repeat_disable;   // land, wide land, water, path
uniform sampler2D f1 : filter_linear, repeat_disable;   // the kinds of ground that lie over the first
uniform sampler2D above : filter_linear, repeat_disable;// taken from above: sun on the ground, shade in the corners, sun on the sea and on the river
uniform highp vec4 frame;                         // where the fields are
uniform highp vec4 frame_above;
uniform vec3 col_a[5];
uniform vec3 col_b[5];
uniform float pat[5];
uniform vec4 over_path;
uniform int kinds = 1;
uniform vec3 path_a;
uniform vec3 path_b;
uniform vec3 soil[3];
uniform highp vec4 shape = vec4(1.0, 0.0, 0.0, 10.0);     // how deep the cliffs are, space or city, whether the first ground hides the path, dots to a tile
uniform vec3 neon;

varying highp vec3 v_w;
varying flat float v_shadow;
#ifdef SIDE
varying highp vec3 v_n;
varying highp vec4 v_d;
#endif

void vertex() {
	v_w = VERTEX.xzy;
#ifdef SIDE
	v_n = NORMAL.xzy;
	v_d = CUSTOM0;
#endif
	v_shadow = PROJECTION_MATRIX[3][3] > 0.5 ? 1.0 : 0.0;
}

#define DT(u, l) textureLod(r3_det, u, gl + (l))
// the fine grain, read at the sharpness this distance asks for (l: how much this layer is stretched)
vec3 ground_kind(int i, highp vec2 q, vec4 n1, vec4 n2, highp float gl, out vec3 bump, out float gls, out float emi) {
	vec3 a = col_a[i], b = col_b[i], c;
	int p = int(pat[i] + 0.5);
	bump = vec3(0.0); gls = 0.22; emi = 0.0;
	if (p == 1) { // grass
		c = mix(a, b, smoothstep(0.45, 0.55, n1.r) * 0.85);
		c = mix(c, a * 1.13, smoothstep(0.55, 0.63, n2.r) * 0.6);
		float g = DT(q * 0.62, -0.69).g;
		c *= 0.93 + 0.14 * g;
		bump = vec3(g - 0.5, DT(q * 0.62 + 0.31, -0.69).g - 0.5, 0.0) * 0.42;
		gls = 0.2;
		return c;
	}
	if (p == 2) { // sand combed by the wind
		highp float ph = (q.x * 0.75 + q.y * 1.15) * 5.2 + n1.r * 13.0;
		float r = sin(ph) * 0.5 + 0.5;
		c = mix(a, b, smoothstep(0.46, 0.6, n1.r) * 0.7);
		c *= 0.965 + 0.05 * r;
		c *= 0.97 + 0.06 * DT(q * 1.4, 0.485).g;
		bump = vec3(0.75, 1.15, 0.0) * cos(ph) * 0.045;
		gls = 0.16;
		return c;
	}
	if (p == 7) { // dunes
		highp float ph = (q.y * 0.98 - q.x * 0.2) * 7.4 + n1.r * 15.0 + sin((q.x * 0.98 + q.y * 0.2) * 0.9) * 0.8;
		float k = smoothstep(0.44, 0.6, n2.r), d = cos(ph) + 0.4 * cos(2.0 * ph + 0.7);
		c = mix(a, b, smoothstep(0.46, 0.6, n1.r) * 0.7);
		c *= 0.97 + 0.06 * DT(q * 1.4, 0.485).g;
		bump = vec3(-0.2, 0.98, 0.0) * d * (0.03 + 0.13 * k);
		gls = 0.16;
		return c;
	}
	if (p == 8) { // cobbles
		highp float r = q.y / 0.21;
		highp float s = q.x / 0.3 + 0.5 * mod(floor(r), 2.0);
		highp float h = fract(sin(floor(r) * 12.71 + floor(s) * 78.23) * 43.758);
		vec2 e = vec2(fract(s) - 0.5, fract(r) - 0.5), z = abs(e);
		float w = 0.02 * exp2(gl), k = (1.0 - smoothstep(0.43 - w, 0.47 + w, z.x)) * (1.0 - smoothstep(0.41 - w, 0.46 + w, z.y));
		c = mix(a, b, h * 0.8);
		c = mix(b * 0.72, c, k);
		bump = vec3(smoothstep(0.2, 0.48, z.x) * sign(e.x), smoothstep(0.2, 0.47, z.y) * sign(e.y), 0.0) * 0.34 * k;
		gls = 0.3;
		return c;
	}
	if (p == 9) { // floorboards
		highp float r = q.x / 0.36, n0 = floor(r), h = fract(sin(n0 * 12.71) * 43.758);
		highp float s = q.y / 2.3 + h * 3.0, h2 = fract(sin(n0 * 12.71 + floor(s) * 78.23) * 43.758);
		float ex = fract(r) - 0.5, es = fract(s) - 0.5, w = 0.012 * exp2(gl);
		float gr = DT(vec2(q.x * 0.9 + h2 * 3.0, q.y * 0.11), -0.5).b;
		c = mix(a, b, h2 * 0.85);
		c *= 0.86 + 0.26 * gr;
		float k = max(smoothstep(0.465 - w, 0.49 + w, abs(ex)), smoothstep(0.492 - w * 0.2, 0.498 + w * 0.2, abs(es)));
		c *= 1.0 - 0.45 * k;
		bump = vec3(smoothstep(0.36, 0.5, abs(ex)) * sign(ex), 0.0, 0.0) * 0.4 + vec3(gr - 0.5, 0.0, 0.0) * 0.12;
		gls = 0.5;
		return c;
	}
	if (p == 3) { // paving
		vec3 e = textureLod(r3_cel, q * 0.42, gl - 1.25).xyz;
		float k = smoothstep(0.03, 0.24, e.x);
		c = mix(b * 0.74, mix(a, b, n2.r * 0.9), k);
		bump = vec3(0.5 - e.yz, 0.0) * 0.799 * (1.0 - smoothstep(0.2, 0.42, e.x));
		gls = 0.34;
		return c;
	}
	if (p == 4) { // rock
		vec3 e = textureLod(r3_cel, q * 0.27 + 0.13, gl - 1.89).xyz;
		c = mix(a, b, smoothstep(0.4, 0.6, n1.r));
		c *= mix(0.86, 1.0, smoothstep(0.0, 0.2, e.x));
		bump = vec3(0.5 - e.yz, 0.0) * 0.461;
		gls = 0.26;
		return c;
	}
	if (p == 6) { // tiles that glow
		highp vec2 f = abs(fract(q) - 0.5);
		float l = max(f.x, f.y), w = 0.0045 * exp2(gl) + 0.004, k = smoothstep(0.47 - w, 0.47 + w, l);
		highp vec2 id = floor(q);
		float h = fract(sin(dot(id, vec2(12.7, 78.2))) * 437.5);
		c = mix(a, b, h);
		float pu = 0.5 + 0.5 * sin(r3_env.z * 1.6 - (id.x + id.y) * 0.55);
		c = mix(c, neon, k * (0.35 + 0.4 * pu));
		emi = k * (0.25 + 0.4 * pu);
		gls = 0.6;
		return c;
	}
	c = mix(a, b, smoothstep(0.42, 0.58, n1.r));
	c *= 0.95 + 0.1 * n2.g;
	bump = vec3(n2.g - 0.5, n1.g - 0.5, 0.0) * 0.3;
	gls = 0.18;
	return c;
}

void fragment() {
	highp vec2 uv = (v_w.xy - frame.xy) * frame.zw;
	vec4 f = texture(f0, uv);
#ifdef CUT
	if (f.r < 0.6 || f.b > 0.42) discard;
#endif
#ifdef SIDE
	int k = int(v_d.x + 0.5);
	if (k == 1 && f.b > 0.5 && v_w.z > -0.2) discard;
#endif
	if (v_shadow > 0.5) {
		ALBEDO = to_bytes(pack_depth(at_still(v_w).z));
	} else {
#ifdef SIDE
		highp vec3 N = normalize(v_n);
#else
		highp vec3 N = vec3(0.0, 0.0, 1.0);
#endif
		highp float gl = r3_lod.x;
		vec3 c = vec3(0.0), bm = vec3(0.0);
		float g = 0.22, e = 0.0, ao = 1.0;
		vec4 l = texture(f1, uv), wf = fwidth(f), n2 = DT(v_w.xy * 0.21 + 0.37, -2.25);
		vec4 v = l + (n2.r - 0.5) * 0.17 * step(0.04, l) * step(l, vec4(0.96)), w = fwidth(v) * 0.8 + 0.004;
		highp vec2 ua = (v_w.xy - frame_above.xy) * frame_above.zw;
		vec2 ea = abs(ua - 0.5);
		vec4 gs = max(ea.x, ea.y) < 0.5 ? textureLod(above, ua, 0.0) : vec4(1.0);
#ifdef SIDE
		bool earth = (k == 1 || k == 2 || (k == 4 && v_d.w < 0.5)) && (k == 4 || v_d.w < 0.5) && (-v_w.z > (k == 2 ? 0.08 : 0.21));
		if (!earth)
#endif
		{
			vec4 n1 = DT(v_w.xy * 0.095, -3.4), a = smoothstep(0.5 - w, 0.5 + w, v);
			highp vec2 px = frame.zw / shape.w;
			vec3 bump; float gls, emi;
			// the highest kind of ground that covers everything here comes first; the ones underneath are never painted
			int s = 0;
			if (kinds > 1 && a.x > 0.998) s = 1;
			if (kinds > 2 && a.y > 0.998) s = 2;
			if (kinds > 3 && a.z > 0.998) s = 3;
			if (kinds > 4 && a.w > 0.998) s = 4;
			c = ground_kind(s, v_w.xy, n1, n2, gl, bump, gls, emi);
			bm = bump; g = gls; e = emi;
			vec4 near = step(0.36, v) * step(v, vec4(0.62));
			if (kinds > 1 && dot(near, vec4(1.0)) + dot(a * (1.0 - step(0.998, a)), vec4(1.0)) > 0.0) {
				vec4 lx = textureLod(f1, uv + vec2(px.x, 0.0), 0.0), ly = textureLod(f1, uv + vec2(0.0, px.y), 0.0);
				for (int i = max(s, 1); i < kinds; i++) {
					float y = v[i - 1];
					if (y <= 0.36) continue;
					float A = a[i - 1], rim = A * (1.0 - smoothstep(0.5, 0.62, y));
					vec3 gr = vec3(vec2(lx[i - 1] - l[i - 1], ly[i - 1] - l[i - 1]) * shape.w, 0.0);
					if (i == s) { c *= 1.0 + 0.1 * rim; bm -= gr * (rim * 0.9); continue; }
					float under = smoothstep(0.36, 0.5, y) * (1.0 - A);
					c *= 1.0 - 0.2 * under;
					if (A > 0.0) {
						vec3 q = ground_kind(i, v_w.xy, n1, n2, gl, bump, gls, emi);
						c = mix(c, q * (1.0 + 0.1 * rim), A);
						bm = mix(bm, bump, A); g = mix(g, gls, A); e = mix(e, emi, A);
					}
					bm -= gr * (rim * 0.9 + under * 0.25);
				}
			}
			// the earth path runs up to the paving and goes under its rim
			if (f.a > 0.3) {
				float w2 = wf.a * 0.8 + 0.004, pa = smoothstep(0.5 - w2, 0.5 + w2, f.a), pe = smoothstep(0.385 - w2, 0.385 + w2, f.a);
				float cv = 1.0 - min(dot(a, over_path) + shape.z * (1.0 - a.x) * (1.0 - a.y) * (1.0 - a.z) * (1.0 - a.w), 1.0);
				pa *= cv; pe *= cv;
				vec2 gp = vec2(0.0);
				if (f.a < 0.66) gp = vec2(textureLod(f0, uv + vec2(px.x, 0.0), 0.0).a - f.a, textureLod(f0, uv + vec2(0.0, px.y), 0.0).a - f.a) * shape.w;
				vec3 pc = mix(path_a, path_a * 0.93, smoothstep(0.45, 0.6, n2.r));
				pc *= mix(0.93, 1.03, smoothstep(0.02, 0.2, textureLod(r3_cel, v_w.xy * 0.55, gl - 0.86).x));
				c = mix(mix(c, path_b, pe), pc, pa);
				bm = mix(bm, vec3(0.0), pe) + vec3(gp, 0.0) * (pe * (1.0 - smoothstep(0.5, 0.66, f.a))) * 0.75;
				g = mix(g, 0.24, pe);
				e *= 1.0 - pe;
			}
#ifdef SIDE
			ao = v_w.z > -0.1 ? gs.g : 1.0;
#else
			ao = gs.g;
#endif
		}
#ifdef SIDE
		if (k == 1 || k == 2 || (k == 4 && v_d.w < 0.5)) { // layered cake
			float dz = -v_w.z, sand = k == 4 ? 0.0 : v_d.w;
			float lip = k == 2 ? 0.075 : 0.155 + 0.03 * sin(v_d.z * 7.0) + 0.02 * sin(v_d.z * 17.0 + 1.0);
			if (sand < 0.5 && dz > lip) {
				float t = clamp((dz - 0.17) / (shape.x - 0.17), 0.0, 0.999) * 3.0 + (DT(vec2(v_d.z * 0.06, 0.3), -4.0).r - 0.5) * 0.5;
				vec3 s = t < 1.0 ? soil[0] : (t < 2.0 ? soil[1] : soil[2]);
				float ft = fract(t);
				s *= 0.9 + 0.14 * smoothstep(0.0, 0.3, ft) * (1.0 - smoothstep(0.75, 1.0, ft));
				s *= 0.92 + 0.16 * DT(vec2(v_d.z * 0.22, dz * 0.9), -0.15).g;
				c = s; g = 0.3; bm = vec3(0.0); e = 0.0;
				if (k == 2) c = soil[1] * 0.82;
				ao = mix(0.95, 0.62, clamp(dz / shape.x, 0.0, 1.0));
			}
			if (sand >= 0.5) {
				float wt = smoothstep(0.3, 0.44, dz);
				c = mix(c, c * vec3(0.74, 0.69, 0.62), wt);
				g = mix(g, 0.75, wt * 0.8);
			}
		}
		if (k == 4) { // the walls of a cave
			float t = v_d.w;
			if (t >= 0.5) {
				float n = DT(vec2(v_d.z * 0.16, v_w.z * 0.5), -1.0).r, h = v_w.z;
				if (h > 0.012) {
					c = mix(soil[0], soil[1], n) * (1.0 + 0.25 * (DT(vec2(v_d.z * 0.4, v_w.z * 1.1), 0.14).g - 0.5));
					bm = vec3(n - 0.5, 0.5 - n, 0.0) * 1.4;
					g = 0.3;
					c *= mix(1.0, 0.05, smoothstep(0.35, 0.95, h));
					ao = mix(0.8, 1.0, smoothstep(0.0, 0.3, h));
				}
			} else c *= 1.0 - smoothstep(0.25, 1.2, -v_w.z);
		}
		if (shape.y > 1.5 && k == 2) { // the stone quays of a river in town
			float dz = -v_w.z;
			if (dz > 0.075) {
				highp float r = dz / 0.19, q = v_d.z / 0.42 + 0.5 * mod(floor(r), 2.0);
				vec3 s = mix(soil[0], soil[1], fract(sin(floor(r) * 12.7 + floor(q) * 78.2) * 43.7) * 0.6);
				float jr = abs(fract(r) - 0.5), jq = abs(fract(q) - 0.5);
				s *= 1.0 - 0.26 * max(smoothstep(0.40, 0.49, jr), smoothstep(0.45, 0.495, jq));
				s *= 0.88 + 0.24 * DT(vec2(v_d.z * 0.22, dz * 0.9), -0.15).g;
				float wl = smoothstep(shape.x - 0.34, shape.x - 0.05, dz);
				c = mix(s, soil[2], wl * 0.75);
				g = mix(0.28, 0.7, wl);
				ao = mix(1.0, 0.72, clamp(dz / shape.x, 0.0, 1.0));
			}
		}
		if (shape.y > 0.5 && shape.y < 1.5 && k == 1) c *= mix(1.0, 0.55, smoothstep(0.3, shape.x, -v_w.z));
#endif
		N = normalize(N + bm * (N.z > 0.3 ? 1.0 : 0.4));
		highp vec3 Ey = CAMERA_POSITION_WORLD.xzy - v_w, V = Ey * inversesqrt(dot(Ey, Ey));
		float sh = 1.0;
		if (dot(N, r3_sun) > -0.12) {
#ifdef SIDE
			float t = smoothstep(-0.2, -0.07, v_w.z) * step(v_w.z, 0.02);
			sh = mix(t < 1.0 ? sun_still(v_w, N) : 1.0, gs.r, t);
#else
			sh = gs.r;
#endif
			if (r3_env.y < 0.25) sh = 1.0;
			if (sh > 0.004) sh = min(sh, sun_move(v_w, vec3(0.0, 0.0, 1.0)));
			if (sh > 0.01) sh *= clouds(v_w.xy);
		}
		ALBEDO = to_screen(film(haze(lit(c, N, v_w, V, g, e, ao, sh), dot(Ey, r3_view.xyz))));
	}
}
