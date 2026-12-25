shader_type canvas_item;
render_mode blend_premul_alpha;
// A picture of the photo studio inside a frame with round corners. `head` is how far it may stand out above the frame.
uniform vec2 dots = vec2(100.0, 100.0);         // its size, in points
uniform vec4 corners = vec4(16.0);              // top left, top right, bottom right, bottom left
uniform float head = 0.0;
uniform vec4 part = vec4(0.0, 0.0, 1.0, 1.0);  // which piece of the picture shows: where it begins, and how much of it

varying float seen;                             // how much of it shows (in fragment, COLOR already carries the picture itself)

void vertex() {
	seen = COLOR.a;
}

void fragment() {
	vec4 c = texture(TEXTURE, part.xy + UV * part.zw);
	vec2 p = UV * dots;
	float a = 1.0;
	if (p.y > head) {
		vec2 s = vec2(dots.x, dots.y - head), q = p - vec2(0.0, head);
		bool l = q.x < s.x * 0.5, t = q.y < s.y * 0.5;
		float r = t ? (l ? corners.x : corners.y) : (l ? corners.w : corners.z);
		vec2 d = vec2(l ? q.x : s.x - q.x, t ? q.y : s.y - q.y);
		if (head > 0.0 && t) d.y = 1000.0;          // who stands out above the frame is not cut by its upper edge
		float e = length(max(vec2(r) - d, 0.0)) - r;
		if (r < 0.5 || d.x > r && d.y > r) e = -min(d.x, d.y);
		float w = max(fwidth(p.x), 0.0001);
		a = clamp(0.5 - e / w, 0.0, 1.0);
	}
	COLOR = c * a * seen;
}
