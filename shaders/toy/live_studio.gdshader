shader_type spatial;
render_mode unshaded, skip_vertex_transform, cull_back, shadows_disabled, fog_disabled;
// Whoever stands in front of the photographer's lamps: portraits, the pages of the story, the sets of the challenges.
#define SKIN
#define GRAIN
#define CELLS
#define STUDIO
#include "res://shaders/toy/live.gdshaderinc"
#include "res://shaders/toy/live_fragment.gdshaderinc"
