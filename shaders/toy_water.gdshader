shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back;

uniform vec4 shallow_color : source_color = vec4(0.36, 0.82, 0.94, 0.92);
uniform vec4 deep_color : source_color = vec4(0.22, 0.64, 0.87, 0.96);
uniform vec4 foam_color : source_color = vec4(0.97, 0.99, 1.0, 1.0);
uniform float foam_strength : hint_range(0.0, 1.0) = 1.0;
uniform sampler2D detail_tex : filter_linear_mipmap, repeat_enable;

varying vec3 v_world_pos;
varying float v_shore;

void vertex() {
	v_shore = COLOR.a * foam_strength;
	vec4 wp = MODEL_MATRIX * vec4(VERTEX, 1.0);
	float wave = sin(wp.x * 1.15 + TIME * 1.6) * cos(wp.z * 0.95 - TIME * 1.2) * 0.025;
	VERTEX.y += wave;
	wp.y += wave;
	v_world_pos = wp.xyz;
}

void fragment() {
	vec2 p = v_world_pos.xz;
	float t = TIME;

	// Dual-layer Voronoi caustics light net (like R3 FWT)
	float a1 = texture(detail_tex, p * 0.068 + vec2(t * 0.0085, t * 0.005)).a;
	float a2 = texture(detail_tex, p * 0.078 + vec2(-t * 0.006, t * 0.0095) + vec2(0.43, 0.21)).a;
	float br = texture(detail_tex, p * 0.052 + vec2(t * 0.004, -t * 0.003)).r;
	float caustics = (1.0 - smoothstep(0.0, 0.16, a1)) * 0.55 + (1.0 - smoothstep(0.0, 0.13, a2)) * 0.45;

	float depth_t = clamp(1.0 - v_shore, 0.0, 1.0);
	vec3 col = mix(shallow_color.rgb, deep_color.rgb, smoothstep(0.04, 0.82, depth_t));
	col += vec3(0.75, 0.96, 1.0) * caustics * mix(0.20, 0.06, depth_t);
	col *= (0.94 + 0.12 * br);

	// Lacy animated shoreline foam + incoming gentle wave ring
	float n_edge = texture(detail_tex, p * 0.19 + vec2(t * 0.01, 0.0)).r;
	float lace = texture(detail_tex, p * 0.24 + vec2(t * 0.006, -t * 0.004)).a;
	float shore_w = v_shore + (n_edge - 0.5) * 0.14 + sin(t * 1.5 + n_edge * 6.0) * 0.03;
	float foam_rim = smoothstep(0.68, 0.94, shore_w) * (0.45 + 0.55 * (1.0 - smoothstep(0.05, 0.28, lace)));
	float wave_band = fract(depth_t * 3.6 - t * 0.18 + (n_edge - 0.5) * 0.4);
	float foam_wave = smoothstep(0.86, 0.93, wave_band) * (1.0 - smoothstep(0.95, 1.0, wave_band)) * (1.0 - smoothstep(0.18, 0.65, depth_t)) * 0.55;
	float foam = clamp((foam_rim * 0.78 + foam_wave) * foam_strength, 0.0, 0.85);
	col = mix(col, foam_color.rgb, foam);

	// Subtle normal ripple for crisp specular sun glints
	vec3 rip_n = normalize(vec3((a1 - 0.5) * 0.18, 1.0, (a2 - 0.5) * 0.18));
	NORMAL = normalize((VIEW_MATRIX * vec4(rip_n, 0.0)).xyz);

	// Soft Fresnel sky tint
	float nv = max(dot(NORMAL, VIEW), 0.0);
	float f1 = 1.0 - nv;
	float fres = 0.04 + 0.42 * (f1 * f1 * f1);
	col = mix(col, vec3(0.76, 0.93, 1.0), fres * 0.45);

	ALBEDO = col;
	ALPHA = mix(shallow_color.a, deep_color.a, depth_t);
	ROUGHNESS = mix(0.16, 0.45, foam);
	SPECULAR = 0.65;
	METALLIC = 0.0;
}
