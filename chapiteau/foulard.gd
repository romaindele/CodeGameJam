extends Node2D

var dragging = false
var offset = Vector2.ZERO

@export var grid_size = 16          # Taille d'une case (16x16)
@export var nombre_de_carres = 4    # Valeur à changer dans l'inspecteur pour chaque pièce

func _process(_delta):
	if dragging:
		# Suit la souris en temps réel
		global_position = get_global_mouse_position() + offset

func _input(event):
	# Rotation avec clic droit pendant qu'on porte l'objet
	if dragging and event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			rotation_degrees += 90

func _on_zone_interaction_input_event(_viewport, event, _shape_idx):
	# Détection du clic gauche pour attraper/lâcher
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			dragging = true
			z_index = 10 # Passe au-dessus des autres
			offset = global_position - get_global_mouse_position()
		else:
			dragging = false
			z_index = 1 # Reprend sa place normale
			snap_to_grid()

func snap_to_grid():
	# On cherche le point de repère de la valise
	var grille = get_tree().current_scene.find_child("ZoneGrille", true, false)
	
	if grille:
		# 1. On calcule la position de la pièce par rapport au coin de la valise
		var local_pos = grille.to_local(global_position)
		
		# 2. On arrondit pour tomber pile sur une case
		local_pos.x = round(local_pos.x / grid_size) * grid_size
		local_pos.y = round(local_pos.y / grid_size) * grid_size
		
		# 3. On remet la pièce en position globale (sur l'écran)
		global_position = grille.to_global(local_pos)
	else:
		# Si ZoneGrille n'existe pas, on aimante par rapport au bord de l'écran
		global_position.x = round(global_position.x / grid_size) * grid_size
		global_position.y = round(global_position.y / grid_size) * grid_size
		print("Note : ZoneGrille introuvable, aimantage par défaut.")
