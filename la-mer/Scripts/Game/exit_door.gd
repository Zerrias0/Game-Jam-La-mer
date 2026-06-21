extends Node2D

@onready var exit_sign = $Exit

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	exit_sign.hide()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body is Player:
		body.set_in_door(true)
		exit_sign.show()


func _on_area_2d_body_exited(body: Node2D) -> void:
	if body is Player:
		body.set_in_door(false)
		exit_sign.hide()
