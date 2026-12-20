extends Control

@onready var knight_btn: Button = %KnightButton
@onready var mage_btn: Button = %MageButton
@onready var rogue_btn: Button = %RogueButton

func _ready() -> void:
	knight_btn.pressed.connect(_on_class_selected.bind("knight"))
	mage_btn.pressed.connect(_on_class_selected.bind("mage"))
	rogue_btn.pressed.connect(_on_class_selected.bind("rogue"))

func _on_class_selected(class_id: String) -> void:
	GameState.start_new_run(class_id)
	print("Started run! Party: ", GameState.party)
	get_tree().change_scene_to_file("res://scenes/map_screen.tscn")
