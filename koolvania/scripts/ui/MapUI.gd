extends CanvasLayer

@onready var mini_map: Control = $MiniMap/Rooms
@onready var full_panel: Control = $FullMap
@onready var full_rooms: Control = $FullMap/Rooms

func _ready() -> void:
	MapManager.register_map_ui(mini_map, full_panel, full_rooms)
	$FullMap.visible = false
