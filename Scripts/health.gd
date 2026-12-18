# health.gd
extends Node2D
class_name Armor

var production_cost: int
var current_health: int
var max_health: int

func initialize(a_data: ArmorData)->void:
	production_cost = a_data.production_cost
	current_health = a_data.max_hp
	max_health = a_data.max_hp
	update_visual()

func initialize_by_value(value:int)->void:
	current_health = value
	max_health = value
	update_visual()

func update(change:int)->void:
	current_health += change
	current_health = mini(current_health, max_health)
	update_visual()

func damage(amount: int)->void:
	update(-amount)

func heal(amount: int)->void:
	update(amount)

func update_visual()->void:
	$Bar.scale.x = maxf(float(current_health)/max_health,0)

func is_deceased()->bool:
	return current_health <= 0

func get_overkill()->int:
	return absi(mini(current_health,0))
