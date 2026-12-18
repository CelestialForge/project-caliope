# path.gd
extends Node2D
class_name Path

enum dir { UP, RIGHT, DOWN, LEFT}
const direction_vec : Array[Vector2] = [
	Vector2.UP,
	Vector2.RIGHT,
	Vector2.DOWN,
	Vector2.LEFT
]
var path: Array[Vector2] = []

# Data to remove for mapdata
var condensed_path: Array[Vector2i] = [
		Vector2i(dir.RIGHT	,2),
		Vector2i(dir.DOWN	,2),
		Vector2i(dir.RIGHT	,4),
		Vector2i(dir.UP		,2),
		Vector2i(dir.RIGHT	,2),
		Vector2i(dir.DOWN	,4),
		Vector2i(dir.RIGHT	,6),
	]
var world_start_point:Vector2 = Vector2(125,125)
var cell_start_point:Vector2i = Vector2i(2,2)
var path_scale:= 50

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	buildPath()
	var curve: Curve2D = Curve2D.new()
	for point: Vector2 in path:
		curve.add_point(point)
	$Path2D.curve = curve

func buildPath() -> void:
	# x = Direction
	# y = distance
	
	var start_point:Vector2 = world_start_point
	var last_point:Vector2 = start_point
	path.clear()
	path.append(start_point)
	for point: Vector2i in condensed_path:
		var direction:Vector2 = direction_vec[point.x] * path_scale * point.y
		
		last_point = last_point + direction
		path.append(last_point)
	walk_cells()

func walk_cells()->Array[Vector2i]:
	var start_point:Vector2i = cell_start_point
	var last_point:Vector2i = start_point
	var walked_path: Array[Vector2i] = []
	
	walked_path.append(start_point)
	
	for point: Vector2i in condensed_path:
		var direction:Vector2i = direction_vec[point.x] 
		for steps in range(point.y):
			last_point += direction
			walked_path.append(last_point)
	return walked_path 
