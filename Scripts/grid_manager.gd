extends Node

class_name GridManager

@export var grid_size : int = 128

var occupied_cell : Dictionary[Vector2, UnitBase]

func _ready() -> void:
	NetworkManager.grid_manager = self

func is_cell_occupied(cell : Vector2) -> bool:
	if occupied_cell.has(cell):
		return false
	return true

func add_unit(unit : UnitBase): # il faut que la position soit "snapped" a la grille
	occupied_cell[unit.global_position] = unit
	
func remove_unit(unit : UnitBase): # meme chose
	occupied_cell.erase(unit.global_position)
