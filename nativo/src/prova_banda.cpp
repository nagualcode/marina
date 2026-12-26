// Plays a song without the engine: prova_banda banda.bin song seconds out.f32 studio [five levels]        (32 kHz, both ears side by side; song ?: all of them, only timed)
#include "banda.hpp"
#include <chrono>
#include <cstdio>
#include <cstdlib>
int main(int n, char** a) {
	if (n < 6) return 2; FILE* f = fopen(a[1], "rb"); if (!f) return 3; std::vector<uint8_t> d; uint8_t b[65536]; size_t k; while ((k = fread(b, 1, sizeof b, f)) > 0) d.insert(d.end(), b, b + k); fclose(f);
	auto now = [] { return std::chrono::duration<double>(std::chrono::steady_clock::now().time_since_epoch()).count(); }; banda::Book book; double t0 = now(); if (!book.open(d.data(), d.size())) { puts("bad package"); return 4; } double t1 = now(); int first = book.find(a[2]), last = first; if (first < 0) { first = 0; last = int(book.songs.size()) - 1; }
	for (int s = first; s <= last; s++) { for (int i = 0; i < 5 && 6 + i < n; i++) book.songs[size_t(s)].cal[i] = float(atof(a[6 + i])); double t2 = now(); auto song = std::make_shared<banda::Song>(book, s); double t3 = now(); banda::Player p(song); p.studio = atoi(a[5]); p.rewind(); const int B = int(atof(a[3]) * banda::SR / banda::BLOCK); std::vector<float> out(size_t(B) * banda::BLOCK * 2); float L[banda::BLOCK], R[banda::BLOCK]; double t4 = now(), worst = 0; float top = 0; for (int i = 0; i < B; i++) { double u = now(); p.block(L, R); worst = std::max(worst, now() - u); for (int j = 0; j < banda::BLOCK; j++) { out[size_t(i * banda::BLOCK + j) * 2] = L[j]; out[size_t(i * banda::BLOCK + j) * 2 + 1] = R[j]; top = std::max(top, std::max(fabsf(L[j]), fabsf(R[j]))); } }
		double t5 = now(); printf("%-11s package %.1f ms, opened in %5.1f ms, %4zu KB of sounds, %.2f%% of one processor, worst block %.2f ms, loudest %.2f\n", song->sc->id.c_str(), (t1 - t0) * 1e3, (t3 - t2) * 1e3, song->bytes / 1024, (t5 - t4) / atof(a[3]) * 100, worst * 1e3, top); if (last == first) { f = fopen(a[4], "wb"); fwrite(out.data(), 4, out.size(), f); fclose(f); } }
	return 0;
}
