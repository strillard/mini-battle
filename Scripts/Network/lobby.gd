extends Node2D

@export var game_scene : String = "res://Scenes/main.tscn"
@export var default_server_url : String = "ws://127.0.0.1:9080"
@export var min_players : int = 2

var peers_state : Dictionary = {}  # id (int) -> connexion P2P prête (bool)
var in_lobby : bool = false
var leaving : bool = false
var starting : bool = false

var require_two_teams : bool = false
var current_team : int = 0
var player_teams : Dictionary = {}

@onready var url_edit : LineEdit = $CanvasLayer/ConnexionBox/IpLineEdit
@onready var code_edit : LineEdit = $CanvasLayer/ConnexionBox/LobbyCodeLineEdit
@onready var host_button : Button = $CanvasLayer/ConnexionBox/LobbyCreationButton
@onready var join_button : Button = $CanvasLayer/ConnexionBox/JoinLobbyButton
@onready var lobby_code_edit : LineEdit = $CanvasLayer/LobbyBox/CodeHBox/CodeLineEdit
@onready var copy_button : Button = $CanvasLayer/LobbyBox/CodeHBox/CopyCodeButton
@onready var player_list : ItemList = $CanvasLayer/LobbyBox/PlayerList
@onready var team_select_button : OptionButton = $CanvasLayer/LobbyBox/TeamSelectButton
@onready var gold_spin_box : SpinBox = $CanvasLayer/LobbyBox/GoldHBox/GoldSpinBox
@onready var start_button : Button = $CanvasLayer/LobbyBox/StartButton
@onready var leave_button : Button = $CanvasLayer/LobbyBox/LeaveButton
@onready var status_label : Label = $CanvasLayer/StatusLabel
@onready var connect_box : VBoxContainer = $CanvasLayer/ConnexionBox
@onready var lobby_box : VBoxContainer = $CanvasLayer/LobbyBox

func _ready() -> void:
	host_button.pressed.connect(_on_host_pressed)
	code_edit.text_submitted.connect(func(_t: String) -> void: _on_join_pressed())
	join_button.pressed.connect(_on_join_pressed)
	copy_button.pressed.connect(func() -> void: DisplayServer.clipboard_set(lobby_code_edit.text))
	start_button.pressed.connect(_on_start_pressed)
	leave_button.pressed.connect(_on_leave_pressed)
	team_select_button.item_selected.connect(_on_team_select_button_item_selected)
	gold_spin_box.value_changed.connect(_on_gold_spin_box_value_changed)
	
	for team_id in Team.Id:
		team_select_button.add_item(str(team_id))
	_on_team_select_button_item_selected(0)
	
	MultiplayerClient.connected.connect(_on_connected)
	MultiplayerClient.lobby_joined.connect(_on_lobby_joined)
	MultiplayerClient.disconnected.connect(_on_disconnected)
	MultiplayerClient.peer_connected.connect(_on_signaling_peer_connected)
	MultiplayerClient.peer_disconnected.connect(_on_peer_gone)
	multiplayer.peer_connected.connect(_on_peer_ready)
	multiplayer.peer_disconnected.connect(_on_peer_gone)

	_show_connect_screen("")

func _show_connect_screen(message: String) -> void:
	in_lobby = false
	starting = false
	peers_state.clear()
	connect_box.show()
	lobby_box.hide()
	host_button.disabled = false
	join_button.disabled = false
	status_label.text = message

func _show_lobby_screen() -> void:
	connect_box.hide()
	lobby_box.show()
	_refresh_players()

func _on_host_pressed() -> void:
	_connect("")

func _on_join_pressed() -> void:
	var code := code_edit.text.strip_edges()
	if code.is_empty():
		status_label.text = "Enter lobby code"
		return
	_connect(code)

func _connect(lobby_code: String) -> void:
	var url := url_edit.text.strip_edges()
	if url.is_empty():
		status_label.text = "Enter server adress"
		return
	host_button.disabled = true
	join_button.disabled = true
	status_label.text = "Connecting to server..."
	peers_state.clear()
	MultiplayerClient.start(url, lobby_code, true)

func _on_leave_pressed() -> void:
	leaving = MultiplayerClient.ws.get_ready_state() == WebSocketPeer.STATE_OPEN
	MultiplayerClient.stop()
	_show_connect_screen("Lobby leaved")

func _on_start_pressed() -> void:
	if multiplayer.get_unique_id() != 1 or starting:
		return
	starting = true
	start_button.disabled = true
	MultiplayerClient.seal_lobby()  # plus personne ne peut rejoindre
	_load_game.rpc(player_teams.duplicate())

# peer 1 == créateur du lobby
# lui seulement peut lancer la partie 
@rpc("authority", "call_local", "reliable")
func _load_game(final_teams : Dictionary) -> void:
	GameSession.set_teams(final_teams)
	get_tree().change_scene_to_file(game_scene)

func _on_connected(_id: int, _use_mesh: bool) -> void:
	status_label.text = "Connected to server, joining lobby ..."

func _on_lobby_joined(lobby_code: String) -> void:
	in_lobby = true
	lobby_code_edit.text = lobby_code
	status_label.text = ""
	_show_lobby_screen()

func _on_signaling_peer_connected(id: int) -> void:
	peers_state[id] = false  # connu, mais la connexion P2P n'est pas encore prête
	_refresh_players()

func _on_disconnected() -> void:
	if leaving:
		leaving = false
		return
	if starting or MultiplayerClient.sealed:
		return  # fermeture normale de la signalisation après le seal
	if in_lobby:
		var am_host := multiplayer.get_unique_id() == 1
		_show_connect_screen("Connexion lost" if am_host else "Host has left the game or the game is currently over")
	else:
		_show_connect_screen("Error when joining lobby")

func _on_peer_ready(id: int) -> void:
	peers_state[id] = true
	_refresh_players()

func _on_peer_gone(id: int) -> void:
	peers_state.erase(id)
	_refresh_players()

func _player_label(id: int, is_ready: bool, is_me: bool = false) -> String:
	var text := "Player %d" % id
	if id == 1:
		text += " (Host)"
	if is_me:
		text += " (You)"
	elif not is_ready:
		text += " - connecting..."
	if player_teams.has(id):
		text += " - " + str(Team.Id.find_key(player_teams[id])).capitalize()
	return text

func _refresh_players() -> void:
	if not in_lobby:
		return

	var my_id := multiplayer.get_unique_id()
	player_list.clear()
	player_list.add_item(_player_label(my_id, true, true))

	var ids : Array = peers_state.keys()
	ids.sort()
	var all_ready := true
	for id : int in ids:
		var is_ready : bool = peers_state[id]
		player_list.add_item(_player_label(id, is_ready))
		if not is_ready:
			all_ready = false

	var is_host := my_id == 1
	var enough_players := ids.size() + 1 >= min_players

	start_button.visible = is_host
	start_button.disabled = starting or not (all_ready and enough_players)

	if is_host:
		if not enough_players:
			status_label.text = "Not enough players (min %d)..." % min_players
		elif not all_ready:
			status_label.text = "Connecting..."
		elif not _teams_ok():
			status_label.text = "Players need to be in 2 different teams"
		else:
			status_label.text = "All players are ready"
	else:
		status_label.text = "Waiting for host to start the game..."

func _on_team_select_button_item_selected(index : int) -> void:
	if starting:
		return
	current_team = team_select_button.get_item_id(index)
	player_teams[multiplayer.get_unique_id()] = current_team
	_set_team.rpc(current_team)
	_refresh_players()
 
@rpc("any_peer", "call_remote", "reliable")
func _set_team(team_id: int) -> void:
	if not Team.Id.values().has(team_id):
		return  # valeur invalide : ignorée
	var sender := multiplayer.get_remote_sender_id()
	player_teams[sender] = team_id
	_refresh_players()
 
func _teams_ok() -> bool:
	if not require_two_teams:
		return true
	var distinct : Dictionary = {}
	for t in player_teams.values():
		distinct[t] = true
	return distinct.size() >= 2
	
func _on_gold_spin_box_value_changed(value : float) -> void:
	GameSession.set_starting_gold(int(value))
	
