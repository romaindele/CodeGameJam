extends Area2D

# Si on veut aller sur une autre scène, on glisse le fichier .tscn ici
@export var cible_scene : PackedScene 

# Si on reste sur la même map, on indique les coordonnées X, Y
@export var cible_position : Vector2

func _input_event(_viewport, event, _shape_idx):
	# Détecte le clic gauche de la souris
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		teleporter()

func teleporter():
	if cible_scene:
		# Changer de scène complètement
		get_tree().change_scene_to_packed(cible_scene)
	else:
		# Téléporter le joueur localement
		# On suppose que ton joueur est dans un groupe nommé "player"
		var player = get_tree().get_first_node_in_group("player")
		if player:
			player.global_position = cible_position
			# Petit ajout de sécurité pour ton script de déplacement :
			if "endroit_cible" in player:
				player.endroit_cible = cible_position
