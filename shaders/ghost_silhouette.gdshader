shader_type spatial;
render_mode unshaded, blend_mix, depth_test_disabled, depth_draw_never, cull_back;
// Soft warm translucent silhouette shown ONLY when Marina is occluded behind houses, trees, or cliffs.

uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
uniform vec4 tint_color : source_color = vec4(1.0, 0.93, 0.85, 0.44);

void fragment() {
	float scene_depth = texture(depth_tex, SCREEN_UV).r;
	// In GL Compatibility (OpenGL), depth goes 0 (near) to 1 (far); discard pixels that are in front of the scene
	if (FRAGCOORD.z <= scene_depth + 0.0004) {
		discard;
	}
	float nv = max(dot(normalize(NORMAL), normalize(VIEW)), 0.0);
	float rim = mix(0.65, 1.0, 1.0 - nv);
	ALBEDO = tint_color.rgb;
	ALPHA = tint_color.a * rim;
}
