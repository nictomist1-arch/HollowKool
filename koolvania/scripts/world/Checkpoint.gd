extends Area2D

@export var room_id: String = "Crossroads"
var activated: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node) -> void:
	if activated:
		return
	if body.is_in_group("player"):
		activated = true
		body.hp = body.max_hp
		SaveManager.autosave(body, room_id)
		Globals.checkpoint_picked.emit(room_id, body.global_position)
		$Sprite.modulate = Color(0.5, 1.0, 0.7)
