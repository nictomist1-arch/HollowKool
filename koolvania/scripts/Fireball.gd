extends Area2D

var direction: Vector2 = Vector2.RIGHT
var speed: float = 320.0
var damage: int = 1
var knockback: float = 100.0

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	await get_tree().create_timer(2.0).timeout
	queue_free()

func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta

func _on_body_entered(body: Node) -> void:
	if body.has_method("take_damage"):
		body.take_damage(damage, direction * knockback)
		Globals.soul_collected.emit(1)
	queue_free()
