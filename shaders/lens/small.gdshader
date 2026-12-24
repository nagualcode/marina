shader_type canvas_item;
render_mode unshaded, blend_disabled;
// The place in a tiny picture, 280 dots high: every one of them is the mean of all that it covers, so that nothing flickers.
uniform sampler2D world : filter_linear, repeat_disable;
uniform vec2 dots = vec2(126.0, 280.0);          // of this picture

void fragment() {
	vec2 one = 0.25 / dots;
	vec3 c = vec3(0.0);
	for (int y = 0; y < 4; y++)
		for (int x = 0; x < 4; x++)
			c += textureLod(world, UV + (vec2(float(x), float(y)) - 1.5) * one, 0.0).rgb;
	COLOR = vec4(c * 0.0625, 1.0);
}
