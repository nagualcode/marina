// What stands still in a place: the same picture asked for in as few drawings as possible. What comes by the thousand stays one mould drawn many
// times (a crowd); the many small things melt into one mesh, already bent, turned and coloured, as round as a screen can show and no more.
#pragma once
#include "bandeja.hpp"
struct Bloco : Pedaco { std::string quando; };             // material: 0 plain, 1 skin, 2 walls, 3 glass; quando: at which moments of the story it is there
struct Multidao { int k, classe; bool sombra; uint32_t n; float tamanho; std::vector<float> q; float lo[3], hi[3]; std::string quando; };
void parado(const Linha* L, size_t n, const std::string& quando, bool paredes, std::vector<Bloco>& blocos, std::vector<Multidao>& muitos);
void molde(int k, Pedaco& out);                            // a mould on its own, with its lighter cuts, for the crowds
void brinquedo(const Linha* L, size_t n, std::vector<Pedaco>& out);      // something small that never changes, in one mesh (shaders/toy/mover)
