extends Node2D

@onready var anim = $AnimatedSprite2D

var vitesse = 200
var est_mort = false 

func _process(delta):
	position.x -= vitesse * delta
	if position.x < -100:
		queue_free()

func exploser():
	if est_mort: return
	est_mort = true
	vitesse = 0 
	
	anim.play("mort")
	
	var main = get_tree().current_scene
	if main.has_method("ajouter_point"):
		main.ajouter_point(10)

	await anim.animation_finished
	queue_free()
