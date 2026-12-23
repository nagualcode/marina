shader_type canvas_item;
// Lightweight mobile-first miniature diorama lens (Tilt-Shift DoF + calibrated bloom + storybook vibrancy + vignette + dither).

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float dof_strength : hint_range(0.0, 1.0) = 0.68;
uniform float bloom_strength : hint_range(0.0, 0.5) = 0.14;
uniform float vignette_strength : hint_range(0.0, 0.5) = 0.22;
uniform vec4 color_tint : source_color = vec4(1.0, 0.99, 0.96, 0.05);

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 px = SCREEN_PIXEL_SIZE;
	vec3 base = texture(screen_tex, uv).rgb;

	// Tilt-shift miniature focus band: tack-sharp center, dreamy blur near top & bottom borders
	float edge_y = abs(uv.y - 0.50) * 2.0;
	float coc = smoothstep(0.50, 0.99, edge_y) * dof_strength;

	vec3 col = base;
	if (coc > 0.01) {
		float rad = mix(1.0, 3.8, coc);
		vec3 acc = base * 0.22;
		acc += texture(screen_tex, uv + px * vec2(rad, 0.0)).rgb * 0.11;
		acc += texture(screen_tex, uv + px * vec2(-rad, 0.0)).rgb * 0.11;
		acc += texture(screen_tex, uv + px * vec2(0.0, rad)).rgb * 0.11;
		acc += texture(screen_tex, uv + px * vec2(0.0, -rad)).rgb * 0.11;
		acc += texture(screen_tex, uv + px * vec2(rad * 0.72, rad * 0.72)).rgb * 0.085;
		acc += texture(screen_tex, uv + px * vec2(-rad * 0.72, rad * 0.72)).rgb * 0.085;
		acc += texture(screen_tex, uv + px * vec2(rad * 0.72, -rad * 0.72)).rgb * 0.085;
		acc += texture(screen_tex, uv + px * vec2(-rad * 0.72, -rad * 0.72)).rgb * 0.085;
		col = mix(base, acc, clamp(coc * 0.85, 0.0, 0.85));
	}

	// Calibrated 4-tap highlight bloom (threshold 0.85 keeps bright beach sand crisp without clipping!)
	if (bloom_strength > 0.005) {
		float br = 3.0;
		vec3 b0 = texture(screen_tex, uv + px * vec2(br, br)).rgb;
		vec3 b1 = texture(screen_tex, uv + px * vec2(-br, br)).rgb;
		vec3 b2 = texture(screen_tex, uv + px * vec2(br, -br)).rgb;
		vec3 b3 = texture(screen_tex, uv + px * vec2(-br, -br)).rgb;
		vec3 avg = (b0 + b1 + b2 + b3) * 0.25;
		float lum = max(avg.r, max(avg.g, avg.b));
		vec3 glow = avg * smoothstep(0.85, 1.15, lum);
		col += glow * bloom_strength;
	}

	// Subtle storybook color vibrancy lift (+6% saturation) & warm tint
	float luma = dot(col, vec3(0.299, 0.587, 0.114));
	col = mix(vec3(luma), col, 1.06);
	col = mix(col, col * color_tint.rgb, color_tint.a);

	// Gentle framing vignette
	vec2 centered = uv - vec2(0.5);
	col *= 1.0 - dot(centered, centered) * vignette_strength;

	// Ordered dither to prevent 8-bit sky/fog banding on mobile screens
	float dither = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
	col += (dither - 0.5) / 255.0;

	COLOR = vec4(clamp(col, vec3(0.0), vec3(1.0)), 1.0);
}
