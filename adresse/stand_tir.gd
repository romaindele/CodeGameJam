extends Node2D

const CIBLE_SCENE = preload("res://adresse/Cible.tscn")

@onready var viseur = $Zone_CrossHair
@onready var score_label = %ScoreLabel
@onready var time_label = %TimeLabel
@onready var game_timer = %GameTimer
@onready var spawn_timer = %SpawnTimer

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

func _on_game_timer_timeout():
	finir_jeu()

func finir_jeu():
	jeu_en_cours = false
	spawn_timer.stop() 
	
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	time_label.text = "TEMPS ÉCOULÉ !"
	
	print("--- FIN DU MINI-JEU ---")
	print("Score final : ", score)

func _on_spawn_timer_timeout():
	if not jeu_en_cours:
		return
		
	var nouvelle_cible = CIBLE_SCENE.instantiate()
	var etageres = [200, 350, 500]
	nouvelle_cible.position = Vector2(1200, etageres.pick_random())
	
	var taille = randf_range(2.0, 4.0)
	nouvelle_cible.scale = Vector2(taille, taille)
	
	add_child(nouvelle_cible)
