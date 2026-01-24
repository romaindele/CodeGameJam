extends Node2D

@onready var anim = $Node2D/AnimatedSprite2D
@onready var ding = $Ding
@onready var pouah = $Pouawawa

var points_final : int = 0 
var vitesse = 400
var est_mort = false 
var va_a_droite = false
var est_nul = false 

func _ready():
	if est_nul:
		anim.play("vivant_nul")
	else:
		anim.play("vivant")

func _process(delta):
	if est_mort: return
	
	if va_a_droite:
		position.x += vitesse * delta
		if position.x > 1300: queue_free()
	else:
		position.x -= vitesse * delta
		if position.x < -100: queue_free()

func exploser():
	if est_mort: return
	est_mort = true
	vitesse = 0
	
	if est_nul:
		pouah.play()
		anim.play("mort_nul")
	else:
		ding.play()
		anim.play("mort")
	
	var points_donnes = 0
	
	if est_nul:
		match snapped(scale.x, 0.1):
			1.5: points_donnes = -10
			2.5: points_donnes = -15
			3.5: points_donnes = -25
			4.5: points_donnes = -50
			5.5: points_donnes = -100
			_:   points_donnes = -100
	else:
		match snapped(scale.x, 0.1):
			1.5: points_donnes = 100
			2.5: points_donnes = 50
			3.5: points_donnes = 25
			4.5: points_donnes = 15
			5.5: points_donnes = 10
			_:   points_donnes = 10
	
	points_final = points_donnes
	
	var main = get_tree().current_scene
	if main.has_method("ajouter_point"):
		main.ajouter_point(points_donnes)
	
	await anim.animation_finished
	queue_free()
