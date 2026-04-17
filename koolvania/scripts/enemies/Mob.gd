extends Enemy

@export var patrol_left: float = -80.0
@export var patrol_right: float = 80.0
@export var gravity: float = 900.0

var start_x: float

func _ready() -> void:
	super._ready()
	start_x = global_position.x

func _do_ai(delta: float) -> void:
	if player != null and global_position.distance_to(player.global_position) <= chase_range:
		patrol_dir = 1 if player.global_position.x > global_position.x else -1
		velocity.x = patrol_dir * (move_speed + 25.0)
	else:
		if global_position.x < start_x + patrol_left:
			patrol_dir = 1
		elif global_position.x > start_x + patrol_right:
			patrol_dir = -1
		velocity.x = patrol_dir * move_speed
	velocity.y += gravity * delta

	for i in range(get_slide_collision_count()):
		var collision := get_slide_collision(i)
		if collision.get_collider().is_in_group("player"):
			collision.get_collider().take_damage(contact_damage, Vector2(patrol_dir * 120, -80))
