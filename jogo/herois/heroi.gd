@abstract
class_name Heroi
extends CharacterBody2D
## Base de todo herói: vida, empurrão, tontura, fogo, batida e fuga.
## Cada tipo estende esta classe e escreve _agir().

## Quem está na sala agora, na ordem de chegada. Vale mais que procurar no grupo
## a cada conta. Quando muda, nasce outra lista: quem está percorrendo a antiga
## termina em paz.
static var todos: Array[Heroi] = []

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
## Arremessado pelo desentupidor: atropela quem encontrar.
var _bola := 0.0
var _bola_dano := 0.0
var _elastico := 0.0
var _queda := 0.0
var _pisos := 0.0
var _rumo := Vector2.INF
var _destino := Vector2.INF
var _reto := true
var _frio := 0.0
var _vez := randi() % 3
var _afasta := Vector2.ZERO

## Gelo acumulado: três toques congelam.
var _toques_frios := 0
## Pregos cravados, esperando a marretada.
var pregos := 0
var pregos_em: Array[float] = []
var _rachado := 0.0
var _rachado_k := 1.0
var _sabao := 0.0
var _sabao_k := 1.0
var _espera_choque := 0.0
var _espera_para_raio := 0.0
## Marretada da pregadora: se bater na parede agora, fica preso nela por este tempo.
var _vai_pregar := 0.0
var _janela_do_prego := 0.0
var _queimando := 0.0
var _proxima_queimadura := 0.0
var _desvio := Vector2.ZERO
var _lado: float = [-1.0, 1.0].pick_random()


## O herói mais próximo de um ponto, ou null.
static func mais_perto(arvore: SceneTree, p: Vector2, alcance: float, menos: Heroi = null) -> Heroi:
	var melhor: Heroi = null
	for h: Heroi in Heroi.todos:
		var d := p.distance_to(h.global_position)
		if h != menos and d < alcance:
			alcance = d
			melhor = h
	return melhor


func _ready() -> void:
	raio = dados.raio * (1.2 if rancoroso or vip else 1.0)
	vida_maxima = roundf(dados.vida * (1.0 + Turno.peso() * dados.vida_por_invasao) * (1.6 if rancoroso else 1.0) * (Turno.regra(&"vip", 2.0) if vip else 1.0) * Turno.memo(&"atacado", 1.0) * (1.12 if Turno.nivel >= 1 else 1.0))
	vida = vida_maxima
	add_to_group(&"herois")
	var nova := todos.duplicate()
	nova.append(self)
	todos = nova


func sair_da_lista() -> void:
	remove_from_group(&"herois")
	if self in todos:
		var nova := todos.duplicate()
		nova.erase(self)
		todos = nova


func _exit_tree() -> void:
	sair_da_lista()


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
	_choque_termico()


func descongelar() -> void:
	_frio = 0.0
	_toques_frios = 0


## Dedo gelado: o terceiro toque seguido congela de vez.
func gelar_aos_poucos(tempo: float) -> void:
	_toques_frios = _toques_frios + 1 if gelado() else 1
	esfriar(2.4)
	if _toques_frios >= 3:
		_toques_frios = 0
		atordoar(tempo)
		Efeitos.anel(global_position, raio * 2.2, Color("bfefff"), 0.3)
		Som.tocar(&"bolha", 0.05, 1.4)


func incendiar(tempo: float) -> void:
	_queimando = maxf(_queimando, tempo)
	_choque_termico()


func em_chamas() -> bool:
	return _queimando > 0.0


func rachar(tempo: float, k: float) -> void:
	_rachado = tempo
	_rachado_k = k


func rachado() -> bool:
	return _rachado > 0.0


func ensaboar(k: float) -> void:
	_sabao = 2.0
	_sabao_k = k


func ensaboado() -> bool:
	return _sabao > 0.0


func em_bola() -> bool:
	return _bola > 0.0


func cravar(n: int, dir: Vector2) -> void:
	for i in n:
		pregos_em.append(dir.angle() + randf_range(-0.5, 0.5))
	pregos += n
	pregos_em = pregos_em.slice(-6)


func pregar(tempo: float) -> void:
	_vai_pregar = tempo
	_janela_do_prego = 0.7


## Combinação Choque térmico: fogo e gelo no mesmo herói.
func _choque_termico() -> void:
	if not Turno.tem(&"x_choque") or not gelado() or not em_chamas() or _espera_choque > 0.0 or vida <= 0.0:
		return
	_espera_choque = 1.4
	descongelar()
	_queimando = 0.0
	_estourar(Turno.valor(&"x_choque", 0.0), Color("ffffff"))


func _estourar(dano: float, cor: Color) -> void:
	var p := global_position
	Efeitos.anel(p, 100.0, cor, 0.35)
	Efeitos.clarao(p, 70.0)
	Efeitos.impacto(0.04, 9)
	Som.tocar(&"explosao")
	for o in Reacao.perto(get_tree(), p, 88.0):
		o.machucar(dano, p.direction_to(o.global_position) * 260.0, true)


## Todo raio passa por aqui, para as combinações da Elétrica valerem sempre.
func levar_raio(dano: float, de: Vector2, pula := true) -> void:
	if vida <= 0.0:
		return
	var p := global_position
	Efeitos.raio(de, p + Vector2(0, -12))
	Som.tocar(&"raio")
	var explode := Turno.tem(&"x_gas") and em_chamas() and _espera_choque <= 0.0
	var salta := pula and Turno.tem(&"x_super") and gelado()
	machucar(dano, Vector2.ZERO, true)
	if explode:
		_espera_choque = 0.8
		_estourar(Turno.valor(&"x_gas", 0.0), Color("ffb14a"))
	if salta:
		var n := 0
		for o in Reacao.perto(get_tree(), p, 250.0):
			if o != self and n < int(Turno.valor(&"x_super", 0.0)):
				n += 1
				o.levar_raio(dano, p + Vector2(0, -12), false)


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
	_rachado -= dt
	_sabao -= dt
	_espera_choque -= dt
	_janela_do_prego -= dt
	if pregos >= 4 and Turno.tem(&"p_brasa"):
		incendiar(0.3)
	_queimar(dt)
	_pisos -= dt
	if _queda > 0.0:
		_cair(dt)
		return
	if vida <= 0.0:
		return
	velocity = Vector2.ZERO
	if atordoado > 0.0:
		atordoado -= dt
		_na_tontura(dt)
	elif fuga != Fuga.NAO:
		_fugir()
	elif entrando > 0.0:
		entrando -= dt
		pass
	else:
		var pressa := (_ritmo if _animado > 0.0 else 1.0) * (1.0 if dados.chefe else Turno.regra(&"pressa", 1.0))
		# A cada andar, uma turma mais disposta.
		pressa *= 1.0 + 0.05 * Turno.andar
		if Turno.memorando == &"rush":
			pressa *= 1.2
		if dados.chefe and Turno.nivel >= 4:
			pressa *= 1.2
		if _frio > 0.0:
			pressa *= 0.8 if dados.chefe else 0.45
		# Cheio de prego, ele se arrasta: dá tempo de chegar para a marretada.
		if pregos >= 3 and not dados.chefe:
			pressa *= 0.65
		_agir(dt * pressa)
		velocity *= pressa
	velocity += empurrao + _afastar_dos_outros()
	empurrao *= exp(-ATRITO_EMPURRAO * Turno.valor(&"cera", 1.0) * Turno.memo(&"sabao", 1.0) * _atrito() * dt)
	move_and_slide()
	_tratar_batidas()
	if _bola > 0.0:
		_rolar(dt)
	elif empurrao.length() > 330.0 and Turno.tem(&"boliche"):
		_derrubar_outros()
	if empurrao.length() > 380.0 and Turno.tem(&"x_alcool") and Plataforma.a_cada(0.058):
		Sala.atual.fogo.acender(global_position + Vector2(0, 8), 26.0, Turno.valor(&"x_alcool", 0.0))


func _atrito() -> float:
	return (1.0 / _sabao_k if ensaboado() else 1.0) * (0.35 if gelado() and Turno.tem(&"x_pista") else 1.0)


## Combinações que pedem herói tonto.
func _na_tontura(dt: float) -> void:
	if Turno.tem(&"churrasco"):
		incendiar(0.3)
	if Turno.tem(&"x_para"):
		_espera_para_raio -= dt
		if _espera_para_raio <= 0.0:
			_espera_para_raio = 0.5
			levar_raio(Turno.valor(&"x_para", 0.0), global_position + Vector2(0, -260))


## Chega pela corda: cai do alto e só então começa a agir.
func cair_do_teto() -> void:
	_queda = 0.42
	altura = 330.0


func _cair(dt: float) -> void:
	_queda -= dt
	var k := clampf(_queda / 0.42, 0.0, 1.0)
	altura = 330.0 * k * k
	if _queda <= 0.0:
		altura = 0.0
		Efeitos.fumaca(global_position + Vector2(0, 14), 5)
		if dados.chefe:
			Efeitos.impacto(0.05, 15)
			Efeitos.anel(global_position, 140.0, Traco.PLACA, 0.4)
			Som.tocar(&"estatua")


## Vira projétil: voa reto e machuca os outros no caminho.
func virar_bola(v: Vector2, dano: float, elastico := 0.0) -> void:
	empurrao = v
	_bola = 0.7
	_bola_dano = dano
	_elastico = elastico
	atordoado = maxf(atordoado, 0.5)
	_interromper()


func _rolar(dt: float) -> void:
	_bola -= dt
	Efeitos.rastro(global_position, Color(Traco.LARANJA, 0.4), raio)
	for o: Heroi in Heroi.todos:
		if o != self and o._espera_boliche <= 0.0 and global_position.distance_to(o.global_position) < raio + o.raio + 10.0:
			o._espera_boliche = 0.45
			Som.tocar(&"pancada_forte")
			Efeitos.clarao(o.global_position, 40.0)
			Efeitos.impacto(0.04, 8)
			o.machucar(_bola_dano, empurrao * 0.75, true)
	for x: Objeto in get_tree().get_nodes_in_group(&"objetos"):
		if x is Quebravel or x is Barril or x is Estante:
			if global_position.distance_to(x.global_position) < raio + x.raio + 6.0:
				x.golpe(empurrao.normalized())


func _tratar_batidas() -> void:
	_desvio = Vector2.ZERO
	for i in get_slide_collision_count():
		var c := get_slide_collision(i)
		var peca := c.get_collider() as Peca
		var objeto := c.get_collider() as Objeto
		if objeto and empurrao.dot(c.get_normal()) < -BATIDA_MINIMA:
			objeto.golpe(-c.get_normal())
		if empurrao.dot(c.get_normal()) < -BATIDA_MINIMA:
			_bater(c.get_normal(), peca)
			return
		if peca or objeto:
			_desvio = c.get_normal()
		_esbarrar(peca)


func _bater(n: Vector2, peca: Peca) -> void:
	var forca := empurrao
	empurrao = empurrao.bounce(n) * (0.85 if _bola > 0.0 and _elastico > 0.0 else 0.4)
	if _bola > 0.0 and _elastico > 0.0:
		atordoado = maxf(atordoado, _elastico)
	Som.tocar(&"parede")
	Efeitos.fumaca(global_position - n * raio, 6)
	Efeitos.impacto(0.03, 5)
	if peca:
		peca.reagir(forca)
	else:
		atordoado = maxf(atordoado, 0.5)
	if _janela_do_prego > 0.0 and not dados.chefe:
		# Pregado na parede, como um quadro.
		_janela_do_prego = 0.0
		empurrao = Vector2.ZERO
		_bola = 0.0
		atordoado = maxf(atordoado, _vai_pregar)
		Efeitos.texto(global_position + Vector2(0, -74), "Pregado!", Traco.AMARELO, 22)
		Som.tocar(&"prego")
	if Turno.tem(&"x_agua"):
		levar_raio(Turno.valor(&"x_agua", 0.0), global_position + Vector2(0, -200))
	var k := 1.7 if Turno.tem(&"cera") else (1.2 if Turno.memorando == &"sabao" else 1.0)
	if ensaboado():
		k *= 0.5 + _sabao_k * 0.5
	if gelado() and Turno.tem(&"x_pista"):
		k *= Turno.valor(&"x_pista", 1.0)
	machucar(forca.length() * BATIDA_DANO * k, Vector2.ZERO, true)


## Melhoria Boliche: quem é arremessado derruba os outros.
func _derrubar_outros() -> void:
	if _espera_boliche > 0.0:
		return
	for o: Heroi in Heroi.todos:
		if o != self and o._espera_boliche <= 0.0 and global_position.distance_to(o.global_position) < raio + o.raio + 8.0:
			o._espera_boliche = 0.5
			_espera_boliche = 0.15
			Som.tocar(&"parede")
			Efeitos.clarao(o.global_position, 34.0)
			o.machucar(Turno.valor(&"boliche", 0.0), empurrao * 0.8, true)
			return


func _queimar(dt: float) -> void:
	if _queda <= 0.0 and (Sala.atual.fogo.queima(global_position) or _na_chapa()):
		incendiar(0.25)
	if _queimando <= 0.0:
		return
	_queimando -= dt
	_proxima_queimadura -= dt
	if _proxima_queimadura <= 0.0:
		_proxima_queimadura = FOGO_INTERVALO
		machucar(FOGO_DANO, Vector2.ZERO, true)


func _na_chapa() -> bool:
	if altura >= 5.0:
		return false
	for c in Sala.atual.chapas:
		if c.queima(global_position):
			return true
	return false


## "armadilha" marca dano que não veio direto do martelo ou da vassoura.
func machucar(dano: float, forca := Vector2.ZERO, armadilha := false) -> void:
	if vida <= 0.0 or intocavel():
		return
	if bolha:
		bolha = false
		empurrao += forca * dados.leveza * 0.5
		Efeitos.anel(global_position + Vector2(0, -8), raio * 2.0, Color("bfe9ff"), 0.25)
		Efeitos.faiscas(global_position, 12, Color("bfe9ff"))
		Som.tocar(&"bolha")
		return
	if rachado():
		dano *= _rachado_k
	if atordoado > 0.0 and gelado():
		dano *= Turno.valor(&"x_bloco", 1.0)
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


## Chefe gritando entre uma fase e outra não sente nada.
func intocavel() -> bool:
	return false


func atordoar(tempo: float) -> void:
	atordoado = maxf(atordoado, tempo * lerpf(0.3, 1.0, dados.leveza))
	if dados.leveza > 0.5:
		_interromper()


func _sair(armadilha: bool) -> void:
	sair_da_lista()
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
	var saida := Sala.atual.saida_de_fuga(global_position)
	andar_ate(saida, 175.0)
	frente = velocity.angle()
	if global_position.distance_to(saida) < 46.0:
		vida = 0.0
		sair_da_lista()
		fugiu.emit(self)
		queue_free()


func andar_ate(p: Vector2, rapidez := dados.velocidade) -> void:
	# O caminho é recalculado algumas vezes por segundo, ou se o destino mudar muito.
	if _pisos <= 0.0 or _destino.distance_squared_to(p) > 3600.0 or global_position.distance_squared_to(_rumo) < 400.0:
		_pisos = 0.18 + randf() * 0.08
		_destino = p
		_rumo = Sala.atual.mapa.rumo(global_position, p, raio * 0.8)
		_reto = _rumo.is_equal_approx(p)
	var dir := global_position.direction_to(p if _reto else _rumo)
	if _desvio != Vector2.ZERO:
		# Encostou numa peça: contorna em vez de empurrar.
		dir = (dir + _desvio.orthogonal() * _lado * 1.3).normalized()
	velocity = dir * rapidez
	passo += get_physics_process_delta_time() * rapidez * 0.09


## Para onde o zelador vai estar daqui a pouco: quem persegue corta caminho.
func na_frente(quanto := 0.45) -> Vector2:
	var longe := global_position.distance_to(alvo.global_position)
	var p := alvo.global_position + alvo.velocity * minf(quanto, longe / 400.0)
	return p if not Sala.atual.mapa.solido(p) else alvo.global_position


## Enxerga o zelador, sem parede no meio?
func vendo() -> bool:
	return Sala.atual.mapa.visao(global_position, alvo.global_position)


func afastar_de(p: Vector2, rapidez := dados.velocidade) -> void:
	var longe := global_position + p.direction_to(global_position) * 90.0
	var mapa := Sala.atual.mapa
	if not mapa.livre(longe, raio):
		# Encurralado: escapa pelo lado que tiver mais espaço.
		var lado := p.direction_to(global_position).orthogonal() * 110.0
		longe = global_position + (lado if mapa.livre(global_position + lado, raio) else -lado)
	andar_ate(longe, rapidez)


func virar_para(angulo: float, dt: float) -> void:
	frente = rotate_toward(frente, angulo, dados.giro * dt)


## Refeito a cada três quadros, em rodízio: com a sala cheia, é a conta mais cara.
func _afastar_dos_outros() -> Vector2:
	_vez = (_vez + 1) % 3
	if _vez != 0:
		return _afasta
	var soma := Vector2.ZERO
	for o: Heroi in Heroi.todos:
		var ate := global_position - o.global_position
		var folga := (raio + o.raio) * 0.85 - ate.length()
		if o != self and folga > 0.0:
			soma += ate.normalized() * folga * 12.0
	_afasta = soma
	return soma
