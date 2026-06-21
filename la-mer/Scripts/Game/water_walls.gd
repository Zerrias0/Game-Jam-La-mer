extends TileMapLayer

class_name WaterWall

var in_water = false;
@onready var water_walls = $"."

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func set_in_water(value: bool):
	if in_water == value:
		return
	in_water = value
	if in_water:
		water_walls.collision_enabled = false
	else:
		water_walls.collision_enabled = true
