extends HeroiDesenho


func _posar() -> void:
	var t: Turista = h
	if t.preparando > 0.0:
		pose = -0.2
		arma_giro = -0.9
		braco_giro = -0.8
	elif t.golpeando > 0.0:
		pose = 0.3
		arma_giro = 0.7


func _aviso(c: CanvasItem) -> void:
	if (h as Turista).preparando > 0.0:
		Formas.anel(c, Vector2.ZERO, h.dados.golpe_alcance, 4, Color(Traco.VERMELHO, 0.55))
