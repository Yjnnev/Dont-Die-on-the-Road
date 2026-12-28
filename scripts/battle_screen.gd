extends Control

const BATTLE_UNIT_SCENE := preload("res://scenes/battle_unit.tscn")

@onready var player_side: Control = %PlayerSide
@onready var enemy_side: Control = %EnemySide
@onready var battle_log: Label = %BattleLog
@onready var attack_btn: Button = %AttackButton
@onready var back_btn: Button = %SaveAndQuitButton

var enemies: Array = []
var selected_attacker: Dictionary = {}
var is_defeat: bool = false
var is_run_complete: bool = false

func _ready() -> void:
	if GameState.party.is_empty():
		GameState.party.append(CharacterData.create_character("knight"))

	if GameState.active_enemies.size() > 0:
		enemies = GameState.active_enemies
	else:
		var node_type: MapGenerator.NodeType = int(GameState.current_node.get("type", MapGenerator.NodeType.BATTLE)) as MapGenerator.NodeType
		enemies = EnemyData.generate_encounter(node_type)
		GameState.active_enemies = enemies

	attack_btn.pressed.connect(_on_attack_pressed)
	back_btn.pressed.connect(_on_back_pressed)

	var first_hero = _get_first_alive(GameState.party)
	if first_hero != null:
		selected_attacker = first_hero

	_refresh_ui()


func _refresh_ui() -> void:
	_populate_side(player_side, GameState.party, true)
	_populate_side(enemy_side, enemies, false)


func _populate_side(side_node: Control, units: Array, is_player: bool) -> void:
	var slots := side_node.get_children()
	for i in range(slots.size()):
		var slot: Control = slots[i]

		# Remember the exact position of the editor placeholder inside this slot
		var spawn_pos := Vector2.ZERO
		if slot.get_child_count() > 0:
			spawn_pos = slot.get_child(0).position

		# Clear editor placeholders or old units inside the slot
		for child in slot.get_children():
			child.queue_free()

		# Leave slot empty if there are fewer units than slots
		if i >= units.size():
			continue

		var unit: Dictionary = units[i]
		var is_selected: bool = is_player and (unit == selected_attacker)
		var is_disabled: bool = (unit["hp"] <= 0) if is_player else (unit["hp"] <= 0 or selected_attacker.is_empty())

		var unit_node: Control = BATTLE_UNIT_SCENE.instantiate()
		unit_node.position = spawn_pos
		slot.add_child(unit_node)

		var hp_bar: ProgressBar = unit_node.get_node("%HPBar")
		var hp_label: Label = unit_node.get_node("%HPLabel")
		var sprite_btn: TextureButton = unit_node.get_node("%SpriteButton")

		# 1. Update HP bar and text
		hp_bar.min_value = 0
		hp_bar.max_value = int(unit.get("max_hp", 100))
		hp_bar.value = int(unit.get("hp", hp_bar.max_value))
		hp_label.text = "%d / %d" % [int(hp_bar.value), int(hp_bar.max_value)]

		# 2. Update sprite texture
		var sprite_path: String = unit.get("sprite", "")
		if sprite_path != "" and ResourceLoader.exists(sprite_path):
			sprite_btn.texture_normal = load(sprite_path)

		# 3. Click handler & visual feedback for selected / unselected / dead
		sprite_btn.disabled = is_disabled
		if unit["hp"] <= 0:
			sprite_btn.modulate = Color(0.35, 0.35, 0.35, 0.7)
		elif is_selected:
			sprite_btn.modulate = Color(1.0, 1.0, 1.0, 1.0)
		else:
			sprite_btn.modulate = Color(0.8, 0.8, 0.8, 1.0)

		if is_player:
			sprite_btn.pressed.connect(_on_player_unit_clicked.bind(unit))
		else:
			sprite_btn.pressed.connect(_on_enemy_unit_clicked.bind(unit))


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
			GameState.active_enemies.clear()
			GameState.delete_save()
			get_tree().change_scene_to_file("res://scenes/victory_screen.tscn")
			return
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
	GameState.active_enemies.clear()
	GameState.delete_save()
	get_tree().change_scene_to_file("res://scenes/defeat_screen.tscn")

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
