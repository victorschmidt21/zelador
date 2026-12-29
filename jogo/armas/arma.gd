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
## Medidores que disparam as melhorias dos setores, por gesto.
var _medidor := {&"golpe": 0.0, &"volta": 0.0}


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


## Multiplica a velocidade do Zé enquanto a arma está em uso.
func freio() -> float:
	return 1.0


## Tudo o que multiplica o dano de uma pancada neste herói.
func bonus(h: Heroi, via := &"golpe") -> float:
	var k := (Turno.valor(&"pesada", 1.0) if via == &"golpe" else 1.0) * (0.7 if Turno.memorando == &"vassoura" else 1.0)
	if dono.vida <= 2:
		k *= Turno.valor(&"furia", 1.0)
	if h.vida >= h.vida_maxima:
		k *= Turno.valor(&"primeira", 1.0)
	k *= 1.0 + Turno.valor(&"colecao", 0.0) * Turno.pecas.size()
	k *= 1.0 + minf(0.4, Turno.valor(&"reserva", 0.0) * Turno.gorjetas)
	return k


## Uma pancada, com combo, som, clarão e as melhorias que valem para toda arma.
## "via" é o gesto: &"golpe" ou &"volta".
func ferir(h: Heroi, dir: Vector2, dano: float, forca: float, via := &"golpe") -> void:
	combo += 1
	_sem_acertar = 0.0
	Turno.melhor_combo = maxi(Turno.melhor_combo, combo)
	var total := dano * bonus(h, via) * (1.0 + minf(1.0, (combo - 1) * dados.bonus_combo))
	h.machucar(total, dir * forca)
	var forte := total > 40.0
	# Cada acerto seguido soa um pouco mais agudo: dá para ouvir o combo.
	Som.tocar(&"pancada_forte" if forte else &"pancada", 0.05, 1.0 + minf(0.35, (combo - 1) * 0.04))
	Efeitos.clarao(h.global_position - dir * h.raio * 0.5 + Vector2(0, -8), 30.0 + minf(total, 70.0) * 0.5)
	Efeitos.impacto((0.075 if forte else 0.045) * dados.peso_do_impacto, (10.0 if forte else 6.0) * dados.peso_do_impacto)
	if combo > 1:
		Efeitos.texto(h.global_position + Vector2(0, -80), "%d×" % combo, Traco.LARANJA, mini(22 + combo * 2, 46))
	_medidor[via] += dados.gatilho if via == &"golpe" else 1.0
	if _medidor[via] >= 1.0:
		_medidor[via] = fmod(_medidor[via], 1.0)
		Reacao.disparar(via, h, dir)
	acertou.emit(h, combo)


## Combo de armas sem ida e volta: acaba depois de um tempo sem acertar.
func esfriar_combo(dt: float) -> void:
	_sem_acertar += dt
	if _sem_acertar > 1.4:
		combo = 0
