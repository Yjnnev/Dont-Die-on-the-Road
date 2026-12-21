extends Control

@onready var player_side: VBoxContainer = %PlayerSide
@onready var enemy_side: VBoxContainer = %EnemySide
@onready var battle_log: Label = %BattleLog
@onready var attack_btn: Button = %AttackButton
@onready var back_btn: Button = %EndRunButton

var enemies: Array = []

func _ready() -> void:
	var node_type: MapGenerator.NodeType = GameState.current_node.get("type", MapGenerator.NodeType.BATTLE)
	enemies = EnemyData.generate_encounter(node_type)

	attack_btn.pressed.connect(_on_attack_pressed)
	back_btn.pressed.connect(_on_back_to_map)
	back_btn.visible = false

	_refresh_ui()

func _refresh_ui() -> void:
	for c in player_side.get_children(): c.queue_free()
	for c in enemy_side.get_children(): c.queue_free()

	for member in GameState.party:
		var lbl := Label.new()
		lbl.text = "%s  HP: %d/%d" % [member["name"], member["hp"], member["max_hp"]]
		player_side.add_child(lbl)

	for enemy in enemies:
		var lbl := Label.new()
		lbl.text = "%s  HP: %d/%d" % [enemy["name"], enemy["hp"], enemy["max_hp"]]
		enemy_side.add_child(lbl)

func _on_attack_pressed() -> void:
	var attacker = _get_first_alive(GameState.party)
	var target = _get_first_alive(enemies)
	if attacker == null or target == null:
		return

	# Player attacks
	var dmg: int = maxi(1, attacker["atk"] - target["def"])
	target["hp"] = maxi(0, target["hp"] - dmg)
	battle_log.text = "%s hits %s for %d!" % [attacker["name"], target["name"], dmg]

	if _get_first_alive(enemies) == null:
		_on_victory()
		return

	# Enemies strike back
	var enemy_attacker = _get_first_alive(enemies)
	var player_target = _get_first_alive(GameState.party)
	var e_dmg: int = maxi(1, enemy_attacker["atk"] - player_target["def"])
	player_target["hp"] = maxi(0, player_target["hp"] - e_dmg)
	battle_log.text += "\n%s hits %s for %d!" % [enemy_attacker["name"], player_target["name"], e_dmg]

	if _get_first_alive(GameState.party) == null:
		battle_log.text = "Defeat! Your party fell."
		attack_btn.disabled = true

	_refresh_ui()

func _on_victory() -> void:
	var total_gold := 0
	for e in enemies:
		total_gold += e["gold"]
	GameState.gold += total_gold
	battle_log.text = "Victory! Earned %d gold (Total: %d)." % [total_gold, GameState.gold]
	attack_btn.visible = false
	back_btn.visible = true
	_refresh_ui()

func _get_first_alive(unit_list: Array):
	for u in unit_list:
		if u["hp"] > 0:
			return u
	return null

func _on_back_to_map() -> void:
	get_tree().change_scene_to_file("res://scenes/map_screen.tscn")
