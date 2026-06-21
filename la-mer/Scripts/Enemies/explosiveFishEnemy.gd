extends CharacterBody2D

@onready var anim_sprite = $AnimatedSprite2D
@onready var vision_area = $VisionArea
@onready var hitbox_area = $HitBoxArea
@onready var hitbox_range = $HitBoxRangeArea/HitboxRange
@onready var health_bar = $HealthBar

@export var movement_speed: float = 120.0  
@export var max_health: int = 1
@export var explosion_delay: float = 0.5 
@export var slow_gravity_modifier: float = 0.2 

var current_health: int
var player_target: Node2D = null
var is_attacking: bool = false
var is_dead: bool = false
var is_falling_dead: bool = false
var in_water: bool = false

var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")

func _ready():
	current_health = max_health
	if health_bar:
		health_bar.max_value = max_health
		health_bar.value = current_health
	hitbox_range.set_deferred("disabled", true) 
	anim_sprite.play("Idle") 
	vision_area.body_entered.connect(_on_vision_area_body_entered)
	vision_area.body_exited.connect(_on_vision_box_body_exited)
	hitbox_area.body_entered.connect(_on_hitbox_area_body_entered)
	anim_sprite.animation_finished.connect(_on_animated_sprite_2d_animation_finished)

func _physics_process(delta):
	if is_falling_dead or not in_water or is_dead:
		velocity.x = move_toward(velocity.x, 0, movement_speed)
		if not is_on_floor():
			velocity.y += (gravity * slow_gravity_modifier) * delta 
		else:
			velocity.y = 0 
		move_and_slide()
		return
	if is_attacking:
		velocity = Vector2.ZERO
		return
	if player_target != null:
		var direction = (player_target.global_position - global_position).normalized()
		velocity = direction * movement_speed
		if velocity.x > 0:
			anim_sprite.flip_h = false  
		elif velocity.x < 0:
			anim_sprite.flip_h = true
	else:
		velocity = Vector2.ZERO
		if anim_sprite.animation != "Idle":
			anim_sprite.play("Idle")
	move_and_slide()

func set_in_water(value: bool):
	if in_water == value:
		return
	in_water = value
	if not in_water:
		player_target = null
		if health_bar:
			health_bar.visible = false
		vision_area.set_deferred("monitoring", false)
		hitbox_area.set_deferred("monitoring", false)
		hitbox_range.set_deferred("disabled", true)
		is_attacking = false
		anim_sprite.play("Death")
	else:
		if not is_dead and current_health > 0:
			if health_bar:
				health_bar.visible = true
			vision_area.set_deferred("monitoring", true)
			hitbox_area.set_deferred("monitoring", true)
			anim_sprite.play("Idle")

func take_damage(amount: int, attacker: Node2D = null):
	if is_dead: 
		return 
	current_health -= amount
	if health_bar:
		health_bar.value = current_health
	if current_health <= 0:
		die()

func die():
	is_dead = true
	player_target = null
	if health_bar:
		health_bar.visible = false
	vision_area.set_deferred("monitoring", false)
	hitbox_area.set_deferred("monitoring", false)
	velocity = Vector2.ZERO 
	anim_sprite.play("Death") 

func _on_vision_area_body_entered(body):
	if not in_water or is_dead: return
	if body.is_in_group("Player") or body.name == "Player":
		player_target = body

func _on_vision_box_body_exited(body):
	if body == player_target:
		player_target = null 

func _on_hitbox_area_body_entered(body):
	if not in_water or is_dead: return
	if (body.is_in_group("Player") or body.name == "Player") and not is_attacking:
		prepare_explosion()

func prepare_explosion():
	is_attacking = true
	velocity = Vector2.ZERO
	await get_tree().create_timer(explosion_delay).timeout
	if not is_dead and in_water:
		execute_explosion()
	else:
		is_attacking = false

func execute_explosion():
	hitbox_range.set_deferred("disabled", false)
	anim_sprite.play("Attack") 

func _on_animated_sprite_2d_animation_finished():
	if anim_sprite.animation == "Attack":
		hitbox_range.set_deferred("disabled", true)
		queue_free()
	if anim_sprite.animation == "Death" and (is_dead or not in_water):
		is_falling_dead = true
