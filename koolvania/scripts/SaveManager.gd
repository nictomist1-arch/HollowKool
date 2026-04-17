extends Node

const SAVE_PATH := "user://savegame.json"

func save_game(player: Node, room_id: String) -> void:
	var save_data := {
		"scene_path": get_tree().current_scene.scene_file_path,
		"room_id": room_id,
		"player_position": {"x": player.global_position.x, "y": player.global_position.y},
		"player_hp": player.hp,
		"player_mana": player.mana,
		"weapon_id": player.weapon_controller.current_weapon_id,
		"boss_defeated": Globals.boss_is_defeated,
		"revealed_rooms": Globals.revealed_rooms
	}
	var json := JSON.stringify(save_data)
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(json)
		file.close()

func load_game() -> Dictionary:
	if not FileAccess.file_exists(SAVE_PATH):
		return {}
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return {}
	var text := file.get_as_text()
	file.close()
	var parsed := JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	return parsed

func apply_loaded_data(player: Node, data: Dictionary) -> void:
	player.hp = int(data.get("player_hp", player.max_hp))
	player.mana = int(data.get("player_mana", player.max_mana))
	player.weapon_controller.switch_weapon(int(data.get("weapon_id", 1)))
	var p := data.get("player_position", {"x": 0.0, "y": 0.0})
	player.global_position = Vector2(float(p.get("x", 0.0)), float(p.get("y", 0.0)))
	Globals.boss_is_defeated = bool(data.get("boss_defeated", false))
	Globals.revealed_rooms = data.get("revealed_rooms", {})

func autosave(player: Node, room_id: String) -> void:
	if player == null:
		return
	save_game(player, room_id)
