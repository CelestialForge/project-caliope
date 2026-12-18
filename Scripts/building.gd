extends CharacterBody2D
class_name Building

var building_type : GameGrid.occupant_type

func get_type()->GameGrid.occupant_type:
	return building_type 

func set_type(type:GameGrid.occupant_type)->void:
	building_type = type
