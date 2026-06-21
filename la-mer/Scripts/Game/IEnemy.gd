extends CharacterBody2D
class_name IEnemy

signal died(enemy)


@export var max_health : int = 60
@export var move_speed : float = 50.0
@export var attack_damage : int = 10
@export var attack_cooldown : float = 1.0

@export var detect_zone : Area2D
@export var attack_zone : Area2D
@export var hit_box : Area2D

@export var health_bar : ProgressBar
@export var animator : AnimatedSprite2D


var player_chase = false
var in_water = false
var health : int
var player : Player = null
var player_detected := false
var can_attack := true
var is_attacking := false
var player_in_attack_range = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	health = max_health
	var fill_style = StyleBoxFlat.new()
	fill_style.bg_color = Color.RED
	$HealthBar.add_theme_stylebox_override("fill", fill_style)

	if health_bar:
		health_bar.max_value = max_health
		health_bar.value = health

	if detect_zone:
		detect_zone.body_entered.connect(_on_detect_zone_body_entered)
		detect_zone.body_exited.connect(_on_detect_zone_body_exited)

	if attack_zone:
		attack_zone.body_entered.connect(_on_attack_zone_body_entered)
		attack_zone.body_exited.connect(_on_attack_zone_body_exited)
	
	if hit_box:
		hit_box.set_meta("enemy", self)

func set_in_water(value: bool):
	if in_water == value:
		return
	in_water = value
	if in_water:
		emit_signal("enter_water")
	else:
		emit_signal("exit_water")

func take_damage(amount : int) -> void:
	print("Enemy took damage:", amount)
	health -= amount
	if health_bar:
		health_bar.value = health
	animator.play("take_damage")
	if health <= 0:
		die()

func die() -> void:
	animator.play("death")
	set_physics_process(false)
	if detect_zone:
		detect_zone.monitoring = false
	if attack_zone:
		attack_zone.monitoring = false
	emit_signal("died", self)
	await animator.animation_finished
	queue_free()

func attack() -> void:
	if not player:
		return
	if not can_attack:
		return
	is_attacking = true
	can_attack = false
	player.take_damage(attack_damage)
	animator.play("attack")
	await animator.animation_finished
	is_attacking = false
	await get_tree().create_timer(attack_cooldown).timeout
	can_attack = true

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	if is_attacking:
		velocity = Vector2.ZERO
		move_and_slide()
		return
	if player_in_attack_range:
		attack()
		return
	if player_detected and player:
		var direction = (player.global_position - global_position).normalized()

		velocity = direction * move_speed
		update_facing()
		move_and_slide()

		animator.play("walk")
	else:
		velocity = Vector2.ZERO
		animator.play("idle")

func update_facing():
	if velocity.x > 0:
		animator.flip_h = false
	elif velocity.x < 0:
		animator.flip_h = true

func _on_attack_zone_body_entered(body):
	if body is Player:
		player_in_attack_range = true

func _on_attack_zone_body_exited(body):
	if body is Player:
		player_in_attack_range = false

func _on_detect_zone_body_entered(body):
	if body is Player:
		player = body
		player_detected = true

func _on_detect_zone_body_exited(body):
	if body == player:
		player = null
		player_detected = false
