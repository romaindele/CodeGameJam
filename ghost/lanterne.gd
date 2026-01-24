extends Node2D

@onready var lumiere = $PointLight2D
@onready var zone = $ZoneDetection

const SCENE_ENIGME = preload("res://ghost/enigme_splash.tscn")

var joueur_dans_la_zone = false

var est_allumee = false

signal lanterne_allumee_confirmation

func _ready():
	add_to_group("lanternes")
	lumiere.enabled = false
	zone.body_entered.connect(_on_joueur_entre)
	zone.body_exited.connect(_on_joueur_sort)

func _input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if joueur_dans_la_zone:
			if lumiere.enabled:
				lumiere.enabled = false
			else:
				ouvrir_enigme()

func ouvrir_enigme():
	if get_tree().root.has_node("EnigmeSplash"): 
		return
		
	var instance = SCENE_ENIGME.instantiate()
	instance.name = "EnigmeSplash" 
	get_tree().root.add_child(instance)
	
	instance.enigme_reussie.connect(_allumer_definitivement)

func _allumer_definitivement():
	est_allumee = true
	lumiere.enabled = true
	lanterne_allumee_confirmation.emit()

func _on_joueur_entre(body):
	if body.name == "player":
		joueur_dans_la_zone = true

func _on_joueur_sort(body):
	if body.name == "player":
		joueur_dans_la_zone = false
