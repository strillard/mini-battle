extends CanvasLayer

class_name HUD

@onready var gold_value_label : Label = $GoldHBox/GoldValueLabel
@onready var animation_player : AnimationPlayer = $AnimationPlayer

var player : Player = null
var sprite : AnimatedSprite2D # preview sur la map

func _ready() -> void:
	player = get_tree().get_first_node_in_group("Player")
	player.gold_changed.connect(update_gold)
	player.game_started.connect(_on_game_started)
	
	for child in get_tree().get_nodes_in_group("UnitButton"):
		if child is UnitButton:
			child.unit_selected.connect(update_selected_unit)
	
	update_gold(player.gold)
	
func _process(delta: float) -> void:
	if sprite:
		sprite.global_position = player.get_mouse_snapped_position()

func update_gold(gold : int):
	animation_player.play("gold_changed")
	gold_value_label.text = str(gold)

func update_selected_unit(unit : UnitData.Unit_Type, sprite_frames : SpriteFrames):
	player.selected_unit_type = unit
	if sprite:
		sprite.queue_free()
	sprite = AnimatedSprite2D.new()
	sprite.sprite_frames = sprite_frames
	sprite.play("idle")
	get_parent().add_child(sprite)
	
func _on_game_started() -> void:
	update_selected_unit(UnitData.Unit_Type.NONE, null)
	
