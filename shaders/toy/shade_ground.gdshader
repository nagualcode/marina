shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
// And for the ground: its top, its edge (cut where the land ends) and its sides.
#include "res://shaders/toy/light.gdshaderinc"

uniform sampler2D f0 : filter_linear, repeat_disable;
uniform highp vec4 frame;
uniform int part = 0;                // 0 top, 1 edge, 2 sides

varying highp vec3 v_w;
varying flat float v_k;

void vertex() {
	v_w = VERTEX.xzy;
	v_k = part == 2 ? CUSTOM0.x : 0.0;
}

void fragment() {
	vec4 f = textureLod(f0, (v_w.xy - frame.xy) * frame.zw, 0.0);
	if (part == 1 && (f.r < 0.6 || f.b > 0.42)) discard;
	if (int(v_k + 0.5) == 1 && f.b > 0.5 && v_w.z > -0.2) discard;
	ALBEDO = to_bytes(pack_depth(at_still(v_w).z));
}
