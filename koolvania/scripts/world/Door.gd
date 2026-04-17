extends Area2D

@export_file("*.tscn") var target_scene: String
@export var target_spawn_node: String = ""

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node) -> void:
	if not body.is_in_group("player"):
		return
	SaveManager.autosave(body, Globals.current_room_id)
	Globals.change_scene(target_scene, target_spawn_node)
