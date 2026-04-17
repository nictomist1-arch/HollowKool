extends CharacterBody2D
class_name Enemy

signal damaged(amount: int)
signal died

@export var max_hp: int = 4
@export var move_speed: float = 60.0
@export var contact_damage: int = 1
@export var chase_range: float = 180.0

var hp: int
var player: Node2D
var patrol_dir: int = -1

func _ready() -> void:
	hp = max_hp
	add_to_group("enemies")
	player = get_tree().get_first_node_in_group("player")

func _physics_process(delta: float) -> void:
	if player == null or not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player")
	_do_ai(delta)
	move_and_slide()

func _do_ai(_delta: float) -> void:
	velocity.x = patrol_dir * move_speed

func take_damage(amount: int, knockback: Vector2 = Vector2.ZERO) -> void:
	hp -= amount
	velocity += knockback
	damaged.emit(amount)
	Globals.enemy_damaged.emit(self, amount)
	Globals.soul_collected.emit(1)
	if hp <= 0:
		_die()

func _die() -> void:
	died.emit()
	Globals.enemy_died.emit(self)
	queue_free()
