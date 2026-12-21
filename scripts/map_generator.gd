class_name MapGenerator

enum NodeType { BATTLE, ELITE, CAMPFIRE, SHOP, MYSTERY, RECRUIT, BOSS }

static func generate_map(total_floors: int = 8, grid_columns: int = 5) -> Array:
	grid_columns = maxi(3, mini(grid_columns, 5)) # At least 3 (for 3 starters), max 5

	var grid: Array = []
	for f in range(total_floors):
		var row: Array = []
		for c in range(grid_columns):
			row.append(null)
		grid.append(row)

	# 1. choose exactly 3 distinct starting columns on floor 0
	var all_cols: Array[int] = []
	for c in range(grid_columns):
		all_cols.append(c)
	all_cols.shuffle()
	var start_cols: Array[int] = all_cols.slice(0, 3)

	var visited_cols: Dictionary = {}

	# 2. draw the 3 starting paths up to the top floor
	for start_col in start_cols:
		var col: int = start_col
		for f in range(total_floors):
			visited_cols[col] = true
			if grid[f][col] == null:
				grid[f][col] = {
					"floor": f,
					"col": col,
					"type": _pick_node_type(f, total_floors),
					"next": []
				}
			if f < total_floors - 1:
				var next_col: int = _pick_non_crossing_col(grid, f, col, grid_columns)
				if not grid[f][col]["next"].has(next_col):
					grid[f][col]["next"].append(next_col)
				col = next_col

	# 3. Guarantee every column has at least 1 node AND connect it downward so its reachable
	for c in range(grid_columns):
		if not visited_cols.has(c):
			var col: int = c
			var start_floor: int = randi_range(1, maxi(1, total_floors - 2))

			# Walk upward to the top floor
			for f in range(start_floor, total_floors):
				if grid[f][col] == null:
					grid[f][col] = {
						"floor": f,
						"col": col,
						"type": _pick_node_type(f, total_floors),
						"next": []
					}
				if f < total_floors - 1:
					var next_col: int = _pick_non_crossing_col(grid, f, col, grid_columns)
					if not grid[f][col]["next"].has(next_col):
						grid[f][col]["next"].append(next_col)
					col = next_col

			# Connect the starting node to the nearest existing node on the floor below it
			var prev_floor: int = start_floor - 1
			var best_prev_col: int = -1
			var best_dist: int = 999
			for pc in range(grid_columns):
				if grid[prev_floor][pc] != null:
					var dist: int = absi(pc - c)
					if dist < best_dist:
						best_dist = dist
						best_prev_col = pc
			if best_prev_col != -1 and not grid[prev_floor][best_prev_col]["next"].has(c):
				grid[prev_floor][best_prev_col]["next"].append(c)

	# enforce min 2, max 3 Recruit nodes across the ENTIRE map (skip row 0 and last row before Boss)
	var min_recruits: int = 2
	var max_recruits: int = 3
	var middle_nodes: Array = []
	var recruits: Array = []

	for f in range(1, total_floors - 1):
		for c in range(grid_columns):
			var node = grid[f][c]
			if node != null:
				middle_nodes.append(node)
				if node["type"] == NodeType.RECRUIT:
					recruits.append(node)

	# Cap at max 3 total across the whole map
	recruits.shuffle()
	while recruits.size() > max_recruits:
		var extra = recruits.pop_back()
		extra["type"] = NodeType.BATTLE

	# Boost up to min 2 total across the whole map
	var others: Array = middle_nodes.filter(func(n): return n["type"] != NodeType.RECRUIT)
	others.shuffle()
	while recruits.size() < min_recruits and not others.is_empty():
		var converted = others.pop_back()
		converted["type"] = NodeType.RECRUIT
		recruits.append(converted)

	# 4. Connect all top-floor nodes to the Boss node
	var boss_node := {
		"floor": total_floors,
		"col": int(grid_columns / 2.0),
		"type": NodeType.BOSS,
		"next": []
	}
	for c in range(grid_columns):
		if grid[total_floors - 1][c] != null:
			grid[total_floors - 1][c]["next"].append(boss_node["col"])

	var boss_row: Array = []
	for c in range(grid_columns):
		if c == boss_node["col"]:
			boss_row.append(boss_node)
		else:
			boss_row.append(null)
	grid.append(boss_row)

	return grid


static func _pick_non_crossing_col(grid: Array, floor_idx: int, col: int, grid_columns: int) -> int:
	var candidates: Array[int] = []
	for offset: int in [-1, 0, 1]:
		var target: int = col + offset
		if target < 0 or target >= grid_columns:
			continue
		if offset == -1 and grid[floor_idx][col - 1] != null and grid[floor_idx][col - 1]["next"].has(col):
			continue
		if offset == 1 and grid[floor_idx][col + 1] != null and grid[floor_idx][col + 1]["next"].has(col):
			continue
		candidates.append(target)

	if candidates.is_empty():
		return col
	return candidates[randi() % candidates.size()]

static func _pick_node_type(floor_idx: int, total_floors: int) -> NodeType:
	if floor_idx == 0:
		return NodeType.BATTLE
	if floor_idx == total_floors - 1:
		return NodeType.CAMPFIRE
	var roll := randf()
	if roll < 0.45: return NodeType.BATTLE
	if roll < 0.60: return NodeType.ELITE
	if roll < 0.72: return NodeType.MYSTERY
	if roll < 0.84: return NodeType.CAMPFIRE
	if roll < 0.94: return NodeType.SHOP
	return NodeType.RECRUIT
