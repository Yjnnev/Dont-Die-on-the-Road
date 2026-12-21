extends Control

@onready var title_label: Label = %TitleLabel
@onready var desc_label: Label = %DescLabel
@onready var choices_container: VBoxContainer = %ChoicesContainer
@onready var leave_btn: Button = %LeaveButton

func _ready() -> void:
	leave_btn.pressed.connect(_on_back_to_map)
	leave_btn.visible = false

	# Clear any editor dummy placeholders first
	for c in choices_container.get_children():
		c.queue_free()

	_trigger_random_event()

func _trigger_random_event() -> void:
	var events := ["abandoned_camp", "shrine", "chest"]
	var chosen: String = events[randi() % events.size()]

	match chosen:
		"abandoned_camp":
			title_label.text = "Abandoned Camp"
			desc_label.text = "Warm embers still glow here. Nobody is around."
			_add_choice("Rest quietly (+20 HP to all)", func():
				for m in GameState.party:
					if m["hp"] > 0:
						m["hp"] = mini(m["max_hp"], m["hp"] + 20)
				_finish_event("You feel rested and recover 20 HP each.")
			)
			_add_choice("Search the packs (+30 Gold)", func():
				GameState.gold += 30
				_finish_event("You found a forgotten pouch with 30 Gold!")
			)

		"shrine":
			title_label.text = "Wandering Shrine"
			desc_label.text = "A cracked stone statue hums with faint energy."
			_add_choice("Offer blood (-10 HP each, +3 ATK each)", func():
				for m in GameState.party:
					if m["hp"] > 0:
						m["hp"] = maxi(1, m["hp"] - 10)
						m["atk"] += 3
				_finish_event("Power surges through your party! (+3 ATK)")
			)
			_add_choice("Pray safely (+10 HP each)", func():
				for m in GameState.party:
					if m["hp"] > 0:
						m["hp"] = mini(m["max_hp"], m["hp"] + 10)
				_finish_event("A warm breeze mends your wounds. (+10 HP)")
			)

		"chest":
			title_label.text = "Hidden Chest"
			desc_label.text = "Half-buried in the dirt, a rusty chest glints."
			_add_choice("Open carefully (+35 Gold)", func():
				GameState.gold += 35
				_finish_event("Inside was 35 Gold!")
			)
			_add_choice("Smash the lock (50/50: +65 Gold or -12 HP)", func():
				if randf() < 0.5:
					GameState.gold += 65
					_finish_event("Jackpot! You grabbed 65 Gold!")
				else:
					for m in GameState.party:
						if m["hp"] > 0:
							m["hp"] = maxi(1, m["hp"] - 12)
					_finish_event("A trap sprung! Everyone takes 12 damage.")
			)

func _add_choice(text: String, callback: Callable) -> void:
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(300, 44)
	btn.text = text
	btn.pressed.connect(callback)
	choices_container.add_child(btn)

func _finish_event(result_text: String) -> void:
	desc_label.text = result_text
	choices_container.visible = false
	leave_btn.visible = true

func _on_back_to_map() -> void:
	get_tree().change_scene_to_file("res://scenes/map_screen.tscn")
