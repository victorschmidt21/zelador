class_name MapaDesenho
extends Node2D
## Pinta a sala com as texturas do andar: piso, topo e face das paredes,
## sombras de canto, manchas, enfeites e tochas. O chão é dividido em pedaços
## porque cada objeto aceita no máximo 16 luzes.

const PEDACO := 6
const FACE_ALTA := 92.0
const FACE_BAIXA := 56.0
const PASTA := "res://arte/andares/%s/%s"

static var _sombra: GradientTexture2D

var mapa: Mapa

var _piso: Texture2D
var _topo: Texture2D
var _face: Texture2D
var _marcas: Array[Texture2D] = []
var _enfeites: Array[Texture2D] = []
var _capacho: Texture2D
var _rng := RandomNumberGenerator.new()
var _onde_marcas: Array = []
var _onde_enfeites: Array = []


## Onde entram o piso, as paredes e as manchas: direto na sala ou no forno.
var _base: Node = self
var _imagem: SubViewport = null
var _pedacos: Array[Sprite2D] = []
var _tochas: Array[Tocha] = []
## Cópias da luz das tochas dentro do forno, e a cor ambiente de lá.
var _pintadas: Array[Node] = []
var _com_tochas := false


## Tudo o que a pintura de um andar lê do disco.
static func imagens(arte: StringName) -> PackedStringArray:
	var lista := PackedStringArray(["res://arte/andares/capacho.png"])
	for n: String in ["topo.webp", "piso.webp", "piso_relevo.png", "face.webp", "face_relevo.png"]:
		lista.append(PASTA % [arte, n])
	for i in 4:
		lista.append(PASTA % [arte, "marca_%d.png" % i])
	for i in 6:
		lista.append(PASTA % [arte, "enfeite_%d.png" % i])
	return lista


func montar(semente: int) -> void:
	_base = self
	_imagem = null
	_pedacos.clear()
	_tochas.clear()
	_pintadas.clear()
	_com_tochas = false
	for f in get_children():
		remove_child(f)
		f.queue_free()
	_rng.seed = semente
	var arte := mapa.andar.arte
	_piso = _com_relevo(arte, "piso")
	_topo = Acervo.imagem(PASTA % [arte, "topo.webp"])
	_face = _com_relevo(arte, "face")
	_capacho = Acervo.imagem("res://arte/andares/capacho.png")
	_marcas.clear()
	_enfeites.clear()
	for i in 4:
		_marcas.append(Acervo.imagem(PASTA % [arte, "marca_%d.png" % i]))
	for i in 6:
		_enfeites.append(Acervo.imagem(PASTA % [arte, "enfeite_%d.png" % i]))
	if _sombra == null:
		_sombra = GradientTexture2D.new()
		_sombra.gradient = Gradient.new()
		_sombra.gradient.offsets = PackedFloat32Array([0.0, 0.35, 1.0])
		_sombra.gradient.colors = PackedColorArray([Color(0.05, 0.02, 0.09, 0.72), Color(0.05, 0.02, 0.09, 0.3), Color(0.05, 0.02, 0.09, 0.0)])
		_sombra.fill_to = Vector2(0, 1)
		_sombra.width = 8
		_sombra.height = 64
	_espalhar()
	var t := mapa.tamanho()
	if Plataforma.switch:
		_base = _forno(t)
	for y in range(0, t.y, PEDACO):
		for x in range(0, t.x, PEDACO):
			var n := Node2D.new()
			var r := Rect2i(x, y, mini(PEDACO, t.x - x), mini(PEDACO, t.y - y))
			n.draw.connect(_pintar.bind(n, r))
			_base.add_child(n)
	# Manchas e capacho cruzam a emenda dos pedaços: cada um é um nó.
	for m: Array in _onde_marcas:
		_pousar(_marcas[m[0]], m[1], Vector2(120, 120) * m[3], m[2])
	var chamas := Chamas.new()
	for f in get_children():
		if f is Tocha:
			_tochas.append(f)
	chamas.tochas = _tochas
	add_child(chamas)
	_pousar(_capacho, mapa.entrada + Vector2(0, 10), Vector2(152, 52), 0.0)


func _pousar(t: Texture2D, p: Vector2, tamanho: Vector2, giro: float) -> void:
	var s := Sprite2D.new()
	s.texture = t
	s.position = p
	s.rotation = giro
	s.scale = tamanho / t.get_size()
	_base.add_child(s)


## No Switch, a sala parada é pintada uma vez só, numa imagem, e a cada quadro
## só a imagem é desenhada: são 400 chamadas a menos. O preço é o relevo das
## pedras, que não reage às tochas. Continua dividida por causa das 16 luzes.
func _forno(t: Vector2i) -> SubViewport:
	var v := SubViewport.new()
	v.size = t * int(Mapa.CELULA)
	v.world_2d = World2D.new()
	v.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(v)
	var lado := PEDACO * Mapa.CELULA
	for y in range(0, v.size.y, int(lado)):
		for x in range(0, v.size.x, int(lado)):
			var s := Sprite2D.new()
			s.texture = v.get_texture()
			s.centered = false
			s.region_enabled = true
			s.region_filter_clip_enabled = true
			s.region_rect = Rect2(x, y, minf(lado, v.size.x - x), minf(lado, v.size.y - y))
			s.position = Vector2(x, y)
			add_child(s)
			_pedacos.append(s)
	_imagem = v
	return v


## Em teste no Switch (Opções > Tochas pintadas): a luz das tochas no chão é
## pintada junto com ele, e as de verdade só iluminam personagens. Sem luz
## ("acesas" falso, no apagão), o chão volta a ser pintado limpo.
func pintar_tochas(acesas: bool) -> void:
	if _imagem == null:
		return
	var quer := acesas and Plataforma.tochas_pintadas
	if quer == _com_tochas:
		return
	_com_tochas = quer
	for t in _tochas:
		t.luz.range_item_cull_mask = 2 if quer else 3
	for n in _pintadas:
		_imagem.remove_child(n)
		n.queue_free()
	_pintadas.clear()
	var ambiente := mapa.andar.ambiente
	if quer:
		var escuro := CanvasModulate.new()
		escuro.color = ambiente
		_pintadas.append(escuro)
		for t in _tochas:
			var l := Luz.criar(t.cor, Tocha.FORCA, Tocha.ALCANCE)
			l.position = t.position + t.luz.position
			_pintadas.append(l)
		for n in _pintadas:
			_imagem.add_child(n)
	# A penumbra da sala escurece o chão de novo: isto desfaz.
	for s in _pedacos:
		s.self_modulate = Color(1.0 / ambiente.r, 1.0 / ambiente.g, 1.0 / ambiente.b) if quer else Color.WHITE
	_imagem.render_target_update_mode = SubViewport.UPDATE_ONCE


func _com_relevo(arte: StringName, nome: String) -> CanvasTexture:
	var c := CanvasTexture.new()
	c.diffuse_texture = Acervo.imagem(PASTA % [arte, nome + ".webp"])
	c.normal_texture = Acervo.imagem(PASTA % [arte, nome + "_relevo.png"])
	return c


## Parede com piso logo abaixo: é onde a face aparece.
func _tem_face(c: Vector2i) -> bool:
	return mapa.parede(c) and not mapa.parede(c + Vector2i.DOWN)


func _altura(c: Vector2i) -> float:
	return FACE_ALTA if mapa.parede(c + Vector2i.UP) else FACE_BAIXA


## Sorteia tochas, enfeites de parede e manchas do chão.
func _espalhar() -> void:
	_onde_marcas.clear()
	_onde_enfeites.clear()
	var t := mapa.tamanho()
	var ultima := {}
	var tochas: Array[Vector2] = []
	for y in t.y:
		for x in t.x:
			var c := Vector2i(x, y)
			if not mapa.parede(c):
				if mapa.letra(c) == "." and _rng.randf() < 0.075 and range(9).all(func(k: int) -> bool: return not mapa.parede(c + Vector2i(k % 3 - 1, k / 3 - 1))):
					_onde_marcas.append([_rng.randi() % _marcas.size(), mapa.meio(c) + Vector2(_rng.randf_range(-20, 20), _rng.randf_range(-20, 20)), _rng.randf() * TAU, _rng.randf_range(0.7, 1.25)])
				continue
			if not _tem_face(c) or _altura(c) != FACE_ALTA or mapa.letra(c) == "D":
				continue
			var p := Vector2(mapa.meio(c).x, (y + 1) * Mapa.CELULA)
			if mapa.saidas.any(func(s: Vector2) -> bool: return s.y == p.y and absf(s.x - p.x) < 110.0):
				# Uma tocha de cada lado da porta.
				tochas.append(p + Vector2(18.0 * signf(p.x - mapa.saidas.reduce(func(m: Vector2, s: Vector2) -> Vector2: return s if s.distance_to(p) < m.distance_to(p) else m).x), -46))
			elif x - int(ultima.get(y, -9)) >= 2 and _rng.randf() < 0.62:
				ultima[y] = x
				_onde_enfeites.append([_rng.randi() % _enfeites.size(), p + Vector2(0, -50)])
			elif _rng.randf() < 0.3:
				tochas.append(p + Vector2(0, -46))
	# Nas paredes de dentro, uma tocha a cada tanto, para o meio não ficar no breu.
	for y in t.y:
		for x in t.x:
			var c := Vector2i(x, y)
			var p := Vector2(mapa.meio(c).x, (y + 1) * Mapa.CELULA - 32)
			if y > 1 and _tem_face(c) and tochas.all(func(q: Vector2) -> bool: return q.distance_to(p) > 330.0):
				tochas.append(p)
	_onde_enfeites = _onde_enfeites.filter(func(e: Array) -> bool: return tochas.all(func(q: Vector2) -> bool: return q.distance_to(e[1]) > 50.0))
	for p in tochas:
		if get_children().filter(func(n: Node) -> bool: return n is Tocha and n.position.distance_to(p) < 120.0).is_empty():
			var to := Tocha.new()
			to.position = p
			to.cor = mapa.andar.tocha
			to.z_index = 1
			add_child(to)


func _pintar(n: Node2D, r: Rect2i) -> void:
	var q := Mapa.CELULA
	var area := Rect2(Vector2(r.position) * q, Vector2(r.size) * q)
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			var c := Vector2i(x, y)
			var a := Vector2(c) * q
			if mapa.parede(c):
				n.draw_texture_rect_region(_topo, Rect2(a, Vector2(q, q)), Rect2(posmod(x, 4) * 160, posmod(y, 4) * 160, 160, 160))
			else:
				n.draw_texture_rect_region(_piso, Rect2(a, Vector2(q, q)), Rect2(posmod(x, 8) * 160, posmod(y, 8) * 160, 160, 160))
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			_sombrear(n, Vector2i(x, y))
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			_contornar(n, Vector2i(x, y))
	for e: Array in _onde_enfeites:
		if area.has_point(e[1]):
			n.draw_texture_rect(_enfeites[e[0]], Rect2(e[1] - Vector2(40, 40), Vector2(80, 80)), false)


func _sombrear(n: Node2D, c: Vector2i) -> void:
	if mapa.parede(c):
		return
	var q := Mapa.CELULA
	var a := Vector2(c) * q
	if mapa.parede(c + Vector2i.UP):
		n.draw_texture_rect(_sombra, Rect2(a, Vector2(q, 52)), false)
	n.draw_set_transform(a + Vector2(0, q), -PI / 2)
	if mapa.parede(c + Vector2i.LEFT):
		n.draw_texture_rect(_sombra, Rect2(0, 0, q, 30), false)
	n.draw_set_transform(a + Vector2(q, 0), PI / 2)
	if mapa.parede(c + Vector2i.RIGHT):
		n.draw_texture_rect(_sombra, Rect2(0, 0, q, 30), false)
	n.draw_set_transform(Vector2.ZERO)


func _contornar(n: Node2D, c: Vector2i) -> void:
	if not mapa.parede(c):
		return
	var q := Mapa.CELULA
	var a := Vector2(c) * q
	var friso := Color(1, 0.92, 0.85, 0.13)
	# Friso claro por dentro e tinta por fora, onde o topo encontra o piso.
	if not mapa.parede(c + Vector2i.LEFT):
		n.draw_rect(Rect2(a + Vector2(2, 0), Vector2(7, q)), friso)
		n.draw_line(a, a + Vector2(0, q), Traco.TINTA, 6)
	if not mapa.parede(c + Vector2i.RIGHT):
		n.draw_rect(Rect2(a + Vector2(q - 9, 0), Vector2(7, q)), friso)
		n.draw_line(a + Vector2(q, 0), a + Vector2(q, q), Traco.TINTA, 6)
	if not mapa.parede(c + Vector2i.UP):
		n.draw_rect(Rect2(a + Vector2(0, 2), Vector2(q, 7)), friso)
		n.draw_line(a + Vector2(-3, 0), a + Vector2(q + 3, 0), Traco.TINTA, 6)
	if not _tem_face(c):
		return
	var h := _altura(c)
	var f := Rect2(a + Vector2(0, q - h), Vector2(q, h))
	n.draw_texture_rect_region(_face, f, Rect2(posmod(c.x, 8) * 160, 184.0 - h * 2.0, 160, h * 2.0))
	n.draw_rect(Rect2(f.position, Vector2(q, 9)), Color(0.05, 0.02, 0.09, 0.38))
	n.draw_line(f.position + Vector2(-1, 0), f.position + Vector2(q + 1, 0), Traco.TINTA, 5)
	n.draw_line(f.position + Vector2(-3, h), f.end + Vector2(3, 0), Traco.TINTA, 6)
	if not _tem_face(c + Vector2i.LEFT):
		n.draw_line(f.position, f.position + Vector2(0, h), Traco.TINTA, 5)
	if not _tem_face(c + Vector2i.RIGHT):
		n.draw_line(f.position + Vector2(q, 0), f.end, Traco.TINTA, 5)
