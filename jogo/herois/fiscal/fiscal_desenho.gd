extends HeroiDesenho


func _posar() -> void:
	var f: Fiscal = h
	match f.golpe:
		&"carimbos", &"marcha":
			pose = sin(tempo * 18.0) * 0.14
			braco_giro = 0.3 + sin(tempo * 18.0) * 0.5
			arma_giro = 0.7 + sin(tempo * 18.0) * 0.6
		&"multa":
			pose = -0.18
			erguida = true
			braco_giro = -1.5
			arma_giro = -1.3
		&"espiral":
			pose = 0.08
			braco_giro = -0.6
		&"interdita":
			pose = 0.12
			arma_giro = 0.6
	if f.gritando > 0.0:
		pose = -0.2 + sin(tempo * 40.0) * 0.04
		erguida = true
		braco_giro = -1.8


func _aviso(c: CanvasItem) -> void:
	var f: Fiscal = h
	if f.golpe == &"multa":
		var pts := PackedVector2Array([Vector2.ZERO])
		for i in 13:
			pts.append(Vector2.from_angle(f.frente + (i / 12.0 - 0.5) * f.n("multa_abertura")) * 330.0)
		c.draw_colored_polygon(pts, Color(Traco.VERMELHO, 0.22))
	elif f.golpe == &"marcha":
		for l in 2 + f.fase:
			var dir := Vector2.from_angle(f.frente + (l - (1 + f.fase) / 2.0) * 0.55)
			c.draw_line(dir * 50.0, dir * 420.0, Color(Traco.VERMELHO, 0.3), 60)
	elif f.golpe == &"interdita" and is_instance_valid(f.peca_alvo):
		var p := f.peca_alvo.global_position - f.global_position
		c.draw_arc(p, 46, tempo * 4, tempo * 4 + 4.6, 30, Traco.AMARELO, 6, true)
