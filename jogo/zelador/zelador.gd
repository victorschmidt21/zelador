class_name Zelador
extends CharacterBody2D
## O jogador: anda, esquiva, arremessa e chama o martelo, dá vassourada.

signal vida_mudou(atual: int, maxima: int)
signal caiu

@export var dados: DadosZelador
@export var martelo: Martelo

## A arma na mão. É o próprio martelo, a menos que ele tenha trocado.
var arma: Arma

var vida := 0
## Ponto para onde olha. Vem do mouse, a menos que controle_externo esteja ligado.
var mira := Vector2.ZERO
var controle_externo := false
var direcao := Vector2.ZERO

var angulo := 0.0
var carga := 0.0
var carregando := false
var invencivel := 0.0
var esquivando := 0.0
var varrendo := 0.0
var passo := 0.0
## Melhoria Pegou o embalo: o próximo arremesso já sai carregado.
var embalado := false
## Só para testes e fotos: apanha, mas não perde vida.
var imune := false

var _empurrao := Vector2.ZERO
var _ataque_apertado := false
var _chamar_apertado := false
## Mira do controle, em radianos, e por quanto tempo ela ainda vale mais
## que a direção do movimento.
var _mira_controle := 0.0
var _segura_mira := 0.0
var _dir_esquiva := Vector2.RIGHT
var _recarga_esquiva := 0.0
var _recarga_vassoura := 0.0
var _atropelados: Array[Heroi] = []
var _v_esquiva := 0.0
## A corrida atual é da arma, e não uma esquiva.
var _investida := false
var _andar := Vector2.ZERO


func _ready() -> void:
	arma = martelo
	preparar(global_position)


## Troca a arma. "id" é um dos nomes de Perfil.MARTELOS.
func empunhar(id: StringName) -> void:
	var d := Perfil.dados_martelo(id)
	martelo.recolher()
	if arma != martelo:
		arma.recolher()
		arma.queue_free()
	arma = martelo
	match d.familia:
		&"rodo": arma = Rodo.new()
		&"pregadora": arma = Pregadora.new()
		&"desentupidor": arma = Desentupidor.new()
	arma.dados = d
	if arma != martelo:
		arma.dono = self
		get_parent().add_child(arma)


## Coice, onda, qualquer empurrão que não machuca.
func empurrar(v: Vector2) -> void:
	_empurrao += v


func recolher_arma() -> void:
	carregando = false
	carga = 0.0
	arma.recolher()


## Deixa pronto para uma nova invasão.
func preparar(onde: Vector2) -> void:
	global_position = onde
	vida = Turno.vida
	velocity = Vector2.ZERO
	_empurrao = Vector2.ZERO
	recolher_arma()
	_ataque_apertado = Input.is_action_pressed(&"arremessar")
	_chamar_apertado = Input.is_action_pressed(&"chamar")
	invencivel = 0.0
	embalado = false
	esquivando = 0.0
	_andar = Vector2.ZERO
	varrendo = 0.0
	_recarga_esquiva = 0.0
	_recarga_vassoura = 0.0
	vida_mudou.emit(vida, Turno.vida_maxima)


func curar(n: int) -> void:
	Turno.curar(n)
	vida = Turno.vida
	vida_mudou.emit(vida, Turno.vida_maxima)


func _unhandled_input(e: InputEvent) -> void:
	if controle_externo or vida <= 0:
		return
	# Um gatilho analógico manda vários eventos por aperto. Só a mudança conta.
	if e.is_action(&"arremessar"):
		var apertado := Input.is_action_pressed(&"arremessar")
		if apertado != _ataque_apertado:
			_ataque_apertado = apertado
			if apertado:
				apertar_ataque()
			else:
				soltar_ataque()
	elif e.is_action(&"chamar"):
		var apertado := Input.is_action_pressed(&"chamar")
		if apertado and not _chamar_apertado:
			arma.segundo()
		_chamar_apertado = apertado
	elif e.is_action_pressed(&"esquivar"):
		esquivar()


func apertar_ataque() -> void:
	arma.apertar()


func soltar_ataque() -> void:
	var tinha := carregando
	arma.soltar()
	if tinha:
		_recarga_vassoura = 0.2
	carregando = false
	carga = 0.0


func _physics_process(dt: float) -> void:
	invencivel -= dt
	varrendo -= dt
	_recarga_esquiva -= dt
	_recarga_vassoura -= dt
	if vida <= 0:
		return
	if not controle_externo:
		# Soltou durante a pausa: o aviso não chegou aqui.
		if _ataque_apertado and not Input.is_action_pressed(&"arremessar"):
			_ataque_apertado = false
			soltar_ataque()
		if _chamar_apertado and not Input.is_action_pressed(&"chamar"):
			_chamar_apertado = false
		direcao = Input.get_vector(&"esquerda", &"direita", &"cima", &"baixo")
		mira = _mirar_no_controle(dt) if Entrada.no_controle else get_global_mouse_position()
	angulo = (mira - global_position).angle()
	carga = carga + dt if carregando else 0.0

	if esquivando > 0.0:
		esquivando -= dt
		velocity = _dir_esquiva * _v_esquiva
		_quebrar_no_caminho()
		if Turno.tem(&"rodo"):
			_atropelar()
		if not _investida:
			if Turno.tem(&"c_sola") and Engine.get_physics_frames() % 5 == 0:
				Sala.atual.fogo.acender(global_position + Vector2(0, 10), 30.0, Turno.valor(&"c_sola", 0.0))
			if esquivando <= 0.0:
				Reacao.acabou_a_esquiva(self)
		Efeitos.rastro(global_position + Vector2(0, 8), Color(1, 1, 1, 0.4), 12)
	else:
		var v := dados.velocidade if arma.na_mao() else dados.velocidade_sem_martelo
		v *= Turno.valor(&"cafe", 1.0) * Turno.memo(&"rush", 1.0)
		v *= arma.freio()
		if carga > 0.1:
			v *= dados.freio_ao_carregar
		# Com sabão no piso, ele demora a pegar e a perder velocidade.
		_andar = _andar.lerp(direcao * v, 1.0 - exp(-3.6 * dt)) if Turno.memorando == &"sabao" else direcao * v
		velocity = _andar
		if direcao != Vector2.ZERO:
			var antes := sin(passo)
			passo += dt * 11.0
			if signf(antes) != signf(sin(passo)):
				Som.tocar(&"passo")
	velocity += _empurrao
	_empurrao *= exp(-7.0 * dt)
	move_and_slide()


## Analógico direito mira. Sem ele, a mira segue o movimento.
func _mirar_no_controle(dt: float) -> Vector2:
	var alavanca := Input.get_vector(&"mira_esquerda", &"mira_direita", &"mira_cima", &"mira_baixo")
	_segura_mira -= dt
	if alavanca.length() > 0.35:
		_mira_controle = alavanca.angle()
		_segura_mira = 0.35
	elif carregando and _segura_mira > 0.0:
		# Soltou o analógico com o martelo armado: mantém a última mira.
		_segura_mira = 0.35
	elif _segura_mira <= 0.0 and direcao != Vector2.ZERO:
		_mira_controle = direcao.angle()
	var final := _ajudar_mira(_mira_controle) if carregando else _mira_controle
	return global_position + Vector2.from_angle(final) * 300.0


## Puxa a mira para o herói mais alinhado. Ignora quem apararia o golpe,
## para não atrapalhar quem quer passar por ele e acertar na volta.
func _ajudar_mira(a: float) -> float:
	var menor := deg_to_rad(dados.mira_assistida)
	var melhor := a
	for h: Heroi in get_tree().get_nodes_in_group(&"herois"):
		var ate := h.global_position - global_position
		var desvio := absf(angle_difference(a, ate.angle()))
		if desvio < menor and ate.length() < 700.0 and not h.apararia(ate.normalized()):
			menor = desvio
			melhor = ate.angle()
	return melhor


func esquivar() -> void:
	if _recarga_esquiva > 0.0:
		return
	_dir_esquiva = direcao.normalized() if direcao != Vector2.ZERO else Vector2.from_angle(angulo)
	esquivando = dados.esquiva_duracao
	_v_esquiva = dados.esquiva_velocidade
	if Turno.tem(&"plantao") and arma == martelo and not martelo.na_mao():
		# Troca de plantão: ele e o martelo correm um para o outro.
		var ate := martelo.global_position - global_position
		_dir_esquiva = ate.normalized()
		_v_esquiva = Turno.valor(&"plantao", 0.0)
		esquivando = clampf(ate.length() / _v_esquiva * 0.7, 0.08, 0.4)
		martelo.chamar()
	_atropelados.clear()
	invencivel = maxf(invencivel, maxf(dados.esquiva_invencivel, esquivando + 0.12))
	_recarga_esquiva = dados.esquiva_recarga * (0.5 if Turno.tem(&"cafe") else 1.0)
	_investida = false
	Som.tocar(&"esquiva")
	Efeitos.fumaca(global_position + Vector2(0, 16), 5)
	Reacao.esquivou(self)


## Investida curta de uma arma: como a esquiva, mas quem manda é ela.
func investir(dir: Vector2, rapidez: float, tempo: float, protege := -1.0) -> void:
	_investida = true
	_dir_esquiva = dir
	_v_esquiva = rapidez
	esquivando = tempo
	invencivel = maxf(invencivel, protege if protege >= 0.0 else tempo + 0.12)
	_atropelados.clear()


func _quebrar_no_caminho() -> void:
	for o: Objeto in get_tree().get_nodes_in_group(&"objetos"):
		if o is Quebravel and global_position.distance_to(o.global_position) < o.raio + 26.0:
			o.golpe(_dir_esquiva)


func _atropelar() -> void:
	for h: Heroi in get_tree().get_nodes_in_group(&"herois"):
		if h not in _atropelados and global_position.distance_to(h.global_position) < h.raio + 34.0:
			_atropelados.append(h)
			h.machucar(Turno.valor(&"rodo", 0.0), _dir_esquiva * 520.0)
			Som.tocar(&"pancada")
			Efeitos.impacto(0.03, 4)


func varrer() -> void:
	if _recarga_vassoura > 0.0:
		return
	_recarga_vassoura = dados.vassoura_recarga
	_varrer_em_volta(deg_to_rad(dados.vassoura_abertura))


func _varrer_em_volta(abertura: float) -> void:
	varrendo = 0.18
	Som.tocar(&"vassoura")
	var acertou := false
	var frente := Vector2.from_angle(angulo)
	for h: Heroi in get_tree().get_nodes_in_group(&"herois"):
		var ate := h.global_position - global_position
		if ate.length() < dados.vassoura_alcance + h.raio and absf(frente.angle_to(ate)) <= abertura:
			h.varrido = true
			h.machucar(Turno.valor(&"aco", dados.vassoura_dano) * Turno.memo(&"vassoura", 1.0), (frente if abertura < PI else ate.normalized()) * dados.vassoura_empurrao)
			if Turno.tem(&"aco"):
				h.atordoar(0.7)
			acertou = true
	for p: Projetil in get_tree().get_nodes_in_group(&"projeteis"):
		if not p.rebatido and p.global_position.distance_to(global_position) < 110.0:
			p.rebater(frente)
			acertou = true
	for o: Objeto in get_tree().get_nodes_in_group(&"objetos"):
		var ate := o.global_position - global_position
		if ate.length() < dados.vassoura_alcance + o.raio and absf(frente.angle_to(ate)) <= abertura:
			o.golpe(frente)
	if acertou:
		Efeitos.impacto(0.03, 4)
	if Turno.tem(&"vento") and abertura < PI:
		var v := Vento.new()
		v.direcao = frente
		v.position = position + frente * 50.0
		get_parent().add_child(v)


## Chamado pelo martelo quando chega à mão.
func pegou_martelo(vinda: Vector2, acertos := 0) -> void:
	_empurrao += vinda * 90.0
	if Turno.tem(&"embalo") and acertos >= Turno.valor(&"embalo", 3.0):
		embalado = true
		Efeitos.texto(global_position + Vector2(0, -64), "Embalado!", Traco.LARANJA, 22)
	if Turno.tem(&"redemoinho"):
		Efeitos.anel(global_position, dados.vassoura_alcance + 20.0, Traco.PLACA, 0.25)
		_varrer_em_volta(PI)


func apanhar(de_onde: Vector2, forca := 320.0) -> void:
	if invencivel > 0.0 or vida <= 0:
		return
	_empurrao = (global_position - de_onde).normalized() * forca
	invencivel = dados.invencivel_apos_dano
	carregando = false
	Sala.atual.apanhou_na_invasao = true
	if Turno.tem(&"o_capacete") and Turno.capacete_gasto != Turno.andar and not imune:
		Turno.capacete_gasto = Turno.andar
		Efeitos.texto(global_position + Vector2(0, -76), "O capacete segurou!", Traco.AMARELO, 24)
		Efeitos.anel(global_position, 90.0, Traco.AMARELO, 0.35)
		Som.tocar(&"estatua")
		return
	if vida == 1 and Turno.gato:
		Turno.gato = false
		invencivel = 2.0
		Efeitos.texto(global_position + Vector2(0, -76), "O gato levou essa por você!", Traco.AMARELO, 26)
		Efeitos.anel(global_position, 120.0, Traco.AMARELO, 0.4)
		Efeitos.camera_lenta(0.5)
		Som.tocar(&"miau", 0.0)
		return
	if imune:
		return
	vida -= 1
	Turno.vida = vida
	Som.tocar(&"dano")
	Efeitos.impacto(0.1, 13)
	Efeitos.faiscas(global_position, 12, Traco.VERMELHO)
	vida_mudou.emit(vida, Turno.vida_maxima)
	if vida <= 0:
		caiu.emit()
