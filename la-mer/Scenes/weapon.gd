extends Node2D
@export var controller : Player
@export var weaponOffset = 40

func _process(_delta):
	if controller.get_real_velocity().x > 0:
		$Attack/AnimatedSprite2D.position.x = weaponOffset
		$Attack/AnimatedSprite2D.flip_h = false
	elif controller.get_real_velocity().x < 0 :
		$Attack/AnimatedSprite2D.position.x = -weaponOffset
		$Attack/AnimatedSprite2D.flip_h = true
	
func _on_character_body_2d_attack() -> void:
	$Attack/AnimatedSprite2D.show()
	$Attack/AnimatedSprite2D.play("attack")
	pass # Replace with function body.
