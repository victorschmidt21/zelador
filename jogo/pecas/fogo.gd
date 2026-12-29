class_name Fogo
extends Node2D
## Todo o fogo da sala. O zelador é à prova de fogo; os heróis, não.

const LIMITE := 40
const CHAO: Texture2D = preload("res://arte/particulas/scorch_02.png")

var _focos: Array[Dictionary] = []
var _calor := Node2D.new()
var _luzes: Array[Luz] = []


func acender(p: Vector2, raio: float, duracao: float) -> void:
	if _focos.size() < LIMITE:
		_focos.append({p = p, r = raio, t = duracao})


func queima(p: Vector2) -> bool:
	for f in _focos:
		var d: Vector2 = p - f.p
		if Vector2(d.x, d.y * 1.4).length() < f.r + 6.0:
			return true
	return false


func quantos() -> int:
	return _focos.size()


func apagar() -> void:
	_focos.clear()
	queue_redraw()


func _physics_process(dt: float) -> void:
	for f in _focos:
		f.t -= dt
	_focos = _focos.filter(func(f: Dictionary) -> bool: return f.t > 0.0)


func _process(_dt: float) -> void:
	queue_redraw()
	_calor.queue_redraw()
	# Uma luz a cada três focos basta para iluminar a poça inteira.
	for i in _luzes.size():
		var l := _luzes[i]
		var k := i * 3 + 1
		l.visible = k < _focos.size() or (i == 0 and not _focos.is_empty())
		if l.visible:
			var f := _focos[mini(k, _focos.size() - 1)]
			l.position = f.p
			l.forca = 1.3 * clampf(f.t * 1.5, 0.0, 1.0)


func _ready() -> void:
	material = Traco.sem_luz()
	_calor.material = Traco.soma()
	_calor.z_index = -1
	_calor.draw.connect(func() -> void:
		for f in _focos:
			var r: float = f.r * 3.4
			_calor.draw_texture_rect(Traco.mancha(), Rect2(f.p - Vector2(r, r * 0.8), Vector2(r * 2, r * 1.6)), false, Color(1.0, 0.36, 0.08, 0.2 * clampf(f.t * 1.5, 0.0, 1.0))))
	add_child(_calor)
	for i in 3:
		var l := Luz.criar(Color("ff7a2a"), 1.3, 460.0, 0.2)
		l.visible = false
		_luzes.append(l)
		add_child(l)


func _draw() -> void:
	var tempo := Time.get_ticks_msec() / 1000.0
	for f in _focos:
		var s := clampf(f.t * 1.5, 0.0, 1.0)
		var r: float = f.r * 1.75
		draw_texture_rect(CHAO, Rect2(f.p - Vector2(r, r * 0.72), Vector2(r * 2, r * 1.44)), false, Color(0.12, 0.05, 0.08, 0.8 * s))
	for camada: Array in [[1.05, Color("a5321c")], [0.86, Color("e8581c")], [0.6, Color("ff9a2e")]]:
		for f in _focos:
			var s := clampf(f.t * 2.5, 0.2, 1.0) * float(camada[0]) * (1.0 + 0.03 * sin(tempo * 8.0 + f.p.x))
			draw_colored_polygon(Traco.elipse(f.p, f.r * s, f.r * 0.6 * s, 0.0, TAU - 0.01, 20), Color(camada[1], clampf(f.t * 2.5, 0.0, 1.0)))
	for f in _focos:
		var s := clampf(f.t * 2.5, 0.2, 1.0)
		for i in 5:
			var base: Vector2 = f.p + Vector2((i - 2) * f.r * 0.36, sin(i * 2.3 + f.p.y) * f.r * 0.24 + 4.0)
			Tocha.chama(self, base, f.r * (0.85 + 0.2 * sin(i * 2.0)) * s, f.r * 0.2 * s, tempo + i * 1.3 + f.p.x, false)
