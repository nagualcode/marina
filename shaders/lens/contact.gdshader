shader_type spatial;
render_mode unshaded, blend_mul, depth_test_disabled, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled, skip_vertex_transform;
// Where two things touch, less light gets in between them. The depths of the picture say where that is: twelve looks along a spiral around every dot, each
// as long as two fifths of a tile, and what stands before the surface it looks from takes a little of its light. A sheet of glass before the camera (WorldView),
// only for whoever has strength to spare: here a graphics card has to lay down the whole picture before it goes on.
uniform highp sampler2D depths : hint_depth_texture, filter_nearest, repeat_disable;
uniform highp float reach = 0.42;
uniform mediump float much = 1.0;        // it comes and goes little by little

void vertex() {
	POSITION = vec4(VERTEX.xy * 2.0, 1.0, 1.0);
}

highp vec3 at(highp vec2 u, highp mat4 back) {
	highp vec4 p = back * vec4(u * 2.0 - 1.0, textureLod(depths, u, 0.0).r * 2.0 - 1.0, 1.0);
	return p.xyz / p.w;
}

void fragment() {
	highp vec2 one = 1.0 / VIEWPORT_SIZE;
	highp vec3 P = at(SCREEN_UV, INV_PROJECTION_MATRIX);
	highp vec3 r = at(SCREEN_UV + vec2(one.x, 0.0), INV_PROJECTION_MATRIX) - P, l = P - at(SCREEN_UV - vec2(one.x, 0.0), INV_PROJECTION_MATRIX);
	highp vec3 u = at(SCREEN_UV + vec2(0.0, one.y), INV_PROJECTION_MATRIX) - P, d = P - at(SCREEN_UV - vec2(0.0, one.y), INV_PROJECTION_MATRIX);
	highp vec3 N = normalize(cross(abs(r.z) < abs(l.z) ? r : l, abs(u.z) < abs(d.z) ? u : d));
	N *= N.z < 0.0 ? -1.0 : 1.0;
	highp vec2 wide = vec2(PROJECTION_MATRIX[0][0], PROJECTION_MATRIX[1][1]) * (0.5 * reach / max(-P.z, 0.1));
	// the four neighbours of a little square look along spirals turned a quarter of a step from one another, and share what they saw: forty-eight looks, and no grain
	mediump vec2 mine = mod(floor(FRAGCOORD.xy), 2.0);
	highp float a = (mine.x + mine.y * 2.0) * 0.6 + 0.3, wider = (mine.x * 2.0 + mine.y) * 0.25;
	mediump float s = 0.0;
	for (int k = 0; k < 12; k++) {
		highp float t = a + float(k) * 2.39996, q = (float(k) + 0.25 + wider) * 0.083333;
		highp vec3 D = at(SCREEN_UV + vec2(cos(t), sin(t)) * wide * q, INV_PROJECTION_MATRIX) - P;
		highp float d2 = dot(D, D), far = sqrt(d2);
		mediump float f = max(1.0 - d2 / (reach * reach), 0.0);
		s += f * f * max(dot(D, N) - 0.012 - 0.07 * far, 0.0) / (far + 0.02);
	}
	s = clamp(s * 0.62, 0.0, 1.0);
	s -= (mine.x - 0.5) * dFdx(s);
	s -= (mine.y - 0.5) * dFdy(s);
	s = clamp(s, 0.0, 1.0);
	s = 1.0 - s * (0.35 + 0.65 * s) * 0.66 * much;        // (a blade of grass alone hardly counts; the foot of a wall does)
#ifdef RAW
	s = pow(s, 0.4545);
#endif
	ALBEDO = vec3(s);
}
