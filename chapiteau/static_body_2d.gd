extends StaticBody2D

# Utilise bien le clic droit -> "Access as Unique Name" sur tes nœuds dans Godot !
@onready var ui_panel = $CanvasLayer/Panel
@onready var dialog_label = %Label
@onready var input_zone = %LineEdit
@onready var au_rire = $AudioStreamPlayer2D

const ENIGME = "Quel être a quatre pattes le matin, deux le midi et trois le soir ?"

func _ready():
	# On s'assure que tout est bien réinitialisé au départ
	ui_panel.visible = false 

func _input_event(_viewport, event, _shape_idx):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		lancer_enigme()

func lancer_enigme():
	dialog_label.text = "Bonjour voyageur...\n" + ENIGME
	input_zone.text = ""
	ui_panel.show()
	input_zone.grab_focus()

func verifier_reponse():
	var reponse = input_zone.text.to_lower().strip_edges()
	
	if reponse == "l'homme" or reponse == "homme":
		dialog_label.text = "Bravo ! Tu peux passer."
		input_zone.editable = false # Empêche d'écrire encore
		
		# Attendre 2 secondes puis fermer
		await get_tree().create_timer(2.0).timeout
		ui_panel.hide()
		input_zone.editable = true
	else:
		if au_rire: 
			au_rire.play()
		dialog_label.text = "ERREUR ! HAHAHA !\n" + ENIGME
		input_zone.text = ""
		input_zone.grab_focus()

# --- CONNEXIONS DES BOUTONS ---

func _on_button_valider_pressed():
	verifier_reponse()

func _on_button_quitter_pressed():
	ui_panel.hide()

func _on_line_edit_text_submitted(_new_text):
	verifier_reponse()
