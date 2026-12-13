extends Node

enum Unit_Type {NONE, ARCHER, KNIGHT}

const UNIT_SCENES: Dictionary = {
	Unit_Type.ARCHER: preload("res://Scenes/Archer.tscn"),
	Unit_Type.KNIGHT: preload("res://Scenes/Knight.tscn")
}

func get_packed_scene(unit_type : Unit_Type) -> PackedScene :
	return UNIT_SCENES.get(unit_type)
