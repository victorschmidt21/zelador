@abstract
class_name Peca
extends StaticBody2D
## Base das peças. Regra do jogo: toda peça reage ao martelo.

@export var tipo: StringName
@export var dados: DadosPeca

var recarregando := 0.0
var desarmada := false
var balanco := 0.0
## Lugar escolhido na preparação. O mago pode tirar a peça daqui.
var lugar := Vector2.INF


func _ready() -> void:
	add_to_group(&"pecas")


func _physics_process(dt: float) -> void:
	recarregando -= dt
	balanco -= dt


## O que a peça faz quando leva uma pancada nesta direção.
@abstract func _efeito(direcao: Vector2) -> void


## Peça reformada na máquina: alcança mais, bate mais e recarrega antes.
func reformada() -> bool:
	return tipo in Turno.reformas


func alcance() -> float:
	return dados.alcance * (1.25 if reformada() else 1.0)


func dano() -> float:
	return dados.dano * (1.4 if reformada() else 1.0)


func multiplicador() -> float:
	return dados.multiplicador + (0.2 if reformada() else 0.0)


func pronta() -> bool:
	return not desarmada and recarregando <= 0.0


## Pancada de martelo, de herói arremessado ou de Sir Galante.
func reagir(direcao: Vector2, em_corrente := false) -> bool:
	if not pronta():
		return false
	recarregando = dados.recarga * Turno.valor(&"manut", 1.0) * Turno.regra(&"greve", 1.0) * Turno.memo(&"inquietas", 1.0) * (0.65 if reformada() else 1.0)
	balanco = 0.3
	_efeito(direcao.normalized())
	Reacao.peca_reagiu(self)
	if Turno.tem(&"corrente") and not em_corrente:
		for i in int(Turno.valor(&"corrente", 0.0)):
			_chamar_vizinha()
	return true


## Melhoria Peças sindicalizadas: a mais próxima ainda pronta reage junto.
func _chamar_vizinha() -> void:
	var melhor: Peca = null
	var menor := 520.0
	for p: Peca in get_tree().get_nodes_in_group(&"pecas"):
		var dist := global_position.distance_to(p.global_position)
		if p != self and p.pronta() and p.dados.recarga > 0.0 and dist < menor:
			menor = dist
			melhor = p
	if melhor:
		Efeitos.raio(global_position, melhor.global_position)
		melhor.reagir(global_position.direction_to(melhor.global_position), true)


## O martelo voando encostou. Pilar e portal mudam o caminho dele.
func martelada(m: Martelo) -> void:
	if desarmada:
		consertar()
		return
	reagir(m.velocity)
	m.velocity *= 0.8


## O martelo voltando encostou.
func martelada_na_volta(m: Martelo) -> void:
	if desarmada:
		consertar()
	else:
		reagir(m.velocity)


## Levou golpe de uma arma que não é o martelo.
func golpeada(direcao: Vector2) -> void:
	if desarmada:
		consertar()
	else:
		reagir(direcao)


func desarmar() -> void:
	desarmada = true
	Efeitos.texto(global_position + Vector2(0, -50), "Desarmado", Color("ffb3a0"))
	Som.tocar(&"desarme")


func consertar() -> void:
	desarmada = false
	recarregando = 0.5
	Efeitos.texto(global_position + Vector2(0, -50), "Consertado!", Traco.AMARELO)
	Som.tocar(&"conserto", 0.0)


## Volta ao estado inicial entre invasões.
func restaurar() -> void:
	desarmada = false
	recarregando = 0.0
	balanco = 0.0
	if lugar != Vector2.INF:
		position = lugar


func herois_perto(raio: float) -> Array[Heroi]:
	var lista: Array[Heroi] = []
	for h: Heroi in get_tree().get_nodes_in_group(&"herois"):
		if global_position.distance_to(h.global_position) < raio:
			lista.append(h)
	return lista
