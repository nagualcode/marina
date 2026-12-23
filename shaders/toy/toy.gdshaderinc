// Everything still in a place: thousands of soft shapes drawn in a few strokes (see shape.gdshaderinc and light.gdshaderinc).
#include "res://shaders/toy/light.gdshaderinc"
#include "res://shaders/toy/shape.gdshaderinc"

varying highp vec3 v_w;      // where it is
varying highp vec3 v_n;
varying highp vec3 v_l;      // where on its own mould
varying flat vec4 v_c;       // colour, light of its own
varying flat vec4 v_m;       // shine, how see-through, pattern
varying flat highp vec4 v_s; // its measures
varying flat vec2 v_r;       // how it is turned
varying flat float v_shadow; // are we taking the picture of the shadows?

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
	mat.y = 1.0;
#else
	mat.y /= 63.0;
#endif
	highp vec3 N = cross(b, c) * n.x + cross(c, a) * n.y + cross(a, b) * n.z;
	if (dot(a, cross(b, c)) < 0.0) N = -N;
	v_n = normalize(N);
	v_w = w;
	v_l = p;
	v_c = col;
	if (k == 0 && UV.x > 0.5) v_c.rgb = INSTANCE_CUSTOM.rgb;
	v_m = mat;
	v_s = INSTANCE_CUSTOM;
	v_r = a.xy / max(dot(a, a), 1e-6);
	v_shadow = PROJECTION_MATRIX[3][3] > 0.5 ? 1.0 : 0.0;
	VERTEX = (VIEW_MATRIX * vec4(w.xzy, 1.0)).xyz;
	NORMAL = vec3(0.0, 0.0, 1.0);
}
