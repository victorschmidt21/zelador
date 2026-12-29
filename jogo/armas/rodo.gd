class_name Rodo
extends Arma
## Rodo de Aço, a espada do Zé. Botão principal: sequência de três golpes
## (segurar repete). Segundo botão: passa o rodo, empurrando a fila inteira.

const RASTRO: Texture2D = preload("res://arte/particulas/slash_04.png")

## Golpe atual da sequência: 0, 1 e 2 (o giro).
var golpe := 0
var golpeando := 0.0
var recarga_investida := 0.0
var investindo := 0.0

var _dura := 0.25
var _segurando := false
var _pedido := 0.0
var _esfria := 0.0
var _angulo := 0.0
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
	recarga_investida = 0.0
	_segurando = false
	combo = 0


func apertar() -> void:
	_segurando = true
	_pedido = 0.25


func soltar() -> void:
	_segurando = false


func segundo() -> void:
	if recarga_investida > 0.0 or investindo > 0.0:
		Som.tocar(&"foco")
		return
	investindo = d.investida_tempo
	recarga_investida = d.investida_recarga
	golpeando = 0.0
	_levados.clear()
	_tocadas.clear()
	_angulo = dono.angulo
	dono.investir(Vector2.from_angle(_angulo), d.investida_rapidez, d.investida_tempo)
	Som.tocar(&"rodo")


func alcance() -> float:
	return d.alcance * Turno.valor(&"r_cabo", 1.0)


func _physics_process(dt: float) -> void:
	global_position = dono.global_position
	esfriar_combo(dt)
	recarga_investida -= dt
	_pedido -= dt
	_esfria -= dt
	_avisos.queue_redraw()
	if investindo > 0.0:
		_empurrar(dt)
		return
	if golpeando > 0.0:
		golpeando -= dt
		if golpe == 2:
			_acertar_em_volta()
		if golpeando <= 0.0:
			golpe = (golpe + 1) % 3
			_esfria = 0.55
		return
	if _esfria <= 0.0:
		golpe = 0
	if (_segurando or _pedido > 0.0) and dono.esquivando <= 0.0 and dono.vida > 0:
		_golpear()


func _golpear() -> void:
	_pedido = 0.0
	_dura = d.tempo_do_giro if golpe == 2 else d.tempo_do_golpe
	golpeando = _dura
	_angulo = dono.angulo
	_levados.clear()
	_tocadas.clear()
	Som.tocar(&"corte", 0.06, 1.0 - golpe * 0.09)
	if golpe < 2:
		_acertar_em_volta()
	elif Turno.tem(&"r_onda"):
		var v := Vento.new()
		v.direcao = Vector2.from_angle(_angulo)
		v.dano = Turno.valor(&"r_onda", 0.0) * Turno.valor(&"pesada", 1.0)
		v.position = dono.position + v.direcao * 40.0
		get_parent().add_child(v)


## Os dois primeiros cortam à frente; o terceiro gira e pega em volta.
func _acertar_em_volta() -> void:
	var frente := Vector2.from_angle(_angulo)
	var giro := golpe == 2
	var meia := PI if giro else deg_to_rad(d.abertura)
	var longe := alcance() * (1.12 if giro else 1.0)
	# No rodopio duplo, a segunda metade do giro acerta de novo.
	if giro and Turno.tem(&"r_giro") and golpeando < _dura * 0.5 and not _tocadas.has(&"meio"):
		_tocadas.append(&"meio")
		_levados.clear()
		Som.tocar(&"corte", 0.06, 0.9)
	for h: Heroi in get_tree().get_nodes_in_group(&"herois"):
		var ate := h.global_position - dono.global_position
		if h in _levados or ate.length() > longe + h.raio or absf(frente.angle_to(ate)) > meia or h.altura > 60.0:
			continue
		if not Sala.atual.mapa.visao(dono.global_position, h.global_position):
			continue
		_levados.append(h)
		if not giro and h.bloqueia(ate.normalized()):
			continue
		ferir(h, ate.normalized(), d.dano * (d.forca_do_giro if giro else 1.0), d.empurrao * (2.1 if giro else 1.0))
	for p: Projetil in get_tree().get_nodes_in_group(&"projeteis"):
		var ate := p.global_position - dono.global_position
		if not p.rebatido and ate.length() < longe + 14.0 and absf(frente.angle_to(ate)) <= meia:
			p.rebater(frente if not giro else ate.normalized())
	for x: Node2D in get_tree().get_nodes_in_group(&"pecas") + get_tree().get_nodes_in_group(&"objetos"):
		var ate := x.global_position - dono.global_position
		var r: float = (x as Peca).dados.raio if x is Peca else (x as Objeto).raio
		if x not in _tocadas and ate.length() < longe + r * 0.5 and absf(frente.angle_to(ate)) <= meia:
			_tocadas.append(x)
			if x is Peca:
				(x as Peca).golpeada(ate.normalized() if giro else frente)
			else:
				(x as Objeto).golpe(ate.normalized() if giro else frente)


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
				ferir(h, dir, d.investida_dano, 420.0)
				if Turno.tem(&"r_sabao"):
					h.esfriar(Turno.valor(&"r_sabao", 0.0))
					h.atordoar(0.7)
				if Turno.tem(&"r_limpo") and h.vida <= 0.0 and antes > 0.0:
					recarga_investida = 0.0
			elif h.dados.leveza > 0.3:
				h.empurrao = h.empurrao.lerp(dir * d.investida_rapidez * 0.8 * h.dados.leveza, 0.2)
	for x: Node2D in get_tree().get_nodes_in_group(&"pecas") + get_tree().get_nodes_in_group(&"objetos"):
		if x not in _tocadas and x.global_position.distance_to(dono.global_position + dir * 40.0) < 54.0:
			_tocadas.append(x)
			if x is Peca:
				(x as Peca).golpeada(dir)
			else:
				(x as Objeto).golpe(dir)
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
	if investindo > 0.0:
		braco = mira
		arma = mira
	elif golpeando > 0.0:
		var k := ease(clampf(1.0 - golpeando / _dura, 0.0, 1.0), 0.4)
		var de := -1.5 if golpe != 1 else 1.4
		var ate := 1.4 if golpe == 0 else (-1.5 if golpe == 1 else -1.5 + TAU)
		braco = mira + lerpf(de, ate, k)
		arma = braco
	boneco.braco(c, tronco, braco, &"rodo", arma, Vector2.ZERO, tinta, 1.0 + (Turno.valor(&"r_cabo", 1.0) - 1.0) * 0.6)


func _desenhar() -> void:
	if golpeando > 0.0:
		var a := clampf(golpeando / _dura, 0.0, 1.0)
		var e := alcance() / 104.0
		var lado := -1.0 if golpe == 1 else 1.0
		var cor := Color(0.75, 0.95, 1.0, a) if golpe < 2 else Color(1.0, 0.75, 0.35, a)
		var giros := 2.0 if golpe == 2 and Turno.tem(&"r_giro") else 1.0
		_avisos.draw_set_transform(Vector2(0, -6), _angulo + PI / 2 + ((0.5 - a) * 1.1 * lado if golpe < 2 else (1.0 - a) * TAU * giros), Vector2(lado * e, e))
		_avisos.draw_texture_rect(RASTRO, Rect2(-150, -196, 300, 300), false, cor)
		if golpe == 2:
			_avisos.draw_set_transform(Vector2(0, -6), _angulo - PI / 2 + (1.0 - a) * TAU * giros, Vector2(e, e))
			_avisos.draw_texture_rect(RASTRO, Rect2(-150, -196, 300, 300), false, cor)
		_avisos.draw_set_transform(Vector2.ZERO)
	# Balde no pé: cheio quando a investida está pronta.
	if recarga_investida > 0.0 and dono.vida > 0:
		var k := 1.0 - recarga_investida / d.investida_recarga
		_avisos.draw_arc(Vector2(0, 36), 9, 0, TAU, 24, Color(Traco.TINTA, 0.8), 8, true)
		_avisos.draw_arc(Vector2(0, 36), 9, -PI / 2, -PI / 2 + TAU * k, 24, Color("7fd6e8"), 4, true)
