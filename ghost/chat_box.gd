extends CanvasLayer

@onready var panel = $Panel
@onready var label = $Panel/Label
@onready var timer_disparition = $Panel/Timer

func _ready():
	panel.hide()
	label.visible_characters = 0

func afficher_texte(message: String):
	label.text = message
	label.visible_characters = 0
	panel.show()
	
	var tween = create_tween()
	tween.tween_property(label, "visible_characters", message.length(), 1.5)
	
	tween.finished.connect(_on_lettres_finies)

func _on_lettres_finies():
	if timer_disparition:
		timer_disparition.start()

func _on_timer_timeout():
	panel.hide()
