shader_type spatial;
render_mode unshaded, skip_vertex_transform, cull_disabled, shadows_disabled, fog_disabled, blend_premul_alpha, depth_draw_never;
// Soft lights and shades that are not solid: 0 shade on the ground, 1 glow, 2 smoke, 3 ring on the ground, 4 star, 5 disc of light.
//   VERTEX: where it stands; UV: the corner; COLOR: its colour, how strong; CUSTOM0: kind, wide, high, turn; CUSTOM1: how thick a ring is
#include "res://shaders/toy/light.gdshaderinc"

varying vec2 v_q;
varying flat vec4 v_c;
varying flat vec2 v_k;

void vertex() {
	highp vec3 o = VERTEX.xzy;
	highp vec4 m = vec4(CUSTOM0.yzw, CUSTOM1.x);
	vec2 q = UV;
	float c = cos(m.z), z = sin(m.z), sc = length(MODEL_MATRIX[0].xyz);
	highp vec2 r = vec2(q.x * c - q.y * z, q.x * z + q.y * c) * m.xy * sc;
	int kind = int(CUSTOM0.x + 0.5);
	highp vec3 w = (MODEL_MATRIX * vec4(o.xzy, 1.0)).xyz;
	if (kind == 0 || kind == 3 || kind == 5) w += mat3(MODEL_MATRIX) * vec3(r.x, 0.0, r.y) / max(sc, 0.0001);     // flat on whatever it lies on
	else w += INV_VIEW_MATRIX[0].xyz * r.x + INV_VIEW_MATRIX[1].xyz * r.y;
	v_q = q;
	v_c = vec4(COLOR.rgb * COLOR.rgb, COLOR.a);
	v_k = vec2(float(kind), m.w);
	VERTEX = (VIEW_MATRIX * vec4(w, 1.0)).xyz;
	if (kind == 1 || kind == 4) VERTEX.z += 0.4;
	NORMAL = vec3(0.0, 0.0, 1.0);
}

#include "res://shaders/toy/sprite_fragment.gdshaderinc"
