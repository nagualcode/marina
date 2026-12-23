shader_type canvas_item;
// The lens of a miniature: near and far go out of focus, the brightest things glow, the corners rest a little.

uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform float dof = 0.92;            // how much of the far and the near melts
uniform float bloom = 0.34;
uniform float vignette = 0.34;
uniform vec4 tint = vec4(1.0, 1.0, 1.0, 0.0);
uniform float soft = 3.0;            // which of the smaller pictures is about 280 lines high
uniform vec2 screen = vec2(720.0, 1280.0);
uniform int looks = 8;

void fragment() {
	vec2 uv = SCREEN_UV;
	vec3 q = textureLod(screen_tex, uv, 0.0).rgb;
	vec2 e = uv - 0.5, d2 = abs(e) * 2.0;
	float maj = max(screen.x, screen.y);
	// how far the ground is there, against the point she stands on: the camera leans, so the top of the picture is far
	float y = -e.y * 2.0 * screen.y / maj;
	float deep = 1.249 * y / (1.0 - 0.223 * y);
	float c = smoothstep(0.0, 1.0, clamp((abs(deep) - 0.62) * 1.15, 0.0, 1.0)) * dof;
	c = max(c, max(smoothstep(0.74, 1.0, d2.y) * 0.75, smoothstep(screen.x > screen.y ? 0.8 : 0.88, 1.0, d2.x) * 0.6) * step(0.01, dof));
	vec2 one = vec2(1.0, screen.x / screen.y) / screen.x * exp2(soft);
	vec3 glow = vec3(0.0), melt = vec3(0.0);
	if (looks > 0) {
		float n = float(looks);
		for (int i = 0; i < looks; i++) {
			float a = 6.2832 * (float(i) + 0.5) / n;
			vec2 o = vec2(cos(a), sin(a)) * one * (i % 2 == 0 ? 1.35 : 2.5);
			if (c > 0.01) melt += textureLod(screen_tex, uv + o, soft).rgb;
			vec3 b = textureLod(screen_tex, uv + o * 2.4, soft + 1.0).rgb;
			glow += b * smoothstep(0.8, 1.05, max(b.r, max(b.g, b.b)));
		}
		melt /= n;
		glow /= n;
		if (c > 0.01) q = mix(q, mix(melt, textureLod(screen_tex, uv, soft).rgb, 0.2), c);
	}
	q += glow * bloom;
	q = mix(q, q * tint.rgb, tint.a);
	q *= 1.0 - dot(e, e) * vignette;
	highp float g = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
	COLOR = vec4(q + (g - 0.5) / 255.0, 1.0);
}
