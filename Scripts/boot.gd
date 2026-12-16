extends Node

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if "--server" in args:
		get_tree().change_scene_to_file.call_deferred("res://Scenes/signaling_server.tscn")
	else:
		get_tree().change_scene_to_file.call_deferred("res://Scenes/lobby.tscn")
