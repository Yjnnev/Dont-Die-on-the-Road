class_name EnemyData

const TEMPLATES := {
	"slime": {
		"name": "Road Slime",
		"max_hp": 30,
		"atk": 7,
		"def": 1,
		"spd": 6,
		"gold": 12
	},
	"bandit": {
		"name": "Bandit",
		"max_hp": 45,
		"atk": 11,
		"def": 3,
		"spd": 10,
		"gold": 20
	},
	"wolf": {
		"name": "Dire Wolf",
		"max_hp": 38,
		"atk": 13,
		"def": 2,
		"spd": 14,
		"gold": 18
	},
	"golem": {
		"name": "Stone Golem",
		"max_hp": 90,
		"atk": 14,
		"def": 6,
		"spd": 4,
		"gold": 40
	},
	"boss_king": {
		"name": "Road King",
		"max_hp": 160,
		"atk": 18,
		"def": 5,
		"spd": 11,
		"gold": 100
	}
}

static func create_enemy(enemy_id: String) -> Dictionary:
	var t: Dictionary = TEMPLATES[enemy_id]
	return {
		"id": enemy_id,
		"name": t["name"],
		"max_hp": t["max_hp"],
		"hp": t["max_hp"],
		"atk": t["atk"],
		"def": t["def"],
		"spd": t["spd"],
		"gold": t["gold"],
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
