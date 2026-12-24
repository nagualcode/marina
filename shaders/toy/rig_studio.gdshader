shader_type spatial;
render_mode unshaded, skip_vertex_transform, cull_back, shadows_disabled, fog_disabled;
// The same people in front of the photographer's lamps, for portraits.
#define SKIN
#define GRAIN
#define CELLS
#define STUDIO
#include "res://shaders/toy/rig.gdshaderinc"
#include "res://shaders/toy/mover_fragment.gdshaderinc"
