extends SceneTree
## Writes LICENCAS.txt, which goes inside the app: the licences of the engine, of its parts and of the letters ask for it.
## Run again after changing the version of the engine: godot --headless --path . --script tools/licencas.gd

func _process(_d: float) -> bool:
	var out: String = """MARINA ESTÁ DE FÉRIAS
jardimsonoro.com

Este jogo usa os componentes abaixo, cada um com a sua licença. This game uses the components below, each under its own licence.


== Letras / Fonts ==

M PLUS Rounded 1c
Copyright 2016 The Rounded M+ Project Authors.
SIL Open Font License, Version 1.1 (texto completo mais abaixo, em "OFL-1.1")


== Godot Engine ==

"""
	out += Engine.get_license_text().strip_edges() + "\n\n\n== Partes do motor / Engine third-party components ==\n"
	for c: Dictionary in Engine.get_copyright_info():
		out += "\n" + str(c["name"]) + "\n"
		for part: Dictionary in c["parts"]:
			for line in part["copyright"]:
				out += "  Copyright " + str(line) + "\n"
			out += "  Licença / License: " + str(part["license"]) + "\n"
	out += "\n\n== Textos das licenças / Licence texts ==\n"
	var L: Dictionary = Engine.get_license_info()
	for k: String in L:
		out += "\n--- " + k + " ---\n\n" + str(L[k]).strip_edges() + "\n"
	var f: FileAccess = FileAccess.open("res://LICENCAS.txt", FileAccess.WRITE)
	f.store_string(out)
	f.close()
	print("LICENCAS.txt: ", out.length() / 1024, " KB; ", L.keys())
	return true
