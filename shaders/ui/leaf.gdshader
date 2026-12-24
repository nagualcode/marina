shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;
// A leaf of the book while it turns. What is written on it was painted flat, a moment before, in the picture that this group
// has for itself; the leaf is cut in strips (BookLeaf) that know where on that picture each of them comes from.
uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;
uniform vec4 blank : source_color = vec4(1.0, 0.976, 0.929, 1.0);

void fragment() {
	vec4 light = COLOR;                    // how lit this strip is; without light there is nothing here
	vec4 c = UV.x < -0.5 ? blank : textureLod(screen_texture, UV, 0.0);
	COLOR = light.a < 0.002 ? vec4(0.0) : vec4(c.rgb * light.rgb * light.a, c.a * light.a);
}
