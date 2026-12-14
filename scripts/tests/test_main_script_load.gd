extends SceneTree

func _initialize() -> void:
	var main_script := load("res://scripts/main.gd") as Script
	if main_script == null:
		push_error("MAIN_SCRIPT_LOAD_FAILED: Godot could not load scripts/main.gd")
		quit(1)
		return
	if not main_script.can_instantiate():
		push_error("MAIN_SCRIPT_NOT_INSTANTIABLE: scripts/main.gd parsed but cannot instantiate")
		quit(1)
		return
	print("MAIN_SCRIPT_PARSE_AND_LOAD_PASSED")
	quit(0)
