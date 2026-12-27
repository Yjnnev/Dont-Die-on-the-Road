extends Control

@onready var player_side: VBoxContainer = %PlayerSide
@onready var enemy_side: VBoxContainer = %EnemySide
@onready var battle_log: Label = %BattleLog
@onready var attack_btn: Button = %AttackButton
@onready var back_btn: Button = %EndRunButton

var enemies: Array = []
var selected_attacker: Dictionary = {}
var is_defeat: bool = false
var is_run_complete: bool = false

func _ready() -> void:
	if GameState.active_enemies.size() > 0:
		enemies = GameState.active_enemies
	else:
		var node_type: MapGenerator.NodeType = int(GameState.current_node.get("type", MapGenerator.NodeType.BATTLE)) as MapGenerator.NodeType
		enemies = EnemyData.generate_encounter(node_type)
		GameState.active_enemies = enemies

	attack_btn.pressed.connect(_on_attack_pressed)
	back_btn.pressed.connect(_on_back_pressed)
	back_btn.visible = false

	# Auto-select your first living hero for convenience
	var first_hero = _get_first_alive(GameState.party)
	if first_hero != null:
		selected_attacker = first_hero

	_refresh_ui()

func _refresh_ui() -> void:
	# Clear any editor dummy placeholders first
	for c in player_side.get_children():
		c.queue_free()
	for c in enemy_side.get_children():
		c.queue_free()

	for member in GameState.party:
		var is_sel: bool = (member == selected_attacker)
		var is_disabled: bool = (member["hp"] <= 0)
		var unit_node := _create_unit_node(member, is_sel, is_disabled, _on_player_unit_clicked)
		player_side.add_child(unit_node)

	for enemy in enemies:
		var is_disabled: bool = (enemy["hp"] <= 0 or selected_attacker.is_empty())
		var unit_node := _create_unit_node(enemy, false, is_disabled, _on_enemy_unit_clicked)
		enemy_side.add_child(unit_node)

func _create_unit_node(unit: Dictionary, is_selected: bool, is_disabled: bool, on_click: Callable) -> VBoxContainer:
	var wrapper := VBoxContainer.new()
	wrapper.alignment = BoxContainer.ALIGNMENT_END
	wrapper.add_theme_constant_override("separation", 4)

	# 1. Placeholder green HP bar with "current / max" text overlaid
	var hp_bar := ProgressBar.new()
	hp_bar.min_value = 0
	hp_bar.max_value = int(unit.get("max_hp", 100))
	hp_bar.value = int(unit.get("hp", hp_bar.max_value))
	hp_bar.show_percentage = false
	hp_bar.custom_minimum_size = Vector2(120, 22)

	var bg_style := StyleBoxFlat.new()
	bg_style.bg_color = Color(0.18, 0.18, 0.18, 0.9)
	hp_bar.add_theme_stylebox_override("background", bg_style)

	var fill_style := StyleBoxFlat.new()
	fill_style.bg_color = Color(0.22, 0.78, 0.28, 1.0)
	hp_bar.add_theme_stylebox_override("fill", fill_style)

	var hp_label := Label.new()
	hp_label.text = "%d / %d" % [int(hp_bar.value), int(hp_bar.max_value)]
	hp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hp_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hp_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hp_bar.add_child(hp_label)

	wrapper.add_child(hp_bar)

	# 2. Sprite if available, otherwise fallback to a normal Button
	var sprite_path: String = unit.get("sprite", "")
	if sprite_path != "" and ResourceLoader.exists(sprite_path):
		var sprite_btn := TextureButton.new()
		sprite_btn.texture_normal = load(sprite_path)
		sprite_btn.ignore_texture_size = true
		sprite_btn.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		sprite_btn.custom_minimum_size = Vector2(160, 160)
		sprite_btn.disabled = is_disabled

		# Visual feedback for selected / unselected / dead
		if unit["hp"] <= 0:
			sprite_btn.modulate = Color(0.35, 0.35, 0.35, 0.7)
		elif is_selected:
			sprite_btn.modulate = Color(1.0, 1.0, 1.0, 1.0)
		else:
			sprite_btn.modulate = Color(0.8, 0.8, 0.8, 1.0)

		sprite_btn.pressed.connect(on_click.bind(unit))
		wrapper.add_child(sprite_btn)
	else:
		var fallback_btn := Button.new()
		var unit_name: String = unit.get("name", "Unit")
		fallback_btn.text = ("> " + unit_name + " <") if is_selected else unit_name
		fallback_btn.custom_minimum_size = Vector2(120, 64)
		fallback_btn.disabled = is_disabled
		fallback_btn.pressed.connect(on_click.bind(unit))
		wrapper.add_child(fallback_btn)

	return wrapper

func _on_player_unit_clicked(member: Dictionary) -> void:
	selected_attacker = member
	battle_log.text = "%s is ready! Click an enemy to attack." % member["name"]
	_refresh_ui()

func _on_enemy_unit_clicked(target: Dictionary) -> void:
	if selected_attacker.is_empty() or selected_attacker["hp"] <= 0:
		return
	_execute_turn(selected_attacker, target)

func _on_attack_pressed() -> void:
	var attacker = selected_attacker if not selected_attacker.is_empty() and selected_attacker["hp"] > 0 else _get_first_alive(GameState.party)
	var target = _get_first_alive(enemies)
	if attacker == null or target == null:
		return
	_execute_turn(attacker, target)

func _execute_turn(attacker: Dictionary, target: Dictionary) -> void:
	# Player attacks chosen target
	var dmg: int = maxi(1, attacker["atk"] - target["def"])
	target["hp"] = maxi(0, target["hp"] - dmg)
	battle_log.text = "%s hits %s for %d!" % [attacker["name"], target["name"], dmg]

	if _get_first_alive(enemies) == null:
		_on_victory()
		return

	# Enemy strikes back
	var enemy_attacker = _get_first_alive(enemies)
	var player_target = _get_first_alive(GameState.party)
	var e_dmg: int = maxi(1, enemy_attacker["atk"] - player_target["def"])
	player_target["hp"] = maxi(0, player_target["hp"] - e_dmg)
	battle_log.text += "\n%s hits %s for %d!" % [enemy_attacker["name"], player_target["name"], e_dmg]

	if _get_first_alive(GameState.party) == null:
		_on_defeat()
		return

	# If selected hero got knocked out, auto-switch to the next alive hero
	if selected_attacker["hp"] <= 0:
		selected_attacker = _get_first_alive(GameState.party)

	GameState.save_run("res://scenes/battle_screen.tscn")
	_refresh_ui()

func _on_victory() -> void:
	var total_gold := 0
	for e in enemies:
		total_gold += e["gold"]
	GameState.gold += total_gold

	var is_boss: bool = GameState.current_node.get("type") == MapGenerator.NodeType.BOSS
	if is_boss:
		var has_next_stage: bool = GameState.advance_stage()
		if has_next_stage:
			battle_log.text = "Boss defeated! Stage %d/%d unlocked! Earned %d gold." % [
				GameState.current_stage, GameState.max_stages, total_gold
			]
			back_btn.text = "Next Stage"
			is_run_complete = false
		else:
			battle_log.text = "VICTORY! You survived all %d stages of Don't Die on the Road!" % GameState.max_stages
			back_btn.text = "Return to Menu"
			is_run_complete = true
	else:
		battle_log.text = "Victory! Earned %d gold (Total: %d)." % [total_gold, GameState.gold]
		back_btn.text = "Back to Map"
		is_run_complete = false

	attack_btn.visible = false
	back_btn.visible = true
	is_defeat = false
	
	GameState.active_enemies.clear()
	GameState.save_run("res://scenes/map_screen.tscn")
	_refresh_ui()

func _on_defeat() -> void:
	battle_log.text = "Defeat! Your party fell."
	attack_btn.visible = false
	back_btn.text = "Return to Menu"
	back_btn.visible = true
	is_defeat = true
	is_run_complete = false
	GameState.active_enemies.clear()
	_refresh_ui()

func _get_first_alive(unit_list: Array):
	for u in unit_list:
		if u["hp"] > 0:
			return u
	return null

func _on_back_pressed() -> void:
	if is_defeat or is_run_complete:
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	else:
		get_tree().change_scene_to_file("res://scenes/map_screen.tscn")
