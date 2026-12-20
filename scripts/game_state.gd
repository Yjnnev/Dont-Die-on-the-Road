extends Node

var gold: int = 50
var current_floor: int = 0
var selected_class: String = ""

# Up to 6 characters (first 3 active, last 3 bench)
var party: Array = [] 

var map_data: Array = []

# Tracks where the player currently is
var current_node: Dictionary = {} # Empty at the start of a run

func start_new_run(class_id: String) -> void:
	selected_class = class_id
	gold = 50
	current_floor = 0
	current_node.clear()
	map_data.clear()
	party.clear()
	party.append(CharacterData.create_character(class_id))
