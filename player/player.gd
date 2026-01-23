extends CharacterBody2D

const SPEED = 300.0
@onready var sprite = $Sprite2D

# L'endroit où le perso doit aller
var endroit_cible:Vector2 # J'lui donne pas de valeur direct pour pas que le player se déplace sans qu'on lui ai dit

func _ready():
	endroit_cible = global_position
	velocity = Vector2(0,0)
	
func _physics_process(_delta):
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		endroit_cible = get_global_mouse_position()

	var direction = global_position.direction_to(endroit_cible)
	var distance = global_position.distance_to(endroit_cible)
	if distance>5: # Si je mets pas ça l'image bug à mort sur elle même à l'arrivée
		velocity= direction * SPEED
		update_sprite_animation(direction)
	else:
		velocity=Vector2(0,0)
	move_and_slide()
	update_sprite_animation(direction)


# C'est juste la fonction pour change le sprite au déplacement, normalement j'aurai jamais besoin de revenir dessus sauf si je veux bouger les pieds etc
func update_sprite_animation(vel):
	if vel.length() > 0:
		if abs(vel.x) > abs(vel.y):
			# A l'horizontal c'est frame 2 pour la droite et frame 3 pour la gauche du coup
			sprite.frame = 2 if vel.x > 0 else 3
		else:
			# Pareil avec frame 0 pour le bas et frame 1 pour le haut
			sprite.frame = 0 if vel.y > 0 else 1
