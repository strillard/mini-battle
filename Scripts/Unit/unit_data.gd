extends Node

enum Unit_Type {NONE, ARCHER, KNIGHT}

const UNIT_SCENES: Dictionary = {
	Unit_Type.ARCHER: preload("res://Scenes/Archer.tscn"),
	Unit_Type.KNIGHT: preload("res://Scenes/Knight.tscn")
}


@onready var ARROW_SCENE : PackedScene = load("res://Scenes/Arrow.tscn")

var active_units: Dictionary[int, UnitBase]

func get_packed_scene(unit_type : Unit_Type) -> PackedScene :
	return UNIT_SCENES.get(unit_type)

func get_unit(id: int) -> UnitBase :
	return active_units.get(id)

func enable_units() -> void :
	for unit in active_units.values() :
		unit.enabled = true
