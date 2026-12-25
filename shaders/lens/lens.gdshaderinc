// The lens of a miniature, shared by its two halves: lens (every dot of the screen) and melt (a tiny picture).
uniform highp vec2 screen = vec2(720.0, 1280.0);
uniform highp float dof = 0.92;            // how much of the far and the near melts
uniform highp float vignette = 0.34;
uniform highp vec4 tint = vec4(1.0, 1.0, 1.0, 0.0);

// how much of what is there is out of focus. How far the ground is, against the point she stands on: the camera leans, so
// the top of the picture is far; and what touches the edges of the screen rests a little too
highp float melts(highp vec2 uv) {
	highp vec2 e = uv - 0.5, d = abs(e) * 2.0;
	highp float y = -e.y * 2.0 * screen.y / max(screen.x, screen.y), deep = 1.249 * y / (1.0 - 0.223 * y);
	highp float c = smoothstep(0.0, 1.0, clamp((abs(deep) - 0.62) * 1.15, 0.0, 1.0)) * dof;
	return max(c, max(smoothstep(0.74, 1.0, d.y) * 0.75, smoothstep(screen.x > screen.y ? 0.8 : 0.88, 1.0, d.x) * 0.6) * step(0.01, dof));
}
// the mood of the place, and the corners a little darker
highp vec3 tone(highp vec2 uv) {
	highp vec2 e = uv - 0.5;
	return mix(vec3(1.0), tint.rgb, tint.a) * (1.0 - dot(e, e) * vignette);
}
