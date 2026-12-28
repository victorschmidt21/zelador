extends HeroiDesenho


func _posar() -> void:
	if (h as Arqueira).mirando > 0.0:
		pose = -0.08


func _arma(tronco: Transform2D, mira: float) -> void:
	var a: Arqueira = h
	var mirando := a.mirando > 0.0
	var giro := mira - pose - boneco.inclina if mirando else mira * 0.4 + 0.55
	var puxa := clampf(1.0 - a.mirando / a.d.golpe_preparo, 0.0, 1.0) * 13.0 if mirando else 0.0
	var t := tronco * Transform2D(giro, boneco.d.ombro + Vector2.from_angle(giro) * 15.0)
	# A corda estica junto com a flecha.
	draw_set_transform_matrix(t)
	draw_polyline([Vector2(-4, -27), Vector2(-5.0 - puxa, 0), Vector2(-4, 27)], Color("f4efe2"), 1.4, true)
	if mirando:
		boneco.d.parte(self, &"flecha", t * Transform2D(0.0, Vector2(16.0 - puxa, 0)), tinta)
	boneco.d.parte(self, &"arma", t, tinta)
	boneco.d.parte(self, &"braco", tronco * Transform2D(giro, boneco.d.ombro), tinta)


func _aviso(c: CanvasItem) -> void:
	if (h as Arqueira).mirando > 0.0:
		c.draw_line(Vector2.ZERO, _ate_a_parede(), Color(Traco.VERMELHO, 0.4), 4, true)
