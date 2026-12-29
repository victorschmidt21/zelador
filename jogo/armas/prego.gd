class_name Prego
extends Node2D
## Um tiro da Pregadora. Crava no herói, que passa a carregar o prego até a
## marretada, ou cai no chão. O grampo quica uma vez na parede.

var arma: Pregadora
var velocidade := Vector2.ZERO
var forca := 1.0

var _atingidos: Array[Heroi] = []
var _tocadas: Array = []
var _ricochetes := 0
var _t := 0.0


func _ready() -> void:
	add_to_group(&"pregos")
	z_index = 4
	Traco.destacar(self)
	rotation = velocidade.angle()


func _physics_process(dt: float) -> void:
	_t += dt
	# Dois passos por quadro: rápido demais para um só.
	for i in 2:
		var antes := position
		position += velocidade * dt * 0.5
		if Sala.atual.mapa.solido(position):
			position = antes
			_na_parede(dt)
			return
		if _procurar():
			return
	Efeitos.rastro(global_position, Color(Traco.AMARELO, 0.35), 5.0)
	if _t > arma.d.vida_do_tiro:
		queue_free()


func _na_parede(dt: float) -> void:
	Efeitos.faiscas(position, 3, Color("ffd9a0"), 130.0)
	if arma.d.jeito != &"grampo" or _ricochetes > 0:
		queue_free()
		return
	_ricochetes += 1
	_t = 0.0
	# Descobre em que eixo bateu e devolve.
	var mapa := Sala.atual.mapa
	var bate_x := mapa.solido(position + Vector2(velocidade.x * dt, 0))
	var bate_y := mapa.solido(position + Vector2(0, velocidade.y * dt))
	if bate_x or not bate_y:
		velocidade.x = -velocidade.x
	if bate_y or not bate_x:
		velocidade.y = -velocidade.y
	rotation = velocidade.angle()
	_atingidos.clear()


## Devolve true se o tiro acabou aqui.
func _procurar() -> bool:
	for h: Heroi in get_tree().get_nodes_in_group(&"herois"):
		if h in _atingidos or global_position.distance_to(h.global_position + Vector2(0, -6)) > h.raio + 9.0:
			continue
		_atingidos.append(h)
		var dir := velocidade.normalized()
		if h.bloqueia(dir):
			queue_free()
			return true
		h.cravar(arma.d.vale, dir)
		arma.ferir(h, dir, arma.d.dano * forca, arma.d.empurrao)
		if _atingidos.size() > arma.d.atravessa + int(Turno.valor(&"p_fura", 0.0)):
			queue_free()
			return true
	for x: Node2D in get_tree().get_nodes_in_group(&"pecas") + get_tree().get_nodes_in_group(&"objetos"):
		if x in _tocadas:
			continue
		var r: float = (x as Peca).dados.raio if x is Peca else (x as Objeto).raio
		if global_position.distance_to(x.global_position) > r + 6.0:
			continue
		_tocadas.append(x)
		if x is Pilar and not (x as Peca).desarmada and _ricochetes < 3:
			var alvo := Heroi.mais_perto(get_tree(), x.global_position, (x as Peca).alcance())
			if alvo:
				_ricochetes += 1
				_t = 0.0
				(x as Peca).balanco = 0.2
				velocidade = global_position.direction_to(alvo.global_position) * velocidade.length()
				rotation = velocidade.angle()
				forca *= (x as Peca).multiplicador()
				_atingidos.clear()
				Som.tocar(&"ricochete")
		elif x is Peca:
			(x as Peca).golpeada(velocidade.normalized())
		else:
			(x as Objeto).golpe(velocidade.normalized())
	return false


func _draw() -> void:
	desenhar(self, Color("ffb14a") if forca > 1.05 else Color("dfe7f0"), arma.d.jeito)


static func desenhar(c: CanvasItem, cor: Color, jeito: StringName) -> void:
	if jeito == &"grampo":
		var pts := PackedVector2Array([Vector2(8, -6), Vector2(-7, -6), Vector2(-7, 6), Vector2(8, 6)])
		c.draw_polyline(pts, Traco.TINTA, 6, true)
		c.draw_polyline(pts, cor, 2.6, true)
		return
	var g := 1.7 if jeito == &"rebite" else 1.0
	c.draw_line(Vector2(-13, 0), Vector2(11, 0), Traco.TINTA, 7 * g, true)
	c.draw_line(Vector2(-11, 0), Vector2(8, 0), cor, 3.2 * g, true)
	c.draw_line(Vector2(-12, -5 * g), Vector2(-12, 5 * g), Traco.TINTA, 6, true)
	c.draw_line(Vector2(-12, -4 * g), Vector2(-12, 4 * g), cor, 2.6, true)
