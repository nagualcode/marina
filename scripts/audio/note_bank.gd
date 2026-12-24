class_name NoteBank
extends Resource
## Single notes of nostalgia.sf2, as the band plays them (tools/musica/notas.py): for the interface and the challenges,
## which are never the same twice. The songs are recorded whole, in res://audio/musicas.

@export var notes: Dictionary = {}          ## player -> {midi note -> AudioStreamWAV}; what has no pitch is under 0
@export var levels: Dictionary = {}         ## how loud each player is


## the recorded note nearest to this one: [stream, how much faster it has to run]
func nearest(who: String, midi: int) -> Array:
	var L: Dictionary = notes.get(who, {})
	if L.is_empty():
		return []
	if L.has(0):
		return [L[0], 1.0]
	var best: int = -100
	for m: int in L:
		if absi(m - midi) < absi(best - midi):
			best = m
	return [L[best], pow(2.0, float(clampi(midi - best, -9, 9)) / 12.0)]
