extends Control

@export var total_floors: int = 8
@export var grid_columns: int = 5

@onready var map_container: Control = $MapContainer

const LABELS = {
	MapGenerator.NodeType.BATTLE: "Battle",
	MapGenerator.NodeType.ELITE: "Elite",
	MapGenerator.NodeType.CAMPFIRE: "Camp",
	MapGenerator.NodeType.SHOP: "Shop",
	MapGenerator.NodeType.MYSTERY: "?",
	MapGenerator.NodeType.RECRUIT: "Recruit",
	MapGenerator.NodeType.BOSS: "BOSS",
}

func _ready() -> void:
	if GameState.map_data.is_empty():
		GameState.map_data = MapGenerator.generate_map(total_floors, grid_columns)
	_draw_map()


func _draw_map() -> void:
	var x_spacing := 160.0
	var y_spacing := 68.0
	var start_x := 220.0
	var start_y := 560.0

	# draw connecting lines first so buttons sit on top
	for f in range(GameState.map_data.size() - 1):
		for c in range(GameState.map_data[f].size()):
			var node = GameState.map_data[f][c]
			if node == null:
				continue
			var from_pos := Vector2(start_x + c * x_spacing, start_y - f * y_spacing)
			for next_c in node["next"]:
				var to_pos := Vector2(start_x + next_c * x_spacing, start_y - (f + 1) * y_spacing)
				var line := Line2D.new()
				line.add_point(from_pos + Vector2(36, 16))
				line.add_point(to_pos + Vector2(36, 16))
				line.width = 2.0
				line.default_color = Color(0.7, 0.7, 0.7, 0.6)
				map_container.add_child(line)

	# draw clickable node buttons
	for f in range(GameState.map_data.size()):
		for c in range(GameState.map_data[f].size()):
			var node = GameState.map_data[f][c]
			if node == null:
				continue
			var btn := Button.new()
			btn.text = LABELS[node["type"]]
			btn.position = Vector2(start_x + c * x_spacing, start_y - f * y_spacing)
			btn.custom_minimum_size = Vector2(72, 32)
			btn.pressed.connect(_on_node_clicked.bind(node))
			map_container.add_child(btn)
			
			var is_available: bool = false
			if GameState.current_node.is_empty():
				# Start of run: only floor 0 nodes are clickable
				is_available = (node["floor"] == 0)
			else:
				# Otherwise: only nodes connected from your current node
				is_available = (
					node["floor"] == GameState.current_node["floor"] + 1
					and GameState.current_node["next"].has(node["col"])
				)

			btn.disabled = not is_available

func _on_node_clicked(node: Dictionary) -> void:
	GameState.current_node = node
	GameState.current_floor = node["floor"]

	match node["type"]:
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
			print("Moved to floor ", node["floor"], " col ", node["col"], " (", LABELS[node["type"]], ")")
			for child in map_container.get_children():
				child.queue_free()
			_draw_map()
