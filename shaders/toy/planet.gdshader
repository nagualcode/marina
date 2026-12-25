shader_type canvas_item;
render_mode unshaded, blend_disabled;
// The ringed planet of the dream: its bands, its ring behind it and in front. (The colours already have the alpha in them)
uniform vec2 size = vec2(0.56, 0.33);      // how much of the sky the picture takes, in heights of the screen

vec4 over(vec4 a, vec3 c, float k) { return vec4(a.rgb * (1.0 - k) + c * k, a.a + k - a.a * k); }

void fragment() {
	vec2 e = (UV - 0.5) * size * vec2(1.0, -1.0);
	float R = 0.135, w = length(e), ca = cos(0.35), sa = sin(0.35);
	vec2 rr = vec2(e.x * ca - e.y * sa, e.x * sa + e.y * ca);
	float ring = length(vec2(rr.x, rr.y * 4.4)) / R, rg = smoothstep(1.45, 1.5, ring) * (1.0 - smoothstep(2.05, 2.1, ring)) * (0.75 + 0.25 * sin(ring * 24.0)) * 0.68;
	vec3 gold = vec3(1.0, 0.84, 0.65), n = vec3(e / R, sqrt(max(0.0, 1.0 - dot(e, e) / (R * R))));
	float l = pow(max(dot(n, normalize(vec3(-0.55, 0.5, 0.7))) * 0.5 + 0.5, 0.0), 2.0);
	vec3 band = mix(vec3(0.96, 0.62, 0.46), vec3(1.0, 0.82, 0.62), smoothstep(-0.2, 0.2, sin(rr.y / R * 9.0 + sin(rr.x / R * 3.0) * 0.4)));
	vec4 c = vec4(0.0);
	if (rr.y >= 0.0) c = over(c, gold, rg);
	c = over(c, band * (0.17 + 0.78 * l) + vec3(1.0, 0.9, 0.74) * pow(l, 30.0) * 0.13, 1.0 - smoothstep(R - 0.002, R + 0.002, w));
	if (rr.y < 0.0) c = over(c, gold, rg);
	COLOR = c;
}
