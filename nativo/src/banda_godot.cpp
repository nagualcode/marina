// The band of banda.hpp as a sound of the engine: VelvetSong, a song that any player can play, and VelvetSongPlayback, somebody playing it.
//   song.open_band(bytes) -> bool        once, for all songs (audio/banda.bin); from any thread
//   song.tune(name, rate) -> bool        gets everything this song needs ready; takes a moment, so from a thread of its own
//   song.studio(size)                    0: the band alone; 1: the room; 2: the echo and the wide pads as well (for whoever is playing, little by little)
//   song.cost() -> float                 how much of a processor the playing takes, lately (0.01: a hundredth of one)
#include "banda.hpp"
#include "classe.hpp"
#include <atomic>
#include <mutex>
#include <new>
#include <time.h>
namespace {
using namespace classe;
GDExtensionClassLibraryPtr casa;
std::shared_ptr<banda::Book> livro; std::mutex porta_do_livro; std::atomic<int> estudio{0}; std::atomic<float> custo{0};
std::shared_ptr<banda::Book> o_livro() { std::lock_guard<std::mutex> l(porta_do_livro); return livro; }
double agora() { timespec t; clock_gettime(CLOCK_THREAD_CPUTIME_ID, &t); return double(t.tv_sec) + double(t.tv_nsec) * 1e-9; }

struct Cancao { std::shared_ptr<banda::Book> livro; std::shared_ptr<banda::Song> song; double rate = 44100; };
struct Toque { std::shared_ptr<banda::Book> livro; std::unique_ptr<banda::Player> p; double rate = 44100; std::atomic<bool> toca{false}; double gasto = 0, tocado = 0; };

GDExtensionObjectPtr cria_toque(void*, GDExtensionBool avisa) { return nasce("AudioStreamPlayback", "VelvetSongPlayback", new (std::nothrow) Toque, avisa); }
void acaba_toque(void*, GDExtensionClassInstancePtr eu) { delete (Toque*)eu; }
void vai(Toque& t, double pos) {
	if (!t.p) return;
	t.p->studio = estudio.load(std::memory_order_relaxed); t.p->rewind();
	if (pos > 0.05) { float l[banda::BLOCK], r[banda::BLOCK]; const double dur = t.p->song->sc->dur; if (dur > 0) pos = fmod(pos, dur); for (int k = int(pos * banda::SR / banda::BLOCK); k > 0; k--) t.p->block(l, r); t.p->clock = pos; }        // nobody does this but the tests: a song is always heard from its first note
}
void comeca(GDExtensionClassInstancePtr eu, const GDExtensionConstTypePtr* a, GDExtensionTypePtr) { Toque& t = *(Toque*)eu; vai(t, *(const double*)a[0]); t.toca = t.p != nullptr; }
void para(GDExtensionClassInstancePtr eu, const GDExtensionConstTypePtr*, GDExtensionTypePtr) { ((Toque*)eu)->toca = false; }
void tocando(GDExtensionClassInstancePtr eu, const GDExtensionConstTypePtr*, GDExtensionTypePtr r) { *(uint8_t*)r = ((Toque*)eu)->toca; }
void voltas(GDExtensionClassInstancePtr, const GDExtensionConstTypePtr*, GDExtensionTypePtr r) { *(int64_t*)r = 0; }
void onde(GDExtensionClassInstancePtr eu, const GDExtensionConstTypePtr*, GDExtensionTypePtr r) { Toque& t = *(Toque*)eu; *(double*)r = t.p ? t.p->where() : 0; }
void salta(GDExtensionClassInstancePtr eu, const GDExtensionConstTypePtr* a, GDExtensionTypePtr) { vai(*(Toque*)eu, *(const double*)a[0]); }
void nada(GDExtensionClassInstancePtr, const GDExtensionConstTypePtr*, GDExtensionTypePtr) {}
void mistura(GDExtensionClassInstancePtr eu, const GDExtensionConstTypePtr* a, GDExtensionTypePtr r) {
	Toque& t = *(Toque*)eu; float* para_ca = *(float* const*)a[0]; const double pressa = *(const double*)a[1]; const int n = int(*(const int64_t*)a[2]);
	*(int64_t*)r = n;
	if (!t.p || !t.toca) { memset(para_ca, 0, size_t(n) * 8); return; }
	const double antes = agora(); t.p->studio = estudio.load(std::memory_order_relaxed); t.p->mix(para_ca, n, banda::SR / t.rate * (pressa > 0.01 ? pressa : 1.0));
	t.gasto += agora() - antes; t.tocado += double(n) / t.rate;
	if (t.tocado > 1.0) { const float c = float(t.gasto / t.tocado), era = custo.load(std::memory_order_relaxed); custo.store(era == 0 ? c : era + (c - era) * 0.4f, std::memory_order_relaxed); t.gasto = t.tocado = 0; }
}
GDExtensionClassCallVirtual do_toque(void*, GDExtensionConstStringNamePtr nome, uint32_t) {
	static const struct { Nome n; GDExtensionClassCallVirtual f; } L[] = {{"_mix", mistura}, {"_start", comeca}, {"_stop", para}, {"_is_playing", tocando}, {"_get_loop_count", voltas}, {"_get_playback_position", onde}, {"_seek", salta}, {"_tag_used_streams", nada}};
	for (const auto& q : L) if (q.n.igual(nome)) return q.f;
	return nullptr;
}

GDExtensionObjectPtr cria(void*, GDExtensionBool avisa) { return nasce("AudioStream", "VelvetSong", new (std::nothrow) Cancao, avisa); }
void acaba(void*, GDExtensionClassInstancePtr eu) { delete (Cancao*)eu; }
void toque_novo(GDExtensionClassInstancePtr eu, const GDExtensionConstTypePtr*, GDExtensionTypePtr r) {
	Cancao& c = *(Cancao*)eu; Toque* t = new (std::nothrow) Toque; if (!t) return;
	t->livro = c.livro; t->rate = c.rate; if (c.song) t->p = std::make_unique<banda::Player>(c.song);
	entrega(r, nasce("AudioStreamPlayback", "VelvetSongPlayback", t, true));
}
void dura(GDExtensionClassInstancePtr eu, const GDExtensionConstTypePtr*, GDExtensionTypePtr r) { Cancao& c = *(Cancao*)eu; *(double*)r = c.song ? c.song->sc->dur : 0; }
void um_so(GDExtensionClassInstancePtr, const GDExtensionConstTypePtr*, GDExtensionTypePtr r) { *(uint8_t*)r = 0; }
void sempre(GDExtensionClassInstancePtr, const GDExtensionConstTypePtr*, GDExtensionTypePtr r) { *(uint8_t*)r = 1; }
GDExtensionClassCallVirtual do_cancao(void*, GDExtensionConstStringNamePtr nome, uint32_t) {
	static const struct { Nome n; GDExtensionClassCallVirtual f; } L[] = {{"_instantiate_playback", toque_novo}, {"_get_length", dura}, {"_is_monophonic", um_so}, {"_has_loop", sempre}};
	for (const auto& q : L) if (q.n.igual(nome)) return q.f;
	return nullptr;
}
// what the game asks for by name
gd::V abre(Cancao&, const GDExtensionConstVariantPtr* a) { int64_t n; const uint8_t* b = gd::octetos(a[0], n); if (!b) return gd::de(false); auto novo = std::make_shared<banda::Book>(); if (!novo->open(b, size_t(n))) return gd::de(false); std::lock_guard<std::mutex> l(porta_do_livro); livro = novo; return gd::de(true); }
gd::V afina(Cancao& c, const GDExtensionConstVariantPtr* a) { auto b = o_livro(); const int k = b ? b->find(gd::texto(a[0]).c_str()) : -1; if (k < 0) return gd::de(false); c.livro = b; c.rate = fmax(8000, gd::num(a[1], 44100)); c.song = std::make_shared<banda::Song>(*b, k); return gd::de(true); }
gd::V sala(Cancao&, const GDExtensionConstVariantPtr* a) { estudio = int(gd::num(a[0])); return gd::V(); }
gd::V pesa(Cancao&, const GDExtensionConstVariantPtr*) { return gd::de(double(custo.load())); }
struct Pedido { const char* nome; int quantos; gd::V (*faz)(Cancao&, const GDExtensionConstVariantPtr*); };
const Pedido PEDIDOS[] = {{"open_band", 1, abre}, {"tune", 2, afina}, {"studio", 1, sala}, {"cost", 0, pesa}};
void chama(void* quem, GDExtensionClassInstancePtr eu, const GDExtensionConstVariantPtr* a, GDExtensionInt n, GDExtensionVariantPtr r, GDExtensionCallError* e) {
	const Pedido& p = *(const Pedido*)quem; if (n < p.quantos || !eu) { e->error = GDEXTENSION_CALL_ERROR_TOO_FEW_ARGUMENTS; e->expected = p.quantos; return; }
	e->error = GDEXTENSION_CALL_OK; gd::poe(r, p.faz(*(Cancao*)eu, a));
}
}
void banda_comeca(GDExtensionClassLibraryPtr biblioteca) {
	casa = biblioteca;
	registra(casa, "AudioStreamPlayback", "VelvetSongPlayback", cria_toque, acaba_toque, do_toque);
	registra(casa, "AudioStream", "VelvetSong", cria, acaba, do_cancao);
	for (const Pedido& p : PEDIDOS) {
		Nome eu("VelvetSong"), nome(p.nome), vazio(""); alignas(8) char dica[8]; ((GDExtensionInterfaceStringNewWithUtf8Chars)gd::porta("string_new_with_utf8_chars"))(dica, "");
		GDExtensionPropertyInfo volta = {GDEXTENSION_VARIANT_TYPE_NIL, &vazio, &vazio, 0, dica, 6 | 1 << 17}; GDExtensionClassMethodInfo m; memset(&m, 0, sizeof m);
		m.name = &nome; m.method_userdata = (void*)&p; m.call_func = chama; m.method_flags = GDEXTENSION_METHOD_FLAG_NORMAL | GDEXTENSION_METHOD_FLAG_VARARG; m.has_return_value = true; m.return_value_info = &volta; m.return_value_metadata = GDEXTENSION_METHOD_ARGUMENT_METADATA_NONE;
		((GDExtensionInterfaceClassdbRegisterExtensionClassMethod)gd::porta("classdb_register_extension_class_method"))(casa, &eu, &m);
	}
}
void banda_termina() { for (const char* n : {"VelvetSong", "VelvetSongPlayback"}) esquece(casa, n); std::lock_guard<std::mutex> l(porta_do_livro); livro.reset(); }
