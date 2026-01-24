extends Area2D

@export var type = "mouton"
var etat = "rive_gauche"
var place_index = -1

func _ready():
	# Initialisation visuelle
	$SpriteMouton.visible = (type == "mouton")
	$SpriteLoup.visible = (type == "loup")
	
	# Attendre que la scène soit prête pour calculer la place
	await get_tree().process_frame
	place_index = get_index()
	# On force la position de départ à gauche
	reposer_sur_rive("gauche")

func _on_input_event(_viewport, event, _shape_idx):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		# On empêche de cliquer plusieurs fois pendant un mouvement
		tenter_mouvement()

func tenter_mouvement():
	var radeau = get_tree().current_scene.find_child("Radeau", true, false)
	
	# CAS 1 : L'animal est sur le radeau -> Il veut descendre
	if etat == "radeau":
		descendre(radeau)
	
	# CAS 2 : L'animal est sur une rive -> Il veut monter
	else:
		# On vérifie si le radeau est du même côté que l'animal
		var cote_animal = "gauche" if etat == "rive_gauche" else "droite"
		if cote_animal == radeau.cote_actuel:
			var pos_cible = radeau.prendre_place_libre(self)
			if pos_cible != null:
				monter(radeau, pos_cible)

func monter(radeau, pos_sur_le_bois):
	# On change de parent AVANT de changer la position
	reparent(radeau)
	# Position LOCALE (0,0 = centre du radeau)
	position = pos_sur_le_bois
	etat = "radeau"

func descendre(radeau):
	radeau.liberer_place(self)
	# On change de parent vers la scène principale
	reparent(get_tree().current_scene)
	# On le téléporte à sa place sur la rive actuelle
	reposer_sur_rive(radeau.cote_actuel)

func reposer_sur_rive(cote):
	etat = "rive_" + cote
	var nom_zone = "PlacesRiveGauche" if cote == "gauche" else "PlacesRiveDroite"
	var zone = get_tree().current_scene.find_child(nom_zone, true, false)
	
	if zone and place_index < zone.get_child_count():
		# On utilise global_position pour être SÛR de l'endroit sur l'écran
		global_position = zone.get_child(place_index).global_position
