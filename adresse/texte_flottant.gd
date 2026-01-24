extends Label

func _ready():
	z_index = 10 
	top_level = true 
	
	var tw = create_tween()
	tw.tween_property(self, "position:y", position.y - 60, 2.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(self, "modulate:a", 0, 1.0).set_delay(1.5)
	tw.finished.connect(queue_free)

func setup(texte: String, couleur: Color):
	self.text = texte
	self.modulate = couleur
