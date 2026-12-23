shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, unshaded;

// Soft radial Gaussian-feathered contact AO shadow disc (grounds miniatures like Link's Awakening / R3 baked AO)
uniform vec4 shadow_color : source_color = vec4(0.14, 0.12, 0.18, 0.34);

void fragment() {
	vec2 d = (UV - vec2(0.5)) * 2.0;
	float r2 = dot(d, d);
	if (r2 >= 1.0) {
		discard;
	}
	float falloff = exp(-r2 * 2.8) * smoothstep(1.0, 0.25, r2);
	ALBEDO = shadow_color.rgb;
	ALPHA = shadow_color.a * falloff;
}
