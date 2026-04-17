extends CanvasLayer

@export var player_path: NodePath
@onready var panel: Panel = $Panel
@onready var stats: Label = $Panel/Stats
var player: Node

func _ready() -> void:
	player = get_node_or_null(player_path)
	panel.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("character_menu"):
		panel.visible = not panel.visible
		if panel.visible:
			_refresh()

func _refresh() -> void:
	if player == null:
		return
	var weapon := player.weapon_controller.get_current_weapon()
	stats.text = "HP: %d/%d\nMana: %d/%d\nWeapon: %s\nDamage: %d" % [
		player.hp, player.max_hp, player.mana, player.max_mana,
		weapon.weapon_name, weapon.damage
	]
