shader_type spatial;
render_mode unshaded, blend_mul, depth_draw_never, cull_disabled, shadows_disabled;
#include "res://shaders/toy/light.gdshaderinc"
// A soft shade under those who stand, for the devices that cannot afford the picture of the shadows that move.
varying float v_dark;

void vertex() {
	v_dark = INSTANCE_CUSTOM.x;
	POSITION = PROJECTION_MATRIX * (MODELVIEW_MATRIX * vec4(VERTEX, 1.0) + vec4(0.0, 0.0, 0.12, 0.0));      // never under the grass
}

void fragment() {
	vec2 e = UV * 2.0 - 1.0;
	float r = dot(e, e);
	if (r > 1.0) discard;
	float s = (1.0 - r) * (1.0 - r);
	ALBEDO = to_screen(mix(vec3(1.0), vec3(0.46, 0.44, 0.56), s * v_dark));
}
