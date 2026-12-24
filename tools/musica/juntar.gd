extends SceneTree
## Puts the notes recorded by notas.py in one small file (QOA, a fifth of the size):
## godot --headless --path . --script tools/musica/juntar.gd -- pasta

func _process(_d: float) -> bool:
	var dir: String = OS.get_cmdline_user_args()[0]
	var bank: Resource = (load("res://scripts/audio/note_bank.gd") as GDScript).new()
	var notes: Dictionary = {}
	for f: String in DirAccess.get_files_at(dir):
		if not f.ends_with(".wav"):
			continue
		var w: AudioStreamWAV = AudioStreamWAV.load_from_file(dir + "/" + f, {"compress/mode": 2})
		var name: String = f.get_basename()
		var k: int = name.rfind("_")
		var who: String = name.substr(0, k) if k > 0 else name
		if not notes.has(who):
			notes[who] = {}
		notes[who][int(name.substr(k + 1)) if k > 0 else 0] = w
	bank.set("notes", notes)
	bank.set("levels", JSON.parse_string(FileAccess.get_file_as_string(dir + "/forca.json")))
	var err: int = ResourceSaver.save(bank, "res://audio/notas.res", ResourceSaver.FLAG_COMPRESS)
	var one: AudioStreamWAV = (notes["bell"] as Dictionary).values()[0]
	print("notas.res: ", error_string(err), ", ", notes.size(), " players, ", FileAccess.get_file_as_bytes("res://audio/notas.res").size() / 1024, " KB, format ", one.format, " ", one.mix_rate, " Hz ", one.get_length(), " s")
	return true
