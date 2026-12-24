shader_type canvas_item;
render_mode unshaded, blend_disabled;
// The lens of a miniature: near and far go out of focus, the brightest things glow, the corners rest a little.
// All that is slow was done in two tiny pictures (small, melt): here the whole screen is painted with three looks.
uniform sampler2D world : filter_linear, repeat_disable;
uniform sampler2D melted : filter_linear, repeat_disable;
uniform float dof = 0.92;            // how much of the far and the near melts
uniform float bloom = 0.34;
uniform float vignette = 0.34;
uniform vec4 tint = vec4(1.0, 1.0, 1.0, 0.0);
uniform vec2 screen = vec2(720.0, 1280.0);
uniform vec2 one = vec2(0.001);      // a dot of the picture of the place
uniform float crisp = 0.0;           // gives back the edges that a smaller picture loses

void fragment() {
	vec2 e = UV - 0.5, d2 = abs(e) * 2.0;
	// how far the ground is there, against the point she stands on: the camera leans, so the top of the picture is far
	float y = -e.y * 2.0 * screen.y / max(screen.x, screen.y);
	float deep = 1.249 * y / (1.0 - 0.223 * y);
	float c = smoothstep(0.0, 1.0, clamp((abs(deep) - 0.62) * 1.15, 0.0, 1.0)) * dof;
	c = max(c, max(smoothstep(0.74, 1.0, d2.y) * 0.75, smoothstep(screen.x > screen.y ? 0.8 : 0.88, 1.0, d2.x) * 0.6) * step(0.01, dof));
	vec3 q = textureLod(world, UV, 0.0).rgb;
	if (crisp > 0.0 && c < 0.9) {
		vec3 a = textureLod(world, UV + vec2(one.x, 0.0), 0.0).rgb, b = textureLod(world, UV - vec2(one.x, 0.0), 0.0).rgb;
		vec3 f = textureLod(world, UV + vec2(0.0, one.y), 0.0).rgb, g = textureLod(world, UV - vec2(0.0, one.y), 0.0).rgb;
		// never brighter nor darker than what is around: no halos
		q = clamp(q + (q * 4.0 - a - b - f - g) * crisp, min(q, min(min(a, b), min(f, g))), max(q, max(max(a, b), max(f, g))));
	}
	if (c > 0.004) q = mix(q, textureLod(melted, vec2(UV.x, min(UV.y * 0.66666, 0.66547)), 0.0).rgb, c);
	q += textureLod(melted, vec2(UV.x, max(0.66666 + UV.y * 0.33333, 0.66786)), 0.0).rgb * bloom;
	q = mix(q, q * tint.rgb, tint.a);
	q *= 1.0 - dot(e, e) * vignette;
	highp float g = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
	COLOR = vec4(q + (g - 0.5) / 255.0, 1.0);
}
