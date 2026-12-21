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
	var node_type: MapGenerator.NodeType = GameState.current_node.get("type", MapGenerator.NodeType.BATTLE)
	enemies = EnemyData.generate_encounter(node_type)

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
		var btn := Button.new()
		var is_sel: bool = (member == selected_attacker)
		var label_text: String = "%s  HP: %d/%d" % [member["name"], member["hp"], member["max_hp"]]
		btn.text = ("> " + label_text + " <") if is_sel else label_text
		btn.disabled = (member["hp"] <= 0)
		btn.pressed.connect(_on_player_unit_clicked.bind(member))
		player_side.add_child(btn)

	for enemy in enemies:
		var btn := Button.new()
		btn.text = "%s  HP: %d/%d" % [enemy["name"], enemy["hp"], enemy["max_hp"]]
		btn.disabled = (enemy["hp"] <= 0 or selected_attacker.is_empty())
		btn.pressed.connect(_on_enemy_unit_clicked.bind(enemy))
		enemy_side.add_child(btn)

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
	_refresh_ui()

func _on_defeat() -> void:
	battle_log.text = "Defeat! Your party fell."
	attack_btn.visible = false
	back_btn.text = "Return to Menu"
	back_btn.visible = true
	is_defeat = true
	is_run_complete = false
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
