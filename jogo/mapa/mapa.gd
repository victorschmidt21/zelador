class_name Mapa
extends Node2D
## A sala atual: lê a planta, monta paredes, objetos e portas, e responde
## por onde se anda e o que se enxerga.

const CELULA := 80.0
## A malha de caminhos tem metade do tamanho de um quadrado.
const PASSO := 40.0

## Tamanho total, com paredes, em pixels.
var limites := Rect2(0, 0, 1200, 700)
## Retângulo que contém todo o piso.
var piso := Rect2(50, 120, 1100, 540)
var entrada := Vector2(600, 430)
var premio := Vector2(600, 350)
var chefe := Vector2(600, 300)
var saidas: Array[Vector2] = []
var chegadas: Array[Vector2] = []
var vagas: Array[Vector2] = []
var maquina := Vector2.INF
var bebedouro := Vector2.INF
var papel := Vector2.INF
var andar: DadosAndar

var _linhas: PackedStringArray = []
var _malha := AStarGrid2D.new()
var _corpo := StaticBody2D.new()
var _desenho := MapaDesenho.new()
var _livres: Array[Vector2] = []
## Peças e caixotes no caminho: [centro, raio]. Quem anda desvia deles.
var _estorvos: Array = []
var _pesados: Array[Vector2i] = []


func _ready() -> void:
	z_index = -10
	add_child(_corpo)
	_desenho.mapa = self
	add_child(_desenho)


## Letra naquele quadrado. Fora da planta é parede.
func letra(c: Vector2i) -> String:
	if c.y < 0 or c.y >= _linhas.size() or c.x < 0 or c.x >= _linhas[c.y].length():
		return "#"
	return _linhas[c.y][c.x]


func parede(c: Vector2i) -> bool:
	var l := letra(c)
	return l == "#" or l == "D"


func tamanho() -> Vector2i:
	return Vector2i(_linhas[0].length(), _linhas.size())


func meio(c: Vector2i) -> Vector2:
	return (Vector2(c) + Vector2(0.5, 0.5)) * CELULA


func celula(p: Vector2) -> Vector2i:
	return Vector2i((p / CELULA).floor())


## Monta a planta. "semente" garante os mesmos enfeites ao continuar um jogo salvo.
func montar(planta: DadosPlanta, novo_andar: DadosAndar, espelhada := false, semente := 0) -> void:
	andar = novo_andar
	_linhas = planta.linhas()
	if espelhada:
		for i in _linhas.size():
			_linhas[i] = _linhas[i].reverse()
	saidas.clear()
	chegadas.clear()
	vagas.clear()
	_livres.clear()
	_estorvos = []
	_pesados.clear()
	maquina = Vector2.INF
	bebedouro = Vector2.INF
	papel = Vector2.INF
	premio = Vector2.INF
	chefe = Vector2.INF
	for f in _corpo.get_children():
		_corpo.remove_child(f)
		f.queue_free()
	limites = Rect2(Vector2.ZERO, Vector2(tamanho()) * CELULA)
	piso = Rect2()
	_malha = AStarGrid2D.new()
	_malha.region = Rect2i(Vector2i.ZERO, tamanho() * 2)
	_malha.cell_size = Vector2(PASSO, PASSO)
	_malha.offset = Vector2(PASSO, PASSO) / 2.0
	_malha.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_malha.update()
	for y in _linhas.size():
		for x in _linhas[y].length():
			var c := Vector2i(x, y)
			if parede(c):
				_fechar(Rect2(Vector2(c) * CELULA, Vector2(CELULA, CELULA)))
			else:
				var r := Rect2(Vector2(c) * CELULA, Vector2(CELULA, CELULA))
				piso = r if piso.size == Vector2.ZERO else piso.merge(r)
			match _linhas[y][x]:
				"E": entrada = meio(c)
				"D": saidas.append(Vector2(meio(c).x, (y + 1) * CELULA))
				"h": chegadas.append(meio(c))
				"p": vagas.append(meio(c))
				"R": premio = meio(c)
				"C": chefe = meio(c)
				"M": maquina = meio(c)
				"F": bebedouro = meio(c)
				"Q": papel = meio(c)
				".": _livres.append(meio(c))
	if premio == Vector2.INF:
		premio = perto_livre(piso.get_center())
	if chefe == Vector2.INF:
		chefe = perto_livre(piso.get_center() - Vector2(0, 120))
	_erguer_paredes()
	_encarecer_cantos()
	_desenho.montar(semente)


func pintar_tochas(acesas: bool) -> void:
	_desenho.pintar_tochas(acesas)


## Quadrado de piso livre mais perto de um ponto.
func perto_livre(p: Vector2) -> Vector2:
	var melhor := entrada
	var menor := INF
	for l in _livres:
		if l.distance_squared_to(p) < menor and livre(l, 24.0):
			menor = l.distance_squared_to(p)
			melhor = l
	return melhor


## Sorteia um ponto de piso, longe e perto o bastante de outro ponto.
func ponto_solto(de: Vector2, minimo: float, maximo: float) -> Vector2:
	var melhor := perto_livre(de)
	for i in 30:
		if _livres.is_empty():
			break
		var p: Vector2 = _livres.pick_random()
		var d := p.distance_to(de)
		if d >= minimo and d <= maximo and livre(p, 24.0):
			return p
		if absf(d - minimo) < absf(melhor.distance_to(de) - minimo):
			melhor = p
	return melhor


## Um objeto grande ocupa este retângulo: ninguém passa.
func ocupar(r: Rect2, ocupado := true) -> void:
	_fechar(r, ocupado)


func _fechar(r: Rect2, fechado := true) -> void:
	var a := Vector2i((r.position / PASSO).round())
	var b := Vector2i((r.end / PASSO).round())
	for y in range(a.y, b.y):
		for x in range(a.x, b.x):
			if _malha.region.has_point(Vector2i(x, y)):
				_malha.set_point_solid(Vector2i(x, y), fechado)


## Junta as paredes em poucos retângulos grandes, para ninguém tropeçar em emenda.
func _erguer_paredes() -> void:
	var t := tamanho()
	var visto := {}
	for y in t.y:
		for x in t.x:
			var c := Vector2i(x, y)
			if visto.has(c) or not parede(c):
				continue
			var largura := 1
			while x + largura < t.x and parede(c + Vector2i(largura, 0)) and not visto.has(c + Vector2i(largura, 0)):
				largura += 1
			var altura := 1
			while y + altura < t.y and range(largura).all(func(i: int) -> bool: return parede(c + Vector2i(i, altura)) and not visto.has(c + Vector2i(i, altura))):
				altura += 1
			for j in altura:
				for i in largura:
					visto[c + Vector2i(i, j)] = true
			_bloco(Rect2(Vector2(c) * CELULA, Vector2(largura, altura) * CELULA))
	# Molduras de fora, para nada escapar pela borda.
	var l := limites
	for r: Rect2 in [Rect2(-200, -200, l.size.x + 400, 200), Rect2(-200, l.end.y, l.size.x + 400, 200), Rect2(-200, -200, 200, l.size.y + 400), Rect2(l.end.x, -200, 200, l.size.y + 400)]:
		_bloco(r)


func _bloco(r: Rect2) -> void:
	var f := CollisionShape2D.new()
	var s := RectangleShape2D.new()
	s.size = r.size
	f.shape = s
	f.position = r.get_center()
	_corpo.add_child(f)


## Andar rente à parede custa mais: os heróis fazem curvas abertas.
func _encarecer_cantos() -> void:
	var r := _malha.region
	for y in r.size.y:
		for x in r.size.x:
			var c := Vector2i(x, y)
			if _malha.is_point_solid(c):
				continue
			for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				if not r.has_point(c + d) or _malha.is_point_solid(c + d):
					_malha.set_point_weight_scale(c, 2.2)
					break


## Parede ou objeto grande neste ponto?
func solido(p: Vector2) -> bool:
	var c := Vector2i((p / PASSO).floor())
	return not _malha.region.has_point(c) or _malha.is_point_solid(c)


## Cabe um corpo deste raio aqui?
func livre(p: Vector2, raio: float) -> bool:
	for d: Vector2 in [Vector2.ZERO, Vector2(raio, 0), Vector2(-raio, 0), Vector2(0, raio), Vector2(0, -raio)]:
		if solido(p + d):
			return false
	return true


## Anota o que está no chão da sala agora. A Sala chama de tempos em tempos.
func anotar_estorvos(lista: Array) -> void:
	_estorvos = lista
	for c in _pesados:
		_malha.set_point_weight_scale(c, 1.0)
	_pesados.clear()
	for e: Array in lista:
		var meio_: Vector2 = e[0]
		var r := int(ceilf(float(e[1]) / PASSO))
		var c0 := Vector2i((meio_ / PASSO).floor())
		for y in range(-r, r + 1):
			for x in range(-r, r + 1):
				var c := c0 + Vector2i(x, y)
				if _malha.region.has_point(c) and not _malha.is_point_solid(c) and _malha.get_point_position(c).distance_to(meio_) < float(e[1]) + 14.0:
					_malha.set_point_weight_scale(c, 14.0)
					_pesados.append(c)


func _estorvado(a: Vector2, b: Vector2, folga: float) -> bool:
	for e: Array in _estorvos:
		var p: Vector2 = e[0]
		var r: float = float(e[1]) + folga * 0.6
		if a.distance_squared_to(p) < r * r or b.distance_squared_to(p) < r * r:
			continue
		if Geometry2D.get_closest_point_to_segment(p, a, b).distance_squared_to(p) < r * r:
			return true
	return false


## Dá para ir em linha reta, sem parede no meio?
func visao(a: Vector2, b: Vector2, folga := 0.0) -> bool:
	var ate := b - a
	var n := maxi(1, int(ate.length() / 16.0))
	var lado := ate.normalized().orthogonal() * folga
	for i in range(1, n + 1):
		var p := a + ate * (float(i) / n)
		if solido(p) or (folga > 0.0 and i < n and (solido(p + lado) or solido(p - lado))):
			return false
	return true


## Para onde andar agora para chegar lá, desviando das paredes.
func rumo(de: Vector2, ate: Vector2, folga := 14.0) -> Vector2:
	if visao(de, ate, folga) and not _estorvado(de, ate, folga):
		return ate
	var caminho := _malha.get_point_path(_mais_perto(de), _mais_perto(ate), true)
	if caminho.size() < 2:
		return ate
	var melhor := caminho[1]
	for i in range(2, mini(caminho.size(), 14)):
		if not visao(de, caminho[i], folga) or _estorvado(de, caminho[i], folga):
			break
		melhor = caminho[i]
	return melhor


func _mais_perto(p: Vector2) -> Vector2i:
	var c := Vector2i((p / PASSO).floor()).clamp(Vector2i.ZERO, _malha.region.size - Vector2i.ONE)
	if not _malha.is_point_solid(c):
		return c
	var melhor := c
	var menor := INF
	for y in range(-2, 3):
		for x in range(-2, 3):
			var o := c + Vector2i(x, y)
			if _malha.region.has_point(o) and not _malha.is_point_solid(o):
				var d := (_malha.get_point_position(o)).distance_squared_to(p)
				if d < menor:
					menor = d
					melhor = o
	return melhor


## Do ponto até a primeira parede nesta direção.
func ate_a_parede(de: Vector2, dir: Vector2, maximo := 1400.0) -> Vector2:
	var d := 0.0
	while d < maximo and not solido(de + dir * d):
		d += 12.0
	return de + dir * d


## Traz um ponto para dentro do piso.
func prender(p: Vector2, folga := 30.0) -> Vector2:
	var q := p.clamp(piso.position + Vector2(folga, folga), piso.end - Vector2(folga, folga))
	return q if not solido(q) else perto_livre(q)
