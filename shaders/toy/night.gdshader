shader_type canvas_item;
render_mode unshaded, blend_disabled;
// The night of the dream, all that is wide and soft in it: three colours, two nebulae, the glow around the planet and a wave of light.
uniform vec3 c0 = vec3(0.5);
uniform vec3 c1 = vec3(0.5);
uniform vec3 c2 = vec3(0.5);
uniform float aspect = 0.5;

vec3 to_screen(vec3 c) { vec3 t = max(1.0 - 3.5533 * c, 0.0); return c + 0.02516 * t * t; }

void fragment() {
	vec2 v = vec2(UV.x, 1.0 - UV.y);
	vec3 c = mix(mix(c0, c1, smoothstep(0.0, 0.75, UV.y)), c2, smoothstep(0.35, 1.0, UV.y));
	vec2 d = vec2(v.x - 0.22, v.y - 0.7);
	c += vec3(0.42, 0.13, 0.3) * exp(-dot(d, d) * 7.0) * 0.55;
	d = vec2(v.x - 0.85, v.y - 0.3);
	c += vec3(0.1, 0.34, 0.45) * exp(-dot(d, d) * 6.0) * 0.5;
	float w = length(vec2((v.x - 0.82) * aspect, v.y - 0.8)), wave = v.y - 0.62 - 0.16 * sin(v.x * 3.2 + 1.0) - 0.04 * sin(v.x * 9.0);
	c += vec3(1.0, 0.62, 0.45) * exp(-w * w * 14.0) * 0.14;
	c += mix(vec3(0.16, 0.34, 0.55), vec3(0.45, 0.18, 0.46), v.x) * exp(-wave * wave * 55.0) * 0.3 * smoothstep(0.135, 0.351, w);
	COLOR = vec4(to_screen(c) + (fract(sin(dot(FRAGCOORD.xy, vec2(12.9898, 78.233))) * 43758.5453) - 0.5) / 255.0, 1.0);
}
