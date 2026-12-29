extends HeroiDesenho


func _posar() -> void:
	var b: Brunilda = h
	match b.golpe:
		&"machado":
			if b.etapa == 0:
				pose = -0.22
				erguida = true
				braco_giro = -1.6
				arma_giro = -1.0
			else:
				pose = 0.1
		&"salto":
			erguida = true
			braco_giro = -1.7
			arma_giro = -0.9
		&"rodopio":
			pose = 0.12 if b.etapa else -0.15
			braco_giro = 0.2
			arma_giro = 0.3
		&"corte":
			pose = -0.24
			erguida = true
			braco_giro = -1.5
			arma_giro = -1.1
	if b.gritando > 0.0:
		pose = -0.2 + sin(tempo * 40.0) * 0.04
		erguida = true
		braco_giro = -1.8


func _arma(tronco: Transform2D, mira: float) -> void:
	var b: Brunilda = h
	if b.golpe == &"machado" and b.etapa == 1:
		# O machado está no ar.
		boneco.braco(self, tronco, mira * 0.5 + 0.5, &"", 0.0, Vector2.ZERO, tinta)
		return
	super(tronco, mira)


func _aviso(c: CanvasItem) -> void:
	var b: Brunilda = h
	if b.golpe == &"machado" and b.etapa == 0:
		for i in b.fase + 1:
			var dir := Vector2.from_angle(b.frente + (i - b.fase / 2.0) * 0.38)
			c.draw_line(dir * 40.0, dir * 520.0, Color(Traco.VERMELHO, 0.38), 44)
	elif b.golpe == &"rodopio":
		c.draw_circle(Vector2.ZERO, b.n("rodopio_raio"), Color(Traco.VERMELHO, 0.2))
		c.draw_arc(Vector2.ZERO, b.n("rodopio_raio"), 0, TAU, 40, Traco.VERMELHO, 4, true)
		if b.etapa == 1:
			for i in 3:
				var a := tempo * 22.0 + i * TAU / 3.0
				c.draw_arc(Vector2(0, -6), 62, a, a + 1.4, 14, Color(1, 1, 1, 0.55), 10, true)
