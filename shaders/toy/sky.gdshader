shader_type sky;
render_mode disable_fog;
// What is behind a place that floats: the open sky of the hill and of the towers, or the night of the dream with its
// nebulae, stars, a ringed planet and the odd shooting star.

global uniform vec4 r3_env;
global uniform vec4 r3_soft;
uniform int kind = 0;                 // 0 one colour, 1 sky, 2 space
uniform vec3 c0 = vec3(0.5);
uniform vec3 c1 = vec3(0.5);
uniform vec3 c2 = vec3(0.5);
uniform float aspect = 0.5;
uniform vec2 pan = vec2(0.0);

highp float h(highp vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
vec3 to_screen(vec3 c) { vec3 t = max(1.0 - 3.5533 * c, 0.0); return c + 0.02516 * t * t; }

void sky() {
	vec2 v = vec2(SCREEN_UV.x, 1.0 - SCREEN_UV.y);
	highp vec2 q = vec2(v.x * aspect, v.y);
	float y = 1.0 - v.y;
	vec3 c = c0;
	if (kind > 0) c = mix(mix(c0, c1, smoothstep(0.0, 0.75, y)), c2, smoothstep(0.35, 1.0, y));
	if (kind > 1) {
		highp float t = r3_env.z;
		vec2 d = vec2(v.x - 0.22, v.y - 0.7);
		c += vec3(0.42, 0.13, 0.3) * exp(-dot(d, d) * 7.0) * 0.55;
		d = vec2(v.x - 0.85, v.y - 0.3);
		c += vec3(0.1, 0.34, 0.45) * exp(-dot(d, d) * 6.0) * 0.5;
		for (int i = 0; i < 3; i++) {
			float s = 9.0 + float(i) * 8.0;
			highp vec2 g = q * s + pan * (1.0 + float(i) * 0.6), id = floor(g), r = fract(g) - 0.5;
			highp float k = h(id + float(i) * 17.0);
			if (k > 0.72) {
				vec2 e = vec2(h(id + 3.1) - 0.5, h(id + 7.7) - 0.5) * 0.7;
				float w = length(r - e), tw = 0.6 + 0.4 * sin(t * (1.0 + k * 3.0) + k * 40.0);
				c += vec3(1.0, 0.96, 0.9) * smoothstep(0.055 + 0.03 * k, 0.0, w) * tw * (0.9 - 0.22 * float(i));
			}
		}
		// the planet, its bands, its ring in front and behind
		highp vec2 pc = vec2(aspect * 0.82, 0.8) - pan * 0.03, e = q - pc;
		float R = 0.135, w = length(e), ca = cos(0.35), sa = sin(0.35);
		vec2 rr = vec2(e.x * ca - e.y * sa, e.x * sa + e.y * ca);
		float ring = length(vec2(rr.x, rr.y * 4.4)) / R;
		float rg = smoothstep(1.45, 1.5, ring) * (1.0 - smoothstep(2.05, 2.1, ring));
		rg *= 0.75 + 0.25 * sin(ring * 24.0);
		bool front = rr.y < 0.0;
		c += vec3(1.0, 0.62, 0.45) * exp(-w * w * 14.0) * 0.14;
		if (!front) c = mix(c, vec3(1.0, 0.84, 0.65), rg * 0.68);
		if (w < R + 0.004) {
			vec3 n = vec3(e / R, sqrt(max(0.0, 1.0 - dot(e, e) / (R * R))));
			float l = pow(dot(n, normalize(vec3(-0.55, 0.5, 0.7))) * 0.5 + 0.5, 2.0);
			vec3 pb = mix(vec3(0.96, 0.62, 0.46), vec3(1.0, 0.82, 0.62), smoothstep(-0.2, 0.2, sin(rr.y / R * 9.0 + sin(rr.x / R * 3.0) * 0.4)));
			c = mix(c, pb * (0.17 + 0.78 * l) + vec3(1.0, 0.9, 0.74) * pow(l, 30.0) * 0.13, 1.0 - smoothstep(R - 0.002, R + 0.002, w));
		}
		if (front) c = mix(c, vec3(1.0, 0.84, 0.65), rg * 0.68);
		float wv = v.y - 0.62 - 0.16 * sin(v.x * 3.2 + 1.0) - 0.04 * sin(v.x * 9.0);
		c += mix(vec3(0.16, 0.34, 0.55), vec3(0.45, 0.18, 0.46), v.x) * exp(-wv * wv * 55.0) * 0.3 * smoothstep(R, R * 2.6, w);
		highp float ph = fract(t * 0.07);
		if (ph < 0.09) {
			float u = ph / 0.09;
			highp float sd = floor(t * 0.07);
			highp vec2 s0 = vec2(h(vec2(sd, 1.0)) * aspect * 0.7, 0.95 - h(vec2(sd, 2.0)) * 0.2);
			vec2 dr = normalize(vec2(0.8, -0.45)), z = q - (s0 + dr * u * 0.55);
			float al = dot(z, dr), ac = abs(dot(z, vec2(-dr.y, dr.x)));
			c += vec3(1.0, 0.97, 0.9) * smoothstep(0.0035, 0.0, ac) * smoothstep(-0.14, 0.0, al) * step(al, 0.0) * (1.0 - u);
		}
	}
	COLOR = to_screen(c);
}
