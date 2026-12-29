class_name Espinho
extends Objeto
## Placa de espinhos: abaixada, treme de aviso, sobe. Fura quem estiver em cima.

const BAIXO := 2.3
const AVISO := 0.65
const ALTO := 0.8
const DANO := 34.0

var _pegos: Array = []


func _init() -> void:
	rasteiro = true
	raio = 40.0


func _ready() -> void:
	super()
	# Cada placa no seu ritmo, mas vizinhas juntas.
	tempo = fposmod(position.x * 0.004 + position.y * 0.002, 1.0) * 3.0


## 0 = abaixado, 1 = tremendo, 2 = em pé.
func fase() -> int:
	var t := fposmod(tempo, BAIXO + AVISO + ALTO)
	return 0 if t < BAIXO else (1 if t < BAIXO + AVISO else 2)


func golpe(_direcao: Vector2) -> void:
	# Martelada adianta o ciclo: a armadilha também é do Zé.
	if fase() == 0:
		tempo = BAIXO + AVISO * 0.6
		balanco = 0.3


func barra_tiro() -> bool:
	return false


func _physics_process(dt: float) -> void:
	var antes := fase()
	super(dt)
	if fase() != 2:
		_pegos.clear()
		return
	if antes != 2:
		Som.tocar(&"espinho")
		Efeitos.faiscas(global_position, 5, Color("cfd6e2"), 160.0)
	var alvos: Array = get_tree().get_nodes_in_group(&"herois")
	for h: Heroi in alvos:
		if h not in _pegos and h.altura < 5.0 and _em_cima(h.global_position):
			_pegos.append(h)
			h.machucar(DANO, Vector2.ZERO, true)
	var z := Sala.atual.zelador
	if z not in _pegos and z.esquivando <= 0.0 and _em_cima(z.global_position):
		_pegos.append(z)
		z.apanhar(global_position + Vector2(0.1, 0), 200.0)


func _em_cima(p: Vector2) -> bool:
	var d := (p - global_position).abs()
	return d.x < 40.0 and d.y < 40.0
