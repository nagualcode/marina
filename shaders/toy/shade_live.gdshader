shader_type spatial;
render_mode unshaded, skip_vertex_transform, cull_back, shadows_disabled, fog_disabled;
// Whoever moves, while the picture of their shadows is taken: only how deep each part lies (see live.gdshaderinc).
#include "res://shaders/toy/light.gdshaderinc"
#include "res://shaders/toy/shape.gdshaderinc"
global uniform highp sampler2D r3_rows : filter_nearest, repeat_disable;

instance uniform int first = -1;

varying highp float v_z;

void vertex() {
	int q = int(CUSTOM0.x + 0.5), s = first < 0 ? 0 : first + (q >> 4);
	ivec2 at = ivec2((s & 63) * 5, s >> 6);
	highp vec4 r0 = texelFetch(r3_rows, at, 0), r1 = texelFetch(r3_rows, at + ivec2(1, 0), 0), r2 = texelFetch(r3_rows, at + ivec2(2, 0), 0);
	highp float what = texelFetch(r3_rows, at + ivec2(3, 0), 0).w;
	highp vec3 p; vec3 n;
	bend(q & 7, VERTEX, NORMAL, texelFetch(r3_rows, at + ivec2(4, 0), 0), p, n);
	highp vec4 h = vec4(p, 1.0);
	highp vec3 w = (MODEL_MATRIX * vec4(vec3(dot(r0, h), dot(r1, h), dot(r2, h)).xzy, 1.0)).xzy;
	highp float pat = floor(what * 0.0625), sw = what - pat * 16.0 - 8.0;
	if (abs(sw) > 0.01) w.xy += breeze((MODEL_MATRIX * vec4(r0.w, r2.w, r1.w, 1.0)).xz) * (sw > 0.0 ? sw : -sw * p.z * p.z);
	if (pat > 8.5 && pat < 9.5) w = vec3(0.0, 0.0, -99.0);       // threads and the like throw no shadow
	v_z = (r3_m1 * vec4(w, 1.0)).z;
	VERTEX = (VIEW_MATRIX * vec4(w.xzy, 1.0)).xyz;
	NORMAL = vec3(0.0, 0.0, 1.0);
}

void fragment() { ALBEDO = to_bytes(pack_depth(v_z)); }
