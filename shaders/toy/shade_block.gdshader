shader_type spatial;
render_mode unshaded, skip_vertex_transform, cull_back, shadows_disabled, fog_disabled;
// What stands still, while the picture of its shadows is taken (once for each place): only how deep it lies.
#include "res://shaders/toy/light.gdshaderinc"

varying highp float v_z;

void vertex() {
	highp vec3 w = VERTEX.xzy;
	if (CUSTOM0.w > 0.002) w.xy += breeze(w.xy) * CUSTOM0.w;
	if (floor(CUSTOM0.y * 15.0 + 0.5) == 9.0) w = vec3(0.0, 0.0, -99.0);     // threads and the like throw no shadow
	v_z = at_still(w).z;
	VERTEX = (VIEW_MATRIX * vec4(w.xzy, 1.0)).xyz;
	NORMAL = vec3(0.0, 0.0, 1.0);
}

void fragment() { ALBEDO = to_bytes(pack_depth(v_z)); }
