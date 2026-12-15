extends CharacterBody2D

class_name Player

signal gold_changed(gold : int)
signal ready_changed(is_ready : bool)
signal game_started()

@export var max_zoom: Vector2 = Vector2(7.0, 7.0)
@export var min_zoom: Vector2 = Vector2(1.0, 1.0)
@export var scroll_sensitivity: Vector2 = Vector2(0.2, 0.2)
@export var zoom_speed: float = 0.1

@export var movement_speed : float = 400
@export var acceleration_speed : float = 0.4
@export var stop_speed : float = 0.3

@export var is_ready : bool = false
@export var enemy_is_ready : bool = false

@onready var mouse_indicator : Sprite2D = $MouseIndicator
@onready var camera : Camera2D = $Camera
@onready var grid_manager : GridManager = get_tree().get_first_node_in_group("GridManager")
@onready var hud : HUD = get_tree().get_first_node_in_group("HUD")
@onready var tile_map : TileMapLayer = get_tree().get_first_node_in_group("TileMap")

var camera_tween: Tween = null
var default_zoom_level: Vector2 = Vector2(1.0, 1.0)
var move_input : Vector2 = Vector2(0.0, 0.0)
var selected_unit_type : UnitData.Unit_Type = UnitData.Unit_Type.NONE
var team : Team.Id = Team.Id.BLUE
var gold : int = 0

func _ready() -> void:
	team = GameSession.get_team(multiplayer.get_unique_id())
	gold = GameSession.player_starting_gold
	NetworkManager.player = self
	
func _physics_process(delta: float) -> void:
	move_input = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	# smooth movement
	if move_input.length() > 0:
		velocity = velocity.lerp(move_input * movement_speed, acceleration_speed)
	else:
		velocity = velocity.lerp(Vector2.ZERO, stop_speed)

	move_and_slide()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if mouse_indicator:
		mouse_indicator.global_position = mouse_indicator.global_position.lerp(get_mouse_snapped_position(), delta * 25.0)
	
	if Input.is_action_just_pressed("Zoom"):
		if (camera.zoom < max_zoom):
			camera_tween = camera.create_tween()
			camera_tween.tween_property(
				camera,
				"zoom",
				camera.zoom * (default_zoom_level + scroll_sensitivity),
				zoom_speed,
			) # smooth zoom transitions
			camera_tween.set_trans(Tween.TRANS_CUBIC)

	if Input.is_action_just_pressed("Unzoom"):
		if (camera.zoom > min_zoom):
			camera_tween = camera.create_tween()
			camera_tween.tween_property(
				camera,
				"zoom",
				camera.zoom * (default_zoom_level - scroll_sensitivity),
				zoom_speed,
			) # smooth zoom transitions
			camera_tween.set_trans(Tween.TRANS_CUBIC)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("Select") and get_viewport().gui_get_hovered_control() == null:
		if selected_unit_type == UnitData.Unit_Type.NONE:
			return
		var unit : UnitBase = UnitData.get_packed_scene(selected_unit_type).instantiate()
		if not can_buy_unit(unit):
			return
		var mouse_snapped_pos : Vector2 = get_mouse_snapped_position()
		if grid_manager.is_cell_occupied(mouse_snapped_pos) or not has_tile_at(mouse_snapped_pos):
			return
		
		unit.global_position = mouse_snapped_pos
		grid_manager.add_unit(unit)
		get_parent().add_child(unit)
		unit.team = team
		unit.apply_team()
		buy_unit(unit)
		
		NetworkManager.notify_spawn_unit.rpc(unit.id, selected_unit_type, mouse_snapped_pos, unit.team)
		
	if event.is_action_pressed("Unselect"):
		if grid_manager.is_cell_occupied(get_mouse_snapped_position()):
			var unit : UnitBase = grid_manager.get_unit_at_position(get_mouse_snapped_position())
			sell_unit(unit)
			grid_manager.remove_unit(unit)
			unit.queue_free()
		if hud.sprite:
			hud.sprite.queue_free()
		selected_unit_type = UnitData.Unit_Type.NONE

func has_tile_at(world_position: Vector2) -> bool:
	var cell: Vector2i = tile_map.local_to_map(tile_map.to_local(world_position))
	return tile_map.get_cell_source_id(cell) != -1

func get_mouse_snapped_position() -> Vector2:
	var mouse_position: Vector2 = camera.get_global_mouse_position()
	return mouse_position.snapped(Vector2(grid_manager.grid_size, grid_manager.grid_size))

func buy_unit(unit : UnitBase) -> void:
	gold -= unit.cost
	gold_changed.emit(gold)
	
func sell_unit(unit : UnitBase) -> void:
	gold += unit.cost
	gold_changed.emit(gold)
	
func can_buy_unit(unit : UnitBase):
	return gold >= unit.cost

func toggle_ready_state() -> void:
	is_ready = !is_ready
	NetworkManager.notify_ready_state.rpc(is_ready)
	ready_changed.emit(is_ready)
	check_to_start_game()

func check_to_start_game() -> void:
	if is_ready and enemy_is_ready :
		UnitData.enable_units()
		game_started.emit()
