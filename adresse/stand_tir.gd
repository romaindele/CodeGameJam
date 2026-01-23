extends Node2D

const CIBLE_SCENE = preload("res://adresse/Cible.tscn")

@onready var viseur = $Zone_CrossHair
@onready var score_label = %ScoreLabel
@onready var time_label = %TimeLabel
@onready var game_timer = %GameTimer
@onready var spawn_timer = %SpawnTimer
@onready var son_tir = $SonTir
@onready var son_reload = $SonReload

var peut_tirer = true
var cooldown_tir = 0.5

var score = 0
var y_offset = 0.0
var jeu_en_cours = false

func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
	preparer_debut_jeu()

func preparer_debut_jeu():
	score = 0
	jeu_en_cours = true
	actualiser_ui()
	
	game_timer.start(20)
	spawn_timer.start()  

func _process(_delta):
	if not jeu_en_cours:
		return

	var mouse_pos = get_global_mouse_position()
	viseur.position.x = mouse_pos.x
	viseur.position.y = mouse_pos.y + y_offset

	var temps_restant = int(game_timer.time_left)
	time_label.text = "Temps: " + str(temps_restant) + "s"

func _input(event):
	if not jeu_en_cours:
		return
		
	if event.is_action_pressed("ui_accept") or (event is InputEventMouseButton and event.pressed):
		tirer()

func ajouter_point(points):
	if jeu_en_cours:
		score += points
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
			if cible.has_method("exploser"):
				cible.exploser()
			elif cible.get_parent().has_method("exploser"):
				cible.get_parent().exploser()

	await get_tree().create_timer(0.3).timeout
	son_reload.play()

	await get_tree().create_timer(cooldown_tir).timeout
	peut_tirer = true

func _on_game_timer_timeout():
	finir_jeu()

func finir_jeu():
	jeu_en_cours = false
	spawn_timer.stop() 
	
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	time_label.text = "TEMPS ÉCOULÉ !"
	print("Score final : ", score)

	await get_tree().create_timer(3.0).timeout 

	get_tree().change_scene_to_file("res://adresse/Map_hub_adresse.tscn")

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
		nouvelle_cible.ready.connect(func(): nouvelle_cible.get_node("AnimatedSprite2D").flip_h = true)
	else:
		nouvelle_cible.position = Vector2(1200, choix_etagere)
		nouvelle_cible.va_a_droite = false
	
	add_child(nouvelle_cible)
