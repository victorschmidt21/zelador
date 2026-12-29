class_name Formas
## Discos, anéis, brilhos, chamas e tiros já pintados em arte/formas.png.
## Cada círculo ou traço suavizado da Godot é uma chamada de desenho só dele;
## pedaços da mesma imagem, em sequência, saem todos numa chamada.
## Use isto para o que aparece muito na luta.

static var _folha: Texture2D


## Carregada no primeiro uso, para o primeiro import do projeto não falhar.
static func folha() -> Texture2D:
	if _folha == null:
		_folha = Acervo.imagem("res://arte/formas.png")
	return _folha


static func disco(c: CanvasItem, p: Vector2, r: float, cor: Color) -> void:
	elipse(c, p, r, r, cor)


static func elipse(c: CanvasItem, p: Vector2, rx: float, ry: float, cor: Color) -> void:
	var maior := maxf(rx, ry)
	var i := 0 if maior <= 7.0 else (1 if maior <= 18.0 else (2 if maior <= 50.0 else 3))
	# A imagem tem dois pixels de folga em volta do disco.
	var k := 1.0 + 2.0 / FormasMapa.RAIOS_DISCO[i]
	var m := Vector2(rx * k, ry * k)
	c.draw_texture_rect_region(folha(), Rect2(p - m, m * 2.0), FormasMapa.DISCOS[i], cor)


## Anel com o raio no meio do traço, como o draw_arc.
static func anel(c: CanvasItem, p: Vector2, r: float, grossura: float, cor: Color, achata := 1.0) -> void:
	if r <= 0.5:
		return
	var fora := r + grossura / 2.0
	var g := 0 if fora <= 18.0 else (1 if fora <= 50.0 else 2)
	var q := grossura / r
	var i := 0
	while i < 9 and q > (FormasMapa.FINURAS[i] + FormasMapa.FINURAS[i + 1]) / 2.0:
		i += 1
	var m := fora * (1.0 + 2.0 / FormasMapa.RAIOS_ANEL[g])
	c.draw_texture_rect_region(folha(), Rect2(p.x - m, p.y - m * achata, m * 2.0, m * 2.0 * achata), FormasMapa.ANEIS[g * 10 + i], cor)


## Mancha redonda macia, para halos e sombras.
static func brilho(c: CanvasItem, r: Rect2, cor: Color) -> void:
	c.draw_texture_rect_region(folha(), r, FormasMapa.BRILHO, cor)


static func retangulo(c: CanvasItem, r: Rect2, cor: Color) -> void:
	c.draw_texture_rect_region(folha(), r, FormasMapa.CHEIO, cor)


## Traço reto suavizado. Desfaz a transformação de desenho que estiver valendo.
static func risco(c: CanvasItem, a: Vector2, b: Vector2, grossura: float, cor: Color) -> void:
	c.draw_set_transform(a, (b - a).angle())
	c.draw_texture_rect_region(folha(), Rect2(0, -grossura * 0.55, a.distance_to(b), grossura * 1.1), FormasMapa.RISCO, cor)
	c.draw_set_transform_matrix(Transform2D.IDENTITY)


static func tracejado(c: CanvasItem, a: Vector2, b: Vector2, cor: Color, grossura: float, passo: float) -> void:
	c.draw_set_transform(a, (b - a).angle())
	var d := 0.0
	var total := a.distance_to(b)
	while d < total:
		c.draw_texture_rect_region(folha(), Rect2(d, -grossura * 0.55, minf(passo, total - d), grossura * 1.1), FormasMapa.RISCO, cor)
		d += passo * 2.0
	c.draw_set_transform_matrix(Transform2D.IDENTITY)


## Um dos quadros da chama, para um relógio em segundos.
static func quadro(t: float) -> int:
	return int(t * 16.0 * 6.0 / TAU) & 15


## Línguas de fogo de uma poça com este raio.
static func fogo(c: CanvasItem, p: Vector2, r: float, tamanho: float, t: float, vira: bool) -> void:
	var k := r / 48.0
	var area := Rect2(p.x - 50.0 * k, p.y - 68.0 * k * tamanho, 100.0 * k, 90.0 * k * tamanho)
	if vira:
		area.size.x = -area.size.x
	c.draw_texture_rect_region(folha(), area, FormasMapa.FOGO[quadro(t)])


## Chama de tocha com o pé em "p". No tamanho 1 tem 30 de altura.
static func chama(c: CanvasItem, p: Vector2, t: float, tamanho := 1.0) -> void:
	c.draw_texture_rect_region(folha(), Rect2(p + Vector2(-17, -44) * tamanho, Vector2(34, 50) * tamanho), FormasMapa.TOCHA[quadro(t)])
