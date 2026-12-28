extends HeroiDesenho


func _posar() -> void:
	var p: Paladino = h
	if p.preparando > 0.0:
		pose = -0.2
		erguida = true
		braco_giro = -1.75
		arma_giro = -0.75
	elif p.golpeando > 0.0:
		pose = 0.3
		arma_giro = 1.5


func _aviso(c: CanvasItem) -> void:
	var p: Paladino = h
	if p.preparando > 0.0:
		var alcance := p.dados.golpe_alcance
		var pts := PackedVector2Array([Vector2.ZERO])
		for i in 13:
			pts.append(Vector2.from_angle(p.frente - 1.0 + i / 6.0) * alcance)
		c.draw_colored_polygon(pts, Color(Traco.VERMELHO, 0.3))
