#pragma once
#include "gd.hpp"
struct Oficio { const char* nome; gd::V (*faz)(const void* const* a, int n); int minimo; bool solto = false; };     // what the hand can be asked for, with how many words at least, and whether it answers even while the helper is drawing
const Oficio* oficios(int& n); void mao_acorda();
void mao_espera(); void mao_adeus();                          // until the helper has finished; and sends it home
