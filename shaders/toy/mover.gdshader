shader_type spatial;
render_mode unshaded, skip_vertex_transform, cull_back, shadows_disabled, fog_disabled;
#define STILL
#define MOVES
#define GRAIN
#include "res://shaders/toy/mover.gdshaderinc"

#include "res://shaders/toy/mover_fragment.gdshaderinc"
