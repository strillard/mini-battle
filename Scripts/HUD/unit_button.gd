extends Button

class_name UnitButton

signal unit_selected(unit : UnitData.Unit_Type, sprite : SpriteFrames)

@export var unit_type : UnitData.Unit_Type
@export var team_data : TeamData

var player : Player

func _ready() -> void:
	player = get_tree().get_first_node_in_group("Player")
	player.game_started.connect(_on_game_started)
	
	icon = team_data.icons[player.team] 
		

func _on_pressed() -> void:
	unit_selected.emit(unit_type, team_data.skins[player.team])

func _on_game_started() -> void :
	disabled = true
