shader_type canvas_item;
render_mode blend_disabled, unshaded;
// Melts the picture of the still shadows, so that whoever is painted later needs a single look at it (still_at, in
// light.gdshaderinc). Each dot of what comes in says how high the first thing on a ray of the sun is (two bytes). What goes
// out: red: the same, or the height of what stands right beside it if that is a good deal higher; green: how much of the
// light around there gets past it, and blue: down to what height. The edges of a shadow come out three dots wide.
uniform highp sampler2D high : filter_nearest, repeat_disable;
uniform highp float steep = 100.0;           // k_melt

highp float at(ivec2 p) { highp vec2 t = floor(texelFetch(high, p, 0).rg * 255.0 + 0.5); return (t.x + t.y / 255.0) / 255.0; }

void fragment() {
	ivec2 top = textureSize(high, 0) - 1, p = ivec2(UV * vec2(top + 1));
	// (out of the picture nothing throws a shadow: it goes on as it ends)
	if (min(p.x, p.y) < 3 || any(greaterThan(p, top - 3))) COLOR = vec4(0.0, 1.0, 0.0, 1.0);
	else {
		highp float h = at(p), near = h, far = h, gap = 4.1667 / steep, low = 0.0, up = 0.0, all = 0.0, foot = 0.0;
		for (int j = -2; j < 3; j++) for (int i = -2; i < 3; i++) {
			highp float v = at(p + ivec2(i, j));
			far = max(far, v);
			if (max(abs(i), abs(j)) < 2) near = max(near, v);
		}
		bool by_a_step = near - h <= gap && far - h > gap;
		if (near - h > gap) h = near;
		for (int j = -2; j < 3; j++) for (int i = -2; i < 3; i++) {
			highp float w = exp2(-0.8 * float(i * i + j * j)), v = at(p + ivec2(i, j));
			all += w;
			if (v < h - gap) { low += w; foot = max(foot, v); }
			if (v > h + gap) up += w;
		}
		// the dot next to a step is as bright as what is at its foot, or a dark line would run along every shadow. (A little slack
		// there: what lies on the ground, like a pebble, is not a floor of its own)
		if (by_a_step) { low = all - up; foot = h; }
		else foot = low > 0.0 ? foot - 1.6667 / steep : h;
		COLOR = vec4(h, low / all, foot, 1.0);
	}
}
