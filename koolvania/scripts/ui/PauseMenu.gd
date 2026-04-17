extends CanvasLayer

func _ready() -> void:
	visible = false
	$Panel/VBox/Resume.pressed.connect(_on_resume)
	$Panel/VBox/MainMenu.pressed.connect(_on_main_menu)
	$Panel/VBox/Quit.pressed.connect(_on_quit)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		_toggle_pause()

func _toggle_pause() -> void:
	get_tree().paused = not get_tree().paused
	visible = get_tree().paused

func _on_resume() -> void:
	get_tree().paused = false
	visible = false

func _on_main_menu() -> void:
	get_tree().paused = false
	Globals.change_scene("res://scenes/ui/MainMenu.tscn")

func _on_quit() -> void:
	get_tree().quit()
