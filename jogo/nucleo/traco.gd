class_name Traco
## Desenho das peças e da interface: formas com contorno, uma faixa de sombra
## embaixo à direita e um brilho em cima à esquerda.

const TINTA := Color("1f1726")
const PLACA := Color("f7f4ec")
const LARANJA := Color("ff7a1a")
const AMARELO := Color("ffd24a")
const VERMELHO := Color("d92b3a")

const SOMBREADO := Color("2a1540")

static var _estilos: Dictionary[int, StyleBoxFlat] = {}
static var _sem_luz: CanvasItemMaterial
static var _mancha: Texture2D
static var _soma: CanvasItemMaterial
static var _ferramentas: DadosBoneco


## Mancha redonda macia, para halos e sombras. Carregada no primeiro uso,
## para o primeiro import do projeto não falhar.
static func mancha() -> Texture2D:
	if _mancha == null:
		_mancha = load("res://arte/sala/brilho.png")
	return _mancha


## Material para o que precisa ser visto no escuro: avisos, textos, fogo.
static func sem_luz() -> CanvasItemMaterial:
	if _sem_luz == null:
		_sem_luz = CanvasItemMaterial.new()
		_sem_luz.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	return _sem_luz


## Material que soma luz ao fundo, para clarões quentes no chão.
static func soma() -> CanvasItemMaterial:
	if _soma == null:
		_soma = CanvasItemMaterial.new()
		_soma.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
		_soma.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	return _soma


## Personagens e peças ficam mais claros que o cenário e não recebem as luzes
## que só existem para clarear o chão em volta deles.
static func destacar(c: CanvasItem) -> void:
	c.light_mask = 2
	c.self_modulate = Color(1.42, 1.44, 1.3)


static func escuro(cor: Color, k := 0.32) -> Color:
	return Color(cor.lerp(SOMBREADO, k), cor.a)


static func bola(c: CanvasItem, p: Vector2, r: float, cor: Color, linha := 4.0) -> void:
	if r < 5.0 or cor.a < 1.0:
		c.draw_circle(p, r, cor, true, -1.0, true)
	else:
		c.draw_circle(p, r, escuro(cor), true, -1.0, true)
		c.draw_circle(p - Vector2(r, r) * 0.1, r * 0.87, cor, true, -1.0, true)
		c.draw_circle(p + Vector2(-0.36, -0.42) * r, r * 0.17, Color(1, 1, 1, 0.3), true, -1.0, true)
	if linha > 0.0:
		c.draw_circle(p, r, TINTA, false, linha, true)


static func caixa(c: CanvasItem, r: Rect2, raio: int, cor: Color, linha := 4) -> void:
	if minf(r.size.x, r.size.y) < 7.0 or cor.a < 1.0:
		c.draw_style_box(_estilo(cor, raio, linha), r.grow(linha / 2.0))
		return
	c.draw_style_box(_estilo(escuro(cor), raio, 0), r)
	var claro := Rect2(r.position, r.size - Vector2(clampf(r.size.x * 0.16, 1.5, 6.0), clampf(r.size.y * 0.16, 1.5, 6.0)))
	c.draw_style_box(_estilo(cor, raio, 0), claro)
	if r.size.y > 13.0 and r.size.x > 13.0:
		c.draw_style_box(_estilo(Color(1, 1, 1, 0.16), raio, 0), Rect2(r.position + Vector2(1, 1), Vector2(claro.size.x - 2, 4)))
	c.draw_style_box(_estilo(Color(cor, 0.0), raio, linha), r.grow(linha / 2.0))


## StyleBox reaproveitado: criar um por quadro pesaria à toa.
static func _estilo(cor: Color, raio: int, linha: int) -> StyleBoxFlat:
	var chave := hash([cor.to_rgba32(), raio, linha])
	if not _estilos.has(chave):
		var s := StyleBoxFlat.new()
		s.bg_color = cor
		s.draw_center = cor.a > 0.0
		s.border_color = TINTA
		s.set_border_width_all(linha)
		s.set_corner_radius_all(raio + linha / 2)
		_estilos[chave] = s
	return _estilos[chave]


static func poligono(c: CanvasItem, pontos: PackedVector2Array, cor: Color, linha := 4.0) -> void:
	if cor.a >= 1.0:
		var meio := Vector2.ZERO
		for p in pontos:
			meio += p
		meio /= pontos.size()
		var dentro := PackedVector2Array()
		for p in pontos:
			dentro.append(meio + (p - meio) * 0.84 - Vector2(0.6, 0.9))
		c.draw_colored_polygon(pontos, escuro(cor, 0.26))
		c.draw_colored_polygon(dentro, cor)
	else:
		c.draw_colored_polygon(pontos, cor)
	if linha > 0.0:
		var fechado := pontos.duplicate()
		fechado.append(pontos[0])
		c.draw_polyline(fechado, TINTA, linha, true)


static func elipse(centro: Vector2, rx: float, ry: float, de := 0.0, ate := TAU, n := 28) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in n + 1:
		var a := lerpf(de, ate, float(i) / n)
		pts.append(centro + Vector2(cos(a) * rx, sin(a) * ry))
	return pts


## Sombra macia no chão.
static func sombra(c: CanvasItem, p: Vector2, r: float) -> void:
	c.draw_texture_rect(mancha(), Rect2(p - Vector2(r * 1.9, r * 0.8), Vector2(r * 3.8, r * 1.6)), false, Color(0.05, 0.02, 0.09, 0.95))


## Martelo pintado, com o centro da cabeça em (0, -10), apontando para cima.
static func martelo(c: CanvasItem, t: Transform2D, cor := Color.WHITE, arte := &"martelo") -> void:
	if _ferramentas == null:
		_ferramentas = Acervo.pegar("res://arte/personagens/zelador.tres")
	_ferramentas.parte(c, arte, t, cor)


## Contorno feito de curvas: cada trecho é [ponto de controle, ponto final].
static func curva(inicio: Vector2, trechos: Array, n := 10) -> PackedVector2Array:
	var pts := PackedVector2Array([inicio])
	var de := inicio
	for t: Array in trechos:
		var c: Vector2 = t[0]
		var ate: Vector2 = t[1]
		for i in range(1, n + 1):
			var k := float(i) / n
			pts.append(de.lerp(c, k).lerp(c.lerp(ate, k), k))
		de = ate
	return pts
