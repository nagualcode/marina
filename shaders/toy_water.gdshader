shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back;

uniform vec4 shallow_color : source_color = vec4(0.32, 0.80, 0.90, 0.92);
uniform vec4 deep_color : source_color = vec4(0.16, 0.56, 0.82, 0.97);
uniform vec4 foam_color : source_color = vec4(0.98, 0.99, 1.0, 1.0);
uniform float foam_strength : hint_range(0.0, 1.0) = 1.0;
uniform sampler2D detail_tex : filter_linear_mipmap, repeat_enable;

varying vec3 v_world_pos;
varying float v_shore;

void vertex() {
	v_shore = COLOR.a * foam_strength;
	vec4 wp = MODEL_MATRIX * vec4(VERTEX, 1.0);
	float wave = sin(wp.x * 1.15 + TIME * 1.55) * cos(wp.z * 0.95 - TIME * 1.15) * 0.024;
	VERTEX.y += wave;
	wp.y += wave;
	v_world_pos = wp.xyz;
}

void fragment() {
	vec2 p = v_world_pos.xz;
	float t = TIME;

	// Dual-layer Voronoi caustics light net (matching HTML R3 FWT)
	float a1 = texture(detail_tex, p * 0.064 + vec2(t * 0.0085, t * 0.005)).a;
	float a2 = texture(detail_tex, p * 0.074 + vec2(-t * 0.006, t * 0.0095) + vec2(0.43, 0.21)).a;
	float br = texture(detail_tex, p * 0.050 + vec2(t * 0.004, -t * 0.003)).r;
	float caustics = (1.0 - smoothstep(0.0, 0.14, a1)) * 0.55 + (1.0 - smoothstep(0.0, 0.11, a2)) * 0.45;

	// Rich 3-tone turquoise -> cerulean -> sapphire depth gradient
	float depth_t = clamp(1.0 - v_shore, 0.0, 1.0);
	vec3 mid_col = mix(shallow_color.rgb, deep_color.rgb, 0.52);
	vec3 col = mix(shallow_color.rgb, mid_col, smoothstep(0.02, 0.45, depth_t));
	col = mix(col, deep_color.rgb, smoothstep(0.42, 0.95, depth_t));
	// Warm shallow turquoise sand bounce right near the beach edge
	col = mix(col, vec3(0.56, 0.86, 0.82), (1.0 - smoothstep(0.0, 0.16, depth_t)) * 0.35 * foam_strength);
	col += vec3(0.78, 0.98, 1.0) * caustics * mix(0.22, 0.05, depth_t);
	col *= (0.94 + 0.12 * br);

	// Lacy animated shoreline foam + incoming gentle wave laps
	float n_edge = texture(detail_tex, p * 0.19 + vec2(t * 0.01, 0.0)).r;
	float lace = texture(detail_tex, p * 0.23 + vec2(t * 0.006, -t * 0.004)).a;
	float shore_w = v_shore + (n_edge - 0.5) * 0.14 + sin(t * 1.45 + n_edge * 6.5) * 0.032;
	float foam_rim = smoothstep(0.66, 0.92, shore_w) * (0.48 + 0.52 * (1.0 - smoothstep(0.04, 0.26, lace)));
	float wave_band = fract(depth_t * 3.8 - t * 0.16 + (n_edge - 0.5) * 0.42);
	float foam_wave = smoothstep(0.87, 0.93, wave_band) * (1.0 - smoothstep(0.95, 1.0, wave_band)) * (1.0 - smoothstep(0.16, 0.62, depth_t)) * 0.62;
	float foam = clamp((foam_rim * 0.82 + foam_wave) * foam_strength, 0.0, 0.88);
	col = mix(col, foam_color.rgb, foam);

	// Gentle normal ripple for crisp specular sun glints
	vec3 rip_n = normalize(vec3((a1 - 0.5) * 0.16, 1.0, (a2 - 0.5) * 0.16));
	NORMAL = normalize((VIEW_MATRIX * vec4(rip_n, 0.0)).xyz);

	// Fresnel sky reflection
	float nv = max(dot(NORMAL, VIEW), 0.0);
	float f1 = 1.0 - nv;
	float fres = 0.03 + 0.50 * (f1 * f1 * f1);
	col = mix(col, vec3(0.78, 0.94, 1.0), fres * 0.42);

	ALBEDO = col;
	ALPHA = mix(shallow_color.a, deep_color.a, depth_t);
	ROUGHNESS = mix(0.14, 0.48, foam);
	SPECULAR = 0.72;
	METALLIC = 0.0;
}

void light() {
	vec3 lc = LIGHT_COLOR / 3.14159265;
	float nl = max(dot(NORMAL, LIGHT), 0.0);
	float att = clamp(ATTENUATION, 0.0, 1.0);
	DIFFUSE_LIGHT += ALBEDO * lc * (0.48 + 0.42 * nl * att);
	// Crisp sunlit water sparkles (matching HTML R3 FWT sun glint!)
	vec3 h_vec = normalize(LIGHT + VIEW);
	float nh = max(dot(NORMAL, h_vec), 0.0);
	if (nh > 0.75 && att > 0.05) {
		float g2 = nh * nh;
		float g4 = g2 * g2;
		float g8 = g4 * g4;
		float g16 = g8 * g8;
		float g64 = g16 * g16 * g16 * g16;
		SPECULAR_LIGHT += lc * g64 * 1.45 * att * (1.0 - ROUGHNESS);
	}
}
