extends Control

@onready var map_container: Control = %MapContainer
@onready var save_back_btn: Button = %SaveBackButton
@onready var stage_label: Label = %StageLabel
@onready var scroll_container: ScrollContainer = $MarginContainer/VBoxContainer/ScrollContainer

const NODE_ICONS := {
	MapGenerator.NodeType.BATTLE: preload("res://assets/ui/icons/battle_icon.png"),
	MapGenerator.NodeType.ELITE: preload("res://assets/ui/icons/elite.png"),
	MapGenerator.NodeType.CAMPFIRE: preload("res://assets/ui/icons/campfire.png"),
	MapGenerator.NodeType.SHOP: preload("res://assets/ui/icons/shop.png"),
	MapGenerator.NodeType.RECRUIT: preload("res://assets/ui/icons/recruit.png"),
	MapGenerator.NodeType.MYSTERY: preload("res://assets/ui/icons/mystery.png"),
	MapGenerator.NodeType.BOSS: preload("res://assets/ui/icons/boss.png"),
}

const MARKED_ICON: Texture2D = preload("res://assets/ui/icons/marked.png")

const NODE_SIZE := Vector2(48, 48)
const COL_SPACING := 130.0
const FLOOR_SPACING := 68.0
const OFFSET_Y := 24.0

func _ready() -> void:
	save_back_btn.pressed.connect(_on_save_back_pressed)

	# Ensure the ScrollContainer fills the remaining screen space
	scroll_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll_container.size_flags_vertical = Control.SIZE_EXPAND_FILL

	if GameState.map_data.is_empty():
		GameState.map_data = MapGenerator.generate_map()

	stage_label.text = "[%d - %d]" % [GameState.current_stage, GameState.current_floor + 1]
	_draw_map()

func _get_node_pos(floor_idx: int, col_idx: int, total_floors: int) -> Vector2:
	return Vector2(
		col_idx * COL_SPACING,
		OFFSET_Y + (total_floors - 1 - floor_idx) * FLOOR_SPACING
	)

func _draw_map() -> void:
	for child in map_container.get_children():
		child.queue_free()

	var total_floors: int = GameState.map_data.size()
	if total_floors == 0:
		return

	var max_cols: int = GameState.map_data[0].size()
	var content_width: float = (max_cols - 1) * COL_SPACING + NODE_SIZE.x

	# 1. Draw lines behind icons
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
				line.width = 3.0
				line.default_color = Color(0.85, 0.85, 0.85, 0.65)
				line.z_index = -1
				map_container.add_child(line)

	# 2. Draw icon nodes on top
	for f in range(total_floors):
		var row: Array = GameState.map_data[f]
		for c in range(row.size()):
			var node = row[c]
			if node == null:
				continue

			var node_type: int = int(node["type"])
			var clickable: bool = _is_node_clickable(node)
			var is_completed: bool = node.get("visited", false)

			var btn := TextureButton.new()
			btn.texture_normal = NODE_ICONS.get(node_type)
			btn.ignore_texture_size = true
			btn.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
			btn.custom_minimum_size = NODE_SIZE
			btn.size = NODE_SIZE
			btn.position = _get_node_pos(f, c, total_floors)
			btn.disabled = not clickable

			if is_completed:
				# Dims ONLY the base icon, leaving the crimson mark bright
				btn.self_modulate = Color(0.45, 0.45, 0.45, 0.85)
			elif not clickable:
				btn.self_modulate = Color(0.45, 0.45, 0.45, 0.9)
			else:
				btn.self_modulate = Color(1.0, 1.0, 1.0, 1.0)

			btn.pressed.connect(_on_node_clicked.bind(node))
			map_container.add_child(btn)

			if is_completed:
				var mark := TextureRect.new()
				mark.texture = MARKED_ICON
				mark.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				mark.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				mark.size = NODE_SIZE
				mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
				btn.add_child(mark)

	map_container.custom_minimum_size = Vector2(
		content_width,
		total_floors * FLOOR_SPACING + 80.0
	)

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
	node["visited"] = true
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
