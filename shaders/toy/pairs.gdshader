shader_type canvas_item;
render_mode blend_disabled, unshaded;
// Puts two neighbouring depths into every dot, so that one look tells about both.
uniform highp sampler2D raw : filter_nearest, repeat_disable;
void fragment() {
	ivec2 p = ivec2(UV * vec2(textureSize(raw, 0)));
	COLOR = vec4(texelFetch(raw, p, 0).rg, texelFetch(raw, min(p + ivec2(1, 0), textureSize(raw, 0) - 1), 0).rg);
}
