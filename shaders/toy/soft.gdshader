shader_type canvas_item;
render_mode blend_disabled, unshaded;
// The shadows of what moves, as they fall on flat ground, melted the farther they are from what throws them.
// One small picture a frame, so that the ground (most of the screen) needs a single look instead of many. It says how much
// sun is taken away: nothing, where nothing was painted, and only where something alive may shade is anything painted
// (Easel.hand.veil gives the rectangles).
uniform highp mat4 sun;          // from the world to the picture of what moves
uniform highp vec4 ground;       // from the ground to this one: where it begins, how big it is
uniform highp vec2 dots;         // of this one
uniform highp vec2 stride;       // how much of the picture of the shadows a step on the ground takes, along each of its sides
uniform highp sampler2D deep : filter_nearest, repeat_disable;

varying highp vec3 v_q;

vec2 disc(int i, float n) { float r = sqrt((float(i) + 0.5) / n), a = float(i) * 2.39996; return vec2(cos(a), sin(a)) * r; }
highp float depth_at(highp vec2 u) { highp vec2 a = textureLod(deep, u, 0.0).rg; return a.x + a.y / 255.0; }

void vertex() {
	highp vec2 g = ground.xy + (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy / (dots * ground.zw);
	v_q = (sun * vec4(vec2(g.x + g.y, g.y - g.x) * 0.5, 0.0, 1.0)).xyz - vec3(0.0, 0.0, 0.0015);
}

void fragment() {
	float s = 0.0;
	highp vec2 e = abs(v_q.xy - 0.5);
	if (max(e.x, e.y) < 0.49 && v_q.z < 0.9985) {
		// how far above is what blocks the sun?
		highp float zb = 0.0;
		float n = 0.0;
		for (int i = 0; i < 9; i++) {
			highp float z = depth_at(v_q.xy + disc(i, 9.0) * 0.17 * stride);
			if (z < v_q.z) { zb += z; n += 1.0; }
		}
		if (n > 0.5) {
			highp vec2 r = clamp((v_q.z - zb / n) * 0.36 / stride.y, 0.028, 0.17) * stride;
			for (int i = 0; i < 16; i++) s += step(depth_at(v_q.xy + disc(i, 16.0) * r), v_q.z);
			s /= 16.0;
		}
	}
	COLOR = vec4(s, 0.0, 0.0, 1.0);
}
