extends UnitBase

class_name Archer

@export var arrow_scene : PackedScene = null

func _ready() -> void:
	super._ready()
	

func _on_archer_sprite_frame_changed() -> void:
	if state == State.ATTACKING and sprite.frame == 5:
		var arrow : Arrow = arrow_scene.instantiate()
		arrow.move_direction = (target_unit.global_position - global_position).normalized()
		arrow.global_position = global_position
		arrow.owner_unit = self
		get_tree().current_scene.add_child(arrow)
