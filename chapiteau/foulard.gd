extends Node2D

var dragging = false
var offset = Vector2.ZERO
@export var grid_size = 16 # La taille de tes cases
@export var nombre_de_carres = 4
func _process(_delta):
	if dragging:
		# Suit la souris
		global_position = get_global_mouse_position() + offset

func _input(event):
	# Rotation avec clic droit pendant qu'on porte l'objet
	if dragging and event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			rotation_degrees += 90

func _on_zone_interaction_input_event(_viewport, event, _shape_idx):
	# Détecte le clic gauche
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			dragging = true
			z_index = 10 # Met la pièce au premier plan
			offset = global_position - get_global_mouse_position()
		else:
			dragging = false
			z_index = 1
			snap_to_grid()

func snap_to_grid():
	# Aligne la pièce sur la grille de 16x16
	global_position.x = round(global_position.x / grid_size) * grid_size
	global_position.y = round(global_position.y / grid_size) * grid_size
