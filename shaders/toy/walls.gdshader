shader_type spatial;
render_mode unshaded, skip_vertex_transform, cull_back, shadows_disabled, fog_disabled;
#define STILL
#define MOVES
#define GRAIN
#define CELLS
#define WALLS
#include "res://shaders/toy/solid.gdshaderinc"
