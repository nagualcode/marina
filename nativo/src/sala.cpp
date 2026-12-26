// The room of sala.hpp, as an effect that the engine can put on any of its buses: VelvetRoom, and VelvetRoomSound, which is the room in use.
#include "gd.hpp"
#include "sala.hpp"
#include <new>
constexpr int Sala::LONG[], Sala::SOFT[], Sala::WALL[];
namespace {
GDExtensionClassLibraryPtr casa;
struct Nome { alignas(8) char b[8]; Nome(const char* s) { ((GDExtensionInterfaceStringNameNewWithLatin1Chars)gd::porta("string_name_new_with_latin1_chars"))(b, s, true); } bool igual(GDExtensionConstStringNamePtr o) const { return !memcmp(b, o, sizeof(void*)); } };

GDExtensionObjectPtr nasce(const char* pai, const char* eu, void* dentro, GDExtensionBool avisa) {
	Nome p(pai), e(eu), objeto("Object"), nota("notification");
	GDExtensionObjectPtr o = ((GDExtensionInterfaceClassdbConstructObject3)gd::porta("classdb_construct_object3"))(&p);
	((GDExtensionInterfaceObjectSetInstance)gd::porta("object_set_instance"))(o, &e, dentro ? dentro : (GDExtensionClassInstancePtr)o);
	GDExtensionMethodBindPtr m = avisa ? ((GDExtensionInterfaceClassdbGetMethodBind)gd::porta("classdb_get_method_bind"))(&objeto, &nota, 4023243586) : nullptr;
	if (m) { int64_t what = 0; uint8_t rev = 0; GDExtensionConstTypePtr a[2] = {&what, &rev}; ((GDExtensionInterfaceObjectMethodBindPtrcall)gd::porta("object_method_bind_ptrcall"))(m, o, a, nullptr); }
	return o;
}

// the room in use
GDExtensionObjectPtr cria_som(void*, GDExtensionBool avisa) { return nasce("AudioEffectInstance", "VelvetRoomSound", new (std::nothrow) Sala, avisa); }
void acaba_som(void*, GDExtensionClassInstancePtr eu) { delete (Sala*)eu; }
void toca(GDExtensionClassInstancePtr eu, const GDExtensionConstTypePtr* a, GDExtensionTypePtr) { ((Sala*)eu)->play(*(const float* const*)a[0], *(float* const*)a[1], int(*(const int64_t*)a[2])); }
GDExtensionClassCallVirtual do_som(void*, GDExtensionConstStringNamePtr nome, uint32_t) { static Nome processa("_process"); return processa.igual(nome) ? toca : nullptr; }

// the effect: it only knows how to open a room
GDExtensionObjectPtr cria(void*, GDExtensionBool avisa) { return nasce("AudioEffect", "VelvetRoom", nullptr, avisa); }
void acaba(void*, GDExtensionClassInstancePtr) {}
void abre(GDExtensionClassInstancePtr, const GDExtensionConstTypePtr*, GDExtensionTypePtr r) {
	static Nome contado("RefCounted"), solta("unreference");
	static GDExtensionMethodBindPtr m = ((GDExtensionInterfaceClassdbGetMethodBind)gd::porta("classdb_get_method_bind"))(&contado, &solta, 2240911060);
	GDExtensionObjectPtr o = cria_som(nullptr, true);
	((GDExtensionInterfaceRefSetObject)gd::porta("ref_set_object"))(r, o);
	uint8_t morreu = 0;
	if (m) ((GDExtensionInterfaceObjectMethodBindPtrcall)gd::porta("object_method_bind_ptrcall"))(m, o, nullptr, &morreu);        // whoever asked holds it now, and nobody else
}
GDExtensionClassCallVirtual do_efeito(void*, GDExtensionConstStringNamePtr nome, uint32_t) { static Nome instala("_instantiate"); return instala.igual(nome) ? abre : nullptr; }

void registra(const char* pai, const char* eu, GDExtensionClassCreateInstance3 novo, GDExtensionClassFreeInstance fim, GDExtensionClassGetVirtual2 quais) {
	Nome p(pai), e(eu); GDExtensionClassCreationInfo6 c; memset(&c, 0, sizeof c);
	c.is_exposed = true; c.create_instance_func = novo; c.free_instance_func = fim; c.get_virtual_func = quais;
	((GDExtensionInterfaceClassdbRegisterExtensionClass6)gd::porta("classdb_register_extension_class6"))(casa, &e, &p, &c);
}
}
void sala_comeca(GDExtensionClassLibraryPtr biblioteca) {
	casa = biblioteca;
	registra("AudioEffectInstance", "VelvetRoomSound", cria_som, acaba_som, do_som);
	registra("AudioEffect", "VelvetRoom", cria, acaba, do_efeito);
}
void sala_termina() { for (const char* n : {"VelvetRoom", "VelvetRoomSound"}) { Nome eu(n); ((GDExtensionInterfaceClassdbUnregisterExtensionClass)gd::porta("classdb_unregister_extension_class"))(casa, &eu); } }
