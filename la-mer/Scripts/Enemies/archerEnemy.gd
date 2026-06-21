extends CharacterBody2D

@onready var flip_pivot = $FlipAxis
@onready var anim_sprite = $FlipAxis/AnimatedSprite2D
@onready var vision_area = $FlipAxis/VisionArea
@onready var hitbox_area = $FlipAxis/HitBoxArea
@onready var hurtbox_area = $FlipAxis/HurtBoxArea
@onready var attack_hitbox = $FlipAxis/HitBoxArea/HitBoxAttack
@onready var general_hurtbox = $FlipAxis/HurtBoxArea/HurtBox
@onready var fall_area = $FlipAxis/FallArea
@onready var shoot_point = $FlipAxis/ShootPoint
@onready var health_bar = $HealthBar

const ARROW_SCENE = preload("res://Scenes/ennemies/SunkenCity/ArcherArrow.tscn")

@export var movement_speed: float = 80.0
@export var max_health: int = 3
@export var shoot_cooldown: float = 1.0
@export var invincibility_duration: float = 0.4
@export var edge_wait_duration: float = 1.0

var current_health: int
var player_in_vision: bool = false
var is_shooting: bool = false
var is_hurt: bool = false
var is_dead: bool = false
var is_invincible: bool = false
var is_waiting: bool = false
var facing_left: bool = false
var can_shoot: bool = true
var wait_timer: float = 0.0
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
var in_water: bool = false

func _ready():
	current_health = max_health
	if health_bar:
		health_bar.max_value = max_health
		health_bar.value = current_health
	attack_hitbox.set_deferred("disabled", true)
	general_hurtbox.set_deferred("disabled", false)
	anim_sprite.play("Walk")
	vision_area.body_entered.connect(_on_vision_area_body_entered)
	vision_area.body_exited.connect(_on_vision_area_body_exited)
	anim_sprite.animation_finished.connect(_on_animated_sprite_2d_animation_finished)

func _physics_process(delta):
	if in_water:
		velocity = Vector2.ZERO
		move_and_slide()
		return
	if not is_on_floor():
		velocity.y += gravity * delta
	if is_dead or is_hurt:
		velocity.x = move_toward(velocity.x, 0, movement_speed)
		move_and_slide()
		return
	if player_in_vision:
		velocity.x = move_toward(velocity.x, 0, movement_speed)
		if can_shoot and not is_shooting:
			start_shoot()
		move_and_slide()
		return
	if is_waiting:
		velocity.x = move_toward(velocity.x, 0, movement_speed)
		wait_timer -= delta
		if wait_timer <= 0:
			is_waiting = false
			flip_character()
			anim_sprite.play("Walk")
	else:
		if is_on_floor() and not fall_area.has_overlapping_bodies():
			start_edge_wait()
		elif is_on_wall():
			flip_character()
		else:
			var direction = -1.0 if facing_left else 1.0
			velocity.x = direction * movement_speed
			if anim_sprite.animation != "Walk":
				anim_sprite.play("Walk")
	move_and_slide()

func set_in_water(value: bool) -> void:
	if in_water == value:
		return
	in_water = value
	if in_water:
		velocity = Vector2.ZERO
		is_shooting = false
		attack_hitbox.set_deferred("disabled", true)
		general_hurtbox.set_deferred("disabled", false)
		anim_sprite.play("Idle")

func start_edge_wait():
	is_waiting = true
	wait_timer = edge_wait_duration
	velocity.x = 0
	anim_sprite.play("Idle")

func face_target(target_x: float):
	var direction = target_x - global_position.x
	if direction > 0 and facing_left:
		flip_character()
	elif direction < 0 and not facing_left:
		flip_character()

func flip_character():
	facing_left = not facing_left
	flip_pivot.scale.x *= -1
	vision_area.set_deferred("monitoring", false)
	fall_area.set_deferred("monitoring", false)
	vision_area.set_deferred("monitoring", true)
	fall_area.set_deferred("monitoring", true)

func start_shoot():
	is_shooting = true
	can_shoot = false
	velocity.x = 0
	anim_sprite.play("Attack")
	_start_cooldown()
	
func _start_cooldown():
	await get_tree().create_timer(shoot_cooldown).timeout
	can_shoot = true

func fire_arrow():
	var arrow = ARROW_SCENE.instantiate()
	var dir = -1.0 if facing_left else 1.0
	arrow.global_position = shoot_point.global_position
	arrow.set_direction(dir)
	get_tree().current_scene.add_child(arrow)

func take_damage(amount: int, attacker: Node2D = null):
	if is_dead or is_invincible:
		return
	if is_waiting:
		is_waiting = false
	if attacker:
		face_target(attacker.global_position.x)
	current_health -= amount
	if health_bar:
		health_bar.value = current_health
	if current_health <= 0:
		die()
	else:
		hurt()
		start_invincibility()

func start_invincibility():
	is_invincible = true
	anim_sprite.modulate.a = 0.5
	await get_tree().create_timer(invincibility_duration).timeout
	is_invincible = false
	anim_sprite.modulate.a = 1.0

func hurt():
	is_hurt = true
	is_shooting = false
	can_shoot = true
	attack_hitbox.set_deferred("disabled", true)
	general_hurtbox.set_deferred("disabled", false)
	anim_sprite.play("Hurt")

func die():
	is_dead = true
	is_shooting = false
	is_hurt = false
	is_invincible = false
	is_waiting = false
	anim_sprite.modulate.a = 1.0
	if health_bar:
		health_bar.visible = false
	attack_hitbox.set_deferred("disabled", true)
	general_hurtbox.set_deferred("disabled", true)
	vision_area.set_deferred("monitoring", false)
	fall_area.set_deferred("monitoring", false)
	anim_sprite.play("Death")

func _on_vision_area_body_entered(body):
	if body.is_in_group("Player") or body.name == "Player":
		player_in_vision = true

func _on_vision_area_body_exited(body):
	if body.is_in_group("Player") or body.name == "Player":
		player_in_vision = false
		if is_shooting:
			is_shooting = false
			anim_sprite.play("Walk")

func _on_animated_sprite_2d_animation_finished():
	if anim_sprite.animation == "Death":
		set_physics_process(false)
		return
	if anim_sprite.animation == "Hurt":
		is_hurt = false
	if anim_sprite.animation == "Attack":
		is_shooting = false
		fire_arrow()
		if not player_in_vision:
			anim_sprite.play("Walk")
