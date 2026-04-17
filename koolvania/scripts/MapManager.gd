extends Node

var mini_map: Control
var full_map_panel: Control
var full_map_rooms: Control

func _ready() -> void:
	Globals.map_revealed.connect(_on_map_revealed)

func register_map_ui(mini: Control, full_panel: Control, full_rooms: Control) -> void:
	mini_map = mini
	full_map_panel = full_panel
	full_map_rooms = full_rooms
	refresh_map_visuals()

func toggle_full_map() -> void:
	if full_map_panel == null:
		return
	full_map_panel.visible = not full_map_panel.visible
	if full_map_panel.visible:
		refresh_map_visuals()

func discover_room(room_id: String) -> void:
	Globals.reveal_room(room_id)
	refresh_map_visuals()

func refresh_map_visuals() -> void:
	_update_container(mini_map)
	_update_container(full_map_rooms)

func _update_container(container: Control) -> void:
	if container == null:
		return
	for child in container.get_children():
		if child is ColorRect:
			var unlocked := Globals.revealed_rooms.get(child.name, false)
			child.modulate = Color(0.9, 0.9, 0.9, 1.0) if unlocked else Color(0.12, 0.12, 0.12, 0.8)

func _on_map_revealed(_room_id: String) -> void:
	refresh_map_visuals()
