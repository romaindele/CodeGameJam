extends Area2D

@export var cible_scene : PackedScene 
@export var cible_position : Vector2

func _input_event(_viewport, event, _shape_idx):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var player = get_tree().get_first_node_in_group("player")
		
		if player:
			# CAS 1 : Changement de scène
			if cible_scene != null:
				# On colle un "post-it" sur la racine du jeu avec la position
				get_tree().root.set_meta("pos_tp", cible_position)
				get_tree().change_scene_to_packed(cible_scene)
			
			# CAS 2 : TP local
			else:
				player.global_position = cible_position
				player.endroit_cible = cible_position
				player.velocity = Vector2.ZERO
