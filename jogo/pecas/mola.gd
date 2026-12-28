class_name Mola
extends Peca
## Devolve o martelo para a mão, mais forte, e joga longe quem está perto.


func _efeito(_direcao: Vector2) -> void:
	Efeitos.anel(global_position, alcance(), Traco.LARANJA, 0.25)
	Efeitos.impacto(0.02, 5)
	Som.tocar(&"mola")
	for h in herois_perto(alcance()):
		h.machucar(6.0, global_position.direction_to(h.global_position) * 760.0, true)


func martelada(m: Martelo) -> void:
	if desarmada:
		consertar()
	elif reagir(m.velocity):
		m.multiplicador *= multiplicador()
		m.chamar()
	else:
		m.velocity *= 0.8
