# main.gd
extends Node2D

var base_hp := 10
var spawn_timer: Timer
var score:= 0
var clicked_cell: Vector2i
var rebuild_bp: TowerData

@onready var ui_screen : MainUI = $CanvasLayer/MainUI
@onready var main_label : Label= $CanvasLayer/MainLabel
@onready var money_label : Label= $CanvasLayer/MoneyLabel
@onready var grid : GameGrid = $Grid
@onready var path : Path =$Path

@export var enemy_scene: PackedScene
@export var tower_scene: PackedScene
@export var rubble_scene: PackedScene
@export var ui_scene: PackedScene 
@export var greeting: String = "Glass Cannon - Online"
@export var money: int = 100
@export var weapon_catalog: Array[WeaponData]
@export var armor_catalog: Array[ArmorData]
#@export var logic_catalog: Array[LogicData]
var tower_catalog: Array[TowerData]
var tower_presets: Dictionary = {}


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	get_viewport().physics_object_picking_sort = true
	get_viewport().physics_object_picking_first_only = true
	print(greeting)
	output(greeting)
	update_money()
	ui_screen.close_window()
	ui_screen.button_click.connect(build_tower)
	start_game()

func update_label()->void:
	main_label.text = "Base HP: %d, Score: %d" % [base_hp, score]

func update_money()->void:
	money_label.text = "Scrap: %d" % money
	
func start_game()->void:
	grid.register_path(path.walk_cells())
	set_spawn_timer(2.0)
	create_tower_catalog()
	create_tower_presets()
	create_preset_towers()

func set_spawn_timer(spawn_delay:float)->void:
	spawn_timer = Timer.new()
	spawn_timer.autostart = true
	spawn_timer.wait_time = spawn_delay
	spawn_timer.timeout.connect(create_enemy)
	add_child(spawn_timer)

func create_tower_catalog()->void:
	tower_catalog.append(TowerData.new(weapon_catalog[0], armor_catalog[1]))
	tower_catalog.append(TowerData.new(weapon_catalog[1], armor_catalog[0]))

# used when creating towers at the beginning of the level automatically
func create_tower_presets()->void:
	tower_presets[Vector2i(5,3)] = 0
	tower_presets[Vector2i(7,3)] = 1
	print(tower_presets)

func take_damage(damage_dealt:int)-> void:
	base_hp -= damage_dealt
	update_label()
	if base_hp <= 0:
		game_over()

func create_enemy()->void:
	var enemyUnit := enemy_scene.instantiate() as Enemy
	enemyUnit.completedPath.connect(take_damage)
	enemyUnit.enemySlain.connect(add_score)
	$Path/Path2D.add_child(enemyUnit)

func build_tower(index: int)->void:
	if grid.can_build(clicked_cell) and grid.get_type_at(clicked_cell) == GameGrid.occupant_type.RUBBLE:
		grid.vacate(clicked_cell)
	print("I'mma Bild A Towah![%d]" % index)
	if index == 0 and rebuild_bp != null:
		create_tower_from_catalog(clicked_cell, rebuild_bp)
		rebuild_bp = null
	else:
		create_tower_from_catalog(clicked_cell, tower_catalog[index-1])

func create_tower_from_catalog(cell: Vector2i, blueprint: TowerData)->void:
	var location:= grid.cell_to_world_v2i(cell)
	if blueprint.get_cost() > money:
		print("Insufficient resources")
		# print to screen
		return
	if !grid.can_build(cell):
		print("Can't Build Here")
		return
	var tower:= tower_scene.instantiate() as Tower
	tower.initialize(blueprint.weapon, blueprint.armor)
	grid.occupy(cell, tower)
	print("Created Tower, " + tower.print())
	money -= tower.production_cost
	update_money()
	tower.on_destroyed.connect(tower_lost)
	add_child(tower)
	tower.global_position =location

func create_preset_towers()->void:
	for cell: Vector2i in tower_presets:
		
		var location:= grid.cell_to_world_v2i(cell)
		var tower:= tower_scene.instantiate() as Tower
			
		tower.initialize(tower_catalog[tower_presets[cell]].weapon,tower_catalog[tower_presets[cell]].armor)
		print("Created Tower, " + tower.print())
		
		if tower.production_cost > money or not grid.occupy(cell,tower):
			tower.free()
			return
		money -= tower.production_cost
		update_money()
		tower.on_destroyed.connect(tower_lost)
		add_child(tower)
		tower.global_position =location
	
func game_over() -> void: 
	spawn_timer.stop()
	close_ui()
	output("Game Over, Score: %d" % score)
	get_tree().paused = true
	
	print("GAME OVER")

func add_score(value:= 1)->void:
	score += value
	money += value * 3
	update_label()
	update_money()

func tower_lost(tower: Tower)->void:
	var cell: Vector2i =grid.world_to_cell(tower.global_position)
	grid.vacate(cell)
	var overkill:=tower.get_overkill()
	print("overkill reported %d" % overkill)
	var scrap_value := maxi(tower.production_cost - overkill, 0)
	drop_rubble(cell, tower, scrap_value)
	
func drop_rubble(cell: Vector2i, tower: Tower, scrap_value:int =0)->void:
	print("Rubble dropped: %d" % scrap_value)
	var rubble := rubble_scene.instantiate() as Rubble
	rubble.scrap_value = scrap_value
	rubble.recover_scrap.connect(recover_scrap)
	add_child(rubble)
	grid.occupy(cell, rubble)
	rubble.global_position = grid.cell_to_world_v2i(cell)
	rubble.make_blueprint(tower)

func recover_scrap(amount: int)->void:
	money += amount
	update_money()

func output(text: String)->void:
	main_label.text = text

# on grid click
func _on_area_2d_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if GameUtils.detect_click_or_touch(event):
		clicked_cell = grid.world_to_cell(event.position)
		
		#print(cell)
		var cell_occupant: Building = grid.get_occupant(clicked_cell)
		if grid.can_build(clicked_cell):
			if cell_occupant != null:
				print("opening menu with reset")
				open_ui((cell_occupant as Rubble).blueprint)
			else:
				print("opening menu")
				open_ui()
		else:
			if cell_occupant != null:
				cell_occupant.on_tap()

func open_ui(_rebuild_bp:TowerData = null)->void:
	if _rebuild_bp != null:
		print("bp not empty")
		rebuild_bp = _rebuild_bp
	#ui_screen.visible = true
	ui_screen.open_window(_rebuild_bp != null)

func close_ui()->void:
	ui_screen.visible = false
