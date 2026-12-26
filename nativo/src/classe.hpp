// What it takes to add a class to the engine through its plain C door: a name, how it is born, which of its trades it does itself.
#pragma once
#include "gd.hpp"
namespace classe {
struct Nome { alignas(8) char b[8]; Nome(const char* s) { ((GDExtensionInterfaceStringNameNewWithLatin1Chars)gd::porta("string_name_new_with_latin1_chars"))(b, s, true); } bool igual(GDExtensionConstStringNamePtr o) const { return !memcmp(b, o, sizeof(void*)); } };

static inline GDExtensionObjectPtr nasce(const char* pai, const char* eu, void* dentro, GDExtensionBool avisa) {
	Nome p(pai), e(eu), objeto("Object"), nota("notification");
	GDExtensionObjectPtr o = ((GDExtensionInterfaceClassdbConstructObject3)gd::porta("classdb_construct_object3"))(&p);
	((GDExtensionInterfaceObjectSetInstance)gd::porta("object_set_instance"))(o, &e, dentro ? dentro : (GDExtensionClassInstancePtr)o);
	GDExtensionMethodBindPtr m = avisa ? ((GDExtensionInterfaceClassdbGetMethodBind)gd::porta("classdb_get_method_bind"))(&objeto, &nota, 4023243586) : nullptr;
	if (m) { int64_t what = 0; uint8_t rev = 0; GDExtensionConstTypePtr a[2] = {&what, &rev}; ((GDExtensionInterfaceObjectMethodBindPtrcall)gd::porta("object_method_bind_ptrcall"))(m, o, a, nullptr); }
	return o;
}
// hands an object that was just born to whoever asked for it: from then on it lives for as long as they hold it
static inline void entrega(GDExtensionTypePtr r, GDExtensionObjectPtr o) {
	static Nome contado("RefCounted"), solta("unreference");
	static GDExtensionMethodBindPtr m = ((GDExtensionInterfaceClassdbGetMethodBind)gd::porta("classdb_get_method_bind"))(&contado, &solta, 2240911060);
	((GDExtensionInterfaceRefSetObject)gd::porta("ref_set_object"))(r, o);
	uint8_t morreu = 0;
	if (m) ((GDExtensionInterfaceObjectMethodBindPtrcall)gd::porta("object_method_bind_ptrcall"))(m, o, nullptr, &morreu);
}
static inline void registra(GDExtensionClassLibraryPtr casa, const char* pai, const char* eu, GDExtensionClassCreateInstance3 novo, GDExtensionClassFreeInstance fim, GDExtensionClassGetVirtual2 quais) {
	Nome p(pai), e(eu); GDExtensionClassCreationInfo6 c; memset(&c, 0, sizeof c);
	c.is_exposed = true; c.create_instance_func = novo; c.free_instance_func = fim; c.get_virtual_func = quais;
	((GDExtensionInterfaceClassdbRegisterExtensionClass6)gd::porta("classdb_register_extension_class6"))(casa, &e, &p, &c);
}
static inline void esquece(GDExtensionClassLibraryPtr casa, const char* n) { Nome eu(n); ((GDExtensionInterfaceClassdbUnregisterExtensionClass)gd::porta("classdb_unregister_extension_class"))(casa, &eu); }
}
