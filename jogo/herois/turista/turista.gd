class_name Turista
extends Heroi
## Veio com o pacote. Fraco, rápido e em bando: é o herói feito para o combo.

var preparando := 0.0
var golpeando := 0.0
var _acertou := false
var _recarga := randf_range(0.3, 1.0)


func _agir(dt: float) -> void:
	golpeando -= dt
	_recarga -= dt
	var ate := alvo.global_position - global_position
	if golpeando > 0.0:
		_espetar(ate)
		return
	if preparando > 0.0:
		preparando -= dt
		if preparando <= 0.0:
			_recarga = dados.golpe_recarga
			golpeando = 0.16
			_acertou = false
			empurrao += Vector2.from_angle(frente) * dados.avanco
			Som.tocar(&"golpe")
			_espetar(ate)
		return
	frente = ate.angle()
	if ate.length() > dados.golpe_distancia:
		# Cada um chega por um lado: o bando cerca em vez de fazer fila.
		var volta := ate.orthogonal().normalized() * _lado * minf(ate.length() * 0.35, 90.0) if vendo() else Vector2.ZERO
		andar_ate(na_frente() + volta)
	elif _recarga <= 0.0:
		preparando = dados.golpe_preparo


func _espetar(ate: Vector2) -> void:
	if not _acertou and ate.length() < dados.golpe_alcance:
		_acertou = true
		alvo.apanhar(global_position, 220.0)


func _interromper() -> void:
	preparando = 0.0
