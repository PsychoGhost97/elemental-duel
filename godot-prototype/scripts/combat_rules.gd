class_name CombatRules
extends RefCounted

const ELEMENTS := ["Fire", "Forest", "Desert", "Sea", "Mountain"]
const BEATS := {
	"Fire": "Forest",
	"Forest": "Desert",
	"Desert": "Sea",
	"Sea": "Mountain",
	"Mountain": "Fire"
}

# Temporary prototype fixture only. Confirm against the latest source archive
# before treating this value as final game balance.
const PROTOTYPE_ELEMENT_BONUS := 2

static func has_advantage(attacker_element: String, defender_element: String) -> bool:
	return BEATS.get(attacker_element, "") == defender_element

static func calculate_damage(base_power: int, attacker_element: String, defender_element: String) -> int:
	var damage := base_power
	if has_advantage(attacker_element, defender_element):
		damage += PROTOTYPE_ELEMENT_BONUS
	return maxi(1, damage)
