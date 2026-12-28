extends HeroiDesenho


func _posar() -> void:
	if (h as Bardo).tocando():
		pose = sin(tempo * 8.0) * 0.07


func _arma(tronco: Transform2D, _mira: float) -> void:
	# O alaúde fica no peito e a mão dedilha.
	var toque := sin(tempo * 18.0) * 0.22 if (h as Bardo).tocando() else 0.0
	boneco.d.parte(self, &"arma", tronco * Transform2D(-0.35, Vector2(8, 5)), tinta)
	boneco.d.parte(self, &"braco", tronco * Transform2D(0.95 + toque, boneco.d.ombro), tinta)


func _aviso(c: CanvasItem) -> void:
	var b: Bardo = h
	if not b.tocando():
		return
	for i in 2:
		var k := fposmod(tempo * 0.7 + i * 0.5, 1.0)
		c.draw_arc(Vector2(0, 8), b.d.alcance_musica * k, 0, TAU, 48, Color(0.55, 1.0, 0.8, 0.45 * (1.0 - k)), 4, true)


func _extra() -> void:
	if (h as Bardo).tocando():
		for i in 2:
			var k := fposmod(tempo * 0.8 + i * 0.5, 1.0)
			var p := Vector2(-16 + i * 34 + sin(tempo * 4 + i) * 5, -44 - k * 26)
			var cor_nota := Color(0.75, 1.0, 0.85, 1.0 - k)
			draw_circle(p, 4, cor_nota)
			draw_line(p + Vector2(3, 0), p + Vector2(3, -13), cor_nota, 2.5)
			draw_line(p + Vector2(3, -13), p + Vector2(9, -10), cor_nota, 2.5)
