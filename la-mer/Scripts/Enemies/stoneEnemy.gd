extends CharacterBody2D

enum State { PATROL, CHASE, ATTACK }

@export var patrol_speed: float = 50.0
@export var chase_speed: float = 100.0
@export var attack_damage: int = 10
@export var attack_cooldown: float = 1.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var default_hurtbox: CollisionShape2D = $AttackTakeDamage/IdleHurtbox
@onready var attack_hurtbox: CollisionShape2D = $AttackTakeDamage/AttackHurtbox

var state: State = State.PATROL
var player: Node2D = null
var patrol_direction: Vector2 = Vector2.RIGHT
var attack_timer: float = 0.0

# Direction actuelle (1 = droite, -1 = gauche).
var facing: int = 1


func _ready() -> void:
	$VisionArea.body_entered.connect(_on_vision_area_body_entered)
	$VisionArea.body_exited.connect(_on_vision_area_body_exited)
	$AttackPutDamage.body_entered.connect(_on_attack_put_damage_body_entered)
	$AttackPutDamage.body_exited.connect(_on_attack_put_damage_body_exited)

	_set_state(State.PATROL)


func _physics_process(delta: float) -> void:
	attack_timer = max(0.0, attack_timer - delta)

	# Gravité appliquée en premier, et jamais écrasée ensuite :
	# les fonctions d'état ne touchent que velocity.x.
	if not is_on_floor():
		velocity += get_gravity() * delta

	match state:
		State.PATROL:
			_patrol(delta)
		State.CHASE:
			_chase(delta)
		State.ATTACK:
			_attack(delta)

	move_and_slide()
	_update_animation()


func _patrol(_delta: float) -> void:
	velocity.x = patrol_direction.x * patrol_speed
	if is_on_floor() and (is_on_wall() or not _is_ground_ahead()):
		patrol_direction = -patrol_direction


func _chase(_delta: float) -> void:
	if player == null:
		_set_state(State.PATROL)
		return
	var dir_x: float = sign(player.global_position.x - global_position.x)
	velocity.x = dir_x * chase_speed


func _attack(_delta: float) -> void:
	velocity.x = 0.0
	if player and attack_timer <= 0.0:
		if player.has_method("take_damage"):
			player.take_damage(attack_damage)
		attack_timer = attack_cooldown


func _is_ground_ahead() -> bool:
	return $FallArea.has_overlapping_bodies()


func _set_state(new_state: State) -> void:
	state = new_state

	var attacking := state == State.ATTACK
	default_hurtbox.disabled = attacking
	attack_hurtbox.disabled = not attacking


func _set_facing(new_facing: int) -> void:
	if new_facing == facing:
		return
	facing = new_facing

	sprite.flip_h = facing < 0
	$AttackPutDamage.scale.x = facing
	$FallArea.scale.x = facing


func _update_animation() -> void:
	if abs(velocity.x) > 1.0:
		_set_facing(1 if velocity.x > 0 else -1)

	match state:
		State.PATROL, State.CHASE:
			sprite.play("walk" if abs(velocity.x) > 1.0 else "idle")
		State.ATTACK:
			sprite.play("attack")


func _on_vision_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player = body
		_set_state(State.CHASE)


func _on_vision_area_body_exited(body: Node2D) -> void:
	if body == player:
		player = null
		_set_state(State.PATROL)


func _on_attack_put_damage_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		_set_state(State.ATTACK)


func _on_attack_put_damage_body_exited(body: Node2D) -> void:
	if body == player and state == State.ATTACK:
		_set_state(State.CHASE)
