extends Button

class_name ReadyButton

var player : Player

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	player = get_tree().get_first_node_in_group("Player")
	player.ready_changed.connect(_on_ready_state_changed)
	player.game_started.connect(_on_game_started)
	text = "Prêt !"

func _on_pressed() -> void:
	player.toggle_ready_state()
	
func _on_ready_state_changed(is_ready : bool) -> void:
	text = "Prêt !" if (!is_ready) else "Attendez !"

func _on_game_started() -> void :
	disabled = true
