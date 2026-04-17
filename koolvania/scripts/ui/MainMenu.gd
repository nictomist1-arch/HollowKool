extends Control

func _ready() -> void:
	$Center/VBox/Start.pressed.connect(_on_start)
	$Center/VBox/Load.pressed.connect(_on_load)
	$Center/VBox/Quit.pressed.connect(_on_quit)

func _on_start() -> void:
	Globals.reset_run_state()
	Globals.change_scene("res://scenes/world/Crossroads.tscn", "SpawnDefault")

func _on_load() -> void:
	var data := SaveManager.load_game()
	if data.is_empty():
		return
	Globals.loaded_save_data = data
	var scene_path := String(data.get("scene_path", "res://scenes/world/Crossroads.tscn"))
	Globals.change_scene(scene_path)

func _on_quit() -> void:
	get_tree().quit()
