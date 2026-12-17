class_name PrototypeRoster
extends RefCounted

# Names/elements are taken from the inspected combat-dev source.
# HP and power below are temporary test fixtures, not canonical stats.

const TEAM_A := [
	{"name": "Emberling", "element": "Fire", "hp": 20, "power": 4},
	{"name": "Briarclaw", "element": "Forest", "hp": 22, "power": 3},
	{"name": "Dune Ripper", "element": "Desert", "hp": 18, "power": 5},
	{"name": "Reefguard", "element": "Sea", "hp": 24, "power": 3},
	{"name": "Stonehorn", "element": "Mountain", "hp": 26, "power": 2}
]

const TEAM_B := [
	{"name": "Ashhorn", "element": "Fire", "hp": 23, "power": 3},
	{"name": "Elderbark", "element": "Forest", "hp": 25, "power": 2},
	{"name": "Sandback", "element": "Desert", "hp": 21, "power": 4},
	{"name": "Abyssfin", "element": "Sea", "hp": 19, "power": 4},
	{"name": "Crag Golem", "element": "Mountain", "hp": 28, "power": 2}
]

static func fresh_team(source: Array) -> Array:
	var result: Array = []
	for creature in source:
		result.append(creature.duplicate(true))
	return result
