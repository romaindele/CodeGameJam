extends CharacterBody2D

@export var zone_chat : Area2D 
@onready var chatbox = $ChatBox

var enigme_finie = false
var joueur_proche = false

func _ready():
	input_pickable = true 
	if zone_chat:
		zone_chat.body_entered.connect(_on_joueur_entre)
		zone_chat.body_exited.connect(_on_joueur_sort)

func _input_event(_viewport, event, _shape_idx):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if joueur_proche:
			parler()

func parler():
	var message = ""
	if enigme_finie:
		message = "Ah! De la lumière! Je vais pouvoir faire un tour pour savoir si personne ne s'est perdu dans \nl'attraction. Tenez d'ailleurs, avant que les lumières ne s'éteignent j'ai trouvé ça sur les rails, je pense \nque c'est au meurtrier."
	else:
		message = "Encore une coupure de courant... C'est bon pour l'immersion, mais là on n'y voit rien à deux mètres."
	
	chatbox.afficher_texte(message)

func set_enigme_resolue():
	enigme_finie = true

func _on_joueur_entre(body):
	if body.name == "player":
		joueur_proche = true

func _on_joueur_sort(body):
	if body.name == "player":
		joueur_proche = false
		# Optionnel : on cache le message si le joueur s'en va
		if chatbox.has_node("Panel"):
			chatbox.get_node("Panel").hide()
