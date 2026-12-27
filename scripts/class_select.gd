extends Control

const CHARACTER_CARD_SCENE := preload("res://scenes/character_card.tscn")
const STARTER_IDS := ["knight", "mage", "rogue"]

@onready var class_container: HBoxContainer = %ClassContainer
@onready var easy_btn: Button = %EasyButton
@onready var medium_btn: Button = %MediumButton
@onready var hard_btn: Button = %HardButton
@onready var start_btn: Button = %StartButton
@onready var back_btn: Button = %BackButton

var selected_class: String = ""
var selected_difficulty: String = ""
var card_nodes: Dictionary = {}

func _ready() -> void:
	_build_class_cards()

	easy_btn.toggle_mode = true
	medium_btn.toggle_mode = true
	hard_btn.toggle_mode = true
	
	easy_btn.pressed.connect(func(): _on_difficulty_selected("easy"))
	medium_btn.pressed.connect(func(): _on_difficulty_selected("medium"))
	hard_btn.pressed.connect(func(): _on_difficulty_selected("hard"))
	start_btn.pressed.connect(_on_start_pressed)
	back_btn.pressed.connect(_on_back_pressed)
	
	start_btn.disabled = true
	_refresh_difficulty_ui()

func _build_class_cards() -> void:
	for child in class_container.get_children():
		child.queue_free()
	card_nodes.clear()

	for id in STARTER_IDS:
		var card := CHARACTER_CARD_SCENE.instantiate()
		class_container.add_child(card)
		card.setup(id, CharacterData.create_character(id))
		card.card_clicked.connect(_on_card_selected)
		card.set_selected(false)
		card_nodes[id] = card

func _on_card_selected(id: String) -> void:
	selected_class = id
	start_btn.disabled = false
	for card_id in card_nodes:
		card_nodes[card_id].set_selected(card_id == selected_class)
	_update_start_button()

func _on_difficulty_selected(diff_id: String) -> void:
	if selected_difficulty == diff_id:
		selected_difficulty = ""
	else:
		selected_difficulty = diff_id
	_refresh_difficulty_ui()
	_update_start_button()
	
# Disable the start button if theres no class or difficulty selected
func _update_start_button() -> void: 
	start_btn.disabled = (selected_class == "" or selected_difficulty == "")
	
func _refresh_difficulty_ui() -> void:
	easy_btn.text = "Easy"
	medium_btn.text = "Medium"
	hard_btn.text = "Hard" 
	
	easy_btn.button_pressed = (selected_difficulty == "easy")
	medium_btn.button_pressed = (selected_difficulty == "medium")
	hard_btn.button_pressed = (selected_difficulty == "hard")

func _on_start_pressed() -> void:
	if selected_class == "":
		return
	GameState.start_new_run(selected_class, selected_difficulty)
	get_tree().change_scene_to_file("res://scenes/map_screen.tscn")
	
func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
