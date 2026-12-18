# enemy.gd
extends PathFollow2D
class_name Enemy

signal completedPath(damage_dealt:int)
signal enemySlain()

@export var speed:= 100.0
@export var damage:= 1
@export var max_hp:=10
@onready var armor: Armor = $"CharacterBody2D/Health"

func _ready() -> void:
	armor.initialize_by_value(max_hp)
	loop = false

func _process(delta: float) -> void:
	progress += speed * delta

	if progress_ratio >= 1.0:
		path_complete()
	
	armor.global_rotation = 0

func path_complete() -> void:
	if is_queued_for_deletion():
		return
	completedPath.emit(damage)
	print("Knock Knock. I'm Here")
	queue_free()

func take_damage(damage_received:int)->void:
	if is_queued_for_deletion(): return
	armor.update(-damage_received)
	if armor.is_deceased():
		kill_enemy()

func kill_enemy()->void:
	print("oof! I die!")
	enemySlain.emit()
	queue_free()

func _on_area_2d_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if GameUtils.detect_click_or_touch(event):
		take_damage(5)
