extends CanvasLayer

@export var player_path: NodePath
@onready var hearts: Label = $Margin/VBox/Hearts
@onready var mana: ProgressBar = $Margin/VBox/Mana
@onready var weapon_icon: ColorRect = $Margin/VBox/WeaponIcon

var player: Node

func _ready() -> void:
	player = get_node_or_null(player_path)
	if player:
		player.damaged.connect(_on_player_changed)
		player.weapon_controller.weapon_switched.connect(_on_weapon_switched)
	_update()

func _process(_delta: float) -> void:
	_update()

func _update() -> void:
	if player == null:
		return
	var full := "#".repeat(player.hp)
	var empty := "-".repeat(max(0, player.max_hp - player.hp))
	hearts.text = "HP: " + full + empty
	mana.max_value = player.max_mana
	mana.value = player.mana
	var w: WeaponResource = player.weapon_controller.get_current_weapon()
	weapon_icon.color = w.icon_color

func _on_player_changed(_amount: int, _hp_left: int) -> void:
	_update()

func _on_weapon_switched(_weapon_id: int) -> void:
	_update()
