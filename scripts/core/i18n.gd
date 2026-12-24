extends Node
## Multilingual translation singleton for PT / EN / FR / JA using prototype dictionary.

signal language_changed(lang: String)

const LANGS: Array[String] = ["pt", "en", "fr", "ja"]
const LANG_LABELS: Dictionary = {
	"pt": "Português",
	"en": "English",
	"fr": "Français",
	"ja": "日本語",
}
const LANG_SHORT: Dictionary = {
	"pt": "PT",
	"en": "EN",
	"fr": "FR",
	"ja": "JA",
}
const DICT_PATH: String = "res://data/i18n/translations.json"
const SETTINGS_PATH: String = "user://settings.cfg"

var lang: String = "pt"
var persistence_enabled: bool = true
var _dict: Dictionary = {}
var _dict_loaded: bool = false
var _highlight_regex: RegEx = RegEx.new()


func _ready() -> void:
	var err: int = _highlight_regex.compile("\\*([^*]+)\\*")
	if err != OK:
		push_warning("I18n highlight regex compile failed: %d" % err)
	_load_lang()
	if lang != "pt":
		_ensure_dict_loaded()


func _ensure_dict_loaded() -> void:
	if _dict_loaded:
		return
	_dict_loaded = true
	if not FileAccess.file_exists(DICT_PATH):
		push_warning("I18n dictionary missing: %s" % DICT_PATH)
		return
	var f: FileAccess = FileAccess.open(DICT_PATH, FileAccess.READ)
	if f == null:
		return
	var txt: String = f.get_as_text()
	f.close()
	var parsed: Variant = JSON.parse_string(txt)
	if parsed is Dictionary:
		_dict = parsed as Dictionary
	else:
		push_error("I18n dictionary invalid JSON: %s" % DICT_PATH)


func _load_lang() -> void:
	var cfg: ConfigFile = ConfigFile.new()
	if cfg.load(SETTINGS_PATH) == OK and cfg.has_section_key("i18n", "lang"):
		var saved: String = str(cfg.get_value("i18n", "lang", "pt"))
		if LANGS.has(saved):
			lang = saved
			return
	var sys_loc: String = OS.get_locale_language().to_lower()
	if sys_loc.begins_with("pt"):
		lang = "pt"
	elif sys_loc.begins_with("fr"):
		lang = "fr"
	elif sys_loc.begins_with("ja"):
		lang = "ja"
	else:
		lang = "en"                      # whoever speaks something else is more likely to read this one


func set_lang(new_lang: String) -> void:
	if not LANGS.has(new_lang):
		return
	if lang == new_lang:
		return
	lang = new_lang
	if lang != "pt":
		_ensure_dict_loaded()
	if persistence_enabled:
		var cfg: ConfigFile = ConfigFile.new()
		var load_err: int = cfg.load(SETTINGS_PATH)
		if load_err == OK or load_err == ERR_FILE_NOT_FOUND:
			cfg.set_value("i18n", "lang", lang)
			var save_err: int = cfg.save(SETTINGS_PATH)
			if save_err != OK:
				push_warning("I18n failed to save settings: %d" % save_err)
	language_changed.emit(lang)


func cycle_lang() -> void:
	var idx: int = LANGS.find(lang)
	set_lang(LANGS[(idx + 1) % LANGS.size()])


func entry_count() -> int:
	_ensure_dict_loaded()
	return _dict.size()


func t(key: String) -> String:
	var said: String = _in_this_language(Pilot.words(key))      # nobody is told to touch what cannot be touched
	return Pilot.fill(said, lang) if said.contains("{act}") or said.contains("{back}") or said.contains("{in}") else said


func _in_this_language(key: String) -> String:
	if lang == "pt" or key.is_empty():
		return key
	_ensure_dict_loaded()
	if _dict.has(key):
		var arr: Variant = _dict.get(key)
		if arr is Array:
			var a: Array = arr as Array
			var idx: int = 0
			match lang:
				"en":
					idx = 0
				"fr":
					idx = 1
				"ja":
					idx = 2
			if idx < a.size():
				var val: String = str(a[idx])
				if not val.is_empty():
					return val
	return key


func tf(key: String, vars: Dictionary) -> String:
	var out: String = t(key)
	for k in vars.keys():
		out = out.replace("{%s}" % str(k), str(vars[k]))
	return out


func t_bbcode(key: String) -> String:
	var raw: String = t(key)
	raw = raw.replace("[", "[lb]")
	return _highlight_regex.sub(raw, "[b][color=#d94e3f]$1[/color][/b]", true)
