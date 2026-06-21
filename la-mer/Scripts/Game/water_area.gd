extends Node2D

@export var rise_height := 200.0
@export var rise_duration := 5.0
@export var cycle_wait := 60.0

var start_position : Vector2

func _ready():
	start_position = global_position
	start_cycle()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_water_zone_body_entered(body):
	if body is Player:
		body.set_in_water(true)
	if body is IEnemy:
		body.set_in_water(true)

func _on_water_zone_body_exited(body):
	if body is Player:
		body.set_in_water(false)
	if body is IEnemy:
		body.set_in_water(false)

func start_cycle():
	while true:
		await get_tree().create_timer(cycle_wait).timeout
		var tween := create_tween()
		tween.tween_property(
			self,
			"global_position:y",
			start_position.y - rise_height,
			rise_duration
		)
		await tween.finished
		await get_tree().create_timer(cycle_wait).timeout
		tween = create_tween()
		tween.tween_property(
			self,
			"global_position:y",
			start_position.y,
			rise_duration
		)
		await tween.finished
