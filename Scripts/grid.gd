extends Node2D
class_name GameGrid

@export var grid_size := 50
@export var grid_offset := 0
@export var grid_color := Color.DIM_GRAY

#				   |--Can Build--|------Cannot Build---------|
enum occupant_type {EMPTY, RUBBLE, TOWER, PATH, BASE, BLOCKED}
# Blocked = Terrain, Obstacles, etc.
var occupancy: Dictionary = {}

func _ready() -> void:
	
	var rect :=RectangleShape2D.new()
	rect.size = get_viewport_rect().size
	$Area2D/CollisionShape2D.shape = rect
	$Area2D.global_position = get_viewport_rect().size / 2

func _draw()->void: 
	draw_grid()

func draw_grid()->void:
	var max_x := get_viewport_rect().size.x
	var max_y := get_viewport_rect().size.y
	for x in range(max_x):
		if x % grid_size == grid_offset:
			draw_line(Vector2(x,0),Vector2(x,max_y),grid_color)
	for y in range(max_y):
		if y % grid_size == grid_offset:
			draw_line(Vector2(0,y),Vector2(max_x,y), grid_color)

func cell_to_world(x: int, y: int)->Vector2i:
	@warning_ignore("integer_division")
	#return coordinates for the center of the grid square
	var loc :Vector2i = Vector2i((x * grid_size + (grid_size / 2)), (y * grid_size + (grid_size / 2)))
	return loc

func cell_to_world_v2i(cell : Vector2i)->Vector2i:
	return cell_to_world(cell.x, cell.y)

func world_to_cell(world: Vector2i )->Vector2i:
	@warning_ignore("integer_division")
	var loc :Vector2i = Vector2i(floori(world.x / grid_size), floori(world.y / grid_size))
	return loc

func occupy(cell: Vector2i, node: Node2D)->bool:
	if can_build(cell):
		var type: GameGrid.occupant_type = node.get_type()
		occupancy[cell] = {"type": type, "node": node}
		return true #successful occupation
	return false

func block(cell: Vector2i, type: occupant_type)->void: #admin action, there is no fail
	occupancy[cell] = {"type": type}

func can_build(cell: Vector2i)->bool:
	
	if occupancy.has(cell): #if the cell has an occupant
		if occupancy[cell]["type"] == occupant_type.RUBBLE:
			if (occupancy[cell]["node"] as Rubble).scrap_value > 0:
				return false
		elif occupancy[cell]["type"] == occupant_type.EMPTY:
			return true
		else:
			return false
	return true

func vacate(cell: Vector2i)->void:
	if not occupancy.has(cell): return
	occupancy.erase(cell)

func get_occupant(cell: Vector2i)->Building:
	if occupancy.has(cell):
		var type:occupant_type= occupancy[cell]["type"]
		if type == occupant_type.TOWER or type == occupant_type.RUBBLE:
			return occupancy[cell]["node"]
	return null

func get_type_at(cell: Vector2i)->occupant_type:
	if occupancy.has(cell):
		return occupancy[cell]["type"]
	return occupant_type.EMPTY

func register_path(path: Array[Vector2i])->void:
	for cell in path:
		block(cell, occupant_type.PATH)
