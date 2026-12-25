#pragma once
#include "gd.hpp"
struct Oficio { const char* nome; gd::V (*faz)(const void* const* a, int n); int minimo; };     // what the hand can be asked for, and with how many words at least
const Oficio* oficios(int& n); void mao_acorda();
void mao_espera(); void mao_adeus();                          // until the helper has finished; and sends it home
