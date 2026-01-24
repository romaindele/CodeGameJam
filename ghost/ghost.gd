extends Node2D

@export var lanternes_cibles : Array[NodePath] = []
@export var staff_pnj : NodePath 

@onready var lumiere_ambiance = $CanvasModulate

func _ready():
	await get_tree().process_frame
	
	var toutes_les_lanternes = get_tree().get_nodes_in_group("lanternes")
	for lanterne in toutes_les_lanternes:
		lanterne.lanterne_allumee_confirmation.connect(_verifier_victoire)
	
	if staff_pnj.is_empty():
		print("⚠️ Attention : staff_pnj n'est pas assigné !")

func _verifier_victoire():
	var toutes_les_lanternes = get_tree().get_nodes_in_group("lanternes")
	for lanterne in toutes_les_lanternes:
		var est_une_cible = false
		for chemin in lanternes_cibles:
			if get_node(chemin) == lanterne:
				est_une_cible = true
				break
		if est_une_cible and not lanterne.est_allumee: return
		if not est_une_cible and lanterne.est_allumee: return
				
	_declencher_victoire_totale()

func _declencher_victoire_totale():
	print("VICTOIRE : Enigme résolue !")
	
	# 1. Éteindre les halos de TOUTES les lanternes
	var toutes_les_lanternes = get_tree().get_nodes_in_group("lanternes")
	for lanterne in toutes_les_lanternes:
		# On accède au nœud PointLight2D de la lanterne
		# Assure-toi que le nom $PointLight2D correspond au nom dans ton script lanterne
		if lanterne.has_node("PointLight2D"):
			lanterne.get_node("PointLight2D").enabled = false
	
	# 2. Éteindre le halo du Player
	# On cherche le nœud "player" dans la scène
	var player = get_tree().root.find_child("player", true, false)
	if player and player.has_node("PlayerLight"):
		player.get_node("PlayerLight").enabled = false
	
	# 3. Informer le Staff
	if not staff_pnj.is_empty():
		var pnj = get_node(staff_pnj)
		if pnj and pnj.has_method("set_enigme_resolue"):
			pnj.set_enigme_resolue()
	
	# 4. Rallumer la lumière globale (ambiance)
	var tween = create_tween()
	tween.tween_property(lumiere_ambiance, "color", Color.WHITE, 2.0)
