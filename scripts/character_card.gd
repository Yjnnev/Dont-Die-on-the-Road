extends TextureButton

signal card_clicked(char_id: String)

@onready var name_label: Label = $NameLabel
@onready var sprite_rect: TextureRect = $SpriteRect
@onready var hp_value: Label = $GridContainer/HPValue
@onready var atk_value: Label = $GridContainer/ATKValue
@onready var def_value: Label = $GridContainer/DEFValue
@onready var spd_value: Label = $GridContainer/SPDValue

var class_id: String = ""
var is_selected_state: bool = false
var is_hovered_state: bool = false

func _ready() -> void:
	pressed.connect(func(): card_clicked.emit(class_id))
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	_update_visuals()

func setup(id: String, char_data: Dictionary) -> void:
	class_id = id
	name_label.text = char_data.get("name", "Hero")
	hp_value.text = str(int(char_data.get("max_hp", char_data.get("hp", 0))))
	atk_value.text = str(int(char_data.get("atk", 0)))
	def_value.text = str(int(char_data.get("def", 0)))
	spd_value.text = str(int(char_data.get("spd", 0)))

	var sprite_path: String = char_data.get("sprite", "")
	if sprite_path != "" and ResourceLoader.exists(sprite_path):
		sprite_rect.texture = load(sprite_path)
	else:
		sprite_rect.texture = null

func set_selected(is_selected: bool) -> void:
	is_selected_state = is_selected
	_update_visuals()

func _on_mouse_entered() -> void:
	is_hovered_state = true
	_update_visuals()

func _on_mouse_exited() -> void:
	is_hovered_state = false
	_update_visuals()

func _update_visuals() -> void:
	if is_selected_state:
		modulate = Color(1.05, 1.05, 1.05, 1.0) # Bright & selected
	elif is_hovered_state:
		modulate = Color(0.95, 0.95, 0.95, 1.0) # Lights up on hover
	else:
		modulate = Color(0.65, 0.65, 0.65, 0.95) # Dimmed by default
