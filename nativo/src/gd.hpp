// The engine's values, through its plain C door: only what the hand has to take and to give back.
#pragma once
#include "base.hpp"
#include "gdextension_interface.h"
#include <string>
#include <vector>
namespace gd {
bool liga(GDExtensionInterfaceGetProcAddress door);        // finds every door it needs
struct V { alignas(8) unsigned char b[24]; V(); ~V(); V(const V& o); V(V&& o) noexcept; V& operator=(V o) noexcept; };      // a value of the engine
int tipo(const void* v);                                   // GDEXTENSION_VARIANT_TYPE_…
double num(const void* v, double sem = 0); bool sim(const void* v); std::string texto(const void* v);
const float* transforma(const void* v);                    // the twelve numbers of a Transform3D (three rows of the basis, the place), or null
const float* floats(const void* v, int64_t& n); const int32_t* ints(const void* v, int64_t& n); const uint8_t* octetos(const void* v, int64_t& n);       // lists of numbers; vectors come as one number after the other
V de(double x); V de(bool x); V inteiro(int64_t x); V de(const char* s, size_t n); static inline V de(const char* s) { return de(s, strlen(s)); } static inline V de(const std::string& s) { return de(s.data(), s.size()); }
uint8_t* imagem(const void* v, int64_t quantos);            // the bytes of a picture of the engine's, to write on; null when it is not one, or has not so many
V bytes(const void* p, size_t n); V floats(const float* p, size_t n); V ints(const int32_t* p, size_t n); V caixa(const float* lo, const float* hi);
V lista(size_t n = 0); void* em(V& l, size_t i); void poe(void* at, V v);                // a list of n empty values, the place of one of them, puts something there
V mapa(); void poe(V& m, const char* k, V v); void junta(V& l, V v);
V de(Val v); Val para(const void* v);                       // from the drawings' values to the engine's, and back
void reclama(const char* what);
extern GDExtensionInterfaceGetProcAddress porta; extern GDExtensionInterfaceVariantNewCopy v_copia;
}
