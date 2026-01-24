extends Node2D

const CIBLE_SCENE = preload("res://adresse/Cible.tscn")
const TEXTE_FLOTTANT_SCENE = preload("res://adresse/Texte_flottant.tscn")

@onready var viseur = $Zone_CrossHair
@onready var score_label = %ScoreLabel
@onready var timer_bar = %ProgressBar 
@onready var game_timer = %GameTimer
@onready var spawn_timer = %SpawnTimer
@onready var son_tir = $SonTir
@onready var son_reload = $SonReload
@onready var sprite_medaille = $CanvasLayer/Medaille

var peut_tirer = true
var cooldown_tir = 0.5
var temps_total = 30.0 

var score = 0
var y_offset = 0.0
var jeu_en_cours = false

func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
	viseur.show()
	timer_bar.max_value = temps_total
	timer_bar.value = temps_total
	preparer_debut_jeu()

func preparer_debut_jeu():
	score = 0
	jeu_en_cours = true
	actualiser_ui()
	
	game_timer.start(temps_total)
	spawn_timer.start()

func _process(_delta):
	if not jeu_en_cours:
		return

	var mouse_pos = get_global_mouse_position()
	viseur.position.x = mouse_pos.x
	viseur.position.y = mouse_pos.y + y_offset

	var temps_restant = game_timer.time_left
	timer_bar.value = temps_restant
	var ratio = temps_restant / temps_total
	timer_bar.modulate = Color(1.0 - ratio, ratio, 0) 

func _input(event):
	if not jeu_en_cours:
		return
		
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		tirer()

func ajouter_point(points):
	if jeu_en_cours:
		score += points
		if score < 0:
			score = 0
		actualiser_ui()

func actualiser_ui():
	score_label.text = "Score: " + str(score)

func tirer():
	if not peut_tirer: return
	
	peut_tirer = false
	son_tir.play()
	
	var tw = create_tween()
	tw.tween_property(self, "y_offset", -15.0, 0.05)
	tw.tween_property(self, "y_offset", 0.0, 0.1)
	
	var ray = $Zone_CrossHair/RayCast2D 
	if ray.is_colliding():
		var cible = ray.get_collider()
		if cible != null:
			var cible_logique = cible
			if not cible.has_method("exploser") and cible.get_parent().has_method("exploser"):
				cible_logique = cible.get_parent()
			
			if cible_logique.has_method("exploser") and not cible_logique.est_mort:
				cible_logique.exploser() 
				
				var points_reels = cible_logique.points_final
				ajouter_point(points_reels) # Ajout effectif au score
				afficher_score_flottant(points_reels, cible_logique.global_position)

	await get_tree().create_timer(0.3).timeout
	son_reload.play()
	await get_tree().create_timer(cooldown_tir).timeout
	peut_tirer = true

func _on_game_timer_timeout():
	finir_jeu()

func finir_jeu():
	jeu_en_cours = false
	viseur.hide()
	spawn_timer.stop() 
	
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	if has_node("%TimeLabel"):
		%TimeLabel.text = "TEMPS ÉCOULÉ !"

	if score >= 1000:
		sauvegarder_medaille()
		
		if sprite_medaille:
			sprite_medaille.show()
			sprite_medaille.play("default") 
			sprite_medaille.scale = Vector2(0, 0)
			
			var cible_scale = 10.0 
			
			var tw = create_tween()
			tw.tween_property(sprite_medaille, "scale", Vector2(cible_scale, cible_scale), 0.8).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
			
func sauvegarder_medaille():
	var config = ConfigFile.new()
	config.load("user://sauvegarde.cfg")
	
	config.set_value("Progression", "medaille_or", true)
	config.save("user://sauvegarde.cfg")
	print("Médaille d'or sauvegardée !")

func _on_spawn_timer_timeout():
	if not jeu_en_cours:
		return
		
	var nouvelle_cible = CIBLE_SCENE.instantiate()
	
	if randf() <= 0.4:
		nouvelle_cible.est_nul = true
	
	var etageres = [150, 295, 435]
	var choix_etagere = etageres.pick_random()
	var tailles_possibles = [1.5, 2.5, 3.5, 4.5, 5.5]
	var taille_choisie = tailles_possibles.pick_random()

	nouvelle_cible.scale = Vector2(taille_choisie, taille_choisie)
	
	if choix_etagere == etageres[1]:
		nouvelle_cible.position = Vector2(-100, choix_etagere)
		nouvelle_cible.va_a_droite = true 
		nouvelle_cible.ready.connect(func(): if nouvelle_cible.has_node("Node2D/AnimatedSprite2D"): nouvelle_cible.get_node("Node2D/AnimatedSprite2D").flip_h = true)
	else:
		nouvelle_cible.position = Vector2(1200, choix_etagere)
		nouvelle_cible.va_a_droite = false
	
	add_child(nouvelle_cible)

func _on_bouton_retour_hub_pressed() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	get_tree().change_scene_to_file("res://adresse/Map_hub_adresse.tscn")

func afficher_score_flottant(valeur: int, pos: Vector2):
	var tf = TEXTE_FLOTTANT_SCENE.instantiate()
	add_child(tf)
	tf.position = pos + Vector2(-20, -40)
	
	var txt = "+" + str(valeur) if valeur > 0 else str(valeur)
	var col = Color.GREEN if valeur > 0 else Color.RED
	
	if tf.has_method("setup"):
		tf.setup(txt, col)
