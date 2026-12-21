extends Node

var gold: int = 50
var current_floor: int = 0
var selected_class: String = ""

# Up to 6 characters (first 3 active, last 3 bench)
var party: Array = [] 
var map_data: Array = []

# Tracks where the player currently is
var current_node: Dictionary = {} # Empty at the start of a run

# Difficulty configuration
const DIFFICULTY_CONFIG := {
	"easy":   { "label": "Easy",   "max_stages": 3, "base_mult": 1.0, "stage_growth": 0.15 },
	"medium": { "label": "Medium", "max_stages": 5, "base_mult": 1.2, "stage_growth": 0.20 },
	"hard":   { "label": "Hard",   "max_stages": 8, "base_mult": 1.4, "stage_growth": 0.25 },
}

var difficulty: String = "medium"
var current_stage: int = 1
var max_stages: int = 5

func start_new_run(class_id: String, diff_id: String = "") -> void:
	if diff_id != "":
		difficulty = diff_id
	max_stages = DIFFICULTY_CONFIG[difficulty]["max_stages"]
	current_stage = 1
	selected_class = class_id
	gold = 50
	current_floor = 0
	current_node.clear()
	map_data.clear()
	party.clear()
	party.append(CharacterData.create_character(class_id))

func get_enemy_scale() -> float:
	var cfg: Dictionary = DIFFICULTY_CONFIG[difficulty]
	return cfg["base_mult"] + (current_stage - 1) * cfg["stage_growth"]

func advance_stage() -> bool:
	if current_stage >= max_stages:
		return false # Run completed!
	current_stage += 1
	current_floor = 0
	current_node.clear()
	map_data.clear() # Forces map_screen to generate a fresh map
	return true
