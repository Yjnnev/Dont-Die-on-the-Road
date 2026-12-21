extends Control

@onready var play_btn: Button = %PlayButton
@onready var quit_btn: Button = %QuitButton

func _ready() -> void:
	play_btn.pressed.connect(_on_play_pressed)
	quit_btn.pressed.connect(_on_quit_pressed)

func _on_play_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/class_select.tscn")

func _on_quit_pressed() -> void:
	get_tree().quit()
