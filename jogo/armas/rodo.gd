class_name Rodo
extends Arma
## A espada do Zé, e ela tem ritmo. Cada golpe fecha um anel em volta dele:
## clicar quando o anel encosta emenda o segundo e o terceiro golpes, que são
## os que valem. Clicar sem parar tropeça e só dá o golpe fraco.
## Golpe no tempo que acerta enche o balde; o segundo botão gasta o balde
## inteiro para passar o rodo em todo mundo.

const RASTRO: Texture2D = preload("res://arte/particulas/slash_04.png")

## Golpe atual da sequência: 0, 1 e 2.
var golpe := 0
var golpeando := 0.0
var investindo := 0.0
var baldes := 1

var _dura := 0.25
var _depois := 9.0
var _pedido := false
var _tropeco := 0.0
var _encheu := false
var _angulo := 0.0
var _gasto := 1
var _levados: Array[Heroi] = []
var _tocadas: Array = []
var _avisos := Node2D.new()

@onready var d: DadosRodo = dados


func _ready() -> void:
	collision_layer = 0
	collision_mask = 0
	_avisos.material = Traco.sem_luz()
	_avisos.draw.connect(_desenhar)
	_avisos.z_index = 6
	add_child(_avisos)


func na_mao() -> bool:
	return golpeando <= 0.0 and investindo <= 0.0


func recolher() -> void:
	golpe = 0
	golpeando = 0.0
	investindo = 0.0
	baldes = 1
	_pedido = false
	_tropeco = 0.0
	_depois = 9.0
	combo = 0


func freio() -> float:
	return d.freio if golpeando > 0.0 else 1.0


func janela() -> float:
	return d.janela * Turno.valor(&"r_radio", 1.0)


## O anel está encostando agora?
func no_tempo() -> bool:
	return golpeando <= 0.0 and _depois <= janela() and golpe < 2 and _tropeco <= 0.0


func apertar() -> void:
	if investindo > 0.0 or dono.esquivando > 0.0 or dono.vida <= 0:
		return
	if golpeando > 0.0 or _tropeco > 0.0:
		# Cedo demais. O golpe até sai, mas recomeça do primeiro. A folga
		# no fim do movimento perdoa quem errou por um triz.
		if not _pedido and golpeando > 0.0 and golpeando < 0.05 and golpe < 2:
			golpeando = 0.0
			_depois = 0.0
		else:
			_pedido = true
			return
	if no_tempo():
		golpe += 1
		Som.tocar(&"foco", 0.0, 1.0 + golpe * 0.25)
	else:
		golpe = 0
	_golpear()


func soltar() -> void:
	pass


func segundo() -> void:
	if investindo > 0.0:
		return
	if baldes <= 0:
		Som.tocar(&"foco")
		Efeitos.texto(dono.global_position + Vector2(0, -70), "Balde vazio: golpeie no tempo", Traco.PLACA, 18)
		return
	_gasto = baldes
	baldes = 0
	investindo = d.investida_tempo + d.tempo_por_balde * _gasto
	golpeando = 0.0
	golpe = 0
	_depois = 9.0
	_pedido = false
	_levados.clear()
	_tocadas.clear()
	_angulo = dono.angulo
	dono.investir(Vector2.from_angle(_angulo), d.investida_rapidez, investindo, 0.16)
	Som.tocar(&"rodo", 0.05, 1.2 - _gasto * 0.1)


func alcance() -> float:
	return d.alcance * Turno.valor(&"r_cabo", 1.0)


func _physics_process(dt: float) -> void:
	global_position = dono.global_position
	esfriar_combo(dt)
	_avisos.queue_redraw()
	if investindo > 0.0:
		_empurrar(dt)
		return
	if golpeando > 0.0:
		golpeando -= dt
		if golpe == 2:
			_acertar()
		if golpeando <= 0.0:
			_depois = 0.0
			if _pedido:
				_tropeco = d.tropeco
		return
	_depois += dt
	if _tropeco > 0.0:
		_tropeco -= dt
		if _tropeco <= 0.0 and _pedido and dono.esquivando <= 0.0 and dono.vida > 0:
			_depois = 9.0
			golpe = 0
			_golpear()


func _golpear() -> void:
	_pedido = false
	_dura = d.tempo_do_giro if golpe == 2 else d.tempo_do_golpe
	golpeando = _dura
	_angulo = dono.angulo
	_encheu = false
	_levados.clear()
	_tocadas.clear()
	Som.tocar(&"corte", 0.06, 1.0 - golpe * 0.09)
	if golpe == 2:
		_fechar_sequencia()
	else:
		_acertar()


## O terceiro golpe no tempo: é aqui que cada modelo mostra a que veio.
func _fechar_sequencia() -> void:
	var frente := Vector2.from_angle(_angulo)
	if d.jeito == &"vapor":
		var v := Vapor.new()
		v.dados = d
		v.position = dono.position + frente * 70.0
		get_parent().add_child(v)
	elif d.jeito == &"estocada":
		dono.empurrar(frente * 300.0)
	if Turno.tem(&"r_onda"):
		var v := Vento.new()
		v.direcao = frente
		v.dano = Turno.valor(&"r_onda", 0.0) * Turno.valor(&"pesada", 1.0)
		v.position = dono.position + frente * 40.0
		get_parent().add_child(v)


## O ponto está na área deste golpe?
func _pega(p: Vector2, r: float) -> bool:
	var ate := p - dono.global_position
	var frente := Vector2.from_angle(_angulo)
	if d.jeito == &"estocada":
		var longe := alcance() * (1.3 if golpe == 2 else 1.0)
		var ao_longo := frente.dot(ate)
		return ao_longo > -10.0 and ao_longo < longe + r and absf(frente.cross(ate)) < d.largura + r
	if golpe == 2:
		return ate.length() < alcance() * 1.12 + r
	return ate.length() < alcance() + r and absf(frente.angle_to(ate)) <= deg_to_rad(d.abertura)


func _acertar() -> void:
	var frente := Vector2.from_angle(_angulo)
	var final := golpe == 2
	# No rodopio duplo, a segunda metade do golpe acerta de novo.
	if final and Turno.tem(&"r_giro") and golpeando < _dura * 0.5 and not _tocadas.has(&"meio"):
		_tocadas.append(&"meio")
		_levados.clear()
		Som.tocar(&"corte", 0.06, 0.9)
	for h: Heroi in get_tree().get_nodes_in_group(&"herois"):
		if h in _levados or h.altura > 60.0 or not _pega(h.global_position, h.raio):
			continue
		if not Sala.atual.mapa.visao(dono.global_position, h.global_position):
			continue
		_levados.append(h)
		var dir := frente if d.jeito == &"estocada" else dono.global_position.direction_to(h.global_position)
		# Só o terceiro golpe passa pelo escudo.
		if not final and h.bloqueia(dir):
			continue
		if golpe > 0 and not _encheu:
			_encheu = true
			baldes = mini(d.baldes, baldes + 1)
		ferir(h, dir, d.dano * d.forcas[golpe], d.empurrao * (2.1 if final else 1.0))
	# Golpe no tempo rebate tiro. O primeiro, não: rebater é para quem prestou atenção.
	if golpe > 0:
		for p: Projetil in get_tree().get_nodes_in_group(&"projeteis"):
			if not p.rebatido and _pega(p.global_position, 14.0):
				p.rebater(frente if not final else dono.global_position.direction_to(p.global_position))
	for x: Node2D in get_tree().get_nodes_in_group(&"pecas") + get_tree().get_nodes_in_group(&"objetos"):
		var r: float = (x as Peca).dados.raio if x is Peca else (x as Objeto).raio
		if x not in _tocadas and _pega(x.global_position, r * 0.5):
			_tocadas.append(x)
			_bater_em(x, dono.global_position.direction_to(x.global_position) if final else frente)


func _bater_em(x: Node2D, dir: Vector2) -> void:
	if x is Peca:
		(x as Peca).golpeada(dir)
	else:
		(x as Objeto).golpe(dir)


## Passa o rodo: quem está na frente vai junto até o fim.
func _empurrar(dt: float) -> void:
	investindo -= dt
	var dir := Vector2.from_angle(_angulo)
	if Engine.get_physics_frames() % 3 == 0:
		Efeitos.fumaca(dono.global_position + Vector2(0, 16), 1, Color("bfe9ff"), 26.0)
	for h: Heroi in get_tree().get_nodes_in_group(&"herois"):
		var ate := h.global_position - dono.global_position
		if ate.length() < 74.0 + h.raio and dir.dot(ate.normalized()) > -0.2:
			if h not in _levados:
				_levados.append(h)
				var antes := h.vida
				ferir(h, dir, d.investida_dano + d.dano_por_balde * _gasto, 420.0, &"volta")
				if Turno.tem(&"r_sabao"):
					h.esfriar(Turno.valor(&"r_sabao", 0.0))
					h.atordoar(0.7)
				if Turno.tem(&"r_limpo") and h.vida <= 0.0 and antes > 0.0:
					baldes = mini(d.baldes, baldes + 1)
			elif h.dados.leveza > 0.3 and not h.em_bola():
				h.empurrao = h.empurrao.lerp(dir * d.investida_rapidez * 0.8 * h.dados.leveza, 0.2)
	for x: Node2D in get_tree().get_nodes_in_group(&"pecas") + get_tree().get_nodes_in_group(&"objetos"):
		if x not in _tocadas and x.global_position.distance_to(dono.global_position + dir * 40.0) < 54.0:
			_tocadas.append(x)
			_bater_em(x, dir)
	for p: Projetil in get_tree().get_nodes_in_group(&"projeteis"):
		if not p.rebatido and p.global_position.distance_to(dono.global_position) < 80.0:
			p.rebater(dir)


## De -1 a 1: onde o golpe está no arco.
func _curso() -> float:
	return 1.0 - 2.0 * clampf(golpeando / _dura, 0.0, 1.0)


func pose() -> float:
	if investindo > 0.0:
		return 0.34
	return _curso() * 0.16 if golpeando > 0.0 else 0.0


func segurar(c: CanvasItem, boneco: Boneco, tronco: Transform2D, mira: float, tinta: Color) -> void:
	var braco := mira * 0.5 + 0.5
	var arma := mira * 0.5 - 0.55
	var pega := Vector2.ZERO
	if investindo > 0.0:
		braco = mira
		arma = mira
	elif golpeando > 0.0:
		var k := ease(clampf(1.0 - golpeando / _dura, 0.0, 1.0), 0.4)
		if d.jeito == &"estocada":
			braco = mira
			arma = mira
			pega = Vector2(sin(k * PI) * 34.0 - 8.0, 0)
		else:
			var de := -1.5 if golpe != 1 else 1.4
			var ate := 1.4 if golpe == 0 else (-1.5 if golpe == 1 else -1.5 + TAU)
			braco = mira + lerpf(de, ate, k)
			arma = braco
	boneco.braco(c, tronco, braco, d.arte, arma, pega, tinta, 1.0 + (Turno.valor(&"r_cabo", 1.0) - 1.0) * 0.6)


func _desenhar() -> void:
	if golpeando > 0.0:
		_desenhar_golpe()
	if dono.vida <= 0:
		return
	_desenhar_anel()
	# Baldes aos pés: cheios de água quando há passada guardada.
	for i in d.baldes:
		var p := Vector2((i - (d.baldes - 1) / 2.0) * 17.0, 37)
		var cheio := i < baldes
		_avisos.draw_colored_polygon([p + Vector2(-8, -7), p + Vector2(8, -7), p + Vector2(6, 7), p + Vector2(-6, 7)], Traco.TINTA)
		_avisos.draw_colored_polygon([p + Vector2(-5.5, -4.5), p + Vector2(5.5, -4.5), p + Vector2(4, 4.5), p + Vector2(-4, 4.5)], Color("7fd6e8") if cheio else Color(1, 1, 1, 0.2))


func _desenhar_golpe() -> void:
	var a := clampf(golpeando / _dura, 0.0, 1.0)
	var cor := [Color(0.72, 0.82, 0.9, a * 0.8), Color(0.6, 0.95, 1.0, a), Color(1.0, 0.75, 0.35, a)][golpe] as Color
	if d.jeito == &"estocada":
		var frente := Vector2.from_angle(_angulo)
		var lado := frente.orthogonal()
		var longe := alcance() * (1.3 if golpe == 2 else 1.0)
		_avisos.draw_colored_polygon([Vector2(0, -6) + frente * 20.0 + lado * d.largura * 0.5 * a, Vector2(0, -6) + frente * longe, Vector2(0, -6) + frente * 20.0 - lado * d.largura * 0.5 * a], cor)
		return
	var e := alcance() / 104.0
	var vira := -1.0 if golpe == 1 else 1.0
	var giros := 2.0 if golpe == 2 and Turno.tem(&"r_giro") else 1.0
	_avisos.draw_set_transform(Vector2(0, -6), _angulo + PI / 2 + ((0.5 - a) * 1.1 * vira if golpe < 2 else (1.0 - a) * TAU * giros), Vector2(vira * e, e))
	_avisos.draw_texture_rect(RASTRO, Rect2(-150, -196, 300, 300), false, cor)
	if golpe == 2:
		_avisos.draw_set_transform(Vector2(0, -6), _angulo - PI / 2 + (1.0 - a) * TAU * giros, Vector2(e, e))
		_avisos.draw_texture_rect(RASTRO, Rect2(-150, -196, 300, 300), false, cor)
	_avisos.draw_set_transform(Vector2.ZERO)


## O anel fecha sobre o Zé. Encostou e ficou laranja: é a hora.
func _desenhar_anel() -> void:
	if golpe >= 2 or investindo > 0.0:
		return
	var fixo := 46.0
	if golpeando > 0.0:
		var k := golpeando / _dura
		_avisos.draw_arc(Vector2(0, -4), fixo, 0, TAU, 40, Color(1, 1, 1, 0.25), 2, true)
		_avisos.draw_arc(Vector2(0, -4), fixo + 34.0 * k, 0, TAU, 40, Color(1, 1, 1, 0.75), 3, true)
	elif no_tempo():
		_avisos.draw_arc(Vector2(0, -4), fixo, 0, TAU, 40, Color(Traco.LARANJA, 1.0 - 0.4 * _depois / janela()), 6, true)
