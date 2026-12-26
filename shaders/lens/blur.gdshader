shader_type canvas_item;
render_mode unshaded, blend_disabled;
// The place out of focus, all of it: what stays behind a page of the story, the map or a challenge.
#include "res://shaders/lens/soft.gdshaderinc"

void fragment() {
	COLOR = vec4(out_of_focus(UV), 1.0);
}
