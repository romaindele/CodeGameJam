extends CharacterBody2D

const SPEED = 300.0
@onready var sprite = $Sprite2D

var endroit_cible: Vector2
var temps_anime = 0.0

func _ready():
	# --- TON SYSTÈME DE TP (Indispensable) ---
	if get_tree().root.has_meta("pos_tp"):
		global_position = get_tree().root.get_meta("pos_tp")
		get_tree().root.remove_meta("pos_tp")
	
	# --- INITIALISATION ---
	add_to_group("player") # On garde "player" au singulier pour tes TPs
	endroit_cible = global_position
	velocity = Vector2.ZERO
	
	if sprite:
		sprite.hframes = 4
		sprite.vframes = 2

func _physics_process(delta):
	# 1. ARRÊT SI DIALOGUE OUVERT (Code de ton ami)
	var interface = get_tree().current_scene.get_node_or_null("InterfaceDialogue")
	if interface and interface.visible:
		velocity = Vector2.ZERO
		return

	# 2. INPUTS
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		endroit_cible = get_global_mouse_position()
		
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): 
		endroit_cible = get_global_mouse_position()
		verifier_interaction() # Système d'interaction de ton ami

	# 3. MOUVEMENT ET ANIMATION
	var distance = global_position.distance_to(endroit_cible)
	
	if distance > 10:
		var direction = global_position.direction_to(endroit_cible)
		velocity = direction * SPEED
		
		# Calcul de l'animation
		temps_anime += delta * 10
		update_sprite_direction(direction)
		move_and_slide()
	else:
		# Mode repos (Idle)
		velocity = Vector2.ZERO
		temps_anime = 0
		if sprite:
			sprite.frame_coords.x = 0 # Retour à la frame d'arrêt
		endroit_cible = global_position

	# 4. PROFONDEUR (Z-Index automatique)
	gerer_profondeur()

func update_sprite_direction(dir):
	if not sprite: return
	
	# Choix Face (0) ou Dos (1)
	if dir.y < -0.5: 
		sprite.frame_coords.y = 1
	elif dir.y > 0.5: 
		sprite.frame_coords.y = 0
	
	# Cycle de marche (0, 1, 2, 3)
	sprite.frame_coords.x = int(temps_anime) % 4
	
	# Miroir pour la gauche/droite
	if abs(dir.x) > 0.1:
		sprite.flip_h = (dir.x < 0)

func gerer_profondeur():
	var objets = get_tree().get_nodes_in_group("interactifs")
	var doit_etre_derriere = false
	for obj in objets:
		if global_position.y < obj.global_position.y:
			doit_etre_derriere = true
			break
	z_index = -1 if doit_etre_derriere else 1

func verifier_interaction():
	var space_state = get_world_2d().direct_space_state
	var query = PhysicsPointQueryParameters2D.new()
	query.position = get_global_mouse_position()
	query.collide_with_areas = true 
	
	var resultats = space_state.intersect_point(query)
	for res in resultats:
		if res.collider.has_method("interagir"):
			res.collider.interagir()
			break
