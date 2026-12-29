extends HeroiDesenho


func _posar() -> void:
	var g: Guerreiro = h
	if g.preparando > 0.0:
		pose = -0.16
	elif g.golpeando > 0.0:
		pose = 0.24


## Espada na mão da frente; o escudo acompanha o olhar, que é onde ele apara.
func _arma(tronco: Transform2D, mira: float) -> void:
	var g: Guerreiro = h
	var espada := -1.75 if g.preparando > 0.0 else (0.7 if g.golpeando > 0.0 else -0.95)
	var caido := g.atordoado > 0.0
	var escudo := Transform2D(0.5 if caido else 0.0, Vector2(0.6 + 0.4 * absf(sin(mira)), 1.0), 0.0, Vector2(cos(mira) * 20.0, 3.0 + sin(mira) * 9.0 + (9.0 if caido else 0.0)))
	# Olhando para o fundo da sala, o escudo fica atrás do braço.
	if mira < -0.6 and not g.sem_escudo:
		boneco.d.parte(self, &"escudo", tronco * escudo, tinta)
	boneco.braco(self, tronco, (-1.3 if g.preparando > 0.0 else espada * 0.45 + 0.5), &"arma", espada, Vector2.ZERO, tinta)
	if mira >= -0.6 and not g.sem_escudo:
		boneco.d.parte(self, &"escudo", tronco * escudo, tinta)


func _aviso(c: CanvasItem) -> void:
	if (h as Guerreiro).preparando > 0.0:
		var leque := Traco.elipse(Vector2.ZERO, h.dados.golpe_alcance, h.dados.golpe_alcance, h.frente - 1.0, h.frente + 1.0, 20)
		leque.append(Vector2.ZERO)
		c.draw_colored_polygon(leque, Color(Traco.VERMELHO, 0.35))
