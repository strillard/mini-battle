extends CharacterBody2D

class_name UnitBase

signal unit_died

@export var cost : int = 100
@export var max_health : float = 100.0
@export var speed : float = 50.0
@export var damage : float = 10.0
@export var attack_cooldown : float = 1.0

@onready var sprite : AnimatedSprite2D = $AnimatedSprite2D
@onready var attack_hitbox : CollisionShape2D = $AttackHitboxArea/AttackHitbox
@onready var attack_hitbox_area : Area2D = $AttackHitboxArea
@onready var health_bar : ProgressBar = $HealthBar
@onready var animation_player : AnimationPlayer = $AnimationPlayer

@onready var health : float = max_health
var target_pos : Vector2 = Vector2(0, 0)
var is_attacking : bool = false

func _ready() -> void:
	health_bar.value = 100.0

func _physics_process(delta: float) -> void:
	var target_unit : UnitBase = get_closest_unit()
	if target_unit:
		target_pos = target_unit.global_position
		var direction : Vector2 = (target_pos - global_position).normalized()
		var dx : float = target_unit.global_position.x - global_position.x

		if dx > 1.0:
			sprite.flip_h = false
			attack_hitbox_area.scale.x = 1.0
		elif dx < -1.0:
			attack_hitbox_area.scale.x = -1.0
			sprite.flip_h = true
			
		if not is_attacking:
			velocity = direction * speed
			move_and_slide()
	else:
		is_attacking = false
	
	if velocity.length_squared() >= 0.1 and not is_attacking:
		sprite.play("run")
		return
	if is_attacking:
		sprite.play("attack")
		return
	else:
		sprite.play("idle")
		return
		

func take_damage(_damage : float) -> void:
	health -= _damage
	
	health_bar.value = health * 100.0 / max_health / 100.0
	
	animation_player.play("damage_flash")
	
	if health <= 0:
		handle_death()
	
func handle_death() -> void:
	unit_died.emit()
	queue_free()

func attack() -> void:
	is_attacking = true

# detection d'un ennemi dans la zone d'attaque
func _on_area_2d_body_entered(body: Node2D) -> void:
	if body == self:
		return
	attack()
	
# c'est pas tres beau mais ca marche :)
func get_closest_unit() -> UnitBase:
	var units : Array[Node] = get_tree().get_nodes_in_group("Unit")
	if units.is_empty():
		return null
	var units2 : Array[Node]
	for unit in units:
		if unit != self:
			units2.append(unit)
	
	if units2.is_empty():
		return null
	units = units2
	
	var closest_unit : UnitBase = units.get(0)
	var closest_unit_dist : float = closest_unit.global_position.distance_to(global_position)
	for unit in units:
		if unit.global_position.distance_to(global_position) < closest_unit_dist:
			closest_unit = unit
			closest_unit_dist = closest_unit.global_position.distance_to(global_position)
		
	return closest_unit

# detection ennemi dans la hitbox d'attaque 
func _on_attack_hitbox_body_entered(body: Node2D) -> void:
	if body is UnitBase and body != self:
		body.take_damage(damage)


func _on_animated_sprite_2d_frame_changed() -> void:
	if is_attacking and sprite.frame == 3:
		attack_hitbox.disabled = false
	else:
		attack_hitbox.disabled = true
