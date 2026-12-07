extends CharacterBody2D

class_name UnitBase

signal unit_died

@export var cost : int = 100
@export var max_health : float = 100.0
@export var speed : float = 20.0
@export var damage : float = 10.0

@onready var sprite : AnimatedSprite2D = $AnimatedSprite2D

var health : float = max_health

func _ready() -> void:
	sprite.play("default")
	

func _physics_process(delta: float) -> void:
	if velocity.x >= 0:
		sprite.flip_h = false
	else:
		sprite.flip_h = true

func take_damage(damage : float) -> void:
	health -= damage
	
	if health <= 0:
		handle_death()
	
func handle_death() -> void:
	unit_died.emit()
	queue_free()
