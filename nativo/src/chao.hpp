// The ground, its edges, the sides of the land and the water, from the sheets that land3.js cuts out of the map.
#pragma once
#include "bandeja.hpp"
// The fields the ground is painted with: land, wide land, water and path (terra); the kinds of ground that lie over the first (camadas)
struct Campos { const uint8_t *terra, *camadas; int nx, ny, tipos; double x0, y0, passo; float cobre[4], resto; };       // dots to a tile; what of a path each kind hides, and the first one
// The top of the land in half tiles, sorted by how much there is to paint in each: 0 a single kind of ground, 1 the same with a path over it,
// 2 kinds that meet, 3 where the land ends. The first two say which kind: its number, and 8, 16, 32, 64 for each one that lies over the first
void recorta(const std::vector<float>& V, const std::vector<uint32_t>& I, size_t ate, const Campos& c, std::vector<Pedaco> out[4]);
void folha(const std::vector<float>& V, const std::vector<uint32_t>& I, size_t de, size_t ate, bool lado, std::vector<Pedaco>& out);       // ten numbers to a point: where 3, which way it faces 3, what it is 4 (kept only for the sides and the water)
// The sides of the land: what is at the lip still has the ground of the top on it; what is well under it is only soil, stone or rock. Turns the list I[de..ate) round so that the second part comes last, and says where it begins
size_t beirada(const std::vector<float>& V, std::vector<uint32_t>& I, size_t de, size_t ate);
// The water of rivers and lakes: 0 where nothing has to be cut out of it (the ground lies over what does not belong to it), 1 near the coast
void agua(const std::vector<float>& V, const std::vector<uint32_t>& I, size_t ate, const Campos& c, std::vector<Pedaco> out[2]);
