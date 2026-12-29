extends Node2D
## Autoload "Efeitos": faíscas, textos, congelamento e tremor de tela.
## É daqui que vem boa parte da sensação de impacto.

const LIMITE_FAISCAS := 350

## Os testes desligam para não congelar o tempo.
var congelamento_ligado := true

## Carregada no _ready, e não com preload, para o primeiro import do projeto não falhar.
var _fonte: Font
var _nuvem: Texture2D
var _estrela: Texture2D
var _faiscas: Array[Dictionary] = []
var _textos: Array[Dictionary] = []
var _nuvens: Array[Dictionary] = []
var _claroes: Array[Dictionary] = []
var _aneis: Array[Dictionary] = []
var _raios: Array[Dictionary] = []
var _congelar_ate := 0
var _lento_ate := 0
var _tremor := 0.0
## A tela já foi redesenhada sem nenhum efeito.
var _limpo := true


func _ready() -> void:
	_nuvem = load("res://arte/particulas/smoke_07.png")
	_estrela = load("res://arte/particulas/star_08.png")
	_fonte = load("res://fontes/titan_one.woff2")
	z_index = 100
	material = Traco.sem_luz()
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(_delta: float) -> void:
	_atualizar_tempo()
	if get_tree().paused:
		return
	# Tempo real: as faíscas continuam voando durante o congelamento.
	var dt := minf(_delta if Engine.time_scale > 0.0 else 1.0 / 60.0, 0.05)
	_tremor = maxf(0.0, _tremor - 42.0 * dt)
	var vazio := _faiscas.is_empty() and _textos.is_empty() and _nuvens.is_empty() and _claroes.is_empty() and _aneis.is_empty() and _raios.is_empty()
	if vazio and _limpo:
		return
	var freio := pow(0.94, dt * 60.0)
	for f in _faiscas:
		f.p += f.v * dt
		f.v *= freio
	for t in _textos:
		t.p.y -= 38.0 * dt
	freio = pow(0.92, dt * 60.0)
	for n in _nuvens:
		n.p += n.v * dt
		n.v *= freio
	for lista: Array[Dictionary] in [_faiscas, _textos, _nuvens, _claroes, _aneis, _raios]:
		if not lista.is_empty():
			_envelhecer(lista, dt)
	# Mais um desenho depois que tudo acaba, para apagar o último.
	_limpo = vazio
	queue_redraw()


## Desconta o tempo e tira no lugar quem acabou, sem mudar a ordem.
func _envelhecer(lista: Array[Dictionary], dt: float) -> void:
	var fica := 0
	for d in lista:
		d.t -= dt
		if d.t > 0.0:
			lista[fica] = d
			fica += 1
	if fica < lista.size():
		lista.resize(fica)


func _atualizar_tempo() -> void:
	var agora := Time.get_ticks_msec()
	if agora < _congelar_ate:
		Engine.time_scale = 0.0
	elif agora < _lento_ate:
		Engine.time_scale = 0.3
	elif _congelar_ate > 0 or _lento_ate > 0:
		_congelar_ate = 0
		_lento_ate = 0
		Engine.time_scale = 1.0


## Para o jogo por um instante e treme a câmera.
func impacto(congelar: float, tremor: float) -> void:
	_tremor = maxf(_tremor, tremor)
	if tremor >= 3.0:
		Entrada.vibrar(tremor / 12.0, (tremor - 5.0) / 12.0, 0.07 + congelar)
	if congelar > 0.0 and congelamento_ligado:
		Engine.time_scale = 0.0
		_congelar_ate = maxi(_congelar_ate, Time.get_ticks_msec() + int(congelar * 1000.0))


func camera_lenta(duracao: float) -> void:
	if congelamento_ligado:
		_lento_ate = Time.get_ticks_msec() + int(duracao * 1000.0)


func anel(p: Vector2, raio: float, cor: Color, duracao := 0.4) -> void:
	_aneis.append({p = p, r = raio, cor = cor, t = duracao, m = duracao})


func raio(de: Vector2, ate: Vector2) -> void:
	_raios.append({a = de, b = ate, t = 0.16})


func desvio_camera() -> Vector2:
	return Vector2(randf() - 0.5, randf() - 0.5) * _tremor * Opcoes.tremor / 10.0


func faiscas(p: Vector2, n: int, cor: Color, forca := 260.0) -> void:
	for i in n:
		if _faiscas.size() >= LIMITE_FAISCAS:
			return
		var v := Vector2.from_angle(randf() * TAU) * forca * randf_range(0.3, 1.0)
		_faiscas.append({p = p, v = v, t = randf_range(0.3, 0.65), m = 0.6, cor = cor, r = randf_range(2, 7)})


## Poeira ou fumaça que se espalha e some.
func fumaca(p: Vector2, n: int, cor := Color("cdbfd8"), tamanho := 26.0) -> void:
	for i in n:
		if _nuvens.size() < 80:
			var v := Vector2.from_angle(randf() * TAU) * Vector2(90, 45) * randf_range(0.4, 1.2)
			_nuvens.append({p = p, v = v, t = randf_range(0.35, 0.7), m = 0.7, cor = cor, r = tamanho * randf_range(0.6, 1.2), a = randf() * TAU})


## Estrela de impacto: um quadro de luz no ponto da pancada.
func clarao(p: Vector2, tamanho: float, cor := Color("fff0b8")) -> void:
	if not Opcoes.claroes:
		return
	_claroes.append({p = p, r = tamanho, cor = cor, t = 0.13, a = randf() * TAU})


func rastro(p: Vector2, cor: Color, r: float) -> void:
	if _faiscas.size() < LIMITE_FAISCAS:
		_faiscas.append({p = p, v = Vector2.ZERO, t = 0.2, m = 0.2, cor = cor, r = r})


func texto(p: Vector2, s: String, cor := Traco.PLACA, tamanho := 20) -> void:
	_textos.append({p = p, s = s, cor = cor, tam = tamanho, t = 0.8})


func quantas_faiscas() -> int:
	return _faiscas.size()


func limpar() -> void:
	_faiscas.clear()
	_textos.clear()
	_aneis.clear()
	_nuvens.clear()
	_claroes.clear()
	_raios.clear()
	_lento_ate = 0
	_tremor = 0.0
	_congelar_ate = 0
	Engine.time_scale = 1.0


func _draw() -> void:
	for n in _nuvens:
		var k: float = clampf(n.t / n.m, 0.0, 1.0)
		var raio_nuvem: float = n.r * (1.6 - k * 0.8)
		draw_set_transform(n.p, n.a + k)
		draw_texture_rect(_nuvem, Rect2(-raio_nuvem, -raio_nuvem, raio_nuvem * 2, raio_nuvem * 2), false, Color(n.cor, k * 0.75))
	for c in _claroes:
		var k: float = c.t / 0.13
		var tam: float = c.r * (1.3 - k * 0.4)
		draw_set_transform(c.p, c.a)
		Formas.brilho(self, Rect2(-tam, -tam, tam * 2, tam * 2), Color(c.cor, k * 0.8))
		draw_texture_rect(_estrela, Rect2(-tam * 1.3, -tam * 1.3, tam * 2.6, tam * 2.6), false, Color(1, 1, 1, k))
	draw_set_transform(Vector2.ZERO)
	for a in _aneis:
		var k: float = a.t / a.m
		var raio_anel: float = a.r * (1.0 - k * 0.6)
		Formas.anel(self, a.p, raio_anel, 26, Color(a.cor, k * 0.35))
		Formas.anel(self, a.p, raio_anel, 8, Color(a.cor, k))
		Formas.anel(self, a.p, raio_anel, 3, Color(1, 1, 1, k))
	for r in _raios:
		var pts := PackedVector2Array([r.a])
		for i in range(1, 5):
			pts.append(r.a.lerp(r.b, i / 5.0) + Vector2(randf_range(-13, 13), randf_range(-13, 13)))
		pts.append(r.b)
		for i in 5:
			Formas.risco(self, pts[i], pts[i + 1], 8, Color("6fe0ff"))
			Formas.disco(self, pts[i + 1], 4, Color("6fe0ff"))
		for i in 5:
			Formas.risco(self, pts[i], pts[i + 1], 3, Color.WHITE)
	for f in _faiscas:
		var cor: Color = f.cor
		cor.a *= clampf(f.t / f.m, 0.0, 1.0)
		if f.v == Vector2.ZERO:
			var g: float = f.r * 2.1 * clampf(f.t / f.m, 0.3, 1.0)
			Formas.brilho(self, Rect2(f.p - Vector2(g, g), Vector2(g, g) * 2), cor)
		else:
			Formas.brilho(self, Rect2(f.p - Vector2(f.r, f.r) * 2, Vector2(f.r, f.r) * 4), Color(cor, cor.a * 0.35))
	# Fagulha esticada no sentido do voo. Numa volta à parte: alternar imagem e
	# traço, ou suavizar o traço, faria de cada faísca um desenho separado.
	for f in _faiscas:
		if f.v != Vector2.ZERO:
			var cor: Color = f.cor
			cor.a *= clampf(f.t / f.m, 0.0, 1.0)
			var dir: Vector2 = f.v.normalized()
			var comprido: float = clampf(f.v.length() * 0.035, 1.0, 12.0)
			draw_line(f.p - dir * comprido, f.p + dir * f.r, cor, f.r * 1.3)
	var vista := (Sala.atual.camera.position if is_instance_valid(Sala.atual) and Sala.atual.camera else Vector2(600, 350)) - Vector2(600, 350)
	for t in _textos:
		var a := clampf(t.t * 3.0, 0.0, 1.0)
		var largura := _fonte.get_string_size(t.s, HORIZONTAL_ALIGNMENT_LEFT, -1, t.tam).x
		var p := Vector2(clampf(t.p.x - largura / 2.0, vista.x + 12.0, maxf(vista.x + 12.0, vista.x + 1188.0 - largura)), t.p.y)
		draw_string_outline(_fonte, p, t.s, HORIZONTAL_ALIGNMENT_LEFT, -1, t.tam, 8, Color(Traco.TINTA, a))
		draw_string(_fonte, p, t.s, HORIZONTAL_ALIGNMENT_LEFT, -1, t.tam, Color(t.cor, a))
