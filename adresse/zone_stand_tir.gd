extends Area2D

@export var scene_jeu = "res://adresse/StandTir.tscn"
var joueur_veut_jouer = false

func _ready():
	body_entered.connect(_on_body_entered)

func interagir():
	joueur_veut_jouer = true

func _on_body_entered(body):
	if joueur_veut_jouer and body.is_in_group("players"):
		get_tree().change_scene_to_file(scene_jeu)
