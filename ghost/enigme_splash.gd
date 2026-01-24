extends CanvasLayer

signal enigme_reussie

@onready var container = $TextureRect/HBoxContainer
var liste_boutons = []
var influences = {}

func _ready():
	get_tree().paused = true
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	# On récupère les boutons dynamiquement
	liste_boutons = container.get_children()
	
	# Configuration manuelle des influences (Bouton index -> Liste d'index à inverser)
	# On évite les voisins directs pour rendre ça plus mystérieux
	# Exemple pour 5 boutons (0, 1, 2, 3, 4) :
	influences = {
		0: [0, 2, 3], 
		1: [1, 3, 4], 
		2: [2, 0, 4, 5], # Ajout d'une influence vers le 5
		3: [3, 0, 1, 6], # Ajout d'une influence vers le 6
		4: [4, 1, 2, 5], 
		5: [5, 0, 6],    # Le 5 influence lui-même, le tout premier et le tout dernier
		6: [6, 1, 4]     # Le 6 influence lui-même, le 1 et le 4
	}
	
	# Initialisation des boutons
	for i in range(liste_boutons.size()):
		var btn = liste_boutons[i]
		btn.toggle_mode = true
		btn.button_pressed = true # On part de l'état gagné
		
		# Sécurité : on déconnecte avant de connecter (pour éviter les doubles clics)
		if btn.pressed.is_connected(_on_bouton_clique):
			btn.pressed.disconnect(_on_bouton_clique)
		
		btn.pressed.connect(_on_bouton_clique.bind(i))

	# Mélange de l'énigme (3 clics max pour la rendre soluble)
	melanger_enigme(3)
	actualiser_visuel()

func melanger_enigme(nb_clics):
	for i in range(nb_clics):
		var index_au_hasard = randi() % liste_boutons.size()
		appliquer_influence(index_au_hasard)

func _on_bouton_clique(index):
	appliquer_influence(index)
	actualiser_visuel()
	verifier_victoire()

func appliquer_influence(index_source):
	# Si l'index existe dans notre dictionnaire d'influences
	if influences.has(index_source):
		for idx in influences[index_source]:
			# On vérifie que l'index visé existe bien dans la liste des boutons
			if idx < liste_boutons.size():
				var btn = liste_boutons[idx]
				btn.button_pressed = !btn.button_pressed

func actualiser_visuel():
	for btn in liste_boutons:
		if btn.button_pressed:
			btn.modulate = Color(1, 0.9, 0) # Jaune actif
		else:
			btn.modulate = Color(0.1, 0.1, 0.1) # Noir inactif

func verifier_victoire():
	var tout_allume = true
	for btn in liste_boutons:
		if not btn.button_pressed:
			tout_allume = false
			break
			
	if tout_allume:
		$TextureRect.modulate = Color(2, 2, 2)
		await get_tree().create_timer(0.5).timeout
		enigme_reussie.emit()
		fermer()

func fermer():
	get_tree().paused = false
	queue_free()
