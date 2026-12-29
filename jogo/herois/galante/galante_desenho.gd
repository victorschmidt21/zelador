extends HeroiDesenho


func _posar() -> void:
	var g: Galante = h
	match g.golpe:
		&"investida":
			pose = -0.24 if g.etapa == 0 else 0.42
			arma_giro = 0.55 if g.etapa == 0 else 0.15
		&"espelho":
			pose = -0.2 if g.etapa == 0 else 0.42
			arma_giro = 0.4
		&"salto", &"sequencia":
			pose = -0.12
			erguida = true
			braco_giro = -1.7
			arma_giro = -0.9
		&"rosas":
			pose = -0.1
			braco_giro = -0.9
	if g.gritando > 0.0:
		pose = -0.2 + sin(tempo * 40.0) * 0.04
		erguida = true
		braco_giro = -1.8


func _aviso(c: CanvasItem) -> void:
	var g: Galante = h
	if g.golpe == &"investida" and g.etapa == 0:
		c.draw_line(Vector2.ZERO, _ate_a_parede(), Color(Traco.VERMELHO, 0.4), g.n("investida_largura"))


func _extra() -> void:
	# Os reflexos: iguais a ele, só que transparentes.
	var g: Galante = h
	var e := g.raio / 20.0
	for f: Array in g.fantasmas():
		var p: Vector2 = f[0] - g.global_position
		if g.etapa == 1:
			p += Vector2.from_angle(f[1]) * (0.3 - g.tempo) * 2200.0
		var lado := -1.0 if cos(f[1]) < 0.0 else 1.0
		boneco.corpo(self, Transform2D(0.0, Vector2(e * lado, e), 0.0, p), h.passo, -0.2, false, Color(0.8, 0.9, 1.4, 0.6))
	draw_set_transform_matrix(Transform2D.IDENTITY)
