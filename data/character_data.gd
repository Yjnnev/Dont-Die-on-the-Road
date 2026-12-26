class_name CharacterData

const STARTER_CLASSES = {
	"knight": {
		"name": "Knight",
		"max_hp": 120,
		"hp": 120,
		"atk": 18,
		"def": 14,
		"spd": 8,
		"skills": ["Slash", "Shield Bash"],
		"sprite": "res://assets/units/knight.png"
	},
	"mage": {
		"name": "Mage",
		"max_hp": 75,
		"hp": 75,
		"atk": 26,
		"def": 6,
		"spd": 12,
		"skills": ["Firebolt", "Heal"],
		"sprite": "res://assets/units/mage.png"
	},
	"rogue": {
		"name": "Rogue",
		"max_hp": 90,
		"hp": 90,
		"atk": 22,
		"def": 8,
		"spd": 18,
		"skills": ["Backstab", "Quick Step"],
		"sprite": "res://assets/units/rogue.png"
	}
}

static func create_character(class_id: String) -> Dictionary:
	return STARTER_CLASSES[class_id].duplicate(true)
