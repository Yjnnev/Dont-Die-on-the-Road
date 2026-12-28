extends Control

@onready var title_label: Label = %TitleLabel
@onready var choices_container: HBoxContainer = %ChoicesContainer
@onready var skip_btn: Button = %SkipButton

func _ready() -> void:
	for c in choices_container.get_children():
		c.queue_free()

	skip_btn.pressed.connect(_on_back_to_map)

	if GameState.party.size() >= GameState.MAX_PARTY_SIZE:
		title_label.text = "Party Full (%d/%d)!" % [GameState.party.size(), GameState.MAX_PARTY_SIZE]
		skip_btn.text = "Back to Map"
		return

	_generate_choices()

func _generate_choices() -> void:
	for c in choices_container.get_children():
		c.queue_free()

	var pool: Array = ["knight", "mage", "rogue"] # Add more classes here as you expand CharacterData
	var offers: Array = []

	for i in range(3):
		var class_id: String = pool[randi() % pool.size()]
		offers.append(CharacterData.create_character(class_id))

	for hero in offers:
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(180, 120)
		btn.text = "%s\nHP: %d  ATK: %d\nDEF: %d  SPD: %d" % [
			hero["name"], hero["max_hp"], hero["atk"], hero["def"], hero["spd"]
		]
		btn.pressed.connect(_on_hero_recruited.bind(hero))
		choices_container.add_child(btn)

func _on_hero_recruited(hero: Dictionary) -> void:
	if GameState.party.size() >= GameState.MAX_PARTY_SIZE:
		_on_back_to_map()
		return
	GameState.party.append(hero)
	print("Recruited ", hero["name"], "! Party size: ", GameState.party.size())
	_on_back_to_map()

func _on_back_to_map() -> void:
	get_tree().change_scene_to_file("res://scenes/map_screen.tscn")
