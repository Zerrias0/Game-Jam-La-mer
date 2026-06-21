extends CharacterBody2D
class_name Player
signal enter_water
signal exit_water
signal enter_door
signal exit_door
signal attack
signal dead

@export var land_speed = 300.0
@export var land_jump_vel = -600.0
# WATER
@export var water_speed = 200.0
@export var water_jump_vel = -1000.0
@export var water_gravity = 300.0
var in_water : bool = false
var in_door : bool = false

const MAX_HEALTH = 100
var health = MAX_HEALTH
var is_attacking : bool = false
var is_dead : bool = false

func set_health_bar():
	$HealthBar.value = health
	if (health <= 0 && !is_dead):
		is_dead = true
		emit_signal("dead")

func handle_jump():
	if Input.is_action_just_pressed("up") and is_on_floor():
		if (in_water):
			velocity.y = water_jump_vel
		else:
			velocity.y = land_jump_vel

# Handle movement according to land or water state
func handle_movement(delta: float):
	# Get the input direction and handle the movement/deceleration.
	var direction := Input.get_axis("left", "right")
	if direction:
		if in_water:
			velocity.x = direction * water_speed
		else:
			velocity.x = direction * land_speed
	else:
		if in_water:
			velocity.x = move_toward(velocity.x, 0, water_speed)
		else:
			velocity.x = move_toward(velocity.x, 0, land_speed)

func set_in_water(value: bool):
	if in_water == value:
		return
	in_water = value
	if in_water:
		set_collision_mask_value(2, false)
		set_collision_mask_value(3, true)
		emit_signal("enter_water")
	else:
		set_collision_mask_value(2, true)
		set_collision_mask_value(3, false)
		emit_signal("exit_water")

func set_in_door(value: bool):
	if in_door == value:
		return
	in_door = value
	if in_door:
		emit_signal("enter_door")
	else:
		emit_signal("exit_door")


func handle_attack(delta: float):
	if Input.is_action_just_pressed("attack") && !is_attacking:
		health -= 50
		is_attacking = true     
		emit_signal("attack")

func _ready() -> void:
	$HealthBar.value = MAX_HEALTH
	set_collision_mask_value(2, true)
	set_collision_mask_value(3, false)

func _process(delta: float) -> void:
	if (is_dead):
		return
	handle_attack(delta)
	set_health_bar()

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		if in_water:
			velocity.y += water_gravity * delta
		else:
			velocity += get_gravity() * delta

	if (is_dead):
		move_and_slide()
		return
	if Input.is_action_just_pressed("interact") && in_door:
		get_tree().change_scene_to_file("res://Scenes/level_selection.tscn")
	handle_jump()
	handle_movement(delta)
	move_and_slide()


func _on_attack_finished_attack() -> void:
	is_attacking = false
	pass # Replace with function body.
