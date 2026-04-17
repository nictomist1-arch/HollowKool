extends Node2D

signal attacked(weapon_id: int, combo_step: int)
signal did_hit(target: Node, damage: int)
signal weapon_switched(weapon_id: int)

@export var fireball_scene: PackedScene

var current_weapon_id: int = 1
var combo_step: int = 0
var last_attack_time: float = -999.0
var weapon_data: Dictionary = {}

func _ready() -> void:
	weapon_data[1] = preload("res://resources/weapon_nail.tres")
	weapon_data[2] = preload("res://resources/weapon_greatsword.tres")
	weapon_data[3] = preload("res://resources/weapon_fireball.tres")

func get_current_weapon() -> WeaponResource:
	return weapon_data.get(current_weapon_id, weapon_data[1])

func switch_weapon(weapon_id: int) -> void:
	if weapon_data.has(weapon_id):
		current_weapon_id = weapon_id
		weapon_switched.emit(current_weapon_id)

func can_attack(now: float, owner: Node) -> bool:
	var w := get_current_weapon()
	if now - last_attack_time < w.cooldown:
		return false
	if w.mana_cost > 0 and owner.mana < w.mana_cost:
		return false
	return true

func attack(owner: Node, facing: int, origin: Vector2) -> bool:
	var now := Time.get_ticks_msec() / 1000.0
	if not can_attack(now, owner):
		return false
	var w := get_current_weapon()
	last_attack_time = now
	combo_step = (combo_step % 3) + 1
	attacked.emit(current_weapon_id, combo_step)

	if w.mana_cost > 0:
		owner.mana -= w.mana_cost

	if w.is_projectile:
		_spawn_projectile(w, facing, origin)
	else:
		_do_melee_hit(w, facing, origin)
	return true

func _spawn_projectile(w: WeaponResource, facing: int, origin: Vector2) -> void:
	if fireball_scene == null:
		return
	var fireball := fireball_scene.instantiate()
	get_tree().current_scene.add_child(fireball)
	fireball.global_position = origin + Vector2(24 * facing, -6)
	fireball.direction = Vector2(facing, 0)
	fireball.speed = w.projectile_speed
	fireball.damage = w.damage
	fireball.knockback = w.knockback

func _do_melee_hit(w: WeaponResource, facing: int, origin: Vector2) -> void:
	var shape := RectangleShape2D.new()
	shape.size = Vector2(w.range, 26)
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.transform = Transform2D(0.0, origin + Vector2((w.range * 0.5 + 8) * facing, -8))
	query.collision_mask = 2
	var hits := get_world_2d().direct_space_state.intersect_shape(query, 8)
	for hit in hits:
		var collider: Node = hit.collider
		if collider.has_method("take_damage"):
			collider.take_damage(w.damage, Vector2(facing * w.knockback, -30))
			Globals.soul_collected.emit(1)
			did_hit.emit(collider, w.damage)
