shader_type canvas_item;
render_mode blend_disabled, unshaded;
// The picture from above. Near what blocks the sun the edge of a shadow is crisp, farther away it melts, as under a big soft lamp.
// red: the top of the ground; blue: the sea; alpha: rivers; green: the shade in the corners
uniform highp sampler2D deep : filter_nearest, repeat_disable;  // the still shadows, two neighbours in every dot
uniform sampler2D f0 : filter_linear, repeat_disable;
uniform sampler2D f2 : filter_linear, repeat_disable;
uniform highp mat4 sun;
uniform highp vec4 frame;
uniform highp vec4 frame_above;
uniform highp vec4 soft;    // widest look, how fast it melts, narrowest, dots across
uniform highp vec2 level;   // where the sea and the river are

vec2 disc(int i, float n) { float r = sqrt((float(i) + 0.5) / n), a = float(i) * 2.39996; return vec2(cos(a), sin(a)) * r; }
highp float depth_at(highp vec2 u) { highp vec4 a = textureLod(deep, (floor(u * soft.w) + 0.5) / soft.w, 0.0); return a.x + a.y / 255.0; }
float bright(highp vec2 u, highp float z) { // four neighbours, softly
	highp vec2 x = u * soft.w - 0.5, k = floor(x); vec2 f = x - k;
	highp vec4 a = textureLod(deep, (k + 0.5) / soft.w, 0.0), b = textureLod(deep, (k + vec2(0.5, 1.5)) / soft.w, 0.0);
	vec4 t = step(vec4(z), vec4(a.x + a.y / 255.0, a.z + a.w / 255.0, b.x + b.y / 255.0, b.z + b.w / 255.0));
	return mix(mix(t.x, t.y, f.x), mix(t.z, t.w, f.x), f.y);
}
float shade(highp vec3 w) {
	highp vec3 q = (sun * vec4(w, 1.0)).xyz;
	highp vec2 e = abs(q.xy - 0.5);
	if (max(e.x, e.y) > 0.494 || q.z > 1.0) return 1.0;
	q.z -= 0.0012;
	highp float zb = 0.0; float n = 0.0;
	for (int i = 0; i < 20; i++) { highp float z = depth_at(q.xy + disc(i, 20.0) * soft.x); if (z < q.z) { zb += z; n += 1.0; } }
	if (n < 0.5) return 1.0;
	highp float r = clamp((q.z - zb / n) * soft.y, soft.z, soft.x); float s = 0.0;
	for (int i = 0; i < 40; i++) s += bright(q.xy + disc(i, 40.0) * r, q.z);
	return s / 40.0;
}
vec4 cubic(sampler2D t, highp vec2 u) {
	highp vec2 z = vec2(textureSize(t, 0)), p = u * z - 0.5, f = fract(p);
	p -= f;
	highp vec2 f2_ = f * f, f3 = f2_ * f, w0 = (1.0 - f) * (1.0 - f) * (1.0 - f) / 6.0, w1 = (4.0 - 6.0 * f2_ + 3.0 * f3) / 6.0, w3 = f3 / 6.0, w2 = 1.0 - w0 - w1 - w3;
	highp vec2 g0 = w0 + w1, g1 = w2 + w3, a = (p - 0.5 + w1 / g0) / z, b = (p + 1.5 + w3 / g1) / z;
	return (texture(t, a) * g0.x + texture(t, vec2(b.x, a.y)) * g1.x) * g0.y + (texture(t, vec2(a.x, b.y)) * g0.x + texture(t, b) * g1.x) * g1.y;
}
void fragment() {
	highp vec2 p = frame_above.xy + UV / frame_above.zw, u = (p - frame.xy) * frame.zw;
	vec4 f = texture(f0, u), o = vec4(1.0);
	o.g = cubic(f2, u).r;
	o.r = shade(vec3(p, 0.0));
	if (level.x < 0.0 && f.r < 0.62) o.b = shade(vec3(p, level.x));
	if (f.b > 0.2) o.a = shade(vec3(p, level.y));
	COLOR = o;
}
