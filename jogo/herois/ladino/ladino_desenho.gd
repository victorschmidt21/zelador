extends HeroiDesenho


func _posar() -> void:
	var l: Ladino = h
	if l.preparando > 0.0:
		pose = -0.22
	elif l.furando > 0.0:
		pose = 0.42
	elif l.desarmando > 0.0:
		pose = 0.3 + sin(tempo * 20.0) * 0.04
	else:
		pose = 0.1


func _arma(tronco: Transform2D, mira: float) -> void:
	var l: Ladino = h
	var giro := mira if l.furando > 0.0 or l.preparando > 0.0 else mira * 0.4 + 0.5
	if l.desarmando > 0.0:
		giro = 0.7 + sin(tempo * 24.0) * 0.25
	boneco.braco(self, tronco, giro - pose, &"arma", giro - pose - (0.0 if l.furando > 0.0 else 0.35), Vector2.ZERO, tinta)


func _extra() -> void:
	var l: Ladino = h
	if l.desarmando > 0.0:
		draw_arc(Vector2(0, -56), 11, -PI / 2, -PI / 2 + TAU * l.desarmando / l.d.tempo_desarme, 20, Traco.VERMELHO, 5, true)
