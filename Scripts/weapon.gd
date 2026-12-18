# weapon.gd
extends Node2D
class_name Weapon

signal fire_result(amount: int)

var tracked_enemy: CharacterBody2D
var is_loaded := false

var production_cost: int
var target_damage: int
var shot_cost: int 
var reload_delay: float
var initial_delay: float

@onready var reload_timer : Timer = $ReloadTimer

func _ready() -> void:
	reload_timer.timeout.connect(load_weapon)
	reload_timer.one_shot = true

func initialize(data: WeaponData)->void:
	production_cost = data.production_cost
	target_damage = data.target_damage
	shot_cost = data.shot_cost
	reload_delay = data.reload_delay
	initial_delay = data.initial_delay
	reload_timer.start(initial_delay)
	$TurretSprite.texture = data.sprite

func _process(_delta: float) -> void:
	# Call Fire Method
	if is_loaded:
		fire()
	
	# Update Reload Timer Bar
	$ReloadBar.scale.x = 1.0 - float(reload_timer.time_left)/reload_timer.wait_time
	
	# Target Tracking
	if is_instance_valid(tracked_enemy):
		var diff := tracked_enemy.global_position - global_position
		$TurretSprite.rotation = diff.angle() + PI/2

func _on_targeting_range_body_entered(_body: Node2D) -> void:
	get_target()

func _on_targeting_range_body_exited(_body: Node2D) -> void:
	get_target()

func get_target()->void:
	var bodies:Array[Node2D] = $TargetingRange.get_overlapping_bodies()
	tracked_enemy = get_closest_enemy(bodies)

func get_closest_enemy(group: Array)->Node2D: 
	var closestNode : Node2D = null
	var closestDistance := INF
	for node: Node2D in group:
		if not node.is_in_group("Enemy"):
			continue
			
		var distance := global_position.distance_to(node.global_position)
		if distance < closestDistance:
			closestDistance  = distance
			closestNode = node
	return closestNode
	
func load_weapon()->void:
	is_loaded = true

func fire()->void:
	get_target()
	if not is_instance_valid(tracked_enemy): return
	var aim := tracked_enemy.get_parent() as Enemy
	if aim == null or aim.is_queued_for_deletion(): return
	aim.take_damage(target_damage)
	is_loaded = false
	reload_timer.start(reload_delay)
	fire_result.emit(shot_cost)
	
