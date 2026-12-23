shader_type canvas_item;
// The world behind a page or a challenge: photographed once, soft, with a veil over it.
uniform vec4 veil : source_color = vec4(0.1, 0.07, 0.2, 0.62);
uniform float soft = 1.0;

void fragment() {
	vec2 d = TEXTURE_PIXEL_SIZE * 2.2 * soft;
	vec3 c = texture(TEXTURE, UV).rgb * 0.16;
	c += (texture(TEXTURE, UV + d * vec2(1.0, 0.35)).rgb + texture(TEXTURE, UV - d * vec2(1.0, 0.35)).rgb
		+ texture(TEXTURE, UV + d * vec2(-0.35, 1.0)).rgb + texture(TEXTURE, UV - d * vec2(-0.35, 1.0)).rgb) * 0.12;
	c += (texture(TEXTURE, UV + d * vec2(2.3, -1.2)).rgb + texture(TEXTURE, UV - d * vec2(2.3, -1.2)).rgb
		+ texture(TEXTURE, UV + d * vec2(1.2, 2.3)).rgb + texture(TEXTURE, UV - d * vec2(1.2, 2.3)).rgb) * 0.09;
	vec2 q = UV - vec2(0.5, 0.52);
	float v = clamp(veil.a + dot(q, q) * 0.5, 0.0, 0.94);
	COLOR = vec4(mix(c, veil.rgb, v), COLOR.a);
}
