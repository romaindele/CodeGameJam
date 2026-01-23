extends CharacterBody2D

const SPEED = 300.0
@onready var sprite = $Sprite2D

func _physics_process(_delta):
	# Récupère les directions via les touches fléchées ou ZQSD (automatique dans Godot)
	var direction = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	
	velocity = direction * SPEED
	move_and_slide()

	if velocity.length() > 0:
		if abs(velocity.x) > abs(velocity.y):
			# On bouge plus horizontalement : Droite (frame 2) ou Gauche (frame 3)
			sprite.frame = 2 if velocity.x > 0 else 3
		else:
			# On bouge plus verticalement : Bas (frame 0) ou Haut (frame 1)
			sprite.frame = 0 if velocity.y > 0 else 1
