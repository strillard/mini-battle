extends CharacterBody2D

class_name UnitBase

signal unit_died

enum State {IDLE, ATTACKING, RUNNING}

@export var id : int = randi()
@export var cost : int = 100
@export var max_health : float = 100.0
@export var speed : float = 50.0
@export var damage : float = 10.0
@export var attack_cooldown : float = 1.0
@export var spawn_frames : SpriteFrames
@export var data : TeamData 
@export var team : Team.Id = Team.Id.BLUE
@export var enabled = false
@export var is_locally_controlled = true

@onready var sprite : AnimatedSprite2D = $AnimatedSprite2D
@onready var attack_hitboxes : Array[CollisionShape2D] = [$AttackHitboxArea/AttackHitbox, $AttackHitboxArea/AttackHitbox2, $AttackHitboxArea/AttackHitbox3]
@onready var attack_hitbox_area : Area2D = $AttackHitboxArea
@onready var attack_detection_area : Area2D = $AttackDetectionArea
@onready var health_bar : ProgressBar = $HealthBar
@onready var animation_player : AnimationPlayer = $AnimationPlayer

@onready var health : float = max_health

var state : State = State.IDLE
var target_unit : UnitBase = null

func _ready() -> void:
	while (is_locally_controlled && UnitData.active_units.has(id)) :
		id = randi()
	UnitData.active_units.set(id, self)
	
	health_bar.value = 100.0
	
	apply_team()
	spawn_fx()

func _physics_process(delta: float) -> void:
	update_animations()
	if not is_locally_controlled: return
	
	if not target_unit:
		target_unit = get_closest_unit()
		
		if attack_detection_area.get_overlapping_bodies().has(target_unit):
			attack()
		
	if target_unit and enabled:
		var target_pos : Vector2 = target_unit.global_position
		var direction : Vector2 = (target_pos - global_position).normalized()
		var dx : float = target_unit.global_position.x - global_position.x
		
		if dx > 1.0:
			sprite.flip_h = false
			attack_hitbox_area.scale.x = 1.0
		elif dx < -1.0:
			attack_hitbox_area.scale.x = -1.0
			sprite.flip_h = true
			
		if state != State.ATTACKING:
			change_state(State.RUNNING)
			velocity = direction * speed
			move_and_slide()
			
		if Engine.get_physics_frames() % 3 == 0:
			NetworkManager.update_position.rpc(id, global_position, sprite.flip_h)
			
	elif (state != State.IDLE):
		change_state(State.IDLE)
	
	if velocity.length_squared() >= 0.1 and state == State.RUNNING:
		change_state(State.RUNNING)
		return
	if state == State.ATTACKING:
		return
	else:
		if (state != State.IDLE):
			change_state(State.IDLE)
		return

func update_animations() -> void:
	match state:
		State.RUNNING:
			sprite.play("run")
		State.ATTACKING:
			sprite.play("attack")
		State.IDLE:
			sprite.play("idle")

func apply_team() -> void:
	sprite.sprite_frames = data.skins[team]

func take_damage(_damage : float) -> void:
	if (!is_locally_controlled) : return
	health -= _damage
	
	apply_damage_visuals()
	NetworkManager.notify_health_change.rpc(id, health)
	
	if health <= 0:
		handle_death()

func apply_damage_visuals() -> void :
	var new_health : float = health * 100.0 / max_health / 100.0
	
	var tween = create_tween()
	tween.tween_property($HealthBar, "value", new_health, 0.15).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	
	animation_player.stop(false)
	animation_player.play("damage_flash")

func handle_death() -> void:
	if (is_locally_controlled) :
		NetworkManager.notify_unit_death.rpc(id)
	UnitData.active_units.erase(id)
	unit_died.emit()
	death_fx()
	queue_free()
	
func change_state(new_state: State) -> void :
	state = new_state
	if is_locally_controlled :
		NetworkManager.notify_state_change.rpc(id, new_state)

func attack() -> void:
	change_state(State.ATTACKING)

# detection d'un ennemi dans la zone d'attaque
func _on_area_2d_body_entered(body: Node2D) -> void:
	if body == self or body.team == team:
		return
	attack()
	
# c'est pas tres beau mais ca marche :)
func get_closest_unit() -> UnitBase:
	var units : Array[Node] = get_tree().get_nodes_in_group("Unit")
	if units.is_empty():
		return null
	var units2 : Array[Node]
	for unit in units:
		if unit != self and unit.team != team:
			units2.append(unit)
	
	if units2.is_empty():
		return null
	units = units2
	
	var closest_unit : UnitBase = units.get(0)
	var closest_unit_dist : float = closest_unit.global_position.distance_to(global_position)
	for unit in units:
		if unit.global_position.distance_to(global_position) < closest_unit_dist:
			if closest_unit.team != unit.team:
				closest_unit = unit
				closest_unit_dist = closest_unit.global_position.distance_to(global_position)
				
	return closest_unit if closest_unit.team != team else null

# detection ennemi dans la hitbox d'attaque 
func _on_attack_hitbox_body_entered(body: Node2D) -> void:
	if body is UnitBase and body.team != team:
		NetworkManager.notify_attack_enemy.rpc(body.id, damage)


func _on_animated_sprite_2d_frame_changed() -> void:
	if state == State.ATTACKING and sprite.frame == 2 and is_locally_controlled:
		for hitbox in attack_hitboxes:
			hitbox.disabled = false
	else:
		for hitbox in attack_hitboxes:
			hitbox.disabled = true


func _on_area_2d_body_exited(body: Node2D) -> void:
	if body == target_unit:
		target_unit = null
	change_state(State.IDLE)
	
func spawn_fx() -> void:
	var spawn_sprite_fx : AnimatedSprite2D = AnimatedSprite2D.new()
	spawn_sprite_fx.scale = Vector2(2.0, 2.0)
	spawn_sprite_fx.sprite_frames = spawn_frames
	spawn_sprite_fx.global_position = global_position
	get_tree().current_scene.add_child.call_deferred(spawn_sprite_fx)
	spawn_sprite_fx.play("spawn")
	spawn_sprite_fx.animation_finished.connect(spawn_sprite_fx.queue_free)
	
func death_fx() -> void:
	var death_sprite_fx : AnimatedSprite2D = AnimatedSprite2D.new()
	death_sprite_fx.scale = Vector2(1.0, 1.0)
	death_sprite_fx.sprite_frames = spawn_frames
	death_sprite_fx.global_position = global_position
	get_tree().current_scene.add_child(death_sprite_fx)
	death_sprite_fx.play("death")
	death_sprite_fx.animation_finished.connect(death_sprite_fx.queue_free)
