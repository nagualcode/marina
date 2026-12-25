// The tiny picture of the place, out of focus.
uniform mediump sampler2D small : filter_linear, repeat_disable;
uniform highp vec2 dots = vec2(126.0, 280.0);    // how many it has
uniform highp float wide = 1.0;                  // how far around to look, in its dots

highp vec2 ring(int i) {
	highp float a = 0.62832 * (float(i) + 0.5);
	return vec2(cos(a), sin(a)) * (i % 2 == 0 ? 1.35 : 2.5);
}
mediump vec3 out_of_focus(highp vec2 u) {
	mediump vec3 c = vec3(0.0);
	for (int i = 0; i < 10; i++) c += textureLod(small, u + ring(i) * wide / dots, 0.0).rgb;
	return mix(c * 0.1, textureLod(small, u, 0.0).rgb, 0.2);
}
