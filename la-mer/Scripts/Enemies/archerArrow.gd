extends Area2D

@export var speed: float = 300.0
@export var damage: int = 1
@export var lifetime: float = 3.0

var direction: float = 1.0

func _ready():
	body_entered.connect(_on_body_entered)
	await get_tree().create_timer(lifetime).timeout
	queue_free()

func set_direction(dir: float):
	direction = sign(dir)
	if direction < 0:
		scale.x = -abs(scale.x)
	else:
		scale.x = abs(scale.x)

func _physics_process(delta):
	position.x += direction * speed * delta

func _on_body_entered(body):
	if body.is_in_group("Player") or body.name == "Player":
		if body.has_method("take_damage"):
			body.take_damage(damage)
		queue_free()
	elif not body.is_in_group("Enemy"):
		queue_free()
