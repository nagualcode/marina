shader_type canvas_item;
render_mode unshaded, blend_disabled;
// What the lens adds to the sharp picture, worked out once for each dot of a tiny picture instead of for each dot of the
// screen: the place out of focus, as much of it as shows there, and the halo of the brightest things.
#include "res://shaders/lens/lens.gdshaderinc"
#include "res://shaders/lens/soft.gdshaderinc"
uniform mediump float bloom = 0.34;

void fragment() {
	mediump float c = melts(UV);
	mediump vec3 q = c > 0.004 ? out_of_focus(UV) * c : vec3(0.0), h = vec3(0.0);
	highp vec2 u = UV * dots;
	for (int i = 0; i < 10; i++) {
		mediump vec3 b = textureLod(small, floor(u + ring(i) * (2.4 * wide) + 0.5) / dots, 0.0).rgb;      // on a corner: four dots at once
		h += b * smoothstep(0.8, 1.05, max(b.r, max(b.g, b.b)));
	}
	COLOR = vec4((q + h * (0.1 * bloom)) * tone(UV), 1.0);
}
