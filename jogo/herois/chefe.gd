@abstract
class_name Chefe
extends Heroi
## Base dos chefes: três fases, golpes que não se repetem em seguida, um grito
## entre as fases que limpa a tela, e resistência a tontura em sequência.
## Cada fase traz golpe novo, não só pressa: o jogador reaprende a luta.

## O grito: ninguém machuca o chefe, e ele empurra o Zé para longe.
const GRITO := 1.35
const RESISTENCIA := 5.5

var fase := 0
var golpe := &""
## Segundos restantes da etapa atual do golpe, e qual é ela.
var tempo := 0.0
var etapa := 0
var gritando := 0.0
## Golpe que a tontura não cancela, como estar no ar.
var firme := false

var _ultimo := &""
var _descanso := 1.0
var _resistente := 0.0

@onready var d: DadosChefe = dados


## {golpe: peso} do que ele pode fazer agora.
@abstract func _golpes() -> Dictionary
@abstract func _comecar(g: StringName) -> void
@abstract func _seguir(g: StringName, dt: float) -> void


## Reforços e afins, durante o grito.
func _nova_fase() -> void:
	pass


## Como se move entre um golpe e outro.
func _andar(ate: Vector2, _dt: float) -> void:
	if ate.length() > d.golpe_distancia:
		andar_ate(alvo.global_position)


## Um número do golpe. Avisos encurtam um pouco a cada fase.
func n(nome: String) -> float:
	var v := float(d.numeros[nome])
	return v * (1.0 - 0.07 * fase) if nome.ends_with("_aviso") or nome.ends_with("_preparo") or nome.ends_with("_mira") else v


func fases() -> Array:
	return Array(d.fases_em)


func intocavel() -> bool:
	return gritando > 0.0 or _queda > 0.0


func _physics_process(dt: float) -> void:
	_resistente -= dt
	if gritando > 0.0:
		gritando -= dt
		empurrao = Vector2.ZERO
	super(dt)


func _agir(dt: float) -> void:
	if gritando > 0.0:
		return
	var ate := alvo.global_position - global_position
	if golpe == &"":
		virar_para(ate.angle(), dt)
		_descanso -= dt
		_andar(ate, dt)
		if _descanso <= 0.0:
			_sortear_golpe()
		return
	tempo -= dt
	_seguir(golpe, dt)


func _sortear_golpe() -> void:
	var opcoes := _golpes()
	if opcoes.size() > 1:
		opcoes.erase(_ultimo)
	var soma := 0.0
	for k: StringName in opcoes:
		soma += opcoes[k]
	var r := randf() * soma
	for k: StringName in opcoes:
		r -= opcoes[k]
		if r <= 0.0:
			golpe = k
			break
	_ultimo = golpe
	etapa = 0
	tempo = 0.0
	firme = false
	_comecar(golpe)


func terminar(extra := 0.0) -> void:
	golpe = &""
	firme = false
	altura = 0.0
	set_collision_mask_value(5, true)
	_descanso = d.pausa[mini(fase, d.pausa.size() - 1)] + extra


## A vida para em cada marca: nenhuma fase é pulada, por mais forte que bata.
func machucar(dano: float, forca := Vector2.ZERO, armadilha := false) -> void:
	if intocavel():
		return
	var marca := vida_maxima * d.fases_em[fase] if fase < d.fases_em.size() else 0.0
	if marca > 0.0 and vida - dano <= marca:
		super(maxf(1.0, vida - marca), forca, armadilha)
		_gritar()
		return
	super(dano, forca, armadilha)


func _gritar() -> void:
	terminar(0.2)
	gritando = GRITO
	atordoado = 0.0
	_queimando = 0.0
	Efeitos.texto(global_position + Vector2(0, -100), d.falas[mini(fase, d.falas.size() - 1)], Traco.PLACA, 30)
	fase += 1
	for q in get_tree().get_nodes_in_group(&"projeteis") + get_tree().get_nodes_in_group(&"perigos"):
		q.queue_free()
	var ate := alvo.global_position - global_position
	alvo.empurrar(ate.normalized() * clampf(900.0 - ate.length() * 1.5, 150.0, 800.0))
	alvo.invencivel = maxf(alvo.invencivel, 0.9)
	Efeitos.anel(global_position, 280.0, Traco.VERMELHO, 0.6)
	Efeitos.impacto(0.12, 20)
	Efeitos.camera_lenta(0.35)
	Som.tocar(&"grito")
	_nova_fase()


## Uma tontura de cada vez: depois dela, ele resiste por alguns segundos.
func atordoar(tempo_tonto: float) -> void:
	if intocavel() or firme:
		return
	if _resistente > 0.0:
		return
	_resistente = RESISTENCIA
	atordoado = maxf(atordoado, minf(tempo_tonto, 1.3) * 0.75)
	_cancelar()
	terminar()


## Tontura que o próprio chefe causou: é a abertura para bater nele.
func tontear(quanto: float) -> void:
	terminar(0.1)
	atordoado = quanto
	_resistente = maxf(_resistente, quanto + 2.0)


func _cancelar() -> void:
	for p: Perigo in get_tree().get_nodes_in_group(&"perigos"):
		if p.segue == self:
			p.queue_free()


# --- golpes que vários chefes usam

## Corte em leque à frente, com aviso.
func leque(raio_: float, aviso: float, abertura := 1.7) -> void:
	frente = global_position.angle_to_point(alvo.global_position)
	var p := Perigo.cone(global_position, frente, abertura, raio_, aviso, func() -> void:
		Som.tocar(&"golpe")
		Efeitos.impacto(0.0, 7))
	p.segue = self


## Pontos espalhados pela sala, alguns em volta do Zé.
func espalhar(quantos: int, perto: int) -> Array[Vector2]:
	var lista: Array[Vector2] = []
	var mapa := Sala.atual.mapa
	for i in quantos:
		if i < perto:
			lista.append(mapa.prender(alvo.global_position + Vector2.from_angle(randf() * TAU) * randf_range(0.0, 130.0)))
		else:
			lista.append(mapa.ponto_solto(alvo.global_position, 120.0, 620.0))
	return lista


## Roda de tiros iguais, com uma folga para passar.
func roda(tipo_: Projetil.Tipo, quantos: int, rapidez: float, giro := 0.0) -> void:
	for i in quantos:
		var a := giro + TAU * i / quantos
		Projetil.disparar(tipo_, global_position + Vector2.from_angle(a) * raio, Vector2.from_angle(a) * rapidez)
