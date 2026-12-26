shader_type canvas_item;
render_mode unshaded, blend_disabled;
// The lens of a miniature: near and far go out of focus, the brightest things glow, the corners rest a little.
// Whatever melts and whatever glows comes ready from a tiny picture (melt), already with its share of the light; how much
// of the sharp picture stays is worked out at the corners of a net (WorldView). So the screen is painted with two looks.
// PLAIN: without the grain that hides the steps between one tone and the next (on a slow card it is a third of all this work).
#include "res://shaders/lens/lens.gdshaderinc"
uniform mediump sampler2D world : filter_linear, repeat_disable;
uniform mediump sampler2D melted : filter_linear, repeat_disable;
varying mediump vec3 v_keep;

void vertex() {
	v_keep = tone(UV) * (1.0 - melts(UV));
}

void fragment() {
	mediump vec3 c = textureLod(world, UV, 0.0).rgb * v_keep + textureLod(melted, UV, 0.0).rgb;
#ifndef PLAIN
	c += (fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715)))) - 0.5) / 255.0;
#endif
	COLOR = vec4(c, 1.0);
}
