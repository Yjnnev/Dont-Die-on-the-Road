extends Node

const DIFFICULTY_CONFIG := {
	"easy":   { "label": "Easy",   "max_stages": 1, "base_mult": 1.0, "stage_growth": 0.15 },
	"medium": { "label": "Medium", "max_stages": 5, "base_mult": 1.2, "stage_growth": 0.20 },
	"hard":   { "label": "Hard",   "max_stages": 8, "base_mult": 1.4, "stage_growth": 0.25 },
}

const SAVE_PATH := "user://save_run.json"
const MAX_CONTINUES := 10
const MAX_PARTY_SIZE := 5

var difficulty: String = "medium"
var current_stage: int = 1
var max_stages: int = 5
var selected_class: String = ""
var gold: int = 50
var current_floor: int = 0
var current_node: Dictionary = {}
var map_data: Array = []
var party: Array = []
var active_enemies: Array = []

var continues_used: int = 0
var saved_scene: String = ""

func start_new_run(class_id: String, diff_id: String = "") -> void:
	if diff_id != "":
		difficulty = diff_id
	max_stages = DIFFICULTY_CONFIG[difficulty]["max_stages"]
	current_stage = 1
	continues_used = 0
	saved_scene = ""
	delete_save()

	selected_class = class_id
	gold = 50
	current_floor = 0
	current_node.clear()
	map_data.clear()
	party.clear()
	party.append(CharacterData.create_character(class_id))
	
	active_enemies.clear()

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
	active_enemies.clear()
	return true

func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)
	
func get_saved_progress() -> Dictionary:
	if not FileAccess.file_exists(SAVE_PATH):
		return {"stage": 1, "floor": 0}
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return {"stage": 1, "floor": 0}
	var data = JSON.parse_string(file.get_as_text())
	file.close()
	if data is Dictionary:
		return {
			"stage": int(data.get("current_stage", 1)),
			"floor": int(data.get("current_floor", 0)),
		}
	return {"stage": 1, "floor": 0}

func get_continues_left() -> int:
	return maxi(0, MAX_CONTINUES - continues_used)

func save_run(scene_path: String) -> void:
	saved_scene = scene_path
	var data := {
		"difficulty": difficulty,
		"current_stage": current_stage,
		"max_stages": max_stages,
		"selected_class": selected_class,
		"gold": gold,
		"current_floor": current_floor,
		"current_node": current_node,
		"map_data": map_data,
		"party": party,
		"continues_used": continues_used,
		"saved_scene": saved_scene,
		"active_enemies": active_enemies
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data))
		file.close()

func load_run() -> bool:
	if not has_save():
		return false
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not file:
		return false
	var parsed = JSON.parse_string(file.get_as_text())
	file.close()

	if typeof(parsed) != TYPE_DICTIONARY:
		return false

	difficulty = parsed.get("difficulty", "medium")
	current_stage = int(parsed.get("current_stage", 1))
	max_stages = int(parsed.get("max_stages", 5))
	selected_class = parsed.get("selected_class", "knight")
	gold = int(parsed.get("gold", 50))
	current_floor = int(parsed.get("current_floor", 0))
	current_node = parsed.get("current_node", {})
	map_data = parsed.get("map_data", [])
	party = parsed.get("party", [])
	continues_used = int(parsed.get("continues_used", 0))
	saved_scene = parsed.get("saved_scene", "res://scenes/map_screen.tscn")
	active_enemies = parsed.get("active_enemies", [])

	if continues_used >= MAX_CONTINUES:
		return false

	continues_used += 1
	save_run(saved_scene) 
	return true

func delete_save() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)
