// What stands still, as the sun sees it: only for the picture of the still shadows, which is taken when a place opens and when the light changes. What comes
// by the thousand is one mould drawn many times (a crowd); the many small things melt into one mesh. (What the camera sees of them: celas.hpp)
#pragma once
#include "bandeja.hpp"
struct Bloco : Pedaco { std::string quando; };             // quando: at which moments of the story it is there
struct Multidao { int k; uint32_t n; std::vector<float> q; float lo[3], hi[3]; std::string quando; };
void parado(const Linha* L, size_t n, const std::string& quando, double fino, std::vector<Bloco>& blocos, std::vector<Multidao>& muitos);      // fino: how far from round a shadow may be, in tiles
void molde(int k, Pedaco& out);                            // a mould on its own, for the crowds
void brinquedo(const Linha* L, size_t n, std::vector<Pedaco>& out);      // something small that never changes, in one mesh (shaders/toy/mover)
