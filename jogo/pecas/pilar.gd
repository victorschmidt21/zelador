class_name Pilar
extends Peca
## O martelo ricocheteia no herói mais próximo, cada vez mais forte.


func _efeito(_direcao: Vector2) -> void:
	pass


func martelada(m: Martelo) -> void:
	if desarmada:
		consertar()
		return
	reagir(m.velocity)
	var rapidez := maxf(760.0, m.velocity.length())
	var alvo := Heroi.mais_perto(get_tree(), global_position, alcance())
	if alvo and m.pode_ricochetear():
		var dir := global_position.direction_to(alvo.global_position)
		m.global_position = global_position + dir * 46.0
		m.redirecionar(dir * rapidez, multiplicador())
	else:
		m.velocity = global_position.direction_to(m.global_position) * rapidez * 0.5
	Som.tocar(&"ricochete")
	Efeitos.faiscas(global_position + Vector2(0, -10), 9, Color("cfc6b4"))
	Efeitos.impacto(0.02, 5)


func martelada_na_volta(_m: Martelo) -> void:
	if desarmada:
		consertar()


## Sem martelo para ricochetear, o pilar solta uma lasca no herói mais próximo.
func golpeada(direcao: Vector2) -> void:
	if desarmada:
		consertar()
		return
	if recarregando > 0.0:
		return
	reagir(direcao)
	recarregando = 0.35
	var h := Heroi.mais_perto(get_tree(), global_position, alcance())
	if h:
		MarteloEco.soltar(global_position, global_position.direction_to(h.global_position) * 900.0, 20.0 * multiplicador(), true)
	Som.tocar(&"ricochete")
	Efeitos.faiscas(global_position + Vector2(0, -10), 9, Color("cfc6b4"))
