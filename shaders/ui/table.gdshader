shader_type canvas_item;
render_mode unshaded;
// What the book lies on: a photograph of the picnic cloth, and over it the shade of a tree that moves with the wind.
uniform vec2 crop = vec2(1.0);                 // how much of the photograph fits this screen
uniform float wide = 1.0;                      // the shape of the screen
uniform float now = 0.0;

float leaf(vec2 p) {
	vec2 i = floor(p), f = fract(p) - 0.5;
	vec2 h = fract(sin(vec2(dot(i, vec2(12.7, 31.1)), dot(i, vec2(26.9, 18.3)))) * 437.5);
	vec2 o = (h - 0.5) * 0.5 + 0.06 * sin(now * (0.5 + h) + h.yx * 6.0);
	return smoothstep(0.52, 0.10, length((f - o) * vec2(1.0, 1.3)));
}

void fragment() {
	vec3 c = texture(TEXTURE, (UV - 0.5) * crop + 0.5).rgb;
	vec2 p = vec2(UV.x * wide, UV.y) * 3.1 + vec2(0.05 * sin(now * 0.31), 0.04 * sin(now * 0.23));
	float shade = max(leaf(p), 0.8 * leaf(p * 1.6 + 7.3)) * smoothstep(1.35, 0.1, length(UV - vec2(0.12, 0.05)));
	c *= mix(vec3(1.0), vec3(0.70, 0.76, 0.86), shade * 0.75);
	c *= 1.0 - 0.30 * smoothstep(0.35, 0.95, length((UV - 0.5) * vec2(1.0, 1.1)));
	COLOR = vec4(c, 1.0);
}
