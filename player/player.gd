extends CharacterBody2D

const SPEED = 300.0
@onready var sprite = $Sprite2D

var endroit_cible: Vector2
var temps_anime = 0.0

func _ready():
	endroit_cible = global_position
	sprite.hframes = 4
	sprite.vframes = 2

func _physics_process(delta):
	var souris_pos = get_global_mouse_position()
	
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		endroit_cible = get_global_mouse_position()

	var distance = global_position.distance_to(endroit_cible)
	
	if distance > 5:
		var dir_vers_destination = global_position.direction_to(endroit_cible)
		velocity = dir_vers_destination * SPEED
		
		temps_anime += delta * 10
		
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
			var dir_souris = global_position.direction_to(souris_pos)
			update_sprite_direction(dir_souris)
		else:
			update_sprite_direction(dir_vers_destination)
			
		move_and_slide()
		
		if get_real_velocity().length() < 10:
			endroit_cible = global_position
	else:
		velocity = Vector2.ZERO
		sprite.frame_coords.x = 0
		temps_anime = 0
		
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
			var dir_souris = global_position.direction_to(souris_pos)
			update_sprite_direction(dir_souris)

func update_sprite_direction(dir):
	if dir.y < 0:
		sprite.frame_coords.y = 1 # Dos
	else:
		sprite.frame_coords.y = 0 # Face

	var frame_boucle = int(temps_anime) % 4 

	if abs(dir.x) > abs(dir.y):
		sprite.frame_coords.x = frame_boucle 
		sprite.flip_h = (dir.x < 0)
	else:
		sprite.frame_coords.x = frame_boucle
		sprite.flip_h = false
