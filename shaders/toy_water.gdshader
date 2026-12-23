shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back;

uniform vec4 shallow_color : source_color = vec4(0.36, 0.82, 0.94, 0.92);
uniform vec4 deep_color : source_color = vec4(0.22, 0.64, 0.87, 0.96);
uniform vec4 foam_color : source_color = vec4(0.97, 0.99, 1.0, 1.0);
uniform float foam_strength : hint_range(0.0, 1.0) = 1.0;

varying vec3 v_world_pos;
varying float v_shore;

void vertex() {
	v_shore = COLOR.a * foam_strength;
	vec4 wp = MODEL_MATRIX * vec4(VERTEX, 1.0);
	float wave = sin(wp.x * 1.1 + TIME * 1.6) * cos(wp.z * 0.9 - TIME * 1.2) * 0.025;
	VERTEX.y += wave;
	wp.y += wave;
	v_world_pos = wp.xyz;
}

void fragment() {
	float w1 = sin(v_world_pos.x * 2.1 + TIME * 1.35 + v_world_pos.z * 1.4);
	float w2 = cos(v_world_pos.x * 1.3 - TIME * 1.05 + v_world_pos.z * 2.6);
	float ripple = (w1 + w2) * 0.25 + 0.5;

	float depth_t = clamp(1.0 - v_shore, 0.0, 1.0);
	vec3 col = mix(shallow_color.rgb, deep_color.rgb, smoothstep(0.05, 0.85, depth_t));
	col += vec3(0.05, 0.08, 0.10) * smoothstep(0.65, 0.98, ripple);

	// Soft animated shoreline foam band
	float foam_band = smoothstep(0.66, 0.96, v_shore + sin(v_world_pos.x * 3.0 + TIME * 1.8) * 0.06) * foam_strength;
	float shimmer = smoothstep(0.86, 0.98, ripple) * 0.45 * smoothstep(0.1, 0.7, depth_t);
	col = mix(col, foam_color.rgb, clamp(foam_band * 0.52 + shimmer * 0.35, 0.0, 0.68));

	ALBEDO = col;
	ALPHA = mix(shallow_color.a, deep_color.a, depth_t);
	ROUGHNESS = 0.30;
	SPECULAR = 0.42;
	METALLIC = 0.0;
}
