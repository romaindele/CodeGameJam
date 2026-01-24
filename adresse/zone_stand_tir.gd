extends Area2D

@export var scene_jeu = "res://adresse/StandTir.tscn"
var joueur_veut_interagir = false

@onready var menu_dialogue = get_tree().current_scene.get_node("InterfaceDialogue")
@onready var label_texte = get_tree().current_scene.get_node("InterfaceDialogue/PanelContainer/MarginContainer/VBoxContainer/TexteDialogue")

func _ready():
	body_entered.connect(_on_body_entered)

func interagir():
	joueur_veut_interagir = true

func _on_body_entered(body):
	if joueur_veut_interagir and body.is_in_group("players"):
		ouvrir_menu()
		joueur_veut_interagir = false 

func ouvrir_menu():
	if menu_dialogue:
		menu_dialogue.show()
		label_texte.text = "Bienvenue au Stand ! Que veux-tu faire ?"
		var player = get_tree().get_first_node_in_group("players")
		if player: player.velocity = Vector2.ZERO
