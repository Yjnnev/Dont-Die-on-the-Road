extends Control

@onready var map_container: Control = %MapContainer
@onready var save_back_btn: Button = %SaveBackButton
@onready var stage_label: Label = %StageLabel

const LABELS := {
	MapGenerator.NodeType.BATTLE: "Battle",
	MapGenerator.NodeType.ELITE: "Elite",
	MapGenerator.NodeType.CAMPFIRE: "Campfire",
	MapGenerator.NodeType.SHOP: "Shop",
	MapGenerator.NodeType.RECRUIT: "Recruit",
	MapGenerator.NodeType.MYSTERY: "?",
	MapGenerator.NodeType.BOSS: "BOSS",
}

const NODE_SIZE := Vector2(90, 40)
const COL_SPACING := 130.0
const FLOOR_SPACING := 64.0
const OFFSET_X := 180.0
const OFFSET_Y := 16.0

func _ready() -> void:
	save_back_btn.pressed.connect(_on_save_back_pressed)

	if GameState.map_data.is_empty():
		var generator := MapGenerator.new()
		GameState.map_data = generator.generate_map()

	stage_label.text = "[%d - %d]" % [GameState.current_stage, GameState.current_floor + 1]
	_draw_map()

func _get_node_pos(floor_idx: int, col_idx: int, total_floors: int) -> Vector2:
	return Vector2(
		OFFSET_X + col_idx * COL_SPACING,
		OFFSET_Y + (total_floors - 1 - floor_idx) * FLOOR_SPACING
	)

func _draw_map() -> void:
	for child in map_container.get_children():
		child.queue_free()

	var total_floors: int = GameState.map_data.size()

	# 1. Draw lines behind buttons
	for f in range(total_floors - 1):
		var row: Array = GameState.map_data[f]
		for c in range(row.size()):
			var node = row[c]
			if node == null:
				continue
			var start_pos := _get_node_pos(f, c, total_floors) + NODE_SIZE * 0.5
			for next_col in node.get("next", []):
				var next_idx: int = int(next_col)
				var next_node = GameState.map_data[f + 1][next_idx]
				if next_node == null:
					continue
				var end_pos := _get_node_pos(f + 1, next_idx, total_floors) + NODE_SIZE * 0.5
				var line := Line2D.new()
				line.add_point(start_pos)
				line.add_point(end_pos)
				line.width = 2.5
				line.default_color = Color(0.75, 0.75, 0.75, 0.6)
				line.z_index = -1
				map_container.add_child(line)

	# 2. Draw node buttons on top
	for f in range(total_floors):
		var row: Array = GameState.map_data[f]
		for c in range(row.size()):
			var node = row[c]
			if node == null:
				continue

			var node_type: int = int(node["type"])
			var btn := Button.new()
			btn.text = LABELS.get(node_type, "?")
			btn.custom_minimum_size = NODE_SIZE
			btn.position = _get_node_pos(f, c, total_floors)
			btn.disabled = not _is_node_clickable(node)
			btn.pressed.connect(_on_node_clicked.bind(node))
			map_container.add_child(btn)

func _is_node_clickable(node: Dictionary) -> bool:
	if GameState.current_node.is_empty():
		return int(node["floor"]) == 0
	var next_list: Array = []
	for col in GameState.current_node.get("next", []):
		next_list.append(int(col))
	return (
		int(node["floor"]) == int(GameState.current_node["floor"]) + 1
		and int(node["col"]) in next_list
	)

func _on_node_clicked(node: Dictionary) -> void:
	GameState.current_node = node
	GameState.current_floor = int(node["floor"])

	match int(node["type"]):
		MapGenerator.NodeType.BATTLE, MapGenerator.NodeType.ELITE, MapGenerator.NodeType.BOSS:
			get_tree().change_scene_to_file("res://scenes/battle_screen.tscn")
		MapGenerator.NodeType.RECRUIT:
			get_tree().change_scene_to_file("res://scenes/recruit_screen.tscn")
		MapGenerator.NodeType.CAMPFIRE:
			get_tree().change_scene_to_file("res://scenes/campfire_screen.tscn")
		MapGenerator.NodeType.SHOP:
			get_tree().change_scene_to_file("res://scenes/shop_screen.tscn")
		MapGenerator.NodeType.MYSTERY:
			get_tree().change_scene_to_file("res://scenes/mystery_screen.tscn")
		_:
			stage_label.text = "[%d - %d]" % [GameState.current_stage, GameState.current_floor + 1]
			_draw_map()

func _on_save_back_pressed() -> void:
	GameState.save_run("res://scenes/map_screen.tscn")
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
