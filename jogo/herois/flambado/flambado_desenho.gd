extends HeroiDesenho


func _posar() -> void:
	var f: Flambado = h
	match f.golpe:
		&"panelas", &"cutelo":
			pose = -0.22
			erguida = true
			braco_giro = -1.6
			arma_giro = -1.1
		&"rolo":
			pose = sin(tempo * 16.0) * 0.12
			braco_giro = 0.4 + sin(tempo * 16.0) * 0.4
		&"facas":
			pose = 0.1
			braco_giro = -0.4
		&"sopa":
			pose = 0.16
			braco_giro = 0.6 + sin(tempo * 12.0) * 0.3
	if f.gritando > 0.0:
		pose = -0.2 + sin(tempo * 40.0) * 0.04
		erguida = true
		braco_giro = -1.8


func _aviso(c: CanvasItem) -> void:
	var f: Flambado = h
	if f.golpe == &"panelas":
		var quantas := 3 + f.fase
		for i in quantas:
			var dir := Vector2.from_angle(f.frente + (i - (quantas - 1) / 2.0) * 0.42)
			c.draw_dashed_line(dir * 44.0, dir * 260.0, Color(Traco.VERMELHO, 0.6), 8, 16)
	elif f.golpe == &"facas":
		c.draw_arc(Vector2.ZERO, 58.0 + sin(tempo * 20.0) * 4.0, 0, TAU, 36, Color(Traco.VERMELHO, 0.8), 5, true)
