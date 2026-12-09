extends CanvasLayer

@onready var gold_value_label : Label = $GoldValueLabel

var player : Player = null

func _ready() -> void:
	player = get_tree().get_first_node_in_group("Player")
	player.gold_changed.connect(update_gold)
	
	update_gold(player.gold)

func update_gold(gold : int):
	gold_value_label.text = str(gold)
