extends Area2D

var joueur_veut_interagir = false

func _ready():
	add_to_group("interactifs")
	body_entered.connect(_on_body_entered)

func interagir():
	joueur_veut_interagir = true
	# Si le joueur est déjà dans la zone
	for body in get_overlapping_bodies():
		if body.is_in_group("players"):
			ouvrir_menu()

func _on_body_entered(body):
	if joueur_veut_interagir and body.is_in_group("players"):
		ouvrir_menu()

func ouvrir_menu():
	joueur_veut_interagir = false
	
	# --- 1. LECTURE DE LA MÉDAILLE ---
	var a_la_medaille = false
	var config = ConfigFile.new()
	var err = config.load("user://sauvegarde.cfg")
	
	if err == OK:
		# On récupère la valeur, si elle n'existe pas on garde 'false'
		a_la_medaille = config.get_value("Progression", "medaille_or", false)
	
	# --- 2. AFFICHAGE DU DIALOGUE ---
	var menu = get_tree().current_scene.get_node_or_null("InterfaceDialogue")
	if menu:
		menu.show()
		var label = menu.find_child("TexteDialogue", true, false)
		if label:
			if a_la_medaille:
				label.text = "INCROYABLE ! Je vois que tu as gagné la Médaille d'Or ! Félicitations ! Tu es le meilleur tireur du monde."
			else:
				label.text = "Bienvenue au Stand de Tir ! Reviens me voir quand tu auras gagné la Médaille d'Or (1000 points)."
