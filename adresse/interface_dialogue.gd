extends CanvasLayer

@onready var label = $PanelContainer/MarginContainer/VBoxContainer/TexteDialogue

func _on_bouton_jouer_pressed():
	get_tree().change_scene_to_file("res://adresse/StandTir.tscn")

func _on_bouton_infos_pressed():
	label.text = "C'est un jeu de tir. Touche les cibles rouges mais attentions aux cibles violettes ! Tu as 30 secondes pour faire 1000 points."

func _on_bouton_quitter_pressed():
	self.hide() 
