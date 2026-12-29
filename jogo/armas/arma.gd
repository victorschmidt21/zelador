@abstract
class_name Arma
extends CharacterBody2D
## Base das armas do Zé. Todas têm dois botões: o principal (apertar e soltar)
## e o segundo. O que muda é o que cada uma faz com eles.
## Regra da casa: toda arma tem uma "volta", o segundo gesto que rende mais.

signal acertou(heroi: Heroi, combo: int)

@export var dados: DadosMartelo
@export var dono: Zelador

var combo := 0
var _sem_acertar := 0.0


## Botão principal.
@abstract func apertar() -> void
@abstract func soltar() -> void
## Botão direito do mouse ou gatilho esquerdo.
@abstract func segundo() -> void
## Em repouso, pronta para usar?
@abstract func na_mao() -> bool
## Volta ao estado inicial, na mão, ao trocar de sala.
@abstract func recolher() -> void


## Desenha o braço e a arma no espaço do tronco. O martelo tem desenho próprio.
func segurar(_c: CanvasItem, _boneco: Boneco, _tronco: Transform2D, _mira: float, _tinta: Color) -> void:
	pass


## Desenha a arma erguida atrás da cabeça?
func erguida() -> bool:
	return false


## Inclinação do corpo do Zé, em radianos.
func pose() -> float:
	return 0.0


## Tudo o que multiplica o dano de uma pancada neste herói.
func bonus(h: Heroi) -> float:
	var k := Turno.valor(&"pesada", 1.0) * (0.7 if Turno.memorando == &"vassoura" else 1.0)
	if dono.vida <= 2:
		k *= Turno.valor(&"furia", 1.0)
	if h.vida >= h.vida_maxima:
		k *= Turno.valor(&"primeira", 1.0)
	k *= 1.0 + Turno.valor(&"colecao", 0.0) * Turno.pecas.size()
	k *= 1.0 + minf(0.4, Turno.valor(&"reserva", 0.0) * Turno.gorjetas)
	return k


## Uma pancada, com combo, som, clarão e as melhorias que valem para toda arma.
func ferir(h: Heroi, dir: Vector2, dano: float, forca: float) -> void:
	combo += 1
	_sem_acertar = 0.0
	Turno.melhor_combo = maxi(Turno.melhor_combo, combo)
	var total := dano * bonus(h) * (1.0 + minf(1.0, (combo - 1) * dados.bonus_combo))
	h.machucar(total, dir * forca)
	var forte := total > 40.0
	# Cada acerto seguido soa um pouco mais agudo: dá para ouvir o combo.
	Som.tocar(&"pancada_forte" if forte else &"pancada", 0.05, 1.0 + minf(0.35, (combo - 1) * 0.04))
	Efeitos.clarao(h.global_position - dir * h.raio * 0.5 + Vector2(0, -8), 30.0 + minf(total, 70.0) * 0.5)
	Efeitos.impacto((0.075 if forte else 0.045) * dados.peso_do_impacto, (10.0 if forte else 6.0) * dados.peso_do_impacto)
	if combo > 1:
		Efeitos.texto(h.global_position + Vector2(0, -80), "%d×" % combo, Traco.LARANJA, mini(22 + combo * 2, 46))
	if Turno.tem(&"raio") and randf() < dados.chance_de_raio:
		var outro := Heroi.mais_perto(get_tree(), h.global_position, 260.0, h)
		if outro:
			Efeitos.raio(h.global_position + Vector2(0, -12), outro.global_position + Vector2(0, -12))
			outro.machucar(Turno.valor(&"raio", 0.0), Vector2.ZERO, true)
			Som.tocar(&"raio")
	acertou.emit(h, combo)


## Combo de armas sem ida e volta: acaba depois de um tempo sem acertar.
func esfriar_combo(dt: float) -> void:
	_sem_acertar += dt
	if _sem_acertar > 1.4:
		combo = 0
