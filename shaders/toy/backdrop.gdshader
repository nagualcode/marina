shader_type spatial;
render_mode unshaded, skip_vertex_transform, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
// The sky painted behind an illustrated page: three colours from top to bottom, a few stars, a soft light in the middle.
#include "res://shaders/toy/light.gdshaderinc"
uniform vec4 top : source_color = vec4(0.49, 0.78, 0.96, 1.0);
uniform vec4 middle : source_color = vec4(0.79, 0.92, 0.98, 1.0);
uniform vec4 bottom : source_color = vec4(1.0, 0.95, 0.85, 1.0);
uniform float half_way = 0.6;
uniform float stars = 0.0;
uniform float shape = 1.6;       // wide over high
uniform float rays = 0.0;

varying flat highp float v_now;

void vertex() {
	v_now = r3_env.z;
	POSITION = vec4(VERTEX.xy * 2.0, -0.99999, 1.0);     // behind everything (this renderer counts depth from 1 to -1)
}

float speck(vec2 q, float size) {
	vec2 k = floor(q), f = fract(q) - 0.5;
	float r = fract(sin(dot(k, vec2(127.1, 311.7))) * 43758.5453), a = fract(r * 57.3) * 6.283;
	f -= vec2(cos(a), sin(a)) * 0.28;
	float tw = 0.6 + 0.4 * sin(v_now * (1.0 + r * 2.0) + r * 40.0);
	return r > 0.45 ? smoothstep(size * (0.5 + r), 0.0, length(f)) * tw : 0.0;
}

void fragment() {
	vec2 u = SCREEN_UV;
	// the colours come as light: they are painted as seen
	vec3 a = pow(top.rgb, vec3(1.0 / 2.2)), b = pow(middle.rgb, vec3(1.0 / 2.2)), c = pow(bottom.rgb, vec3(1.0 / 2.2));
	vec3 s = u.y < half_way ? mix(a, b, u.y / half_way) : mix(b, c, (u.y - half_way) / max(1.0 - half_way, 0.001));
	vec2 q = vec2((u.x - 0.5) * shape, u.y - 0.62);
	if (rays > 0.0) {
		float an = atan(q.y, q.x) * 7.0 + v_now * 0.12;
		s += rays * (0.5 + 0.5 * sin(an)) * smoothstep(1.2, 0.1, length(q)) * vec3(1.0, 0.95, 0.8);
	}
	if (stars > 0.0) s += stars * (speck(vec2(u.x * shape, u.y) * 7.0, 0.11) + 0.6 * speck(vec2(u.x * shape, u.y) * 13.0 + 4.0, 0.12)) * vec3(1.0, 0.98, 0.9) * smoothstep(1.0, 0.55, u.y);
	s += (fract(sin(dot(FRAGCOORD.xy, vec2(12.9898, 78.233))) * 43758.5453) - 0.5) / 255.0;
	ALBEDO = to_screen(s);
}
