// One mould bends into every size: a rounded box keeps the same edge whatever its measures, a capsule its round ends,
// a cylinder its bevel, a ring its thickness. The mesh only says where on the mould a point is (UV.y: which mould).

void bend(int k, vec3 P, vec3 A, highp vec4 S, out highp vec3 p, out vec3 n) {
	if (k == 0) { p = P; n = A; }
	else if (k == 1) { p = P * (S.xyz - S.w) + A * S.w; n = A; }
	else if (k == 2) {
		highp float al = asin(clamp((S.y - S.z) / S.x, -0.95, 0.95));
		highp float l = P.x < 0.5 ? mix(-1.5707963, al, P.y) : mix(al, 1.5707963, P.y);
		highp float r = P.x < 0.5 ? S.y : S.z;
		n = vec3(A.xy * cos(l), sin(l));
		p = n * r + vec3(0.0, 0.0, P.x * S.x);
	} else if (k == 3) {
		highp float al = asin(clamp((S.x - S.y) / max(S.z, 0.0001), -0.95, 0.95));
		highp float l = P.x < 0.5 ? mix(-1.5707963, al, P.y) : mix(al, 1.5707963, P.y);
		highp float r = max((P.x < 0.5 ? S.x : S.y) - S.w, 0.0);
		n = vec3(A.xy * cos(l), sin(l));
		p = vec3(A.xy * (r * P.z + cos(l) * S.w * P.z), (P.x < 0.5 ? S.w : S.z - S.w) + sin(l) * S.w);
		if (P.z < 0.5) n = vec3(0.0, 0.0, P.x * 2.0 - 1.0);
	} else {
		highp float t = S.w + P.x * S.z, c = cos(t), s = sin(t);
		vec3 rd = vec3(c, s, 0.0);
		n = rd * cos(P.y) + vec3(0.0, 0.0, sin(P.y));
		p = rd * S.x + n * S.y;
	}
}

// a steady breeze with gusts rolling across the place
highp vec2 breeze(highp vec2 q) {
	highp float t = r3_env.z, a = dot(q, r3_wind.xy) * 0.42 - t * 1.3, s = max(0.0, sin(a)), s2 = s * s;
	highp float g = s2 * s2 * s2 * (0.55 + 0.45 * sin(t * 0.21));
	return r3_wind.xy * (r3_wind.z * (0.28 + 0.12 * sin(t * 0.7 + q.x * 0.3)) + g * r3_wind.w) * (1.0 + 0.25 * sin(t * 4.0 + q.x * 3.0 + q.y * 2.0));
}

// what each copy carries besides its place and size: colour, light of its own, shine, sway, pattern
void unpack_copy(highp vec4 q, out vec4 col, out vec4 mat) {
	highp vec3 h = floor(q.xyz / 256.0), l = q.xyz - h * 256.0;
	vec3 c = l / 255.0;
	highp float g1 = floor(h.y / 4.0), g0 = h.y - g1 * 4.0;                  // two bits of shine, one of light
	highp float w = floor(q.w / 2.0), e4 = q.w - w * 2.0, pat = floor(w / 64.0), sw = w - pat * 64.0;
	float em = (g1 + 2.0 * h.z + 16.0 * e4) / 31.0 * 2.0;
	col = vec4(c * c, em * em);
	mat = vec4((h.x + 8.0 * g0) / 31.0, sw, pat, 1.0);
}
