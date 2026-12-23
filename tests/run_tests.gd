extends SceneTree
## Runs tests/suite.gd once the game's singletons (I18n, GameState, ...) are up:
## godot --headless --path . --script res://tests/run_tests.gd

var suite: RefCounted      # kept here: whoever waits for a frame must still exist when it comes


func _init() -> void:
	call_deferred("_go")


func _go() -> void:
	var body: GDScript = load("res://tests/suite.gd") as GDScript
	if body == null or not body.can_instantiate():
		printerr("FAIL: tests/suite.gd does not load")
		quit(1)
		return
	suite = body.new() as RefCounted
	suite.call("run", self)
