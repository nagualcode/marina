class_name Opening
extends Node
## Where the game begins: the name of the game with the marks of the paws (Veil), for only as long as it takes to read the book of
## the title screen and paint it once. All the rest gets ready later, while one looks at the book (WarmUp).

const TITLE: String = "res://scenes/title_screen.tscn"

var _seen: bool = false


func _ready() -> void:
	Veil.over(get_tree()).open()
	ResourceLoader.load_threaded_request(TITLE, "", true)
	for p: String in ["res://art/pages/capa.webp"]:       # what the book will ask for at once
		ResourceLoader.load_threaded_request(p)


## (the script of the book is not read before the first picture is on the screen)
func _process(_delta: float) -> void:
	if not _seen or ResourceLoader.load_threaded_get_status(TITLE) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		_seen = true
		return
	Veil.here.say_the_rest()
	var tree: SceneTree = get_tree()
	var title: Node = (ResourceLoader.load_threaded_get(TITLE) as PackedScene).instantiate()
	tree.root.add_child(title)
	tree.current_scene = title                 # when it has been painted, it lifts the veil
	queue_free()
