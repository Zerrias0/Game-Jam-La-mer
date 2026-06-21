extends CharacterBody2D

const SPEED = 300.0
const JUMP_VELOCITY = -400.0
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")

@onready var attack_area = $AttackArea

func _physics_process(delta):
	# Gravité
	if not is_on_floor():
		velocity.y += gravity * delta

	# Saut basique (Touche Espace / Entrée)
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Mouvement gauche/droite
	var direction = Input.get_axis("ui_left", "ui_right")
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()

	# Lancer l'attaque avec la flèche du Haut
	if Input.is_action_just_pressed("ui_up"):
		test_attack()

func test_attack():
	var areas_in_range = attack_area.get_overlapping_areas()
	
	for area in areas_in_range:
		# .owner permet de récupérer directement la racine de la scène 
		# où se trouve la zone (donc le CharacterBody2D de l'ennemi)
		var enemy = area.owner
		
		# Sécurité : si la zone n'a pas d'owner direct, on teste l'ancien système de parent
		if enemy == null:
			enemy = area.get_parent()
			
		# On vérifie et on applique les dégâts sur l'ennemi
		if enemy != null and enemy.has_method("take_damage"):
			enemy.take_damage(1, self)
			print("SUCCESS : Coup donné à l'ennemi : ", enemy.name)
