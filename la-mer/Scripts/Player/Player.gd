extends CharacterBody2D
class_name Player
signal enter_water
signal exit_water
signal attack

@export var water_zone : Area2D
# LAND
@export var land_speed = 300.0
@export var land_jump_vel = -400.0
# WATER
@export var water_speed = 200.0
@export var water_jump_vel = -600.0
@export var water_gravity = 400.0
var in_water : bool = false
var is_attacking : bool = false

func handle_jump():
	if Input.is_action_just_pressed("up") and is_on_floor():
		if (in_water):
			velocity.y = water_jump_vel
		else:
			velocity.y = land_jump_vel

func water_transition():
	if (in_water):
		if (!water_zone.overlaps_body($".")):
			in_water = false
			emit_signal("exit_water")
	else:
		if (water_zone.overlaps_body($".")):
			in_water = true
			velocity.y *= 0.05
			emit_signal("enter_water")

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

func handle_attack(delta: float):
	if Input.is_action_just_pressed("attack") && !is_attacking:
		is_attacking = true     
		emit_signal("attack")

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		if in_water:
			velocity.y += water_gravity * delta
		else:
			velocity += get_gravity() * delta

	handle_attack(delta)
	handle_jump()
	handle_movement(delta)
	water_transition()
	move_and_slide()


func _on_attack_finished_attack() -> void:
	is_attacking = false
	pass # Replace with function body.
