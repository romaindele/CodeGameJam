extends CharacterBody2D

const SPEED = 300.0
@onready var sprite = $Sprite2D

# L'endroit où le perso doit aller
var endroit_cible:Vector2 # J'lui donne pas de valeur direct pour pas que le player se déplace sans qu'on lui ai dit

func _ready():
	endroit_cible = global_position
	add_to_group("players")

func _physics_process(_delta):
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		endroit_cible = get_global_mouse_position()
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): 
		verifier_interaction()

	var direction = global_position.direction_to(endroit_cible)
	var distance = global_position.distance_to(endroit_cible)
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
		# On vérifie si on est "plus haut" que la base de l'objet
		# On ajoute un petit décalage (ex: +20) pour que ce soit plus naturel
		if global_position.y < obj.global_position.y + 20:
			doit_etre_derriere = true
			break 

	if doit_etre_derriere:
		z_index = -1  # Passe derrière
	else:
		z_index = 1   # Passe devant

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
