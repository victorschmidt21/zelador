extends Node2D
## Desenho das peças, com as partes pintadas em arte/personagens/pecas.tres.

const AZUL := Color("6fe0ff")
const AMBAR := Color("ffb14a")

static var _d: DadosBoneco = null

var _luz: Luz = null
## Falta redesenhar: mudou, ou estava se mexendo no quadro passado.
var _deve := true
var _antes := -1

@onready var p: Peca = get_parent()


func _ready() -> void:
	# Continua desenhando na capa e na preparação, com o resto parado.
	process_mode = Node.PROCESS_MODE_ALWAYS
	if _d == null:
		_d = Acervo.pegar("res://arte/personagens/pecas.tres")
	Traco.destacar(self)
	if p.tipo == &"caldeirao":
		_luz = Luz.criar(Color("ff8a3a"), 0.8, 240.0, 0.12)
	elif p.tipo == &"portal":
		_luz = Luz.criar(AZUL, 0.9, 260.0, 0.05)
	if _luz:
		_luz.position = Vector2(0, -14)
		add_child(_luz)


func _process(_dt: float) -> void:
	var mexe := se_mexe()
	var agora := _estado()
	_deve = _deve or mexe or agora != _antes
	_antes = agora
	if _deve and Plataforma.vale_desenhar(global_position):
		_deve = mexe
		queue_redraw()


## Pilar, estátua, mola, ralo e sino parados ficam como estão.
func se_mexe() -> bool:
	return p.balanco > 0.0 or (p.recarregando > 0.0 and p.dados.recarga > 0.0) or p.tipo == &"caldeirao" or p.tipo == &"portal" or p.reformada() or (p is Ralo and (p as Ralo).sugando > 0.0)


func _estado() -> int:
	return int(p.desarmada) + 2 * int(p is Estatua and (p as Estatua).tombada)


func _draw() -> void:
	var tempo := Time.get_ticks_msec() / 1000.0
	var b := sin(p.balanco * 50) * 6 * p.balanco if p.balanco > 0.0 else 0.0
	var pulo := 1.0 + p.balanco * 0.3 * absf(sin(p.balanco * 30.0)) if p.balanco > 0.0 else 1.0
	# Chacoalha e estica a partir do chão.
	var base := Transform2D(0.0, Vector2(2.0 - pulo, pulo), 0.0, Vector2(b, 22)) * Transform2D(0.0, Vector2(0, -22))
	if not p.dados.rasteira:
		Traco.sombra(self, Vector2(0, 18), p.dados.raio + 7)
	if p.reformada():
		# Peça reformada: friso dourado no chão e um brilho que passa.
		Formas.anel(self, Vector2(0, 14), p.dados.raio + 14, 4, Traco.AMARELO, 0.55)
		var giro := tempo * 1.4
		Traco.bola(self, Vector2(cos(giro) * (p.dados.raio + 14), 14 + sin(giro) * (p.dados.raio + 14) * 0.55), 4, Traco.PLACA, 2)
	match p.tipo:
		&"pilar": _d.parte(self, &"pilar", base)
		&"caldeirao": _caldeirao(base, tempo)
		&"sino": _sino(base, tempo)
		&"portal": _portal(base, tempo)
		&"estatua": _estatua(base)
		&"ralo": _ralo(base, tempo)
		&"mola": _mola(base)
	draw_set_transform_matrix(Transform2D.IDENTITY)
	if p.desarmada and not (p is Estatua and p.tombada):
		_fita()
	elif p.recarregando > 0.0 and p.dados.recarga > 0.0:
		var k := clampf(1.0 - p.recarregando / p.dados.recarga, 0.0, 1.0)
		Formas.disco(self, Vector2(0, 34), 13, Color(Traco.TINTA, 0.8))
		draw_arc(Vector2(0, 34), 9, -PI / 2, -PI / 2 + TAU * k, 24, Traco.PLACA, 4, true)


## Peça desarmada ou interditada: duas fitas zebradas em X.
func _fita() -> void:
	for sentido: float in [-1.0, 1.0]:
		draw_set_transform(Vector2(0, -18), 0.62 * sentido)
		Traco.caixa(self, Rect2(-36, -5, 72, 10), 1, Traco.AMARELO, 3)
		for i in 6:
			draw_line(Vector2(-31 + i * 12, 4), Vector2(-26 + i * 12, -4), Traco.TINTA, 4)
	draw_set_transform_matrix(Transform2D.IDENTITY)


func _caldeirao(base: Transform2D, tempo: float) -> void:
	var virado := p.recarregando > 0.0
	_luz.visible = not virado
	var t := base * _d.junta(&"caldeirao", 0.55 * (p as Caldeirao).inclinacao if virado else sin(tempo * 9.0) * 0.008)
	_d.parte(self, &"caldeirao", t)
	if not virado:
		_d.parte(self, &"caldo", t * _d.junta(&"caldo", 0.0, Vector2(0, sin(tempo * 5.0) * 0.5)))
		for i in 2:
			var k := fposmod(tempo * 0.7 + i * 0.5, 1.0)
			Formas.disco(self, Vector2(-6 + i * 13, -26 - k * 16), 2.6 * (1.0 - k), Color(1.0, 0.75, 0.3, 1.0 - k))


func _sino(base: Transform2D, tempo: float) -> void:
	var cansado := p.recarregando > 0.0
	var giro := sin(tempo * 15.0) * 0.4 * clampf(p.recarregando / maxf(p.dados.recarga, 0.1), 0.0, 1.0)
	var cor := Color(0.78, 0.74, 0.72) if cansado else Color.WHITE
	_d.parte(self, &"badalo", base * _d.junta(&"badalo", -giro * 0.8), cor)
	_d.parte(self, &"sino", base * _d.junta(&"sino", giro), cor)
	_d.parte(self, &"sino_base", base)


func _portal(base: Transform2D, tempo: float) -> void:
	var primeiro := true
	for o: Peca in get_tree().get_nodes_in_group(&"pecas"):
		if o is Portal:
			primeiro = o == p
			break
	var cor := AZUL if primeiro else AMBAR
	_luz.color = cor
	_d.parte(self, &"portal", base)
	for i in 2:
		var k := 1.0 - i * 0.4
		_d.parte(self, &"vortice", base * Transform2D(0.0, Vector2(k, k * 0.87), 0.0, Vector2(0, -8)) * Transform2D(tempo * (3.2 + i * 1.6), Vector2.ZERO), Color(cor, 1.0 - i * 0.35))


func _estatua(base: Transform2D) -> void:
	var e: Estatua = p
	if e.tombada:
		_d.parte(self, &"estatua", base * Transform2D(e.queda + PI / 2, Vector2(1.15, 1.5), 0.0, Vector2(0, 4)) * Transform2D(0.0, Vector2(0, -34)))
	_d.parte(self, &"estatua_base", base)
	if not e.tombada:
		_d.parte(self, &"estatua", base)


func _ralo(base: Transform2D, tempo: float) -> void:
	var r: Ralo = p
	_d.parte(self, &"ralo", base)
	_d.parte(self, &"buraco", base)
	if r.sugando > 0.0:
		draw_set_transform_matrix(base)
		for i in 3:
			var k := fposmod(-tempo * 1.4 + i / 3.0, 1.0)
			draw_arc(Vector2.ZERO, r.alcance() * k, tempo * 7 + i * 2.1, tempo * 7 + i * 2.1 + 3.6, 40, Color(0.5, 0.86, 0.94, 0.75 * (1.0 - k)), 6, true)
		_d.parte(self, &"vortice", base * Transform2D(0.0, Vector2(1.0, 0.74), 0.0, Vector2.ZERO) * Transform2D(-tempo * 12.0, Vector2.ZERO), Color(0.5, 0.86, 0.94))
	else:
		_d.parte(self, &"grade", base)


func _mola(base: Transform2D) -> void:
	var salto := maxf(0.0, p.balanco) * 70.0
	_d.parte(self, &"mola_base", base)
	var passo := 8.0 + salto * 0.25
	for i in 4:
		_d.parte(self, &"mola_volta", base * Transform2D(0.0, Vector2(0, 5.0 - i * passo)))
	_d.parte(self, &"mola_topo", base * Transform2D(0.0, Vector2(0, 3.0 - 4.0 * passo)))
