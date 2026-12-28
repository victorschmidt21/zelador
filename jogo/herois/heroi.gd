@abstract
class_name Heroi
extends CharacterBody2D
## Base de todo herói: vida, empurrão, tontura, fogo, batida e fuga.
## Cada tipo estende esta classe e escreve _agir().

signal expulso(heroi: Heroi)
signal fugiu(heroi: Heroi)
## O chefe pediu reforço.
signal chamou(tipo: StringName, quantos: int)

enum Fuga { NAO, COM_RANCOR, DE_MEDO }

const DESPEDIDAS: Array[String] = ["Tchau!", "Expulso!", "Volte nunca!", "Fora do horário!"]
## Acima desta velocidade de empurrão, bater em algo machuca.
const BATIDA_MINIMA := 250.0
const BATIDA_DANO := 0.035
const ATRITO_EMPURRAO := 4.2
const FOGO_DANO := 8.0
const FOGO_INTERVALO := 0.4

@export var tipo: StringName
@export var dados: DadosHeroi

var alvo: Zelador
var nome := ""
var vida := 0.0
var vida_maxima := 0.0
var raio := 20.0
var rancoroso := false
var fuga := Fuga.NAO
var empurrao := Vector2.ZERO
var atordoado := 0.0
var piscando := 0.0
## Direção para onde está virado, em radianos.
var frente := PI / 2
var passo := 0.0
## Tempo entrando pela porta, sem atacar.
var entrando := 0.6
## Altura do pulo, só para o desenho.
var altura := 0.0
## Bolha do paladino: anula a próxima pancada.
var bolha := false
## Cliente VIP: mais vida, mais gorjeta.
var vip := false
## O último golpe veio da vassoura?
var varrido := false
## Saiu por armadilha, fogo, parede ou pancada de outro herói.
var saiu_por_armadilha := false

var _ritmo := 1.0
var _animado := 0.0
var _espera_boliche := 0.0
var _frio := 0.0

var _queimando := 0.0
var _proxima_queimadura := 0.0
var _desvio := Vector2.ZERO
var _lado: float = [-1.0, 1.0].pick_random()


## O herói mais próximo de um ponto, ou null.
static func mais_perto(arvore: SceneTree, p: Vector2, alcance: float, menos: Heroi = null) -> Heroi:
	var melhor: Heroi = null
	for h: Heroi in arvore.get_nodes_in_group(&"herois"):
		var d := p.distance_to(h.global_position)
		if h != menos and d < alcance:
			alcance = d
			melhor = h
	return melhor


func _ready() -> void:
	raio = dados.raio * (1.2 if rancoroso or vip else 1.0)
	vida_maxima = roundf(dados.vida * (1.0 + Turno.invasao * dados.vida_por_invasao) * (1.6 if rancoroso else 1.0) * (Turno.regra(&"vip", 2.0) if vip else 1.0) * Turno.memo(&"atacado", 1.0) * (1.12 if Turno.nivel >= 1 else 1.0))
	vida = vida_maxima
	add_to_group(&"herois")


## Decide o que fazer neste quadro. Use andar_ate() e virar_para().
@abstract func _agir(dt: float) -> void


## Chamado quando leva um empurrão ou tontura, para cancelar golpes.
func _interromper() -> void:
	pass


## Chamado quando bate numa parede ou peça andando por conta própria.
func _esbarrar(_em: Peca) -> void:
	pass


## Frações de vida em que o chefe muda de fase, para a barra.
func fases() -> Array:
	return []


## O bardo acelera o herói por um instante.
func animar(ritmo: float) -> void:
	_ritmo = ritmo
	_animado = 0.2


## O martelo do freezer deixa o herói lento.
func esfriar(tempo: float) -> void:
	_frio = maxf(_frio, tempo)


func gelado() -> bool:
	return _frio > 0.0


func animado() -> bool:
	return _animado > 0.0


## Diz se a defesa pararia um martelo vindo nesta direção, sem fazer nada.
func apararia(_direcao: Vector2) -> bool:
	return false


## Devolve true se a defesa parou um martelo vindo nesta direção.
func bloqueia(_direcao: Vector2) -> bool:
	return false


func _physics_process(dt: float) -> void:
	piscando -= dt
	_animado -= dt
	_espera_boliche -= dt
	_frio -= dt
	_queimar(dt)
	if vida <= 0.0:
		return
	velocity = Vector2.ZERO
	if atordoado > 0.0:
		atordoado -= dt
	elif fuga != Fuga.NAO:
		_fugir()
	elif entrando > 0.0:
		entrando -= dt
		velocity = Vector2(0, 70)
	else:
		var pressa := (_ritmo if _animado > 0.0 else 1.0) * (1.0 if dados.chefe else Turno.regra(&"pressa", 1.0))
		if Turno.memorando == &"rush":
			pressa *= 1.2
		if dados.chefe and Turno.nivel >= 4:
			pressa *= 1.2
		if _frio > 0.0:
			pressa *= 0.8 if dados.chefe else 0.45
		_agir(dt * pressa)
		velocity *= pressa
	velocity += empurrao + _afastar_dos_outros()
	empurrao *= exp(-ATRITO_EMPURRAO * Turno.valor(&"cera", 1.0) * Turno.memo(&"sabao", 1.0) * dt)
	move_and_slide()
	_tratar_batidas()
	if empurrao.length() > 330.0 and Turno.tem(&"boliche"):
		_derrubar_outros()


func _tratar_batidas() -> void:
	_desvio = Vector2.ZERO
	for i in get_slide_collision_count():
		var c := get_slide_collision(i)
		var peca := c.get_collider() as Peca
		if empurrao.dot(c.get_normal()) < -BATIDA_MINIMA:
			_bater(c.get_normal(), peca)
			return
		if peca:
			_desvio = c.get_normal()
		_esbarrar(peca)


func _bater(n: Vector2, peca: Peca) -> void:
	var forca := empurrao
	empurrao = empurrao.bounce(n) * 0.4
	Som.tocar(&"parede")
	Efeitos.fumaca(global_position - n * raio, 6)
	Efeitos.impacto(0.03, 5)
	if peca:
		peca.reagir(forca)
	else:
		atordoado = maxf(atordoado, 0.5)
	machucar(forca.length() * BATIDA_DANO * (1.7 if Turno.tem(&"cera") else (1.2 if Turno.memorando == &"sabao" else 1.0)), Vector2.ZERO, true)


## Melhoria Boliche: quem é arremessado derruba os outros.
func _derrubar_outros() -> void:
	if _espera_boliche > 0.0:
		return
	for o: Heroi in get_tree().get_nodes_in_group(&"herois"):
		if o != self and o._espera_boliche <= 0.0 and global_position.distance_to(o.global_position) < raio + o.raio + 8.0:
			o._espera_boliche = 0.5
			_espera_boliche = 0.15
			Som.tocar(&"parede")
			Efeitos.clarao(o.global_position, 34.0)
			o.machucar(Turno.valor(&"boliche", 0.0), empurrao * 0.8, true)
			return


func _queimar(dt: float) -> void:
	if Sala.atual.fogo.queima(global_position):
		_queimando = 0.25
	if _queimando <= 0.0:
		return
	_queimando -= dt
	_proxima_queimadura -= dt
	if _proxima_queimadura <= 0.0:
		_proxima_queimadura = FOGO_INTERVALO
		machucar(FOGO_DANO, Vector2.ZERO, true)


## "armadilha" marca dano que não veio direto do martelo ou da vassoura.
func machucar(dano: float, forca := Vector2.ZERO, armadilha := false) -> void:
	if vida <= 0.0:
		return
	if bolha:
		bolha = false
		empurrao += forca * dados.leveza * 0.5
		Efeitos.anel(global_position + Vector2(0, -8), raio * 2.0, Color("bfe9ff"), 0.25)
		Efeitos.faiscas(global_position, 12, Color("bfe9ff"))
		Som.tocar(&"bolha")
		return
	var d := maxf(1.0, roundf(dano))
	vida -= d
	piscando = 0.12
	empurrao += forca * dados.leveza
	if forca.length() * dados.leveza > 200.0:
		_interromper()
	Efeitos.texto(global_position + Vector2(randf_range(-8, 8), -44), str(int(d)), Traco.LARANJA if d >= 45 else Traco.PLACA, 30 if d >= 45 else 20)
	Efeitos.faiscas(global_position + Vector2(0, -10), 6, Traco.PLACA)
	if vida <= 0.0:
		if varrido and not armadilha:
			Turno.por_vassoura += 1
		_sair(armadilha)
	else:
		Sala.atual.talvez_fugir(self)
	varrido = false


func atordoar(tempo: float) -> void:
	atordoado = maxf(atordoado, tempo * lerpf(0.3, 1.0, dados.leveza))
	if dados.leveza > 0.5:
		_interromper()


func _sair(armadilha: bool) -> void:
	remove_from_group(&"herois")
	saiu_por_armadilha = armadilha
	if _queimando > 0.0 and Turno.tem(&"vela"):
		Sala.atual.fogo.acender(global_position, 46.0, Turno.valor(&"vela", 0.0))
	Turno.contar_expulso(armadilha)
	var voa := Expulsao.new()
	voa.boneco = Boneco.new(tipo)
	voa.tamanho = raio / 20.0
	voa.position = position
	voa.lado = signf(empurrao.x) if absf(empurrao.x) > 1.0 else 1.0
	voa.impulso = empurrao.limit_length(520.0) * 0.8 + Vector2(voa.lado * 90.0, -430.0)
	get_parent().add_child.call_deferred(voa)
	Efeitos.faiscas(global_position, 22, [Traco.LARANJA, Traco.AMARELO, Traco.PLACA].pick_random(), 380)
	Efeitos.fumaca(global_position, 9, Color("e9dcf2"), 34.0)
	Efeitos.texto(global_position + Vector2(0, -66), DESPEDIDAS.pick_random(), Traco.AMARELO, 21)
	Efeitos.impacto(0.05, 7)
	Som.tocar(&"expulso")
	expulso.emit(self)
	queue_free()


func _fugir() -> void:
	andar_ate(Sala.PORTA, 175.0)
	frente = velocity.angle()
	if global_position.distance_to(Sala.PORTA) < 42.0:
		vida = 0.0
		remove_from_group(&"herois")
		fugiu.emit(self)
		queue_free()


func andar_ate(p: Vector2, rapidez := dados.velocidade) -> void:
	var dir := global_position.direction_to(p)
	if _desvio != Vector2.ZERO:
		# Encostou numa peça: contorna em vez de empurrar.
		dir = (dir + _desvio.orthogonal() * _lado * 1.3).normalized()
	velocity = dir * rapidez
	passo += get_physics_process_delta_time() * rapidez * 0.09


func afastar_de(p: Vector2, rapidez := dados.velocidade) -> void:
	andar_ate(global_position * 2.0 - p, rapidez)


func virar_para(angulo: float, dt: float) -> void:
	frente = rotate_toward(frente, angulo, dados.giro * dt)


func _afastar_dos_outros() -> Vector2:
	var soma := Vector2.ZERO
	for o: Heroi in get_tree().get_nodes_in_group(&"herois"):
		var ate := global_position - o.global_position
		var folga := (raio + o.raio) * 0.85 - ate.length()
		if o != self and folga > 0.0:
			soma += ate.normalized() * folga * 12.0
	return soma
