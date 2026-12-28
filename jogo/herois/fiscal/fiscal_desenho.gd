extends HeroiDesenho


func _posar() -> void:
	match (h as Fiscal).golpe:
		Fiscal.Golpe.CARIMBA:
			pose = sin(tempo * 18.0) * 0.14
			braco_giro = 0.3 + sin(tempo * 18.0) * 0.5
			arma_giro = 0.7 + sin(tempo * 18.0) * 0.6
		Fiscal.Golpe.MULTA:
			pose = -0.18
			erguida = true
			braco_giro = -1.5
			arma_giro = -1.3
		Fiscal.Golpe.INTERDITA:
			pose = 0.12
			arma_giro = 0.6


func _aviso(c: CanvasItem) -> void:
	var f: Fiscal = h
	for q in f.carimbos:
		var p: Vector2 = q.p - f.global_position
		var k := clampf(1.0 - q.t / f.d.carimbo_queda, 0.0, 1.0)
		c.draw_circle(p, f.d.carimbo_raio, Color(Traco.VERMELHO, 0.2))
		c.draw_circle(p, f.d.carimbo_raio * k, Color(Traco.VERMELHO, 0.25))
		c.draw_arc(p, f.d.carimbo_raio, 0, TAU, 40, Traco.VERMELHO, 4, true)
	if f.golpe == Fiscal.Golpe.MULTA:
		var pts := PackedVector2Array([Vector2.ZERO])
		for i in 13:
			pts.append(Vector2.from_angle(f.frente + (i / 12.0 - 0.5) * f.d.multa_abertura) * 330.0)
		c.draw_colored_polygon(pts, Color(Traco.VERMELHO, 0.22))
	elif f.golpe == Fiscal.Golpe.INTERDITA and is_instance_valid(f.peca_alvo):
		var p := f.peca_alvo.global_position - f.global_position
		c.draw_arc(p, 46, tempo * 4, tempo * 4 + 4.6, 30, Traco.AMARELO, 6, true)
