extends CharacterBody2D

@onready var flip_pivot = $FlipPivot

@onready var anim_sprite = $FlipPivot/AnimatedSprite2D
@onready var vision_area = $FlipPivot/VisionArea
@onready var hitbox_area = $FlipPivot/HitBoxArea
@onready var hurtbox_areas = $FlipPivot/HurtBoxAreas

@onready var attack_hitbox = $FlipPivot/HitBoxArea/AttackHitbox
@onready var attack_hurtbox = $FlipPivot/HurtBoxAreas/AttackHurtbox
@onready var idle_hurtbox = $FlipPivot/HurtBoxAreas/IdleHurtbox

@onready var entity_collision = $EntityCollision
@onready var health_bar = $HealthBar

@export var max_health: int = 3
@export var attack_delay: float = 0.3
@export var invincibility_duration: float = 0.4

var current_health: int
var player_in_vision: bool = false
var is_attacking: bool = false
var is_hurt: bool = false
var is_dead: bool = false
var is_invincible: bool = false
var in_water: bool = false

var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
var facing_left: bool = false 

func _ready():
	current_health = max_health
	if health_bar:
		health_bar.max_value = max_health
		health_bar.value = current_health
	attack_hitbox.set_deferred("disabled", true)
	attack_hurtbox.set_deferred("disabled", true)
	idle_hurtbox.set_deferred("disabled", false)
	anim_sprite.play("Idle")
	vision_area.body_entered.connect(_on_vision_area_body_entered)
	vision_area.body_exited.connect(_on_vision_area_body_exited)
	anim_sprite.animation_finished.connect(_on_animated_sprite_2d_animation_finished)

func _physics_process(delta):
	if not is_on_floor():
		velocity.y += gravity * delta
	move_and_slide()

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
	await get_tree().process_frame
	vision_area.set_deferred("monitoring", true)
	
func set_in_water(value: bool):
	if in_water == value:
		return
	in_water = value
	if in_water:
		set_physics_process(false)
		vision_area.set_deferred("monitoring", false)
		idle_hurtbox.set_deferred("disabled", true)
		attack_hitbox.set_deferred("disabled", true)
		attack_hurtbox.set_deferred("disabled", true)
		velocity = Vector2.ZERO
		anim_sprite.play("Idle")
	else:
		set_physics_process(true)
		vision_area.set_deferred("monitoring", true)
		idle_hurtbox.set_deferred("disabled", false)
		check_vision_and_decide()

func take_damage(amount: int, attacker: Node2D = null):
	if is_dead or is_invincible: 
		return 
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
	is_attacking = false 
	attack_hitbox.set_deferred("disabled", true)
	attack_hurtbox.set_deferred("disabled", true)
	idle_hurtbox.set_deferred("disabled", false)
	anim_sprite.play("Hurt")

func die():
	is_dead = true
	is_attacking = false
	is_hurt = false
	is_invincible = false
	anim_sprite.modulate.a = 1.0
	if health_bar:
		health_bar.visible = false
	attack_hitbox.set_deferred("disabled", true)
	attack_hurtbox.set_deferred("disabled", true)
	idle_hurtbox.set_deferred("disabled", true)
	vision_area.set_deferred("monitoring", false)
	anim_sprite.play("Death")

func _on_vision_area_body_entered(body):
	if body.is_in_group("Player") or body.name == "Player":
		player_in_vision = true
		if not is_attacking and not is_hurt and not is_dead:
			prepare_attack()

func _on_vision_area_body_exited(body):
	if body.is_in_group("Player") or body.name == "Player":
		player_in_vision = false

func prepare_attack():
	if is_dead or is_hurt or is_attacking:
		return
	is_attacking = true
	await get_tree().create_timer(attack_delay).timeout
	if is_dead or is_hurt:
		is_attacking = false
		return
	execute_attack()

func execute_attack():
	idle_hurtbox.set_deferred("disabled", true)
	attack_hurtbox.set_deferred("disabled", false)
	attack_hitbox.set_deferred("disabled", false)
	anim_sprite.play("Attack")

func _on_animated_sprite_2d_animation_finished():
	if anim_sprite.animation == "Death":
		set_physics_process(false)
		return
	if anim_sprite.animation == "Hurt":
		is_hurt = false
		check_vision_and_decide()
		return
	if anim_sprite.animation == "Attack":
		attack_hitbox.set_deferred("disabled", true)
		attack_hurtbox.set_deferred("disabled", true)
		idle_hurtbox.set_deferred("disabled", false)
		is_attacking = false
		if not is_dead and not is_hurt:
			check_vision_and_decide()

func check_vision_and_decide():
	player_in_vision = false
	for body in vision_area.get_overlapping_bodies():
		if body.is_in_group("Player") or body.name == "Player":
			player_in_vision = true
			break
	if player_in_vision:
		prepare_attack()
	else:
		anim_sprite.play("Idle")
