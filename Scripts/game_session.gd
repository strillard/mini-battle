extends Node

var teams : Dictionary = {} #id joueur -> Team.id
var player_starting_gold : int = 1500

func set_teams(new_teams : Dictionary) -> void:
	teams = new_teams.duplicate()

func set_starting_gold(gold : int) -> void:
	player_starting_gold = gold
	
func get_team(player_id : int) -> Team.Id:
	return int(teams.get(player_id, Team.Id.BLUE)) as Team.Id
	
func clear() -> void:
	teams.clear()
