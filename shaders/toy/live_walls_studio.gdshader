shader_type spatial;
render_mode unshaded, skip_vertex_transform, cull_back, shadows_disabled, fog_disabled;
// Houses in front of the photographer's lamps: slates, blocks of stone, windows (only a few pages have them).
#define SKIN
#define WALLS
#define GRAIN
#define CELLS
#define STUDIO
#include "res://shaders/toy/live.gdshaderinc"
#include "res://shaders/toy/live_fragment.gdshaderinc"
