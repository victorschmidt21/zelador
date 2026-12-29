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
	m.global_position = saida.global_position + dir * 48.0 if Sala.atual.mapa.livre(saida.global_position + dir * 48.0, 16.0) else saida.global_position
	m.redirecionar(dir * rapidez, multiplicador() if m.ricochetes < 6 else 1.0, 0.3)
	Efeitos.faiscas(global_position, 10, Color("6fe0ff"))
	Efeitos.faiscas(saida.global_position, 10, Color("ffb14a"))
	Efeitos.impacto(0.02, 3)
	Som.tocar(&"portal")


func martelada_na_volta(_m: Martelo) -> void:
	if desarmada:
		consertar()


## O golpe atravessa e sai pelo outro lado, na direção de um herói.
func golpeada(direcao: Vector2) -> void:
	if desarmada:
		consertar()
		return
	var saida := par()
	if saida == null or recarregando > 0.0:
		return
	recarregando = 0.5
	balanco = 0.3
	saida.balanco = 0.3
	var h := Heroi.mais_perto(get_tree(), saida.global_position, alcance())
	var dir := saida.global_position.direction_to(h.global_position) if h else direcao
	MarteloEco.soltar(saida.global_position, dir * 900.0, 26.0)
	Som.tocar(&"portal")
