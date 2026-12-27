class_name EnemyData

const TEMPLATES := {
	"slime": {
		"name": "Road Slime",
		"max_hp": 30,
		"atk": 7,
		"def": 1,
		"spd": 6,
		"gold": 12,
		"sprite": "res://assets/units/enemy/slime.png"
	},
	"bandit": {
		"name": "Bandit",
		"max_hp": 45,
		"atk": 11,
		"def": 3,
		"spd": 10,
		"gold": 20,
		"sprite": "res://assets/units/enemy/bandit.png"
	},
	"wolf": {
		"name": "Dire Wolf",
		"max_hp": 38,
		"atk": 13,
		"def": 2,
		"spd": 14,
		"gold": 18,
		"sprite": "res://assets/units/enemy/wofl.png"
	},
	"golem": {
		"name": "Stone Golem",
		"max_hp": 90,
		"atk": 14,
		"def": 6,
		"spd": 4,
		"gold": 40,
		"sprite": "res://assets/units/enemy/golem.png"
	},
	"boss_king": {
		"name": "Road King",
		"max_hp": 160,
		"atk": 18,
		"def": 5,
		"spd": 11,
		"gold": 100,
		"sprite": "res://assets/units/enemy/roadking.png"
	}
}

static func create_enemy(enemy_id: String) -> Dictionary:
	var t: Dictionary = TEMPLATES[enemy_id]
	var scale: float = GameState.get_enemy_scale()
	return {
		"id": enemy_id,
		"name": t["name"],
		"max_hp": int(round(t["max_hp"] * scale)),
		"hp": int(round(t["max_hp"] * scale)),
		"atk": int(round(t["atk"] * scale)),
		"def": int(round(t["def"] * scale)),
		"spd": t["spd"], # keep speed flat so the order of the turns would feels consistent
		"gold": int(round(t["gold"] * scale)),
		"sprite": t.get("sprite", ""),
		"is_player": false
	}



static func generate_encounter(node_type: MapGenerator.NodeType) -> Array:
	var enemies: Array = []
	match node_type:
		MapGenerator.NodeType.BATTLE:
			var pool := ["slime", "bandit", "wolf"]
			var count := randi_range(1, 2)
			for i in range(count):
				enemies.append(create_enemy(pool[randi() % pool.size()]))
		MapGenerator.NodeType.ELITE:
			enemies.append(create_enemy("golem"))
			enemies.append(create_enemy("bandit"))
		MapGenerator.NodeType.BOSS:
			enemies.append(create_enemy("bandit"))
			enemies.append(create_enemy("boss_king"))
			enemies.append(create_enemy("wolf"))
	return enemies
