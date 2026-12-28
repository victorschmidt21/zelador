class_name Ralo
extends Peca
## Puxa os heróis em volta. Quem chega ao meio e está fraco é engolido.

const FORCA := 1700.0

var sugando := 0.0

var _pegos: Array[Heroi] = []


func _ready() -> void:
	super()
	z_index = -1


func _efeito(_direcao: Vector2) -> void:
	sugando = dados.duracao
	_pegos.clear()
	Efeitos.anel(global_position, alcance(), Color("7fd6e8"), 0.4)
	Efeitos.impacto(0.02, 5)
	Som.tocar(&"ralo")


func _physics_process(dt: float) -> void:
	super(dt)
	if sugando <= 0.0:
		return
	sugando -= dt
	for h in herois_perto(alcance()):
		var ate := global_position - h.global_position
		if ate.length() > 20.0:
			h.empurrao += ate.normalized() * FORCA * h.dados.leveza * dt
		if ate.length() < 40.0 and h not in _pegos:
			_pegos.append(h)
			if h.vida < h.vida_maxima * multiplicador() and not h.dados.chefe and not h.bolha:
				Efeitos.texto(global_position + Vector2(0, -40), "Glub!", Color("7fd6e8"), 24)
				h.machucar(9999.0, Vector2.ZERO, true)
			else:
				h.machucar(dano(), Vector2.ZERO, true)
				h.atordoar(0.7)


func restaurar() -> void:
	super()
	sugando = 0.0
