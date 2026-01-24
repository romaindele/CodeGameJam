extends Node2D

var cote_actuel = "gauche"
var passagers = [null, null] # On crée 2 slots vides (null)

func deplacer():
	# Le radeau ne bouge que s'il y a au moins un passager
	if passagers[0] != null or passagers[1] != null:
		if cote_actuel == "gauche":
			position.x += 400 # Distance de ta rivière
			cote_actuel = "droite"
		else:
			position.x -= 400
			cote_actuel = "gauche"

# Fonction pour trouver une place libre sur le bateau
func prendre_place_libre(animal):
	if passagers[0] == null:
		passagers[0] = animal
		return $Place1.position # Renvoie la position RELATIVE au radeau
	elif passagers[1] == null:
		passagers[1] = animal
		return $Place2.position
	return null
	
func liberer_place(animal):
	if passagers[0] == animal: passagers[0] = null
	if passagers[1] == animal: passagers[1] = null
