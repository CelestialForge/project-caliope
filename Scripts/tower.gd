# Tower.gd
extends Building
class_name Tower

signal on_destroyed(tower: Tower)

@export var max_hp:int = 10
@export var production_cost: int = 5

@onready var armor: Armor = $Armor
@onready var weapon: Weapon = $Weapon

var weapon_data: WeaponData
var armor_data: ArmorData

func _init() -> void:
	building_type = GameGrid.occupant_type.TOWER

func _ready() -> void: 
	# set up weapon
	weapon.initialize(weapon_data)
	weapon.fire_result.connect(take_damage)
	
	# set up armor
	armor.initialize(armor_data)
	$Sprite2D.texture = armor_data.sprite
	# set up logic

#func create(_armor: Armor, _logic: Node2D, _weapon: WeaponData)->void:

func initialize(w_data: WeaponData, a_data: ArmorData)->void:
	weapon_data = w_data
	armor_data = a_data
	# set up logic
	production_cost = weapon_data.production_cost + armor_data.production_cost

func take_damage(damage_received:int)->void:
	if is_queued_for_deletion(): return
	armor.damage(damage_received)
	if armor.is_deceased():
		#var overkill := health.get_overkill()
		on_destroyed.emit(self)
		destroy_self()

func get_overkill()->int:
	return armor.get_overkill()

func destroy_self()->void:
	print("Tower Down!")
	queue_free()

func on_tap()->void:
	print("Tower tap")
	pass

func print()->String:
	var result: String = "WPN:%s, ARM:%s, $%d" % [weapon_data.display_name, armor_data.display_name, production_cost]
	return result
