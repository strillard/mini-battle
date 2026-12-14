extends Node

var teams : Dictionary = {} #id joueur -> Team.id

func set_teams(new_teams : Dictionary) -> void:
	teams = new_teams.duplicate()
	
	
func get_team(player_id : int) -> Team.Id:
	return int(teams.get(player_id, Team.Id.BLUE)) as Team.Id
	
func clear() -> void:
	teams.clear()
