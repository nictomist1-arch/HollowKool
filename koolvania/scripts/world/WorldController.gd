extends Node2D

@export var room_id: String = "Crossroads"
@export var player_path: NodePath
@export var default_spawn_marker: NodePath

@onready var player: Node2D = get_node(player_path)

func _ready() -> void:
	Globals.current_room_id = room_id
	Globals.room_entered.emit(room_id)
	MapManager.discover_room(room_id)
	_apply_load_data()
	_apply_pending_spawn()
	SaveManager.autosave(player, room_id)

func _apply_load_data() -> void:
	if Globals.loaded_save_data.is_empty():
		return
	var data := Globals.loaded_save_data
	var save_room := String(data.get("room_id", room_id))
	if save_room != room_id:
		return
	SaveManager.apply_loaded_data(player, data)
	Globals.loaded_save_data.clear()

func _apply_pending_spawn() -> void:
	if Globals.pending_spawn_id == "":
		return
	var marker := get_node_or_null(NodePath(Globals.pending_spawn_id))
	if marker != null:
		player.global_position = marker.global_position
	elif default_spawn_marker != NodePath():
		player.global_position = get_node(default_spawn_marker).global_position
	Globals.pending_spawn_id = ""
