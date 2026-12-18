extends Resource
class_name TowerData

@export var display_name: String 
@export var armor: ArmorData
@export var logic: PackedScene
@export var weapon: WeaponData

func _init(weapon_data: WeaponData, armor_data: ArmorData) -> void:
	armor = armor_data
	weapon = weapon_data
# get cost from modules
