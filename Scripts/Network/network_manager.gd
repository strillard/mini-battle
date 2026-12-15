extends Node

var grid_manager : GridManager # mis à jour directement par le GridManager
var player : Player

@rpc("any_peer", "call_remote", "reliable")
func notify_spawn_unit(
	unit_id: int,
	unit_type: UnitData.Unit_Type,
	unit_position: Vector2,
	unit_team: Team.Id
) -> void:
	if (!grid_manager) : return
	
	var selected_unit_scene : PackedScene = UnitData.get_packed_scene(unit_type)
	var unit : UnitBase = selected_unit_scene.instantiate()
	if not unit: print("unit not created :(")
	unit.id = unit_id
	unit.global_position = unit_position
	unit.team = unit_team
	unit.is_locally_controlled = false
	get_parent().add_child(unit) # Probablement pas le bon noeud car chargé globalement, à changer
	unit.apply_team()
	grid_manager.add_unit(unit)

@rpc("any_peer", "call_remote", "reliable")
func notify_spawn_arrow(arrow_position : Vector2, arrow_team : Team.Id, arrow_move_direction : Vector2):
	var arrow : Arrow = UnitData.ARROW_SCENE.instantiate()
	arrow.move_direction = arrow_move_direction
	arrow.global_position = arrow_position
	arrow.team = arrow_team
	get_parent().add_child(arrow)

@rpc("any_peer", "call_remote", "reliable")
func notify_attack_enemy(unit_id : int, damage : int) -> void :
	var target_unit = UnitData.get_unit(unit_id)
	target_unit.take_damage(damage)
	

@rpc("any_peer", "call_remote", "reliable")
func notify_unit_death(unit_id : int) -> void :
	var unit = UnitData.get_unit(unit_id)
	if (!unit.is_locally_controlled) :
		unit.handle_death()

@rpc("any_peer", "call_remote", "reliable")
func notify_health_change(unit_id : int, new_health: float) -> void :
	var unit = UnitData.get_unit(unit_id)
	if (unit && !unit.is_locally_controlled) :
		unit.health = new_health
		unit.apply_damage_visuals()

@rpc("any_peer", "call_remote", "reliable")
func notify_state_change(unit_id : int, new_state : UnitBase.State) -> void :
	var unit = UnitData.get_unit(unit_id)
	if (unit && !unit.is_locally_controlled) :
		unit.change_state(new_state)

@rpc("any_peer", "call_remote", "unreliable_ordered")
func update_position(unit_id : int, new_position : Vector2, is_flipped : bool) -> void :
	var unit = UnitData.get_unit(unit_id)
	if (unit && !unit.is_locally_controlled) :
		unit.global_position = new_position
		unit.sprite.flip_h = is_flipped

@rpc("any_peer", "call_remote", "reliable")
func notify_ready_state(is_ready : bool) -> void :
	if player :
		player.enemy_is_ready = is_ready
		player.check_to_start_game()
