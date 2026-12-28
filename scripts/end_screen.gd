extends Control

@onready var menu_btn: Button = %MenuButton

func _ready() -> void:
	menu_btn.pressed.connect(_on_menu_pressed)

func _on_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
