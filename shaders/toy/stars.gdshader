shader_type spatial;
render_mode unshaded, skip_vertex_transform, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never, blend_add;
// The stars of the dream: the sky is a net of cells three times over, each finer and slower than the one before, and in one cell
// of four there is a star, that beats on its own. Now and then one falls.
//   CUSTOM0: which cell (2), which net (3: the one that falls); UV: which corner of the square of a star
#include "res://shaders/toy/light.gdshaderinc"
uniform highp vec2 pan = vec2(0.0);
uniform float aspect = 0.5;
varying vec3 v_q;                          // from its middle (2); how bright it is
varying flat float v_falls;

highp float h(highp vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

void vertex() {
	highp float t = r3_env.z;
	vec2 e = UV * 2.0 - 1.0, q = vec2(-9.0);
	v_q = vec3(e, 0.0);
	v_falls = 0.0;
	if (CUSTOM0.z < 2.5) {
		highp float i = floor(CUSTOM0.z + 0.5), s = 9.0 + i * 8.0;
		highp vec2 far = pan * (1.0 + i * 0.6), id = floor(far) + floor(CUSTOM0.xy + 0.5);
		highp float k = h(id + i * 17.0);
		if (k > 0.72) {
			q = (id + 0.5 + vec2(h(id + 3.1) - 0.5, h(id + 7.7) - 0.5) * 0.7 - far + e * (0.055 + 0.03 * k)) / s;
			v_q.z = (0.6 + 0.4 * sin(t * (1.0 + k * 3.0) + k * 40.0)) * (0.9 - 0.22 * i);
		}
	} else {
		highp float ph = fract(t * 0.07), sd = floor(t * 0.07);
		if (ph < 0.09) {
			float u = ph / 0.09;
			vec2 dr = normalize(vec2(0.8, -0.45));
			q = vec2(h(vec2(sd, 1.0)) * aspect * 0.7, 0.95 - h(vec2(sd, 2.0)) * 0.2) + dr * (u * 0.55 + (e.x - 1.0) * 0.07) + vec2(-dr.y, dr.x) * (e.y * 0.0035);
			v_q.z = 1.0 - u;
			v_falls = 1.0;
		}
	}
	POSITION = vec4(q.x / aspect * 2.0 - 1.0, (q.y * 2.0 - 1.0) * sign(PROJECTION_MATRIX[1][1]), -0.99999, 1.0);          // (behind everything; which way is up depends on who is painting)
}

void fragment() {
	float k = v_falls > 0.5 ? (1.0 - smoothstep(0.0, 1.0, abs(v_q.y))) * smoothstep(-1.0, 1.0, v_q.x) : 1.0 - smoothstep(0.0, 1.0, length(v_q.xy));
	ALBEDO = vec3(1.0, 0.96, 0.9) * (k * v_q.z);
}
