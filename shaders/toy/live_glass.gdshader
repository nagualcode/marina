shader_type spatial;
render_mode unshaded, skip_vertex_transform, cull_back, shadows_disabled, fog_disabled, blend_premul_alpha, depth_draw_never;
#define STILL
#define GRAIN
#define GLASS
#include "res://shaders/toy/live.gdshaderinc"
#include "res://shaders/toy/live_glass_fragment.gdshaderinc"
