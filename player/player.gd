extends CharacterBody2D

const SPEED = 300.0
@onready var sprite = $Sprite2D

var endroit_cible: Vector2
var temps_anime = 0.0

func _ready():
	endroit_cible = global_position
	sprite.hframes = 4
	sprite.vframes = 2

func _physics_process(_delta):
	# stopper quand c un menu
	if get_tree().current_scene.get_node("InterfaceDialogue").visible:
		velocity = Vector2.ZERO 
		return
	
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		endroit_cible = get_global_mouse_position()

	var distance = global_position.distance_to(endroit_cible)
	
	if distance > 5:
		var dir_vers_destination = global_position.direction_to(endroit_cible)
		velocity = dir_vers_destination * SPEED
		
		temps_anime += delta * 10
		
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
			var dir_souris = global_position.direction_to(souris_pos)
			update_sprite_direction(dir_souris)
		else:
			update_sprite_direction(dir_vers_destination)
			
		move_and_slide()
		
		if get_real_velocity().length() < 10:
			endroit_cible = global_position
	if distance>5: # Si je mets pas ça l'image bug à mort sur elle même à l'arrivée
		velocity= direction * SPEED
		update_sprite_animation(direction)
	else:
		velocity=Vector2(0,0)
	move_and_slide()
	update_sprite_animation(direction)
	
	var objets = get_tree().get_nodes_in_group("interactifs")
	var doit_etre_derriere = false

	for obj in objets:
		if global_position.y < obj.global_position.y + 20:
			doit_etre_derriere = true
			break 

	if doit_etre_derriere:
		z_index = -1 
	else:
		velocity = Vector2.ZERO
		sprite.frame_coords.x = 0
		temps_anime = 0
		
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
			var dir_souris = global_position.direction_to(souris_pos)
			update_sprite_direction(dir_souris)

func update_sprite_direction(dir):
	if dir.y < 0:
		sprite.frame_coords.y = 1 # Dos
	else:
		sprite.frame_coords.y = 0 # Face

	var frame_boucle = int(temps_anime) % 4 

	if abs(dir.x) > abs(dir.y):
		sprite.frame_coords.x = frame_boucle 
		sprite.flip_h = (dir.x < 0)
	else:
		sprite.frame_coords.x = frame_boucle
		sprite.flip_h = false
		z_index = 1

# C'est juste la fonction pour change le sprite au déplacement, normalement j'aurai jamais besoin de revenir dessus sauf si je veux bouger les pieds etc
func update_sprite_animation(vel):
	if vel.length() > 0:
		if abs(vel.x) > abs(vel.y):
			# A l'horizontal c'est frame 2 pour la droite et frame 3 pour la gauche du coup
			sprite.frame = 2 if vel.x > 0 else 3
		else:
			# Pareil avec frame 0 pour le bas et frame 1 pour le haut
			sprite.frame = 0 if vel.y > 0 else 1
			
func verifier_interaction():
	var mouse_pos = get_global_mouse_position()
	var space_state = get_world_2d().direct_space_state
	
	var query = PhysicsPointQueryParameters2D.new()
	query.position = mouse_pos
	query.collide_with_areas = true 
	
	var resultats = space_state.intersect_point(query)

	for res in resultats:
		var objet = res.collider
		if objet.has_method("interagir"):
			endroit_cible = objet.global_position 
			objet.interagir()
			break
