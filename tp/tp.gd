extends Area2D

@export var cible_scene : PackedScene 
@export var cible_position : Vector2

func _input_event(_viewport, event, _shape_idx):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var player = get_tree().get_first_node_in_group("player")
		
		if player:
			if cible_scene != null:
				get_tree().change_scene_to_packed(cible_scene)
			else:
				# --- LA SEQUENCE DE TP MAGIQUE ---
				
				# 1. On change la position (Le saut)
				player.global_position = cible_position
				
				# 2. On change la destination dans son script (Il croit qu'il est arrivé)
				player.endroit_cible = cible_position
				
				# 3. On coupe sa vitesse net (Il ne glisse plus)
				player.velocity = Vector2.ZERO
				
				# 4. On force la mise à jour immédiate pour le moteur physique
				if player.has_method("move_and_slide"):
					player.move_and_slide()
				
				print("TP Instantané vers : ", cible_position)
