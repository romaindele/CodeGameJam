extends Area2D

@export var a_medaille_or: bool = false
var joueur_veut_interagir = false

func _ready():
	# On l'ajoute au groupe pour que le joueur puisse le détecter
	add_to_group("interactifs")
	# On connecte le signal pour savoir quand le joueur arrive
	body_entered.connect(_on_body_entered)

func interagir():
	# Le joueur a cliqué sur moi, je me prépare
	joueur_veut_interagir = true
	# Si le joueur est déjà contre moi, on ouvre direct
	for body in get_overlapping_bodies():
		if body.is_in_group("players"):
			ouvrir_menu()

func _on_body_entered(body):
	if joueur_veut_interagir and body.is_in_group("players"):
		ouvrir_menu()

func ouvrir_menu():
	joueur_veut_interagir = false
	var menu = get_tree().current_scene.get_node_or_null("InterfaceDialogue")
	if menu:
		menu.show()
		var label = menu.find_child("TexteDialogue", true, false)
		if label:
			if a_medaille_or:
				label.text = "Félicitations pour ta médaille d'or !"
			else:
				label.text = "Bienvenue ! Reviens avec 1000 points pour l'or."
