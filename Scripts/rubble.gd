# rubble.gd
extends Building
class_name Rubble

signal recover_scrap(amount:int)

# change to resource file
var blueprint: TowerData
var scrap_value: int = 0

@export var red_base : Texture2D
@export var yellow_base : Texture2D

@onready var sprite: Sprite2D = $Sprite2D
@onready var scrap_label : Label = $Label

func _init() -> void:
	building_type = GameGrid.occupant_type.RUBBLE

func _ready() -> void:
	update_visuals()

func harvest(value: int = 5)->int:
	var harvested_amount := mini(value, scrap_value)
	scrap_value -= harvested_amount
	update_visuals()
	return harvested_amount

func update_visuals()->void:
	scrap_label.text = "%d" % scrap_value
	if scrap_value > 0:
		sprite.texture = red_base
	else: 
		sprite.texture = yellow_base

func on_tap()->void:
	print("Rubble tap")
	var recovered_scrap := harvest()
	if recovered_scrap > 0:
		recover_scrap.emit(recovered_scrap)
	else:
		print("Time to rebuild.")
	pass

func make_blueprint(tower: Tower)->void:
	blueprint = TowerData.new(tower.weapon_data,tower.armor_data)
		
