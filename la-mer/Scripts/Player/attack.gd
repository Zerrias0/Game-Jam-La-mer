extends Area2D
signal finished_attack

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$AnimatedSprite2D.hide()
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_animated_sprite_2d_animation_finished() -> void:
	$AnimatedSprite2D.hide()
	emit_signal("finished_attack")
	pass # Replace with function body.
