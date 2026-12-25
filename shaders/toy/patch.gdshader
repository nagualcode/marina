shader_type canvas_item;
render_mode blend_disabled, unshaded;
// Looks at the picture of the still shadows in patches of eight by eight dots (and two around them), so that whoever is
// painted later knows at once whether it is worth looking closer. Left half: a plane that everything in the patch lies
// behind: how deep its middle is (2), how it leans across and down. Right half: how deep the deepest of it is.
uniform highp sampler2D deep : filter_nearest, repeat_disable;       // two neighbours in every dot (pairs.gdshader)
uniform highp float across = 192.0;                                    // how many patches

const highp vec2 BYTES = vec2(1.0, 0.00392156863);
const highp float LEAN = 0.032;

highp vec2 two(ivec2 p, ivec2 top) { highp vec4 a = texelFetch(deep, clamp(p, ivec2(0), top), 0); return vec2(dot(a.xy, BYTES), dot(a.zw, BYTES)); }
highp vec2 split(highp float z) { highp float v = clamp(z, 0.0, 0.99998) * 255.0, a = floor(v); return vec2(a, floor((v - a) * 255.0)) / 255.0; }

void fragment() {
	ivec2 o = ivec2(UV * vec2(2.0 * across, across)), top = textureSize(deep, 0) - 1;
	bool right = o.x >= int(across);
	if (right) o.x -= int(across);
	ivec2 b = o * 8 - 2;
	highp float sum = 0.0, sx = 0.0, sy = 0.0, low = 9.0, high = 0.0;
	for (int j = 0; j < 12; j++) for (int i = 0; i < 12; i += 2) {
		highp vec2 d = two(b + ivec2(i, j), top);
		highp float x = (float(i) - 5.5) * 0.125, y = (float(j) - 5.5) * 0.125;
		sum += d.x + d.y; sx += d.x * x + d.y * (x + 0.125); sy += (d.x + d.y) * y;
		low = min(low, min(d.x, d.y)); high = max(high, max(d.x, d.y));
	}
	if (right) {
		COLOR = vec4(split(high + 0.00003), 0.0, 1.0);
	} else {
		// the plane that fits best, leaning as much as a byte can say, and then as near as whatever comes nearest through it
		highp vec2 lean = floor(clamp(vec2(sx, sy) / 26.8125 / LEAN, -0.498, 0.4999) * 255.0 + 127.5) / 255.0;
		highp vec2 l = (lean - 0.498039216) * LEAN;
		highp float at = 9.0;
		for (int j = 0; j < 12; j++) for (int i = 0; i < 12; i += 2) {
			highp vec2 d = two(b + ivec2(i, j), top);
			highp float x = (float(i) - 5.5) * 0.125, y = (float(j) - 5.5) * 0.125, h = dot(l, vec2(x, y));
			at = min(at, min(d.x - h, d.y - h - l.x * 0.125));
		}
		COLOR = at > low ? vec4(split(at - 0.00002), lean) : vec4(split(low - 0.00002), 0.498039216, 0.498039216);
	}
}
