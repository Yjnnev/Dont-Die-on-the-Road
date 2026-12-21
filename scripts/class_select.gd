extends Control

@onready var class_container: HBoxContainer = %ClassContainer
@onready var easy_btn: Button = %EasyButton
@onready var medium_btn: Button = %MediumButton
@onready var hard_btn: Button = %HardButton
@onready var start_btn: Button = %StartButton

var selected_class_id: String = ""
var class_ids: Array[String] = ["knight", "mage", "rogue"] # Add more classes here as you expand CharacterData

func _ready() -> void:
	easy_btn.pressed.connect(_set_difficulty.bind("easy"))
	medium_btn.pressed.connect(_set_difficulty.bind("medium"))
	hard_btn.pressed.connect(_set_difficulty.bind("hard"))
	start_btn.pressed.connect(_on_start_pressed)

	start_btn.disabled = true

	_refresh_class_ui()
	_update_difficulty_ui()

func _refresh_class_ui() -> void:
	# Clear any editor dummy placeholders first
	for c in class_container.get_children():
		c.queue_free()

	for class_id in class_ids:
		var hero: Dictionary = CharacterData.create_character(class_id)
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(160, 100)

		var label_text: String = "%s\nHP: %d  ATK: %d\nDEF: %d  SPD: %d" % [
			hero["name"], hero["max_hp"], hero["atk"], hero["def"], hero["spd"]
		]
		btn.text = ("> " + hero["name"] + " <\n" + label_text.get_slice("\n", 1) + "\n" + label_text.get_slice("\n", 2)) if selected_class_id == class_id else label_text
		btn.pressed.connect(_on_class_selected.bind(class_id))
		class_container.add_child(btn)

func _on_class_selected(class_id: String) -> void:
	selected_class_id = class_id
	start_btn.disabled = false
	_refresh_class_ui()

func _set_difficulty(diff: String) -> void:
	GameState.difficulty = diff
	_update_difficulty_ui()

func _update_difficulty_ui() -> void:
	easy_btn.text = "> Easy (3) <" if GameState.difficulty == "easy" else "Easy (3)"
	medium_btn.text = "> Medium (5) <" if GameState.difficulty == "medium" else "Medium (5)"
	hard_btn.text = "> Hard (8) <" if GameState.difficulty == "hard" else "Hard (8)"

func _on_start_pressed() -> void:
	if selected_class_id == "":
		return
	GameState.start_new_run(selected_class_id, GameState.difficulty)
	get_tree().change_scene_to_file("res://scenes/map_screen.tscn")
