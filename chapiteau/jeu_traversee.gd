extends Node2D

func _on_bouton_traverser_pressed():
	print("Le bouton a bien été cliqué !") # Ce texte doit s'afficher en bas
	if has_node("Radeau"):
		print("Radeau trouvé, appel de la fonction deplacer...")
		$Radeau.deplacer()
	else:
		print("ERREUR : Le nœud Radeau est introuvable dans la scène !")

func _input(event):
	if event is InputEventMouseButton and event.pressed:
		print("La souris a cliqué à la position : ", event.position)
