shader_type canvas_item;
render_mode blend_disabled, unshaded;
// How the water of a place looks in its sun, each depth of it, with the shadows of what stands still: painted when the light
// changes, looked up by every dot of water (water.gdshaderinc). The sea on the left half, rivers and ponds on the right one, when
// there are both. Alpha: how far the shore is, (it + 0.12) / 1.12: less than nothing on what is no longer water.
#include "res://shaders/toy/light.gdshaderinc"
uniform sampler2D f0 : filter_linear, repeat_disable;          // land, wide land, water, path
uniform sampler2D f2 : filter_linear, repeat_disable;
uniform sampler2D above : filter_linear, repeat_disable;       // blue: how much sun gets to the sea; alpha: to the rivers
uniform highp vec4 frame;
uniform highp vec4 frame_above;
uniform vec2 parts = vec2(1.0, 0.0);                           // is there a sea, is there a river?
uniform vec3 sea[3];
uniform vec3 river[2];

void fragment() {
	bool both = parts.x + parts.y > 1.5, salt = both ? UV.x < 0.5 : parts.x > 0.5;
	highp vec2 u = both ? vec2(fract(UV.x * 2.0), UV.y) : UV, a = (frame.xy + u / frame.zw - frame_above.xy) * frame_above.zw, e = abs(a - 0.5);
	vec4 f = texture(f0, u), s = max(e.x, e.y) < 0.5 ? textureLod(above, a, 0.0) : vec4(1.0);
	// (where the picture ends the water goes on as at its edge: no shadow may lie there)
	highp vec2 edge = min(u, 1.0 - u) / frame.zw;
	s = mix(vec4(1.0), s, smoothstep(0.1, 1.2, min(edge.x, edge.y)));
	vec3 c;
	float q;
	if (salt) {
		float thr = mix(0.47, 0.17, smoothstep(0.4, 0.72, texture(f2, u).g));
		q = (thr - f.g) / thr;
		c = mix(mix(sea[0], sea[1], smoothstep(0.0, 0.55, q)), sea[2], smoothstep(0.5, 1.0, q) * 0.8);
	} else {
		q = f.b * 2.0 - 1.0;
		c = mix(river[0], river[1], smoothstep(0.0, 0.8, q));
	}
	c = c * ((k_all.rgb + k_up.rgb * 0.6) * 0.75 + k_day.rgb * (0.32 + 0.36 * (salt ? s.b : s.a))) + (k_all.rgb + k_up.rgb) * 0.026;
	COLOR = vec4(film(c), clamp((q + 0.12) / 1.12, 0.0, 1.0));
}
