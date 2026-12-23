shader_type canvas_item;
render_mode blend_disabled, unshaded;
// The shadows of what moves, as they fall on flat ground, melted the farther they are from what throws them.
// One small picture a frame, so that the ground (most of the screen) needs a single look instead of many.
global uniform mat4 r3_m1;
global uniform vec4 r3_shz;
global uniform vec4 r3_soft;
uniform highp sampler2D deep : filter_nearest, repeat_disable;

vec2 disc(int i, float n) { float r = sqrt((float(i) + 0.5) / n), a = float(i) * 2.39996; return vec2(cos(a), sin(a)) * r; }
highp float depth_at(highp vec2 u) { highp vec2 a = textureLod(deep, u, 0.0).rg; return a.x + a.y / 255.0; }

void fragment() {
	highp vec2 p = r3_soft.xy + (UV - 0.5) / r3_soft.z;
	highp vec3 q = (r3_m1 * vec4(p, 0.0, 1.0)).xyz;
	float s = 1.0;
	highp vec2 e = abs(q.xy - 0.5);
	if (max(e.x, e.y) < 0.49 && q.z < 1.0) {
		q.z -= 0.0015;
		// how far above is what blocks the sun?
		highp float wide = 0.17 * r3_soft.w, zb = 0.0;
		float n = 0.0;
		for (int i = 0; i < 9; i++) {
			highp float z = depth_at(q.xy + disc(i, 9.0) * wide);
			if (z < q.z) { zb += z; n += 1.0; }
		}
		if (n > 0.5) {
			highp float r = clamp((q.z - zb / n) * 0.36, 0.028 * r3_soft.w, wide);
			float c = 0.0;
			for (int i = 0; i < 16; i++) c += step(q.z, depth_at(q.xy + disc(i, 16.0) * r));
			s = c / 16.0;
		}
	}
	COLOR = vec4(s, s, s, 1.0);
}
