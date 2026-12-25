// What stands still and comes by the hundred: one mould drawn many times (see shape.gdshaderinc and light.gdshaderinc).
#include "res://shaders/toy/light.gdshaderinc"
#include "res://shaders/toy/bathe.gdshaderinc"
#include "res://shaders/toy/shape.gdshaderinc"

varying flat mediump vec4 v_c;       // colour, light of its own
varying highp vec3 v_w;
varying highp vec3 v_l;              // where on its own mould
varying flat highp vec4 v_s;         // its measures
varying flat mediump vec4 v_r;       // how it is turned (2), pattern, shine
#ifdef GLASS
varying flat mediump float v_t;      // how see-through
#endif

void vertex() {
	vec4 col, mat;
	unpack_copy(COLOR, col, mat);
	int k = int(UV.y + 0.5);
	highp vec3 p; vec3 n;
	bend(k, VERTEX, NORMAL, INSTANCE_CUSTOM, p, n);
	highp vec3 a = MODEL_MATRIX[0].xzy, b = MODEL_MATRIX[1].xzy, c = MODEL_MATRIX[2].xzy, o = MODEL_MATRIX[3].xzy;
	highp vec3 w = a * p.x + b * p.y + c * p.z + o;
#ifndef GLASS
	float sm = mat.y >= 32.0 ? mat.y - 32.0 : mat.y, sw = sm / 31.0 * 2.0;
	if (sm > 0.5) w.xy += breeze(o.xy) * (sw * sw) * (mat.y >= 32.0 ? p.z * p.z : 1.0);
#else
	v_t = mat.y / 63.0;
#endif
	highp vec3 bc = cross(b, c), N = normalize(bc * n.x + cross(c, a) * n.y + cross(a, b) * n.z);
	if (dot(a, bc) < 0.0) N = -N;
	BATHE(w, N)
	v_w = w;
	v_l = p;
	v_c = col;
	if (k == 0 && UV.x > 0.5) v_c.rgb = INSTANCE_CUSTOM.rgb;
	v_s = INSTANCE_CUSTOM;
	v_r = vec4(a.xy / max(dot(a, a), 1e-6), mat.z, mat.x);
	VERTEX = (VIEW_MATRIX * vec4(w.xzy, 1.0)).xyz;
	NORMAL = vec3(0.0, 0.0, 1.0);
}
