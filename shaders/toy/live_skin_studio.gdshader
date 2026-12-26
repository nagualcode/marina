shader_type spatial;
render_mode unshaded, skip_vertex_transform, cull_back, shadows_disabled, fog_disabled;
// The same, for the few with wood, stone or leaves somewhere.
#define SKIN
#define GRAIN
#define CELLS
#define STUDIO
#include "res://shaders/toy/live.gdshaderinc"
#include "res://shaders/toy/live_fragment.gdshaderinc"
