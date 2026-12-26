shader_type spatial;
render_mode unshaded, skip_vertex_transform, cull_back, shadows_disabled, fog_disabled;
// What stands still, while the picture of its shadows is taken (once for each place): only how high it reaches.
#include "res://shaders/toy/light.gdshaderinc"

varying highp vec3 v_z;

void vertex() {
	highp vec3 w = VERTEX.xzy;
	if (CUSTOM0.w > 0.002) w.xy += breeze(w.xy) * (CUSTOM0.w * CUSTOM0.w * 4.0);
	v_z = w;
	VERTEX = (VIEW_MATRIX * vec4(w.xzy, 1.0)).xyz;
	NORMAL = vec3(0.0, 0.0, 1.0);
}

void fragment() { ALBEDO = to_bytes(throws_still(v_z)); }
