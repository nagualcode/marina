shader_type canvas_item;
// What the map is painted on: the sea of the region, the night of the dream, or the paper of old Paris.
uniform int kind = 0;                      // 0 sea, 1 space, 2 paper
uniform vec2 dots = vec2(380.0, 560.0);
uniform float corner = 26.0;
uniform vec4 col_a : source_color = vec4(0.75, 0.9, 0.96, 1.0);
uniform vec4 col_b : source_color = vec4(0.55, 0.8, 0.92, 1.0);
uniform vec4 col_c : source_color = vec4(0.48, 0.23, 0.48, 1.0);
global uniform sampler2D r3_det : filter_linear_mipmap, repeat_enable;

float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

void fragment() {
	vec2 p = UV * dots;
	float t = TIME;
	vec4 d = texture(r3_det, p / 520.0);
	vec3 c;
	if (kind == 0) {
		// shallow water: broad slow patches, a net of light, little waves in rows
		float n = texture(r3_det, p / 900.0 + vec2(t * 0.002, t * 0.0013)).r;
		float r = length((UV - 0.5) * vec2(1.0, 1.1));
		c = mix(col_a.rgb, col_b.rgb, smoothstep(0.1, 0.75, r + (n - 0.5) * 0.9));
		float w = texture(r3_det, p / 260.0 + vec2(-t * 0.006, t * 0.004)).a * texture(r3_det, p / 310.0 + vec2(t * 0.005, 0.0)).a;
		c += vec3(0.3, 0.38, 0.38) * smoothstep(0.1, 0.9, w) * 0.16;
		vec2 k = vec2(62.0, 46.0), q = p + vec2(mod(floor(p.y / k.y), 2.0) * k.x * 0.5, 0.0), id = floor(q / k), f = fract(q / k) - 0.5;
		float a = h(id), y = f.y * k.y + sin((f.x * k.x) * 0.34 + a * 6.0 + t * 0.9) * 2.0 + (a - 0.5) * 18.0;
		c = mix(c, vec3(1.0), smoothstep(1.7, 0.5, abs(y)) * smoothstep(0.26, 0.16, abs(f.x)) * step(0.45, a) * 0.6);
	} else if (kind == 1) {
		float n = texture(r3_det, p / 700.0 + t * 0.0012).r, m = texture(r3_det, p / 380.0 + 0.37 - t * 0.0016).r;
		c = mix(col_a.rgb, col_b.rgb, clamp(UV.y * 1.1 + (n - 0.5) * 0.7, 0.0, 1.0));
		c = mix(c, col_c.rgb, smoothstep(0.45, 0.85, m) * 0.6 * smoothstep(1.1, 0.2, length(UV - vec2(0.75, 0.8))));
		c += vec3(0.1, 0.34, 0.45) * exp(-dot(UV - vec2(0.2, 0.2), UV - vec2(0.2, 0.2)) * 9.0) * 0.5;
		for (int i = 0; i < 2; i++) {
			float s = i == 0 ? 34.0 : 58.0;
			vec2 id = floor(p / s), f = fract(p / s) - 0.5;
			float k = h(id + float(i) * 9.0);
			if (k > 0.5) {
				f -= (vec2(h(id + 3.1), h(id + 7.7)) - 0.5) * 0.7;
				float tw = 0.5 + 0.5 * sin(t * (1.0 + k * 2.0) + k * 50.0), l = length(f) * s;
				c += vec3(1.0, 0.97, 0.9) * (smoothstep(1.7, 0.4, l) + 0.35 * smoothstep(5.0, 0.0, l) * step(0.86, k)) * tw;
			}
		}
	} else {
		c = mix(col_a.rgb, col_b.rgb, smoothstep(0.3, 0.8, length(UV - 0.5)) * 0.55 + (d.r - 0.5) * 0.25);
	}
	// the grain of the paper, and a soft light from the top left
	c *= 0.965 + 0.07 * texture(r3_det, p / 90.0).g;
	c += 0.035 * (1.0 - UV.x - UV.y) + 0.02;
	vec2 e = min(p, dots - p);
	float o = length(max(vec2(corner) - e, 0.0)) - corner;
	COLOR = vec4(c, clamp(0.5 - o / max(fwidth(p.x), 0.0001), 0.0, 1.0) * COLOR.a);
}
