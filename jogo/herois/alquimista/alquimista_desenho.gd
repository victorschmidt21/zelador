extends HeroiDesenho


func _posar() -> void:
	if (h as Alquimista).jogando > 0.0:
		pose = 0.2
		braco_giro = -1.0
		arma_giro = -0.6


func _extra() -> void:
	for f: Array in (h as Alquimista).frascos:
		var k := 1.0 - float(f[2]) / float(f[3])
		var p: Vector2 = (f[0] as Vector2).lerp(f[1], k) - h.global_position + Vector2(0, -sin(k * PI) * 170.0 - 20.0 * (1.0 - k))
		Traco.bola(self, p, 9, Color("9be35a"), 3)
		Traco.caixa(self, Rect2(p + Vector2(-3, -17), Vector2(6, 9)), 2, Color("e6ecf2"), 2)
