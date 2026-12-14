extends UnitBase

class_name Archer

#@export var arrow_scene : PackedScene = null

func _ready() -> void:
	super._ready()
	for hitbox in attack_hitboxes:
		hitbox.disabled = true

func _on_animated_sprite_2d_frame_changed() -> void:
	if state == State.ATTACKING and sprite.frame == 5:
		if not is_locally_controlled : return
		var arrow : Arrow = UnitData.ARROW_SCENE.instantiate()
		
		var move_direction : Vector2  = (target_unit.global_position - global_position).normalized()
		arrow.move_direction = move_direction
		arrow.global_position = global_position
		arrow.team = team
		get_tree().current_scene.add_child(arrow)
		
		NetworkManager.notify_spawn_arrow.rpc(global_position, team, move_direction)
