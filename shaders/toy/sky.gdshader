shader_type sky;
render_mode disable_fog;
// What is behind a place that floats: the open sky of the hill and of the towers, or the night of the dream, that comes painted
// beforehand (scripts/art/night_sky.gd).

uniform int kind = 0;                 // 0 one colour, 1 sky, 2 the night
uniform vec3 c0 = vec3(0.5);
uniform vec3 c1 = vec3(0.5);
uniform vec3 c2 = vec3(0.5);
uniform mediump sampler2D night : filter_linear, repeat_disable;

vec3 to_screen(vec3 c) { vec3 t = max(1.0 - 3.5533 * c, 0.0); return c + 0.02516 * t * t; }

void sky() {
	if (kind == 2) COLOR = textureLod(night, SCREEN_UV, 0.0).rgb;
	else {
		vec3 c = c0;
		if (kind > 0) c = mix(mix(c0, c1, smoothstep(0.0, 0.75, SCREEN_UV.y)), c2, smoothstep(0.35, 1.0, SCREEN_UV.y));
		COLOR = to_screen(c);
	}
}
