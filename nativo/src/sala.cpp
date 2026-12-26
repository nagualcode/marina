// The room of sala.hpp, as an effect that the engine can put on any of its buses: VelvetRoom, and VelvetRoomSound, which is the room in use.
#include "classe.hpp"
#include "sala.hpp"
#include <new>
constexpr int Sala::LONG[], Sala::SOFT[], Sala::WALL[], Sala::LONG16[], Sala::SOFT16[], Sala::WALL16[];
namespace {
using namespace classe;
GDExtensionClassLibraryPtr casa;
// the room in use
GDExtensionObjectPtr cria_som(void*, GDExtensionBool avisa) { return nasce("AudioEffectInstance", "VelvetRoomSound", new (std::nothrow) Sala, avisa); }
void acaba_som(void*, GDExtensionClassInstancePtr eu) { delete (Sala*)eu; }
void toca(GDExtensionClassInstancePtr eu, const GDExtensionConstTypePtr* a, GDExtensionTypePtr) { ((Sala*)eu)->play(*(const float* const*)a[0], *(float* const*)a[1], int(*(const int64_t*)a[2])); }
GDExtensionClassCallVirtual do_som(void*, GDExtensionConstStringNamePtr nome, uint32_t) { static Nome processa("_process"); return processa.igual(nome) ? toca : nullptr; }

// the effect: it only knows how to open a room
GDExtensionObjectPtr cria(void*, GDExtensionBool avisa) { return nasce("AudioEffect", "VelvetRoom", nullptr, avisa); }
void acaba(void*, GDExtensionClassInstancePtr) {}
void abre(GDExtensionClassInstancePtr, const GDExtensionConstTypePtr*, GDExtensionTypePtr r) {
	entrega(r, cria_som(nullptr, true));
}
GDExtensionClassCallVirtual do_efeito(void*, GDExtensionConstStringNamePtr nome, uint32_t) { static Nome instala("_instantiate"); return instala.igual(nome) ? abre : nullptr; }

}
void sala_comeca(GDExtensionClassLibraryPtr biblioteca) {
	casa = biblioteca;
	registra(casa, "AudioEffectInstance", "VelvetRoomSound", cria_som, acaba_som, do_som);
	registra(casa, "AudioEffect", "VelvetRoom", cria, acaba, do_efeito);
}
void sala_termina() { for (const char* n : {"VelvetRoom", "VelvetRoomSound"}) esquece(casa, n); }
