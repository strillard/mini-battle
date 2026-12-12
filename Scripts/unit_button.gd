extends Button

class_name UnitButton

signal unit_selected(unit : PackedScene, sprite : SpriteFrames)

@export var unit_scene : PackedScene
@export var team_data : TeamData

var player : Player

func _ready() -> void:
	player = get_tree().get_first_node_in_group("Player")

func _on_pressed() -> void:
	unit_selected.emit(unit_scene, team_data.skins[player.team])
