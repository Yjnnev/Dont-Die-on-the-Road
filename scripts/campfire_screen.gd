extends Control

@onready var title_label: Label = %TitleLabel
@onready var party_list: VBoxContainer = %PartyList
@onready var choices_container: HBoxContainer = %ChoicesContainer
@onready var rest_btn: Button = %RestButton
@onready var train_btn: Button = %TrainButton
@onready var leave_btn: Button = %LeaveButton

func _ready() -> void:
	rest_btn.pressed.connect(_on_rest_pressed)
	train_btn.pressed.connect(_on_train_pressed)
	leave_btn.pressed.connect(_on_back_to_map)
	leave_btn.visible = false

	_refresh_party_ui()

func _refresh_party_ui() -> void:
	# Clear any editor dummy placeholders first
	for c in party_list.get_children():
		c.queue_free()

	for member in GameState.party:
		var lbl := Label.new()
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.text = "%s  —  HP: %d/%d  |  ATK: %d" % [
			member["name"], member["hp"], member["max_hp"], member["atk"]
		]
		party_list.add_child(lbl)

func _on_rest_pressed() -> void:
	for member in GameState.party:
		if member["hp"] > 0:
			var heal_amount: int = maxi(1, int(member["max_hp"] * 0.4))
			member["hp"] = mini(member["max_hp"], member["hp"] + heal_amount)

	title_label.text = "Your party rested and recovered 40% HP!"
	_finish_choice()

func _on_train_pressed() -> void:
	for member in GameState.party:
		member["atk"] += 3

	title_label.text = "Your party trained! Everyone gained +3 ATK!"
	_finish_choice()

func _finish_choice() -> void:
	choices_container.visible = false
	leave_btn.visible = true
	_refresh_party_ui()

func _on_back_to_map() -> void:
	get_tree().change_scene_to_file("res://scenes/map_screen.tscn")
