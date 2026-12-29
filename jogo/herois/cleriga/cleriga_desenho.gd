extends HeroiDesenho


func _arma(tronco: Transform2D, mira: float) -> void:
	# Cajado de pé; levanta quando está curando alguém.
	var cura := is_instance_valid((h as Cleriga).curando) and h.atordoado <= 0.0
	boneco.braco(self, tronco, (-0.45 if cura else 0.4) + mira * 0.2, &"arma", -1.25 + (sin(tempo * 6.0) * 0.08 if cura else 0.0), Vector2(2, 0), tinta)


func _extra() -> void:
	var c: Cleriga = h
	if is_instance_valid(c.curando) and c.atordoado <= 0.0:
		var ate := c.curando.global_position - c.global_position + Vector2(0, -10)
		Formas.risco(self, Vector2(0, -10), ate, 6, Color("8dff9d77"))
		Formas.risco(self, Vector2(0, -10), ate, 2, Color("eafff0"))
