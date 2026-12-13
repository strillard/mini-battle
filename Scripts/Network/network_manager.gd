extends Node

var grid_manager : GridManager # mis à jour directement par le GridManager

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
	unit.id = unit_id
	unit.global_position = unit_position
	unit.team = unit_team
	unit.apply_team()
	get_parent().add_child(unit) # Probablement pas le bon noeud car chargé globalement, à changer
	grid_manager.add_unit(unit)
