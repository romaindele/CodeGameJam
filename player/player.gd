extends CharacterBody2D

const SPEED = 300.0
@onready var sprite = $Sprite2D

var endroit_cible: Vector2
var temps_anime = 0.0

func _ready():
	# On regarde si le portail a laissé une position dans les "Meta"
	if get_tree().root.has_meta("pos_tp"):
		global_position = get_tree().root.get_meta("pos_tp")
		# On jette le post-it après usage
		get_tree().root.remove_meta("pos_tp")
	
	endroit_cible = global_position
	velocity = Vector2.ZERO
	if sprite:
		sprite.hframes = 4
		sprite.vframes = 2
	add_to_group("player")

func _physics_process(delta):
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		endroit_cible = get_global_mouse_position()

	var distance = global_position.distance_to(endroit_cible)
	
	if distance > 5:
		var direction = global_position.direction_to(endroit_cible)
		velocity = direction * SPEED
		temps_anime += delta * 10
		update_sprite_direction(direction)
		move_and_slide()
	else:
		velocity = Vector2.ZERO
		if sprite: sprite.frame_coords.x = 0
		temps_anime = 0

func update_sprite_direction(dir):
	if not sprite: return
	if dir.y < -0.5: sprite.frame_coords.y = 1
	elif dir.y > 0.5: sprite.frame_coords.y = 0
	sprite.frame_coords.x = int(temps_anime) % 4
	if abs(dir.x) > abs(dir.y): sprite.flip_h = (dir.x < 0)
	else: sprite.flip_h = false
