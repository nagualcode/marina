shader_type canvas_item;
render_mode unshaded, blend_disabled;
// The world behind a page or a challenge, as the lens melted it (the upper two thirds of shaders/lens/melt.gdshader),
// a little softer still, with a veil over it.
uniform vec4 veil = vec4(0.1, 0.07, 0.2, 0.62);
uniform vec4 tint = vec4(1.0, 1.0, 1.0, 0.0);

void fragment() {
	vec2 d = vec2(TEXTURE_PIXEL_SIZE.x, TEXTURE_PIXEL_SIZE.y) * 2.1, u = vec2(UV.x, UV.y * 0.6656);
	vec2 a = d * vec2(1.0, 0.35), b = d * vec2(-0.35, 1.0);
	vec3 c = texture(TEXTURE, u).rgb * 0.28 + (texture(TEXTURE, vec2(u.x + a.x, min(u.y + a.y, 0.6656))).rgb + texture(TEXTURE, u - a).rgb
		+ texture(TEXTURE, vec2(u.x + b.x, min(u.y + b.y, 0.6656))).rgb + texture(TEXTURE, u - b).rgb) * 0.18;
	c = mix(c, c * tint.rgb, tint.a);
	vec2 q = UV - vec2(0.5, 0.52);
	c = mix(c, veil.rgb, clamp(veil.a + dot(q, q) * 0.5, 0.0, 0.94));
	COLOR = vec4(c + (fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715)))) - 0.5) / 255.0, 1.0);
}
