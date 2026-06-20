extends Node2D

@export var controller : Player
@export var animated_sprite : AnimatedSprite2D

var is_attacking : bool = false

func _process(_delta):
	if controller.get_real_velocity().x > 0:
		animated_sprite.flip_h = true
	elif controller.get_real_velocity().x < 0 :
		animated_sprite.flip_h = false

	if controller.is_dead:
		return

	if (is_attacking == true):
		return

	if !controller.is_on_floor() :
		if controller.velocity.y < 0 :
			animated_sprite.play("jump")
		elif animated_sprite.get_animation() != "fall" :
			animated_sprite.play("fall")

	else :
		if abs(controller.velocity.x) > 0 :
			animated_sprite.play("run")
		else :
			animated_sprite.play("idle")


# When player enters water slow down animation
func _on_character_body_2d_enter_water() -> void:
	$AnimatedSprite2D.speed_scale = 1.0
	$GPUParticles2D.emitting = true
	pass # Replace with function body.


func _on_character_body_2d_exit_water() -> void:
	$AnimatedSprite2D.speed_scale = 2.0
	$GPUParticles2D.emitting = false
	pass # Replace with function body.


func _on_character_body_2d_attack() -> void:
	is_attacking = true
	animated_sprite.play("attack")
	pass # Replace with function body.


func _on_animated_sprite_2d_animation_finished() -> void:
	if (animated_sprite.animation == "attack"):
		is_attacking = false
	pass # Replace with function body.


func _on_character_body_2d_dead() -> void:
	$GPUParticles2D.emitting = false
	animated_sprite.play("dead")
	pass # Replace with function body.
