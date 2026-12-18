extends Resource
class_name TowerData

@export var display_name: String 
@export var armor: ArmorData
@export var logic: PackedScene
@export var weapon: WeaponData

func _init(weapon_data: WeaponData = null, armor_data: ArmorData = null) -> void:
	armor = armor_data
	weapon = weapon_data

# get cost from modules
func get_cost()->int:
	var cost: int = 0
	if armor != null:
		cost += armor.production_cost
	if weapon != null:
		cost += weapon.production_cost
	if logic != null:
		cost += logic.production_cost
	return cost
