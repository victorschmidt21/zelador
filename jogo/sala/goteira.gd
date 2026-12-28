class_name Goteira
extends Node2D
## Memorando Goteira elétrica: marca o chão e, um instante depois, cai um raio.

const RAIO := 64.0
const AVISO := 1.15
const INTERVALO := 3.2

var _marcas: Array[Dictionary] = []
var _espera := 2.0


func _ready() -> void:
	material = Traco.sem_luz()
	z_index = -1


func limpar() -> void:
	_marcas.clear()
	_espera = 2.0
	queue_redraw()


func _physics_process(dt: float) -> void:
	if Turno.memorando != &"goteira":
		return
	_espera -= dt
	if _espera <= 0.0:
		_espera = INTERVALO
		var alvos: Array = get_tree().get_nodes_in_group(&"herois")
		alvos.append(Sala.atual.zelador)
		var a: Node2D = alvos.pick_random()
		var p := a.position + Vector2.from_angle(randf() * TAU) * randf_range(0.0, 60.0)
		_marcas.append({p = p.clamp(Sala.AREA.position + Vector2(30, 40), Sala.AREA.end - Vector2(30, 30)), t = AVISO})
	for m in _marcas:
		m.t -= dt
		if m.t <= 0.0:
			_cair(m.p)
	_marcas = _marcas.filter(func(m: Dictionary) -> bool: return m.t > 0.0)
	queue_redraw()


func _cair(p: Vector2) -> void:
	for i in 3:
		Efeitos.raio(Vector2(p.x + randf_range(-60, 60), 20), p)
	Efeitos.clarao(p, 70.0, Color("cfe9ff"))
	Efeitos.impacto(0.03, 9)
	Som.tocar(&"raio")
	for h: Heroi in get_tree().get_nodes_in_group(&"herois"):
		if h.position.distance_to(p) < RAIO + h.raio * 0.5:
			h.atordoar(0.8)
			h.machucar(Turno.memo(&"goteira", 0.0), Vector2.ZERO, true)
	for x: Peca in get_tree().get_nodes_in_group(&"pecas"):
		if x.position.distance_to(p) < RAIO:
			x.reagir(p.direction_to(x.position) if p != x.position else Vector2.DOWN)
	var z := Sala.atual.zelador
	if z.position.distance_to(p) < RAIO:
		z.apanhar(p + Vector2(0.1, 0), 260.0)


func _draw() -> void:
	for m in _marcas:
		var k := 1.0 - float(m.t) / AVISO
		draw_circle(m.p, RAIO, Color(0.55, 0.85, 1.0, 0.16))
		draw_circle(m.p, RAIO * k, Color(0.55, 0.85, 1.0, 0.22))
		draw_arc(m.p, RAIO, 0, TAU, 40, Color("9fdcff"), 4, true)
