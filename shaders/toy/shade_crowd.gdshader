shader_type spatial;
render_mode unshaded, skip_vertex_transform, cull_back, shadows_disabled, fog_disabled;
// The same for what comes by the hundred.
#include "res://shaders/toy/light.gdshaderinc"
#include "res://shaders/toy/shape.gdshaderinc"

varying highp float v_z;

void vertex() {
	vec4 col, mat;
	unpack_copy(COLOR, col, mat);
	highp vec3 p; vec3 n;
	bend(int(UV.y + 0.5), VERTEX, NORMAL, INSTANCE_CUSTOM, p, n);
	highp vec3 o = MODEL_MATRIX[3].xzy, w = MODEL_MATRIX[0].xzy * p.x + MODEL_MATRIX[1].xzy * p.y + MODEL_MATRIX[2].xzy * p.z + o;
	float sm = mat.y >= 32.0 ? mat.y - 32.0 : mat.y, sw = sm / 31.0 * 2.0;
	if (sm > 0.5) w.xy += breeze(o.xy) * (sw * sw) * (mat.y >= 32.0 ? p.z * p.z : 1.0);
	v_z = at_still(w).z;
	VERTEX = (VIEW_MATRIX * vec4(w.xzy, 1.0)).xyz;
	NORMAL = vec3(0.0, 0.0, 1.0);
}

void fragment() { ALBEDO = to_bytes(pack_depth(v_z)); }
