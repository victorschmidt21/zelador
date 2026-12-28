class_name Portal
extends Peca
## O martelo entra por um e sai pelo outro, mais rápido e mais forte.


func _efeito(_direcao: Vector2) -> void:
	pass


func par() -> Portal:
	for p: Peca in get_tree().get_nodes_in_group(&"pecas"):
		if p is Portal and p != self and not p.desarmada:
			return p
	return null


func martelada(m: Martelo) -> void:
	if desarmada:
		consertar()
		return
	var saida := par()
	if saida == null:
		return
	balanco = 0.3
	saida.balanco = 0.3
	var dir := m.velocity.normalized()
	var alvo := Heroi.mais_perto(get_tree(), saida.global_position, alcance())
	if alvo:
		dir = saida.global_position.direction_to(alvo.global_position)
	var rapidez := maxf(780.0, m.velocity.length() * 1.3)
	m.global_position = (saida.global_position + dir * 48.0).clamp(Sala.AREA.position + Vector2(16, 16), Sala.AREA.end - Vector2(16, 16))
	m.redirecionar(dir * rapidez, multiplicador() if m.ricochetes < 6 else 1.0, 0.3)
	Efeitos.faiscas(global_position, 10, Color("6fe0ff"))
	Efeitos.faiscas(saida.global_position, 10, Color("ffb14a"))
	Efeitos.impacto(0.02, 3)
	Som.tocar(&"portal")


func martelada_na_volta(_m: Martelo) -> void:
	if desarmada:
		consertar()
