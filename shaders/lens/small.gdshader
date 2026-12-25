shader_type canvas_item;
render_mode unshaded, blend_disabled;
// The place in a tiny picture: every dot of it is the mean of all that it covers, so that nothing flickers.
uniform mediump sampler2D world : filter_linear, repeat_disable;
uniform highp vec2 dots = vec2(126.0, 280.0);          // of this picture
uniform int looks = 4;                                 // across and down: each one sees two dots of the place by two

void fragment() {
	highp float n = float(looks), o = (n - 1.0) * 0.5;
	highp vec2 one = 1.0 / (n * dots);
	mediump vec3 c = vec3(0.0);
	for (int y = 0; y < looks; y++)
		for (int x = 0; x < looks; x++)
			c += textureLod(world, UV + (vec2(float(x), float(y)) - o) * one, 0.0).rgb;
	COLOR = vec4(c / (n * n), 1.0);
}
