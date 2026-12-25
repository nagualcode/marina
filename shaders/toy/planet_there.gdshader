shader_type spatial;
render_mode unshaded, skip_vertex_transform, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never, blend_premul_alpha;
// The planet (planet.gdshader), hung in the sky behind everything.
#include "res://shaders/toy/light.gdshaderinc"
uniform mediump sampler2D picture : filter_linear_mipmap, repeat_disable;
uniform vec2 at = vec2(0.5);               // where its middle is, in heights of the screen
uniform vec2 size = vec2(0.56, 0.33);
uniform float aspect = 0.5;

void vertex() {
	vec2 q = at + (UV - 0.5) * size * vec2(1.0, -1.0);
	POSITION = vec4(q.x / aspect * 2.0 - 1.0, (q.y * 2.0 - 1.0) * sign(PROJECTION_MATRIX[1][1]), -0.99998, 1.0);
}

void fragment() {
	mediump vec4 c = texture(picture, UV);
	ALBEDO = to_screen(c.rgb);
	ALPHA = c.a;
}
