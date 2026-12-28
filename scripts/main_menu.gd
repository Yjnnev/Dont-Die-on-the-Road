extends Control

@onready var continue_btn: Button = %ContinueButton
@onready var play_btn: Button = %PlayButton
@onready var quit_btn: Button = %QuitButton

func _ready() -> void:
	continue_btn.pressed.connect(_on_continue_pressed)
	play_btn.pressed.connect(_on_play_pressed)
	quit_btn.pressed.connect(_on_quit_pressed)

	if GameState.has_save():
		var left: int = GameState.get_continues_left()
		var progress: Dictionary = GameState.get_saved_progress()
		continue_btn.visible = true
		continue_btn.text = "Continue [%d - %d]" % [progress["stage"], progress["floor"] + 1]
		continue_btn.disabled = (left <= 0)
	else:
		continue_btn.visible = false
		quit_btn.position = continue_btn.position

func _on_continue_pressed() -> void:
	if GameState.load_run():
		get_tree().change_scene_to_file(GameState.saved_scene)
	else:
		continue_btn.disabled = true
		continue_btn.text = "No Continues Left"

func _on_play_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/class_select.tscn")

func _on_quit_pressed() -> void:
	get_tree().quit()
