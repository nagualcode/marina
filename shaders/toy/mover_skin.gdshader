shader_type spatial;
render_mode unshaded, skip_vertex_transform, cull_back, shadows_disabled, fog_disabled;
// The same as mover.gdshader, for the few with wood, stone, leaves or bricks somewhere.
#define SKIN
#define STILL
#define MOVES
#define GRAIN
#define CELLS
#include "res://shaders/toy/mover.gdshaderinc"
#include "res://shaders/toy/mover_fragment.gdshaderinc"
