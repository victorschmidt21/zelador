extends HeroiDesenho

const MAGIA := Color("b9a0ff")


func _posar() -> void:
	if (h as Mago).trocando > 0.0:
		pose = -0.1 + sin(tempo * 12.0) * 0.03


func _arma(tronco: Transform2D, mira: float) -> void:
	var truque := (h as Mago).trocando > 0.0
	var giro := -0.7 + sin(tempo * 9.0) * 0.12 if truque else 0.35 + mira * 0.2
	boneco.braco(self, tronco, giro, &"arma", -1.25, Vector2(4, 0), tinta)
	if truque:
		var ponta := tronco * (boneco.d.ombro + Vector2.from_angle(giro) * 15.0 + Vector2.from_angle(-1.25) * 38.0)
		draw_set_transform_matrix(Transform2D.IDENTITY)
		draw_texture_rect(Traco.mancha(), Rect2(ponta - Vector2(26, 26), Vector2(52, 52)), false, Color(MAGIA, 0.6 + 0.3 * sin(tempo * 20.0)))


func _aviso(c: CanvasItem) -> void:
	var m: Mago = h
	if m.trocando <= 0.0:
		return
	var k := 1.0 - m.trocando / m.d.troca_preparo
	for p: Variant in m.par:
		if is_instance_valid(p):
			var ate: Vector2 = (p as Peca).global_position - m.global_position
			c.draw_line(Vector2(0, -10), ate, Color(MAGIA, 0.55), 4, true)
			c.draw_arc(ate, 44, -PI / 2, -PI / 2 + TAU * k, 40, MAGIA, 6, true)
