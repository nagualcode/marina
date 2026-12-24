shader_type spatial;
render_mode unshaded, skip_vertex_transform, cull_back, shadows_disabled, fog_disabled;
#define STILL
#define MOVES
#define GRAIN
#define CELLS
#define SKIN
#define WALLS
#include "res://shaders/toy/block.gdshaderinc"
#include "res://shaders/toy/pattern.gdshaderinc"
#include "res://shaders/toy/block_fragment.gdshaderinc"
