extends Node2D

@export var lanternes_cibles : Array[NodePath] = []
@onready var lumiere_ambiance = $CanvasModulate

func _ready():
	await get_tree().process_frame
	
	for lanterne in get_tree().get_nodes_in_group("lanternes"):
		if not lanterne.lanterne_allumee_confirmation.is_connected(_verifier_victoire):
			lanterne.lanterne_allumee_confirmation.connect(_verifier_victoire)

func _verifier_victoire():
	var toutes_les_lanternes = get_tree().get_nodes_in_group("lanternes")
	
	for lanterne in toutes_les_lanternes:
		var est_une_cible = false
		
		for chemin in lanternes_cibles:
			if get_node(chemin) == lanterne:
				est_une_cible = true
				break
		
		if est_une_cible:
			if not lanterne.est_allumee:
				return
		else:
			if lanterne.est_allumee:
				return
				
	_declencher_victoire_totale()

func _declencher_victoire_totale():
	var tween = create_tween()
	tween.tween_property(lumiere_ambiance, "color", Color.WHITE, 2.0)
