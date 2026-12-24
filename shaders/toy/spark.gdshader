shader_type spatial;
render_mode unshaded, skip_vertex_transform, cull_disabled, shadows_disabled, fog_disabled, blend_premul_alpha, depth_draw_never;
// The soft effects of the moment (rings, glints, footprints, ripples): one square for each, all in a single batch.
//   INSTANCE: where it is, how wide and how high; COLOR: its colour and strength; INSTANCE_CUSTOM: kind, turn, how thick a ring is
#include "res://shaders/toy/light.gdshaderinc"

varying vec2 v_q;
varying flat vec4 v_c;
varying flat vec2 v_k;

void vertex() {
	vec2 q = VERTEX.xy;
	float c = cos(INSTANCE_CUSTOM.y), z = sin(INSTANCE_CUSTOM.y);
	vec2 big = vec2(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz));
	highp vec2 r = vec2(q.x * c - q.y * z, q.x * z + q.y * c) * big;
	int kind = int(INSTANCE_CUSTOM.x + 0.5);
	highp vec3 w = MODEL_MATRIX[3].xyz;
	if (kind == 0 || kind == 3 || kind == 5) w += MODEL_MATRIX[0].xyz / max(big.x, 1e-4) * r.x + normalize(MODEL_MATRIX[2].xyz) * r.y;      // flat on whatever they lie on
	else w += INV_VIEW_MATRIX[0].xyz * r.x + INV_VIEW_MATRIX[1].xyz * r.y;
	v_q = q;
	v_c = vec4(COLOR.rgb * COLOR.rgb, COLOR.a);
	v_k = vec2(float(kind), INSTANCE_CUSTOM.z);
	VERTEX = (VIEW_MATRIX * vec4(w, 1.0)).xyz;
	if (kind == 1 || kind == 4) VERTEX.z += 0.4;
	NORMAL = vec3(0.0, 0.0, 1.0);
}

#include "res://shaders/toy/sprite_fragment.gdshaderinc"
