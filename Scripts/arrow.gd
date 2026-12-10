extends Area2D

class_name Arrow

@export var speed : float = 200.0
@export var owner_group : String
@export var damage : int = 10

@onready var bounce_angle : int = 70
@onready var destroy_timer : Timer = $DestroyTimer

var owner_unit : UnitBase = null

var move_direction : Vector2 

func _process(delta: float) -> void:
	translate(move_direction * speed * delta)
	
	rotation = move_direction.angle()

func _on_body_entered(body: Node2D) -> void:
	if body is UnitBase and not body == owner_unit:
		body.take_damage(damage)
		queue_free()


func _on_destroy_timer_timeout() -> void:
	queue_free()
