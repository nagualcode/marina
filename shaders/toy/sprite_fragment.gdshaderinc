// How the soft lights and shades that are not solid look (shared by sprite.gdshader and spark.gdshader):
// 0 shade on the ground, 1 glow, 2 smoke, 3 ring on the ground, 4 star, 5 disc of light.
void fragment() {
	float d2 = dot(v_q, v_q);
	if (d2 > 1.0 || PROJECTION_MATRIX[3][3] > 0.5) discard;
	float d = sqrt(d2), a = v_c.a;
	int k = int(v_k.x + 0.5);
	vec3 s0 = sqrt(max(v_c.rgb, 0.0)), c = s0 * (1.2053 - 0.3524 * s0 + 0.1471 * v_c.rgb), o;
	float A;
	if (k == 0) { float u = max(1.0 - d2, 0.0); a *= u * sqrt(u); o = c * a; A = a; }
	else if (k == 1 || k == 5) { float u = max(1.0 - d, 0.0), g = u * u * sqrt(sqrt(u)); o = c * (g * a); A = min(max(o.r, max(o.g, o.b)), 1.0) * 0.72; } // a glow keeps its colour over bright ground instead of burning it white
	else if (k == 2) { a *= smoothstep(1.0, 0.35, d); o = c * a; A = a; }
	else if (k == 3) { a *= smoothstep(1.0, 0.93, d) * smoothstep(v_k.y - 0.07, v_k.y, d); o = c * a; A = a; }
	else { vec2 q = abs(v_q); float t = sqrt(q.x) + sqrt(q.y), r = clamp(1.0 - t * t, 0.0, 1.0), u = clamp(1.0 - d * 1.7, 0.0, 1.0), g = u * u * 0.5; a *= clamp(r * 2.2 + g, 0.0, 1.0); o = c * a; A = a * 0.55; }
	ALBEDO = to_screen(o);
	ALPHA = A;
}
