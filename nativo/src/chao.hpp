// The ground, its edges, the sides of the land and the water, from the sheets that land3.js cuts out of the map.
#pragma once
#include "bandeja.hpp"
void folha(const std::vector<float>& V, const std::vector<uint32_t>& I, size_t de, size_t ate, bool lado, std::vector<Pedaco>& out);       // ten numbers to a point: where 3, which way it faces 3, what it is 4 (kept only for the sides and the water)
