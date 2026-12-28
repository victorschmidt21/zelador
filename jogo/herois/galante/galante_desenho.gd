extends HeroiDesenho


func _posar() -> void:
	match (h as Galante).golpe:
		Galante.Golpe.MIRA:
			pose = -0.24
			arma_giro = 0.55
		Galante.Golpe.CORRE:
			pose = 0.42
			arma_giro = 0.15
		Galante.Golpe.SALTA:
			pose = -0.1
			erguida = true
			braco_giro = -1.7
			arma_giro = -0.9


func _aviso(c: CanvasItem) -> void:
	var g: Galante = h
	if g.golpe == Galante.Golpe.MIRA:
		c.draw_line(Vector2.ZERO, _ate_a_parede(), Color(Traco.VERMELHO, 0.4), 46)
	elif g.golpe == Galante.Golpe.SALTA:
		var p := g.alvo_salto - g.global_position
		c.draw_circle(p, g.d.salto_raio, Color(Traco.VERMELHO, 0.27))
		c.draw_arc(p, g.d.salto_raio, 0, TAU, 40, Traco.VERMELHO, 4, true)
