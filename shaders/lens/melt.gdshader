shader_type canvas_item;
render_mode unshaded, blend_disabled;
// What the lens needs, worked out once for each dot of the tiny picture instead of for each dot of the screen.
// The upper two thirds: the place out of focus. The lower third, half as fine: the halo of the brightest things.
uniform sampler2D small : filter_linear, repeat_disable;
uniform vec2 dots = vec2(126.0, 280.0);          // of the tiny picture

vec2 ring(int i) {
	float a = 0.62832 * (float(i) + 0.5);
	return vec2(cos(a), sin(a)) * (i % 2 == 0 ? 1.35 : 2.5);
}

void fragment() {
	vec3 c = vec3(0.0);
	if (UV.y < 0.66666) {
		vec2 u = vec2(UV.x, UV.y * 1.5);
		for (int i = 0; i < 10; i++) c += textureLod(small, u + ring(i) / dots, 0.0).rgb;
		c = mix(c * 0.1, textureLod(small, u, 0.0).rgb, 0.2);
	} else {
		vec2 u = vec2(UV.x, (UV.y - 0.66666) * 3.0) * dots;
		for (int i = 0; i < 10; i++) {
			vec3 b = textureLod(small, floor(u + ring(i) * 2.4 + 0.5) / dots, 0.0).rgb;      // on a corner: four dots at once
			c += b * smoothstep(0.8, 1.05, max(b.r, max(b.g, b.b)));
		}
		c *= 0.1;
	}
	COLOR = vec4(c, 1.0);
}
