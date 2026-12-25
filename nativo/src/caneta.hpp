// The pen: the drawings ask it for balls, boxes, capsules… and it writes down one line for each (the page does the same in r3.js).
#pragma once
#include "base.hpp"
#include <utility>
#include <vector>
struct Linha { int32_t k, vidro; float m[12], cor[3], em, t[4], brilho, balanco, pat, alfa; };   // the mould, glass or not, where and how it stands, colour, own light, sizes, shine, sway, pattern, how solid
struct Luz { int32_t n; float v[12]; };                                                          // soft lights and shadows that are not solid: how many lines came before; place, kind, width, height, turn, k, colour, strength
struct Letra { int32_t n; Str* t; float h, m[12], cor[3], em, brilho, alfa; int32_t desenho; };   // words
struct Fita { std::vector<Linha> p; std::vector<Luz> s; std::vector<Letra> l; void clear() { p.clear(); s.clear(); l.clear(); } };
extern Fita* fita; extern double caneta_zoom;     // where the lines go; how many pixels a tile takes (140 = 1): how fine the shapes are cut
extern double (*caneta_medir)(const char* s, uint32_t n);   // how wide a text is when it is one high
void caneta_moldes(std::initializer_list<Val> L); int caneta_glass(int on); int caneta_ghost(int on); double caneta_largura(Val t, double h);
int caneta_molde(Val key); int caneta_quantos(); bool caneta_finos(int k, std::vector<std::pair<double, int>>& v); Val caneta_geo(int k); const char* caneta_nome(int k);
#define PD double
void P_push(); void P_pop(); void P_reset(); void P_at(PD x, PD y = UN, PD z = UN); void P_rz(PD a); void P_rx(PD a); void P_ry(PD a); void P_sc(PD a, PD b = UN, PD c = UN); void P_basis(PD ax, PD ay, PD az, PD bx, PD by, PD bz, PD cx, PD cy, PD cz);
void P_c(Val h, PD g = UN, PD e = UN); void P_gl(PD g); void P_em(PD e); void P_sway(PD s = UN); void P_pat(PD p = UN); void P_al(PD a = UN); void P_lod(PD b = UN);
void P_sph(PD x, PD y, PD z, PD a, PD b = UN, PD c = UN); void P_box(PD x, PD y, PD z, PD w, PD d, PD h, PD r = UN); void P_cube(PD x, PD y, PD z, PD w, PD d, PD h); void P_cyl(PD x, PD y, PD z, PD r0, PD r1, PD h, PD b = UN);
void P_cap(PD x0, PD y0, PD z0, PD x1, PD y1, PD z1, PD r0, PD r1 = UN); void P_pipe(Val p, Val q, PD r0, PD r1 = UN); void P_tube(Val P, PD r0, PD r1 = UN); void P_tor(PD x, PD y, PD z, PD R, PD r, PD arc = UN, PD st = UN); void P_geo(Val key, PD x, PD y, PD z, PD a = UN, PD b = UN, PD c = UN, Val c2 = U);
void P_spr(PD kind, PD x, PD y, PD z, PD w, PD h = UN, Val c = U, PD a = UN, Val o = U); void P_glow(PD x, PD y, PD z, PD r, Val c = U, PD a = UN); void P_label(Val t, PD x, PD y, PD z, PD h, Val c = U, Val o = U);
