// Leaves, wood, stone, brick, slate, zinc and the windows of Paris, worked out on the spot. (Without CELLS: only the houses)

#ifdef CELLS
mediump vec4 leaf(highp vec3 q, mediump vec3 w) {
	// the height and its slope along the three axes, mixed by the way the surface faces
	mediump vec3 a = texture(r3_cel, q.xy + 0.1).xyz, b = texture(r3_cel, q.yz + 0.3).xyz, c = texture(r3_cel, q.xz + 0.7).xyz;
	mediump float h = a.x * w.z + b.x * w.x + c.x * w.y, t = clamp(h * 2.381, 0.0, 1.0);
	a = a * w.z - 0.5 * w.z; b = b * w.x - 0.5 * w.x; c = c * w.y - 0.5 * w.y;
	return vec4(vec3(a.y + c.y, a.z + b.y, b.z + c.z) * (6.0 * t * (1.0 - t) * 2.381), t * t * (3.0 - 2.0 * t));
}
#endif
mediump float rock(highp vec3 q) { return texture(r3_det, q.xy * 0.45 + q.z * 0.6).r; }
mediump vec3 bump_n(highp vec3 W, mediump vec3 N, mediump float hx, mediump float hy, mediump float k) {
	highp vec3 sx = dFdx(W), sy = dFdy(W), a = cross(sy, N), b = cross(N, sx);
	highp float d = dot(sx, a);
	return normalize(abs(d) * N - sign(d) * (hx * a + hy * b) * k);
}

#ifdef WALLS
#define IN(d, w) smoothstep(-(w), (w), (d))
highp float hsh(highp vec3 q) { return fract(sin(dot(q, vec3(12.71, 78.23, 37.72))) * 437.585); }
// Which side of the box a point is on, from which way it faces and how the box is turned: one of the two that look across it or not;
// how much it is a side at all; the same on all of a side. And whether the courses of a roof run along the other axis
mediump vec3 side_of(mediump vec3 N, mediump vec2 R) {
	mediump vec2 ax = R / max(length(R), 1e-4), an = abs(vec2(dot(N.xy, ax), dot(N.xy, vec2(-ax.y, ax.x))));
	return vec3(an.x > an.y ? 1.0 : 0.0, smoothstep(0.95, 0.99, max(an.x, an.y)), (an.x > an.y) == (abs(ax.x) > 0.7) ? 1.0 : 0.0);
}
// 10 cut stone with tall windows, 11 brick tied with stone, 12 slates, 13 zinc, 14 blocks of stone.
// A box knows its size, so its windows always come out even. F: side_of; nz: how much it faces up
mediump vec3 wall(mediump vec3 a, int p, mediump vec3 F, mediump float nz, highp vec3 W0, highp vec3 L, highp vec4 S, inout mediump float g, inout mediump float em) {
	bool sd = F.x > 0.5;
	if (p < 12) {
		mediump float lt = em; em = 0.0;
		mediump float fl = F.y;
		highp vec3 fw = fwidth(L);
		if (fl <= 0.0) return p == 11 ? mix(a, vec3(0.80, 0.68, 0.50), 0.75) : a;
		highp float u = sd ? L.y + S.y : L.x + S.x, W = 2.0 * (sd ? S.y : S.x), v = L.z + S.z, H = 2.0 * S.z;
		mediump float wu = max(sd ? fw.y : fw.x, 0.0025), wv = max(fw.z, 0.0025);
		highp float n = max(1.0, floor(W / (p == 10 ? 0.62 : 0.70) + 0.35)), m = max(1.0, floor(H / 0.72 + 0.4));
		highp float cw = W / n, ch = H / m, iu = floor(u / cw), iv = floor(v / ch);
		mediump float xs = u - (iu + 0.5) * cw, x = abs(xs), y = v - iv * ch, c = ch, hw = 0.128, z0 = 0.13, z1 = c - 0.15;
		mediump vec3 st = p == 10 ? a * 1.13 : vec3(0.83, 0.71, 0.53);
		mediump float far = 1.0 - smoothstep(0.012, 0.035, wv);
		if (p == 10) {
			mediump float j = abs(fract(v / 0.144) - 0.5) * 0.144;
			a *= 1.0 - 0.13 * far * IN(j - 0.0665, wv * 0.7);
			a = mix(a, st, 1.0 - IN(min(y, c - y) - 0.028, wv));
			a *= 1.0 - 0.2 * IN(y - c + 0.075, wv) * IN(c - 0.03 - y, wv);
		} else {
			highp float r = v / 0.062;
			mediump float w = fract(u / 0.15 + 0.5 * mod(floor(r), 2.0));
			a *= mix(1.0, (0.9 + 0.2 * hsh(vec3(floor(r), floor(u / 0.15 + 0.5 * mod(floor(r), 2.0)), 0.0))) * (1.0 - 0.22 * max(1.0 - IN(abs(fract(r) - 0.5) * -1.0 + 0.42, 0.12), 1.0 - IN(0.46 - abs(w - 0.5), 0.05))), far);
			mediump float t = step(0.5, fract(v * 3.47)) * 0.045;
			mediump float q = max(IN(hw + 0.05 + t - x, wu) * IN(y - 0.06, wv) * IN(c - 0.05 - y, wv), max(IN(0.06 + t - min(u, W - u), wu), 1.0 - IN(min(y, c - y) - 0.036, wv)));
			a = mix(a, st, q);
			a *= 1.0 - 0.16 * IN(y - c + 0.09, wv) * IN(c - 0.05 - y, wv);
		}
		if (x > hw + 0.07 + wu || y < z0 - 0.035 - wv || y > z1 + 0.05 + wv) return a;         // half of a wall is only wall
		highp float h = hsh(vec3(iu, iv, S.x * 3.1 + S.z * 1.7 + (sd ? 5.0 : 0.0)));
		mediump float fy = IN(y - z0 + 0.035, wv) * IN(z1 + 0.05 - y, wv), fr = IN(hw + 0.045 - x, wu) * fy, gl = IN(hw - x, wu) * IN(y - z0, wv) * IN(z1 - y, wv);
		a = mix(a, st * 1.06, fr);
		a *= 1.0 - 0.3 * IN(x - hw - 0.045, wu) * IN(hw + 0.07 - x, wu) * fy * far;
		// the glass, its curtains, its thin white bars
		mediump vec3 k = mix(vec3(0.035, 0.06, 0.10), vec3(0.17, 0.28, 0.38), clamp(y / c * 0.7 + h * 0.35, 0.0, 1.0));
		mediump float hot = step(h, lt), cu = step(0.45, fract(h * 7.3)) * IN(x - 0.045 - 0.05 * fract(h * 13.7) - 0.03 * (y - z0) / c, wu + 0.004);
		k = mix(k, vec3(0.62, 0.56, 0.47), cu * 0.85);
		k = mix(k, vec3(1.0, 0.62, 0.22) * (1.0 - 0.25 * cu), hot);
		mediump float bar = max(IN(0.0085 - x, wu * 0.8), max(IN(0.007 - abs(y - mix(z0, z1, 0.36)), wv * 0.8), IN(0.007 - abs(y - mix(z0, z1, 0.70)), wv * 0.8)));
		if (p == 11) bar = max(bar, max(IN(0.006 - abs(x - 0.064), wu * 0.8), IN(0.006 - abs(y - mix(z0, z1, 0.18)), wv * 0.8)));
		k = mix(k, vec3(0.86, 0.83, 0.77), max(bar, IN(x - hw + 0.017, wu)) * 0.92);
		k *= 1.0 - 0.5 * (1.0 - hot * 0.7) * (1.0 - smoothstep(0.0, 0.085, z1 - y)) - 0.28 * (1.0 - hot) * (1.0 - smoothstep(0.0, 0.05, xs + hw));
		a = mix(a, k, gl);
		g = mix(g, 0.93, gl * (1.0 - cu * 0.8) * (1.0 - bar));
		em = gl * hot * 0.85 * (1.0 - bar * 0.6);
		// a little iron balcony under each window
		if (p == 10) {
			mediump float r1 = z0 + 0.15, ir = max(IN(0.0095 - abs(y - r1), wv), IN(0.008 - abs(y - z0 + 0.012), wv));
			mediump float bs = mix(0.42, IN(0.0075 - abs(fract(x / 0.043) * 0.043 - 0.0215), wu * 0.8), 1.0 - smoothstep(0.012, 0.026, wu));
			ir = max(ir, bs * IN(r1 - y, wv) * IN(y - z0 + 0.012, wv)) * IN(hw + 0.05 - x, wu);
			a = mix(a, vec3(0.022, 0.026, 0.036), ir * 0.95);
			em *= 1.0 - ir;
		}
		return a;
	}
	highp float al = F.z > 0.5 ? W0.y : W0.x;
	if (p == 12) {
		highp float r = W0.z * 8.0;
		mediump float st = 1.0 - smoothstep(0.6, 0.92, nz), f = st * (1.0 - smoothstep(0.25, 0.7, fwidth(r)));
		highp float s = al * 4.6 + 0.5 * mod(floor(r), 2.0);
		a *= mix(1.0, (0.86 + 0.26 * hsh(vec3(floor(r), floor(s), 1.0))) * (1.0 - 0.34 * IN(0.13 - fract(r), 0.06)) * (1.0 - 0.2 * IN(0.06 - abs(fract(s) - 0.5), 0.04)), f);
		g = 0.55;
		return a;
	}
	if (p == 13) {
		highp float s = al * 3.9;
		mediump float w = fwidth(s), d = abs(fract(s) - 0.5), f = 1.0 - smoothstep(0.2, 0.5, w);
		a *= 1.0 + f * (0.24 * IN(0.05 - d, w) - 0.2 * IN(0.1 - abs(d - 0.1), w) * step(0.05, d));
		g = 0.6;
		return a;
	}
	if (p == 14) {
		highp float r = W0.z / 0.2, s = al / 0.38 + 0.5 * mod(floor(r), 2.0);
		mediump float wr = fwidth(r), f = 1.0 - smoothstep(0.2, 0.6, wr), u = 1.0 - smoothstep(0.7, 0.95, nz), k = rock(W0);
		mediump float jr = abs(fract(r) - 0.5), js = abs(fract(s) - 0.5);
		a *= (0.9 + 0.2 * k) * mix(1.0, (0.93 + 0.14 * hsh(vec3(floor(r), floor(s), 2.0))) * (1.0 - 0.2 * max(IN(jr - 0.455, wr * 0.6), IN(js - 0.475, wr * 0.35))), f * u);
	}
	return a;
}
#endif

#ifdef CELLS
// the skin of a shape: changes its colour, which way it faces, its shine
void skin(int p, inout mediump vec3 a, inout mediump vec3 N, inout mediump float g, inout mediump float em, out mediump float cv, highp vec3 W, highp vec3 L, highp vec4 S, mediump vec2 R, mediump vec3 V) {
	cv = 1.0;
	if (p == 0) return;
	if (p == 1 || p == 6) {
		bool fa = p == 6;
		mediump vec3 w = abs(N);
		w *= w; w *= w; w /= w.x + w.y + w.z;
		mediump vec4 h = leaf(L * (fa ? 0.47 : 0.24), w);
		a *= fa ? mix(vec3(0.93, 0.80, 0.68), vec3(1.07), h.w) : vec3(mix(0.76, 1.08, h.w));
		mediump vec3 G = vec3(h.x * R.x - h.y * R.y, h.x * R.y + h.y * R.x, h.z * length(R)) * 0.4424;
		mediump vec3 M = normalize(N - G + N * dot(G, N));
		// a crease never turns away from the eye more than the leaf itself, so its walls stay green instead of mirroring the sun
		mediump float n0 = min(dot(N, V), 0.5), n1 = dot(M, V);
		N = n1 < n0 ? normalize(M + V * (n0 - n1)) : M;
		cv = fa ? 0.45 + 0.55 * h.w : h.w;
	} else if (p == 2) {
		a *= 0.9 + 0.2 * texture(r3_det, vec2(L.x * 0.35 + L.y * 0.35, L.z * 3.0)).b;
	} else if (p == 3) {
		mediump float k = rock(W);
		a *= 0.86 + 0.28 * k;
		N = bump_n(W, N, dFdx(k), dFdy(k), 0.09);
	} else if (p == 4) {
		mediump float k = abs(fract(atan(L.y, L.x) * 0.63662) - 0.5) * 2.0 - 0.5, w = (fwidth(L.x) + fwidth(L.y)) * 0.9 / max(length(L.xy), 0.04);
		a = mix(a, vec3(0.98, 0.95, 0.9), smoothstep(-w, w, k));
	} else if (p == 5) {
		a *= 0.94 + 0.12 * step(0.5, fract(L.z * 4.0));
	}
#ifdef WALLS
	else if (p > 9) a = wall(a, p, side_of(N, R), N.z, W, L, S, g, em);
#endif
}
#endif
