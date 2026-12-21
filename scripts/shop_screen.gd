extends Control

@onready var title_label: Label = %TitleLabel
@onready var gold_label: Label = %GoldLabel
@onready var items_container: HBoxContainer = %ItemsContainer
@onready var leave_btn: Button = %LeaveButton

var shop_items: Array = []

func _ready() -> void:
	leave_btn.pressed.connect(_on_back_to_map)

	shop_items = [
		{ "name": "Health Potion", "desc": "Heal all alive\nheroes +25 HP", "cost": 25, "id": "potion" },
		{ "name": "Whetstone", "desc": "All heroes gain\n+2 ATK", "cost": 40, "id": "whetstone" },
		{ "name": "Vitality Tonic", "desc": "All heroes gain\n+15 Max HP", "cost": 45, "id": "tonic" }
	]

	_refresh_ui()

func _refresh_ui() -> void:
	gold_label.text = "Gold: %d" % GameState.gold

	# Clear any editor dummy placeholders first
	for c in items_container.get_children():
		c.queue_free()

	for item in shop_items:
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(160, 110)
		var is_bought: bool = item.get("bought", false)

		if is_bought:
			btn.text = "%s\n(SOLD)" % item["name"]
			btn.disabled = true
		else:
			btn.text = "%s\n%s\n%d Gold" % [item["name"], item["desc"], item["cost"]]
			btn.disabled = (GameState.gold < item["cost"])

		btn.pressed.connect(_on_buy_item.bind(item))
		items_container.add_child(btn)

func _on_buy_item(item: Dictionary) -> void:
	if GameState.gold < item["cost"] or item.get("bought", false):
		return

	GameState.gold -= item["cost"]
	item["bought"] = true

	match item["id"]:
		"potion":
			for m in GameState.party:
				if m["hp"] > 0:
					m["hp"] = mini(m["max_hp"], m["hp"] + 25)
			title_label.text = "Bought Health Potion!"
		"whetstone":
			for m in GameState.party:
				m["atk"] += 2
			title_label.text = "Bought Whetstone! Party ATK +2!"
		"tonic":
			for m in GameState.party:
				m["max_hp"] += 15
				m["hp"] += 15
			title_label.text = "Bought Vitality Tonic! Party Max HP +15!"

	_refresh_ui()

func _on_back_to_map() -> void:
	get_tree().change_scene_to_file("res://scenes/map_screen.tscn")
