extends Node

signal player_damaged(amount: int, hp_left: int)
signal player_died
signal enemy_damaged(enemy: Node, amount: int)
signal enemy_died(enemy: Node)
signal room_entered(room_id: String)
signal checkpoint_picked(room_id: String, position: Vector2)
signal soul_collected(amount: int)
signal map_revealed(room_id: String)
signal boss_defeated

var current_room_id: String = "Crossroads"
var current_scene_path: String = "res://scenes/world/Crossroads.tscn"
var boss_is_defeated: bool = false
var revealed_rooms: Dictionary = {}
var pending_spawn_id: String = ""
var loaded_save_data: Dictionary = {}

func change_scene(scene_path: String, spawn_id: String = "") -> void:
	pending_spawn_id = spawn_id
	current_scene_path = scene_path
	get_tree().change_scene_to_file(scene_path)

func reveal_room(room_id: String) -> void:
	if not revealed_rooms.has(room_id):
		revealed_rooms[room_id] = true
	map_revealed.emit(room_id)

func reset_run_state() -> void:
	current_room_id = "Crossroads"
	current_scene_path = "res://scenes/world/Crossroads.tscn"
	boss_is_defeated = false
	revealed_rooms.clear()
	pending_spawn_id = ""
	loaded_save_data.clear()
